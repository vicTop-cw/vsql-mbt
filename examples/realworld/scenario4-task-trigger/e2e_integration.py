"""R22: 端到端集成测试(fist-mbt 模拟任务流).

四场景全链验证(模拟 fist-mbt 任务生命周期: 待领取→已领取→执行中→待验收→已完成/已打回):
  1. 正常流: 插入→拾取→执行→done→验收(metrics 确认)
  2. 打回流: 插入→执行→瞬时失败→retry→再次执行→done
  3. 拒绝流: 插入→sandbox_deny→failed(持久, 不重试)
  4. 批量流: 插入 N 个→单轮拾取全部→逐个执行→批量验收

用法: python e2e_integration.py (需 PG 5433 在跑 + moon CLI)
"""
import sys
import os
import io
import json
import time
import tempfile
import shutil

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))
               if "e2e_integration" in __file__ else ".")

import psycopg2
from vsql_task_executor import codec, executor
from vsql_task_executor.executor import process_pending
from vsql_task_executor.metrics import make_collector

PG_DSN = os.environ.get("PG_DSN",
                        "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")

PASS = 0
FAIL = 0


def check(name, cond):
    global PASS, FAIL
    if cond:
        PASS += 1
        print(f"  PASS: {name}")
    else:
        FAIL += 1
        print(f"  FAIL: {name}")


def _connect():
    return psycopg2.connect(PG_DSN)


def _insert_task(name, src, target="js", task_type="moonbit", dialect=""):
    """插入任务行(返回 task_id)。触发器标记 pending。
    R22: 任务名加时间戳后缀(唯一约束下可重跑); 清理用完整前缀(不截断 name)。"""
    import time as _t
    full_name = f"{name}_{int(_t.time())}"
    tmp = os.path.join(tempfile.mkdtemp(prefix="e2e-"), "task.mbt" if task_type == "moonbit" else "task.vsql")
    with io.open(tmp, "w", encoding="utf-8") as f:
        f.write(src)
    blob = codec.compress(tmp, target=target, task_type=task_type, dialect=dialect)
    os.unlink(tmp)
    conn = _connect()
    conn.autocommit = True
    cur = conn.cursor()
    # R22: 清理旧 e2e 行(幂等重跑; 用完整 name 前缀, 不截断)
    cur.execute("DELETE FROM meta.code_tasks WHERE task_name LIKE %s", (name + "\\_%",))
    cur.execute(
        "INSERT INTO meta.code_tasks (task_name, code_blob) VALUES (%s, %s) RETURNING task_id",
        (full_name, blob))
    tid = cur.fetchone()[0]
    conn.close()
    return tid


def _get_task(tid):
    """读取任务行(status/result/error_code/retry_count)。"""
    conn = _connect()
    conn.autocommit = True
    cur = conn.cursor()
    cur.execute(
        "SELECT status, result, error_code, retry_count FROM meta.code_tasks WHERE task_id = %s",
        (tid,))
    row = cur.fetchone()
    conn.close()
    return {"status": row[0], "result": row[1] or "", "error_code": row[2], "retry_count": row[3]}


def scenario1_normal_flow():
    """场景1 正常流: 插入→拾取→执行→done→验收。"""
    print("\n[scenario1] normal flow (insert → pickup → execute → done → verify):")
    src = 'fn main {\n  let mut s : Int = 0\n  for i in 1..<6 {\n    s = s + i\n  }\n  println("sum1to5=" + s.to_string())\n}\n'
    tid = _insert_task("e2e_s1_normal", src)
    t0 = _get_task(tid)
    check("S1a inserted as pending", t0["status"] == "pending")
    # 执行器拾取
    conn = _connect()
    results = process_pending(conn, task_id=tid, quiet=True)
    conn.close()
    r = results[0]
    check("S1b executor returns done", r.status == "done" and r.error_code == "none")
    check("S1c output contains sum1to5=15", "sum1to5=15" in r.output)
    t1 = _get_task(tid)
    check("S1d DB status=done, retry_count=0",
          t1["status"] == "done" and t1["retry_count"] == 0)
    # metrics 确认(fist-mbt 看板消费面)
    mc = make_collector()
    tail = mc.tail(n=50)
    check("S1e metrics emitted for task",
          any(rec.get("task_id") == tid for rec in tail))


def scenario2_bounce_flow():
    """场景2 打回流: 插入→执行→瞬时失败→retry→再次执行→done。
    注: 真实瞬时失败难构造(timeout 需长任务), 用 retry_count 手动模拟打回。"""
    print("\n[scenario2] bounce flow (insert → fail → retry → re-execute → done):")
    src = 'fn main {\n  println("bounce ok")\n}\n'
    tid = _insert_task("e2e_s2_bounce", src)
    # 手动模拟: 置 retry_count=1 + status=pending(模拟打回后重试)
    conn = _connect()
    conn.autocommit = True
    cur = conn.cursor()
    cur.execute("UPDATE meta.code_tasks SET retry_count = 1 WHERE task_id = %s", (tid,))
    conn.close()
    t0 = _get_task(tid)
    check("S2a pre-set retry_count=1", t0["retry_count"] == 1)
    # 执行器拾取(retry_count 已 1, 成功则不再增)
    conn = _connect()
    results = process_pending(conn, task_id=tid, quiet=True)
    conn.close()
    r = results[0]
    check("S2b re-execute done", r.status == "done")
    t1 = _get_task(tid)
    check("S2c retry_count stays 1 (success not counted)", t1["retry_count"] == 1)
    check("S2d output contains 'bounce ok'", "bounce ok" in t1["result"])


def scenario3_deny_flow():
    """场景3 拒绝流: 插入→sandbox_deny→failed(持久, 不重试)。"""
    print("\n[scenario3] deny flow (insert → sandbox_deny → failed, no retry):")
    net_src = 'import {\n  "moonbitlang/core/net" @net,\n}\nfn main {\n  net.connect("evil.com")\n}\n'
    tid = _insert_task("e2e_s3_deny", net_src)
    conn = _connect()
    results = process_pending(conn, task_id=tid, quiet=True)
    conn.close()
    r = results[0]
    check("S3a sandbox_deny rejected", r.status == "failed" and r.error_code == "sandbox_deny")
    t1 = _get_task(tid)
    check("S3b DB status=failed, retry_count=0 (no retry for persistent)",
          t1["status"] == "failed" and t1["retry_count"] == 0)
    check("S3c result contains sandbox deny reason", "sandbox deny" in t1["result"])


def scenario4_batch_flow():
    """场景4 批量流: 插入 N 个→单轮拾取全部→逐个执行→批量验收。"""
    print("\n[scenario4] batch flow (insert N → single pickup → execute all → batch verify):")
    n = 3
    tids = []
    for i in range(n):
        src = f'fn main {{\n  println("batch_task_{i}")\n}}\n'
        tids.append(_insert_task(f"e2e_s4_batch_{i}", src))
    check("S4a inserted %d tasks" % n, len(tids) == n)
    # 单轮拾取(不指定 task_id → 批量)
    conn = _connect()
    results = process_pending(conn, quiet=True)
    conn.close()
    done_count = sum(1 for r in results if r.status == "done")
    check("S4b single pickup executed %d+%d task(s)" % (n, len(results) - n),
          done_count >= n)
    # 批量验收
    all_done = all(_get_task(t)["status"] == "done" for t in tids)
    check("S4c all %d tasks done in DB" % n, all_done)
    # 批量 metrics
    mc = make_collector()
    tail = mc.tail(n=100)
    emitted = sum(1 for rec in tail if rec.get("task_id") in tids)
    check("S4d metrics emitted for batch tasks", emitted >= n)


def main():
    print("R22 e2e integration (fist-mbt simulated task flow):")
    try:
        scenario1_normal_flow()
        scenario2_bounce_flow()
        scenario3_deny_flow()
        scenario4_batch_flow()
    except Exception as e:
        import traceback
        traceback.print_exc()
        print(f"\n[e2e] fatal: {e}")
        return 1
    print(f"\ntotal: PASS={PASS} FAIL={FAIL}")
    return 0 if FAIL == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
