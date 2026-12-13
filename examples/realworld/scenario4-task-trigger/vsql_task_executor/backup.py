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
import hashlib

# dump/restore 的全列(与 SCHEMA_PG meta.code_tasks 列序对齐)
TASK_COLUMNS = ("task_id", "task_name", "code_blob", "namespace", "status",
                "result", "error_code", "exit_code", "duration_ms",
                "depends_on", "priority", "timeout_s", "retry_count", "tags")


def _lines_checksum(task_lines):
    """R78: 任务行 sha256 校验和(hex)。task_lines 为不含换行的 JSON 字符串列表。"""
    return hashlib.sha256("\n".join(task_lines).encode("utf-8")).hexdigest()


def dump_tasks(backend, namespace, output=None):
    """备份: namespace 全部任务全列导出 → JSONL 文件。

    output: 输出路径(None=backup_<namespace>.jsonl)。
    返回 (count, path)。损坏/缺列字段以 None 容错序列化。
    R78: 首行写 meta 头(count+checksum)——verify_roundtrip 往返校验用。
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
    lines = []
    for row in cur.fetchall():
        rec = dict(zip(TASK_COLUMNS, row))
        lines.append(json.dumps(rec, ensure_ascii=False, default=str))
    checksum = _lines_checksum(lines)
    with io.open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps({"_meta": True, "kind": "full", "count": len(lines),
                            "checksum": checksum}) + "\n")
        for line in lines:
            f.write(line + "\n")
    count = len(lines)
    return count, path


def restore_tasks(backend, input_path, namespace=None, update_existing=False):
    """恢复: JSONL → DB(缺省幂等——task_id 已存在则跳过, 不覆盖现有行)。

    namespace: 覆盖目标 namespace(None=保留 dump 原值, 跨租户迁移用)。
    update_existing: True 时已存在行改为 UPDATE 覆盖(R67 增量回放语义——
        增量备份携带状态变化, 必须更新已有行; 全量恢复保持跳过语义不变)。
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
                if rec.get("_meta"):
                    continue  # R78: meta 头行(count/checksum)不是任务行, restore 跳过
                tid = rec.get("task_id")
                if tid is None:
                    bad += 1
                    continue
                ns = namespace if namespace is not None else rec.get("namespace", "default")
                # 幂等: task_id 是全局主键——已存在默认跳过; 增量回放(update)则覆盖
                cur = backend.conn.cursor()
                cur.execute(
                    "SELECT 1 FROM meta.code_tasks WHERE task_id = %s",
                    (tid,),
                )
                exists = cur.fetchone()
                if exists and not update_existing:
                    skipped += 1
                    continue
                if exists:
                    cur.execute(
                        "UPDATE meta.code_tasks SET task_name = %s, code_blob = %s, "
                        "namespace = %s, status = %s, result = %s, error_code = %s, "
                        "exit_code = %s, duration_ms = %s, depends_on = %s, priority = %s, "
                        "timeout_s = %s, retry_count = %s, tags = %s WHERE task_id = %s",
                        (rec.get("task_name", ""), rec.get("code_blob", ""), ns,
                         rec.get("status", "pending"), rec.get("result"), rec.get("error_code"),
                         rec.get("exit_code"), rec.get("duration_ms"), rec.get("depends_on", ""),
                         rec.get("priority", 0), rec.get("timeout_s", 0), rec.get("retry_count", 0),
                         rec.get("tags", ""), tid),
                    )
                    restored += 1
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
    meta 头行(R67 增量)以 {"_meta": true, ...} 标记——合法 JSON 但无 task_id,
    verify/restore 均按各自既有语义处理(verify 计 bad? 不——meta 行入不了
    task_id 分支会被计 bad, 故这里显式跳过 meta 行)。
    """
    valid = bad = 0
    with io.open(dump_path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                rec = json.loads(line)
                if rec.get("_meta"):
                    continue  # R67: 增量 meta 头行, 不计 valid/bad
                if rec.get("task_id") is not None:
                    valid += 1
                    continue
            except json.JSONDecodeError:
                pass
            bad += 1
    return {"valid": valid, "bad": bad}


def verify_roundtrip(dump_path):
    """R78 往返校验: meta 头声明的 count/checksum 与任务行实况对账。

    无 meta 头(R78 前旧格式)→ {"applicable": False}；有 → 逐行重算 sha256 对比，
    返回 {"applicable": True, "expected": N, "actual": M, "checksum_ok": bool}。
    """
    with io.open(dump_path, "r", encoding="utf-8") as f:
        lines = [l.rstrip("\n") for l in f if l.strip()]
    if not lines:
        return {"applicable": False}
    try:
        meta = json.loads(lines[0])
    except json.JSONDecodeError:
        return {"applicable": False}
    if not meta.get("_meta"):
        return {"applicable": False}
    task_lines = lines[1:]
    checksum = _lines_checksum(task_lines)
    return {"applicable": True,
            "expected": meta.get("count", -1),
            "actual": len(task_lines),
            "checksum_ok": checksum == meta.get("checksum")}


def dump_incremental(backend, namespace, watermark_path, output=None):
    """R67 增量备份: 仅导出水位之后变化(created_at/finished_at > 水位)的任务。

    水位文件存上次备份的最大时间戳(epoch 秒); 首次备份=全量(无水位)。
    dump 文件首行为 meta 头 {"_meta": true, "watermark": <新水位>, "namespace": ...}——
    restore/verify 已跳过该行。恢复依赖 restore_tasks 的 task_id 幂等(重放安全)。

    返回 {"count": N, "path": ..., "watermark": <新水位>}(count 不含 meta 行)。
    """
    # 1. 读旧水位(ISO 朴素时间戳串; 无文件/损坏 → None=全量)
    last = None
    if os.path.exists(watermark_path):
        try:
            with io.open(watermark_path, "r", encoding="utf-8") as f:
                last = f.read().strip() or None
        except OSError:
            last = None
    cur = backend.conn.cursor()
    # R67: created_at 是无时区列(服务器墙钟)——比较直接用朴素时间戳串,
    # 不经 epoch 中转(时区二次偏移实测漏采)
    if last:
        cur.execute(
            "SELECT task_id, task_name, code_blob, namespace, status, result, "
            "error_code, exit_code, duration_ms, depends_on, priority, timeout_s, "
            "retry_count, tags, created_at, finished_at "
            "FROM meta.code_tasks WHERE namespace = %s "
            "AND (created_at >= %s OR finished_at >= %s) ORDER BY task_id",
            (namespace, last, last),
        )
    else:
        cur.execute(
            "SELECT task_id, task_name, code_blob, namespace, status, result, "
            "error_code, exit_code, duration_ms, depends_on, priority, timeout_s, "
            "retry_count, tags, created_at, finished_at "
            "FROM meta.code_tasks WHERE namespace = %s ORDER BY task_id",
            (namespace,),
        )
    rows = cur.fetchall()
    # R67: 立即提交读事务——PG 的 CURRENT_TIMESTAMP 是事务起始时间, 若保持
    # 事务开启, 后续 insert_task 落进同一事务会拿到旧时间戳(实测水位==新行
    # created_at, 增量漏采); 提交释放快照, 后续插入才有新鲜时间戳
    backend.conn.commit()
    # 2. 新水位 = DB 服务器本地墙钟(与 created_at 同源: 同为无时区朴素时间戳)
    cur.execute("SELECT now()::timestamp")
    new_watermark = str(cur.fetchone()[0])
    backend.conn.commit()
    path = output or f"backup_{namespace}_incr.jsonl"
    task_lines = []
    for row in rows:
        rec = dict(zip(TASK_COLUMNS, row))
        task_lines.append(json.dumps(rec, ensure_ascii=False, default=str))
    checksum = _lines_checksum(task_lines)
    with io.open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps({"_meta": True, "watermark": new_watermark,
                            "namespace": namespace, "since": last,
                            "kind": "incremental", "count": len(task_lines),
                            "checksum": checksum}) + "\n")
        for line in task_lines:
            f.write(line + "\n")
    count = len(task_lines)
    # 3. 提交水位(备份文件写成功才推进)
    with io.open(watermark_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(str(new_watermark) + "\n")
    return {"count": count, "path": path, "watermark": new_watermark}
