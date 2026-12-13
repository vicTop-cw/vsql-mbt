"""vsql_task_executor.audit: 任务生命周期审计日志(R28).

为 fist-mbt 依赖做准备: fist-mbt 的 call_log 是服务器端时钟不可篡改的调用台账——
本模块同构设计: 任务状态全变迁记录(追加式, 含时间戳/旧态/新态/触发原因),
供审计追溯与异常诊断。

审计事件类型(与 executor 状态变迁一一对应):
  - inserted:   任务插入(触发器 pending)
  - picked:     拾取(pending → running)
  - done:        执行成功(running → done)
  - failed:     执行失败(running → failed, 含 error_code)
  - retried:    重试回退(running/failed → pending, 含 retry_count)
  - reverted:   资源治理回退(budget/disk_quota → pending)
  - stuck_recovered: 悬挂回收(running → pending, 超阈值)
  - canceled:   任务取消(R29 预留)

JSONL 行格式(追加式, 与 metrics 同构):
  {"ts": "...", "task_id": N, "namespace": "...", "event": "picked",
   "from_status": "pending", "to_status": "running", "reason": "...", "extra": {...}}

不可篡改设计:
  - 只追加(append-only), 无 UPDATE/DELETE 接口
  - 每行独立 JSON(损坏行跳过不崩, 与 metrics 容错同构)
  - 时间戳由执行器侧时钟打点(与 fist-mbt call_log 服务器时钟策略对齐的本地近似)
"""
import os
import io
import json
import time

AUDIT_FILE_ENV = "VSQL_AUDIT_FILE"
DEFAULT_AUDIT_FILE = "vsql_tasks_audit.jsonl"

# 审计事件类型(与 executor 状态变迁一一对应)
# R44: dead 事件——重试耗尽进死信队列(running/failed → dead)
EVENTS = ("inserted", "picked", "done", "failed", "retried",
         "reverted", "stuck_recovered", "canceled", "dead",
         "quota_exceeded")


class AuditLogger:
    """任务生命周期审计日志器(追加式 JSONL, 不可篡改)。"""

    def __init__(self, path=None, max_bytes=None, max_backups=None):
        self.path = path or os.environ.get(AUDIT_FILE_ENV, DEFAULT_AUDIT_FILE)
        # R52: 轮转参数(环境变量可覆盖; None=用 rotation 模块默认 10MB/5 backups)
        self._rot_max_bytes = int(os.environ.get("VSQL_AUDIT_ROTATE_BYTES", max_bytes or 0)) or None
        self._rot_max_backups = int(os.environ.get("VSQL_AUDIT_ROTATE_BACKUPS", max_backups or 0)) or None

    def _rotate_check(self):
        """R52: 写入前轮转检查(文件超阈值 → rename 链轮转, 防大文件 I/O 风暴)。"""
        from .rotation import rotate_if_needed, DEFAULT_MAX_BYTES, DEFAULT_MAX_BACKUPS
        mb = self._rot_max_bytes or DEFAULT_MAX_BYTES
        bk = self._rot_max_backups or DEFAULT_MAX_BACKUPS
        return rotate_if_needed(self.path, mb, bk)

    def log(self, task_id, namespace, event, from_status, to_status,
            reason="", extra=None):
        """记录一次状态变迁(追加一行 JSONL)。

        task_id:     任务 ID
        namespace:   租户命名空间
        event:        事件类型(EVENTS 之一)
        from_status:  变迁前状态
        to_status:    变迁后状态
        reason:      触发原因(人可读)
        extra:        附加信息 dict(retry_count/error_code 等)
        """
        if event not in EVENTS:
            raise ValueError("unknown audit event: %s (valid: %s)" % (event, ", ".join(EVENTS)))
        record = {
            "ts": time.strftime("%Y-%m-%dT%H:%M:%S"),
            "task_id": task_id,
            "namespace": namespace,
            "event": event,
            "from_status": from_status,
            "to_status": to_status,
            "reason": reason,
            "extra": extra or {},
        }
        # R52: 写入前轮转检查(超阈值 → 轮转, 新写入从空文件开始)
        try:
            self._rotate_check()
        except Exception:
            pass  # 轮转失败不阻断写入(与容错同构)
        # R61: 线程安全追加(进程级锁, 防多 worker 并发写丢行/交错)
        from .rotation import append_line_safe
        append_line_safe(self.path, json.dumps(record, ensure_ascii=False))
        return record

    def tail(self, n=20, namespace=None, task_id=None):
        """末尾 n 条记录(可按 namespace/task_id 过滤)。"""
        if not os.path.exists(self.path):
            return []
        with io.open(self.path, encoding="utf-8") as f:
            lines = [l.strip() for l in f if l.strip()]
        out = []
        for line in reversed(lines):
            try:
                rec = json.loads(line)
            except json.JSONDecodeError:
                continue  # 损坏行跳过(容错, 与 metrics 同构)
            if namespace is not None and rec.get("namespace") != namespace:
                continue
            if task_id is not None and rec.get("task_id") != task_id:
                continue
            out.append(rec)
            if len(out) >= n:
                break
        out.reverse()
        return out

    def tail_page(self, page=1, page_size=50, namespace=None, task_id=None, max_bytes=262144):
        """R80: 分页消费末尾记录(尾部反向读取, 不全文件扫描)。

        page 从 1 起(1=最新记录); namespace/task_id 过滤在解析时应用。
        返回 {"items": [...], "page": N, "page_size": S, "has_more": bool}。
        has_more=True 表示可能还有更早分页(尾部窗口未覆盖文件头时恒 True)。
        """
        from .rotation import read_tail_lines
        if page < 1:
            page = 1
        lines, reached_start = read_tail_lines(self.path, max_bytes)
        parsed = []
        for line in reversed(lines):
            try:
                rec = json.loads(line)
            except json.JSONDecodeError:
                continue  # 损坏行跳过(容错)
            if namespace is not None and rec.get("namespace") != namespace:
                continue
            if task_id is not None and rec.get("task_id") != task_id:
                continue
            parsed.append(rec)
        start = (page - 1) * page_size
        items = parsed[start:start + page_size]
        has_more = (page * page_size < len(parsed)) or not reached_start
        return {"items": items, "page": page, "page_size": page_size, "has_more": has_more}

    def history(self, task_id, namespace=None):
        """单任务完整生命周期历史(时间序)。"""
        return self.tail(n=10000, namespace=namespace, task_id=task_id)

    def aggregate_events(self):
        """事件类型分布统计(审计概览)。"""
        from collections import Counter
        if not os.path.exists(self.path):
            return {}
        counts = Counter()
        with io.open(self.path, encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    rec = json.loads(line)
                    counts[rec.get("event", "?")] += 1
                except json.JSONDecodeError:
                    pass
        return dict(counts)


def make_audit_logger(path=None):
    """工厂: make_audit_logger() 或 make_audit_logger(path="...")。"""
    return AuditLogger(path)
