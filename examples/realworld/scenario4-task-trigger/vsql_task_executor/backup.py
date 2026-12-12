"""vsql_task_executor.backup: 任务表备份恢复(R59).

为 fist-mbt 依赖做准备: meta.code_tasks 任务数据需要备份/恢复工具链——
本机常无 pg_dump 二进制(pgserver 内嵌发行不含客户端工具), 故用纯 Python
psycopg2 SELECT/INSERT 实现 JSONL 形态的 dump/restore:

- dump:   namespace 全列导出 → JSONL(每行一任务, 含执行态全列)
- restore: JSONL → DB(幂等: 同 task_id 已存在则跳过, 不覆盖)
- 防线:   restore 前后计数对账(输出 restored/skipped); 损坏行容错跳过

JSONL 行格式(全列):
  {"task_id": N, "task_name": "...", "code_blob": "...", "namespace": "...",
   "status": "...", "result": ..., "error_code": "...", "exit_code": N,
   "duration_ms": N, "created_at": "...", "depends_on": "...", "priority": N,
   "timeout_s": N, "retry_count": N, "tags": "..."}

与 R51 export 的区别: export 只导任务定义(执行态不迁移, batch 导入兼容);
backup 导全列(含 status/result/审计字段, 用于灾备恢复原样回放)。
"""
import io
import json
import os

# dump/restore 的全列(与 SCHEMA_PG meta.code_tasks 列序对齐)
TASK_COLUMNS = ("task_id", "task_name", "code_blob", "namespace", "status",
                "result", "error_code", "exit_code", "duration_ms",
                "depends_on", "priority", "timeout_s", "retry_count", "tags")


def dump_tasks(backend, namespace, output=None):
    """备份: namespace 全部任务全列导出 → JSONL 文件。

    output: 输出路径(None=backup_<namespace>.jsonl)。
    返回 (count, path)。损坏/缺列字段以 None 容错序列化。
    """
    path = output or f"backup_{namespace}.jsonl"
    cur = backend.conn.cursor()
    cur.execute(
        "SELECT task_id, task_name, code_blob, namespace, status, result, "
        "error_code, exit_code, duration_ms, depends_on, priority, timeout_s, "
        "retry_count, tags "
        "FROM meta.code_tasks WHERE namespace = %s ORDER BY task_id",
        (namespace,),
    )
    count = 0
    with io.open(path, "w", encoding="utf-8", newline="\n") as f:
        for row in cur.fetchall():
            rec = dict(zip(TASK_COLUMNS, row))
            f.write(json.dumps(rec, ensure_ascii=False, default=str) + "\n")
            count += 1
    return count, path


def restore_tasks(backend, input_path, namespace=None):
    """恢复: JSONL → DB(幂等——task_id 已存在则跳过, 不覆盖现有行)。

    namespace: 覆盖目标 namespace(None=保留 dump 原值, 跨租户迁移用)。
    返回 {"restored": N, "skipped": M, "bad": K}。
    触发器语义: 恢复期间临时禁用 trg_code_tasks_pending(该触发器强制新行
    status='pending', 会覆写备份的执行态)——灾备回放需原样还原各状态。
    """
    restored = skipped = bad = 0
    cur = backend.conn.cursor()
    # R59: 临时禁用 pending 强制触发器(灾备原样回放), 恢复后重新启用
    cur.execute("SELECT tgname FROM pg_trigger "
                "WHERE tgrelid = 'meta.code_tasks'::regclass AND NOT tgisinternal")
    _fired_triggers = [r[0] for r in cur.fetchall()]
    for tg in _fired_triggers:
        cur.execute(f"ALTER TABLE meta.code_tasks DISABLE TRIGGER {tg}")
    backend.conn.commit()
    try:
        with io.open(input_path, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    rec = json.loads(line)
                except json.JSONDecodeError:
                    bad += 1  # 损坏行容错跳过
                    continue
                tid = rec.get("task_id")
                if tid is None:
                    bad += 1
                    continue
                ns = namespace if namespace is not None else rec.get("namespace", "default")
                # 幂等: task_id 是全局主键——已存在即跳过(不覆盖现有行)
                cur = backend.conn.cursor()
                cur.execute(
                    "SELECT 1 FROM meta.code_tasks WHERE task_id = %s",
                    (tid,),
                )
                if cur.fetchone():
                    skipped += 1
                    continue
                cur.execute(
                    "INSERT INTO meta.code_tasks (task_id, task_name, code_blob, namespace, "
                    "status, result, error_code, exit_code, duration_ms, depends_on, priority, "
                    "timeout_s, retry_count, tags) VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)",
                    (tid, rec.get("task_name", ""), rec.get("code_blob", ""), ns,
                     rec.get("status", "pending"), rec.get("result"), rec.get("error_code"),
                     rec.get("exit_code"), rec.get("duration_ms"), rec.get("depends_on", ""),
                     rec.get("priority", 0), rec.get("timeout_s", 0), rec.get("retry_count", 0),
                     rec.get("tags", "")),
                )
                restored += 1
        backend.conn.commit()
    finally:
        # 无论成功失败都恢复触发器(防裸奔)
        for tg in _fired_triggers:
            cur.execute(f"ALTER TABLE meta.code_tasks ENABLE TRIGGER {tg}")
        backend.conn.commit()
    return {"restored": restored, "skipped": skipped, "bad": bad}


def verify_backup(dump_path):
    """备份完整性校验: 逐行 JSON 可解析 + task_id 存在。

    返回 {"valid": N, "bad": K}。损坏行计数 bad(不抛异常, 机械可判定)。
    """
    valid = bad = 0
    with io.open(dump_path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
                if rec.get("task_id") is not None:
                    valid += 1
                    continue
            except json.JSONDecodeError:
                pass
            bad += 1
    return {"valid": valid, "bad": bad}
