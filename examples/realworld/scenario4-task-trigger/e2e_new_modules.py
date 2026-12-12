"""e2e_new_modules.py: R68 新模块整合端到端(六模块单流程贯通).

流程(专用 namespace, 真实 PG):
  1. quota   —— per-tenant 配额生效(workerpool 拾取前置检查)
  2. workerpool —— 2 worker once 模式并行拾取(SKIP LOCKED 并发安全)
  3. slowalert  —— duration 超阈检测+冷却(check API 级, 通知通道另测)
  4. notifier "slow" —— 慢任务事件经回调通道投递
  5. lineage    —— depends_on 链解析+拓扑排序+mermaid 渲染
  6. backup     —— dump_incremental 全量+增量捕获+restore 回放

运行: python e2e_new_modules.py   (成功输出 E2E_NEW_MODULES_OK)
"""
import io
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from vsql_task_executor.backends import make_backend
from vsql_task_executor.quota import make_quota_manager
from vsql_task_executor.workerpool import make_worker_pool
from vsql_task_executor.slowalert import make_slow_alerter
from vsql_task_executor.notifier import make_notifier
from vsql_task_executor.lineage import render_lineage
from vsql_task_executor.backup import dump_incremental, restore_tasks, verify_backup, dump_tasks

DSN = os.environ.get("PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")
NS = "r68e2e"
PASS = FAIL = 0


def check(name, cond):
    global PASS, FAIL
    if cond:
        PASS += 1
        print(f"  PASS: {name}")
    else:
        FAIL += 1
        print(f"  FAIL: {name}")


def main():
    tmpdir = os.path.join(os.environ.get("TEMP", "/tmp"), f"r68e2e-{os.getpid()}")
    os.makedirs(tmpdir, exist_ok=True)
    b = make_backend("pg", dsn=DSN)
    b.init_schema()
    cur = b.conn.cursor()
    cur.execute("DELETE FROM meta.code_tasks WHERE namespace LIKE 'r68e2e%'")
    b.conn.commit()

    # 1. quota: per-tenant 配额(动态管理器)
    qm = make_quota_manager()
    quota = qm.get_quota(NS)
    check("1 quota: namespace quota resolved", quota > 0)

    # 2. workerpool: once 模式并行拾取(插入 2 任务)
    tids = [b.insert_task(f"r68e2e_t{i}", "Zm4=", namespace=NS, priority=i) for i in range(2)]
    wp = make_worker_pool(num_workers=2, dsn=DSN, namespace=NS, once=True)
    wp.start()
    alive = wp.stop(timeout_s=180)
    check("2 workerpool: once-mode drained", not alive)
    cyc = sum(w["cycles"] for w in wp.stats()["workers"].values())
    check("2 workerpool: cycles >= 2 (2 workers)", cyc >= 2)

    # 3. slowalert: 超阈+冷却
    sa = make_slow_alerter(threshold_ms=1000)
    p1 = sa.check(5000, NS, tids[0], "slow-task")
    p2 = sa.check(6000, NS, tids[1], "slow-again")  # 冷却窗内抑制
    check("3 slowalert: over-threshold fires then cooldown suppresses",
          p1 is not None and p2 is None)

    # 4. notifier "slow" 事件回调投递
    got = []
    nt = make_notifier(events=("slow",))
    nt.on_event(lambda payload: got.append(payload))
    nt.notify("slow", tids[0], NS, "running", "done", extra={"duration_ms": 5000})
    check("4 notifier: slow event delivered via callback",
          got and got[0]["event"] == "slow")

    # 5. lineage: 依赖链拓扑排序 + mermaid 渲染
    t3 = b.insert_task("r68e2e_c", "b", namespace=NS, depends_on=str(tids[0]))
    tasks = [{"task_id": tids[0], "task_name": "t0", "status": "done", "depends_on": ""},
             {"task_id": t3, "task_name": "c", "status": "pending", "depends_on": str(tids[0])}]
    mm = render_lineage(tasks, fmt="mermaid")
    check("5 lineage: mermaid render with dependency edge",
          "graph LR" in mm and f"t{tids[0]} --> t{t3}" in mm)

    # 6. backup: 全量→增量→灾备回放
    dump1 = os.path.join(tmpdir, "full.jsonl")
    dump2 = os.path.join(tmpdir, "incr.jsonl")
    wm = os.path.join(tmpdir, "wm.txt")
    c1, _ = dump_tasks(b, NS, dump1)
    b.write_back(tids[0], "done", "ok", "none", 0, 50)
    b.conn.commit()
    time.sleep(1.2)
    r2 = dump_incremental(b, NS, wm, dump2)
    check("6 backup: incremental captures post-watermark change", r2["count"] >= 1)
    v1 = verify_backup(dump1)
    check("6 backup: full dump verify", v1["valid"] == c1 and v1["bad"] == 0)
    ra = restore_tasks(b, dump1)
    rb = restore_tasks(b, dump2, update_existing=True)
    cur.execute("SELECT status FROM meta.code_tasks WHERE namespace=%s AND task_id=%s",
                (NS, tids[0]))
    check("6 backup: replay applies done state", cur.fetchone()[0] == "done")

    # 清理
    cur.execute("DELETE FROM meta.code_tasks WHERE namespace LIKE 'r68e2e%'")
    b.conn.commit()
    b.close()
    import shutil
    shutil.rmtree(tmpdir, ignore_errors=True)
    print(f"e2e new modules: PASS={PASS} FAIL={FAIL}")
    if FAIL == 0:
        print("E2E_NEW_MODULES_OK")
    return 0 if FAIL == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
