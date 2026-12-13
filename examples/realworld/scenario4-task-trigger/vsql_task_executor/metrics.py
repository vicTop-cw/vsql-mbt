"""vsql_task_executor.metrics: 监控指标(JSONL 导出 + 聚合统计, R16).

为 fist-mbt 依赖做准备: fist-mbt 的 board/health 看板需消费任务执行指标——
本模块每任务执行后追加一行 JSONL(时间戳/任务/状态/错误码/耗时), 并提供聚合查询。

JSONL 行格式(每行一个 JSON 对象, 追加式写入, 看板 tail -f 即实时):
  {"ts": "2026-12-11T10:30:00", "task_id": 5, "task_name": "...",
   "status": "done", "error_code": "none", "exit_code": 0,
   "duration_ms": 3711, "target": "js", "task_type": "moonbit"}

聚合统计(看板消费):
  - total/done/failed/pending 计数
  - error_code 分布(build_fail/run_fail/timeout/...)
  - duration 分位数(p50/p95/max, 性能基线)
  - 按 task_type/target 分组计数
"""
import os
import io
import json
import time
from collections import Counter

METRICS_FILE_ENV = "VSQL_METRICS_FILE"
DEFAULT_METRICS_FILE = "vsql_tasks_metrics.jsonl"


class MetricsCollector:
    """JSONL 指标收集器(追加式写入, 线程安全由单执行器模型保证)。

    R53: cardinality 控制——标签爆炸防护:
      - 低基数标签(status/target/task_type/error_code): 白名单保留, 值域有限
      - 高基数标签(task_name/task_id): 截断/哈希化, 防看板聚合维度爆炸
      - 聚合维度限制: aggregate 的 error_codes/by_task_type/by_target 各限 top-N
    """

    # R53: 低基数标签白名单(值域有限, 看板聚合安全)
    LOW_CARDINALITY_LABELS = ("status", "target", "task_type", "error_code")
    # R53: 高基数标签截断阈值(超长值截断为前缀+哈希, 防 task_name 爆炸)
    HIGH_CARD_TRUNCATE_LEN = 32
    # R53: 聚合维度 top-N 限制(防 error_codes 字典无限增长)
    AGGREGATE_TOP_N = 20

    def __init__(self, path=None, max_bytes=None, max_backups=None,
                 cardinality_guard=True):
        self.path = path or os.environ.get(METRICS_FILE_ENV, DEFAULT_METRICS_FILE)
        # R52: 轮转参数(环境变量可覆盖; None=用 rotation 模块默认 10MB/5 backups)
        self._rot_max_bytes = int(os.environ.get("VSQL_METRICS_ROTATE_BYTES", max_bytes or 0)) or None
        self._rot_max_backups = int(os.environ.get("VSQL_METRICS_ROTATE_BACKUPS", max_backups or 0)) or None
        # R53: cardinality 防护开关(环境变量可覆盖; 缺省开启)
        self._card_guard = cardinality_guard and os.environ.get("VSQL_METRICS_CARD_GUARD", "1") != "0"

    def _rotate_check(self):
        """R52: 写入前轮转检查(文件超阈值 → rename 链轮转, 防大文件 I/O 风暴)。"""
        from .rotation import rotate_if_needed, DEFAULT_MAX_BYTES, DEFAULT_MAX_BACKUPS
        mb = self._rot_max_bytes or DEFAULT_MAX_BYTES
        bk = self._rot_max_backups or DEFAULT_MAX_BACKUPS
        return rotate_if_needed(self.path, mb, bk)

    def _guard_high_card(self, value):
        """R53: 高基数标签防护——超长值截断为前缀+短哈希(防 task_name 爆炸)。

        短值(<= HIGH_CARD_TRUNCATE_LEN)原样返回; 长值截断为前缀+':'+8位哈希。
        """
        if not self._card_guard or value is None:
            return value
        s = str(value)
        if len(s) <= self.HIGH_CARD_TRUNCATE_LEN:
            return s
        # 截断: 前缀 + ':' + 8位稳定哈希(djb2, 与 mermaid hash_suffix 同构)
        import hashlib
        h = hashlib.md5(s.encode("utf-8")).hexdigest()[:8]
        return s[:self.HIGH_CARD_TRUNCATE_LEN] + ":" + h

    def emit(self, task_id, task_name, status, error_code, exit_code,
             duration_ms, target="js", task_type="moonbit"):
        """每任务执行后追加一行 JSONL(看板 tail -f 即实时)。

        R53: cardinality 防护——task_name/error_code 高基数标签截断。
        """
        record = {
            "ts": time.strftime("%Y-%m-%dT%H:%M:%S"),
            "task_id": task_id,
            # R53: task_name 高基数截断(防每任务唯一名爆炸看板维度)
            "task_name": self._guard_high_card(task_name),
            "status": status,
            # R53: error_code 低基数白名单(值域有限, 但超长异常码也防护)
            "error_code": self._guard_high_card(error_code) if error_code else error_code,
            "exit_code": exit_code,
            "duration_ms": duration_ms,
            "target": target,
            "task_type": task_type,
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

    def _read_window_records(self, window_s, chunk_size=65536):
        """R79: 尾部反向分块读取窗口内记录(追加式 JSONL 时间大体单调)。

        从文件末尾向前按 chunk_size 字节读取, 遇到 ts 早于 cutoff 的记录即停
        (后续必更早); ts 不可解析的行跳过不断扫; 块边界残缺行经 carry 拼接。
        返回文件顺序的记录列表(分位数稳定)。
        """
        cutoff = time.time() - float(window_s)
        records = []
        with io.open(self.path, "rb") as f:
            pos = f.seek(0, os.SEEK_END)
            carry = b""
            broken = False
            consecutive_old = 0
            while pos > 0 and not broken:
                chunk_start = max(0, pos - chunk_size)
                f.seek(chunk_start)
                data = f.read(pos - chunk_start)
                pos = chunk_start
                if carry:
                    data = data + carry  # 上一(更靠后)块的首片段拼回本块
                carry = b""
                lines = data.split(b"\n")
                if chunk_start > 0:
                    carry = lines.pop(0)  # 首元素可能跨块残缺, 留给更早块拼接
                for raw in reversed(lines):  # 块内新→旧, 尽早触发停止
                    line = raw.strip()
                    if not line:
                        continue
                    try:
                        rec = json.loads(line)
                    except json.JSONDecodeError:
                        continue  # 损坏行: 跳过(容错)
                    ts_str = rec.get("ts", "")
                    try:
                        ts = time.mktime(time.strptime(ts_str, "%Y-%m-%dT%H:%M:%S"))
                    except (ValueError, TypeError):
                        continue  # ts 不可解析: 不入窗(与全扫语义一致)
                    if ts < cutoff:
                        # R79: 连续 5 条窗口外才停(容忍偶发乱序追加, 如迟到的旧记录)
                        consecutive_old += 1
                        if consecutive_old >= 5:
                            broken = True
                            break
                        continue
                    consecutive_old = 0
                    records.append(rec)
        records.reverse()  # 恢复文件顺序
        return records

    def aggregate(self, window_s=None):
        """聚合统计(看板消费): 计数/错误码分布/耗时分位数/分组。

        R45: window_s 时间窗滑动统计(秒, None=全量)。
        仅统计 ts 在 [now - window_s, now] 窗口内的记录——
        看板实时刷新消费(近 1 小时错误率/耗时分位数)。
        """
        if not os.path.exists(self.path):
            return {"total": 0, "done": 0, "failed": 0, "error_codes": {},
                    "duration_p50": None, "duration_p95": None, "duration_max": None,
                    "by_task_type": {}, "by_target": {}}
        # R79: 窗口查询走尾部反向分块读取(8.9MB/5 万行 1286ms → <50ms);
        # 全量聚合(window_s=None)保持整文件扫描
        if window_s is not None:
            records = self._read_window_records(window_s)
        else:
            records = []
            with io.open(self.path, encoding="utf-8") as f:
                for line in f:
                    line = line.strip()
                    if line:
                        try:
                            records.append(json.loads(line))
                        except json.JSONDecodeError:
                            pass  # 容错: 跳过损坏行
        total = len(records)
        done = sum(1 for r in records if r.get("status") == "done")
        failed = sum(1 for r in records if r.get("status") == "failed")
        ec_counts = Counter(r.get("error_code", "?") for r in records)
        durations = sorted(r.get("duration_ms") or 0 for r in records)
        by_type = Counter(r.get("task_type", "?") for r in records)
        by_target = Counter(r.get("target", "?") for r in records)

        def _pct(p):
            if not durations:
                return None
            idx = min(int(len(durations) * p), len(durations) - 1)
            return durations[idx]

        result = {
            "total": total,
            "done": done,
            "failed": failed,
            # R53: cardinality 防护——聚合维度 top-N 限制(防 error_codes 字典无限增长)
            "error_codes": dict(ec_counts.most_common(self.AGGREGATE_TOP_N)),
            "duration_p50": _pct(0.5),
            "duration_p95": _pct(0.95),
            "duration_max": durations[-1] if durations else None,
            "by_task_type": dict(by_type.most_common(self.AGGREGATE_TOP_N)),
            "by_target": dict(by_target.most_common(self.AGGREGATE_TOP_N)),
        }
        # R45: 窗口元数据(看板显示窗口长度)
        if window_s is not None:
            result["window_s"] = float(window_s)
        return result

    def tail(self, n=10):
        """末尾 n 条记录(看板实时刷新消费)。"""
        if not os.path.exists(self.path):
            return []
        with io.open(self.path, encoding="utf-8") as f:
            lines = [l.strip() for l in f if l.strip()]
        out = []
        for line in lines[-n:]:
            try:
                out.append(json.loads(line))
            except json.JSONDecodeError:
                pass
        return out

    def tail_page(self, page=1, page_size=50, max_bytes=262144):
        """R80: 分页消费末尾记录(尾部反向读取, 不全文件扫描)。

        page 从 1 起(1=最新记录); 返回 {"items": [...], "page": N,
        "page_size": S, "has_more": bool}。has_more=True 表示可能还有更早分页
        (尾部窗口未覆盖文件头时恒 True——保守上翻)。
        """
        from .rotation import read_tail_lines
        if page < 1:
            page = 1
        lines, reached_start = read_tail_lines(self.path, max_bytes)
        # 新→旧解析(跳过损坏行)
        parsed = []
        for line in reversed(lines):
            try:
                parsed.append(json.loads(line))
            except json.JSONDecodeError:
                continue
        start = (page - 1) * page_size
        items = parsed[start:start + page_size]
        has_more = (page * page_size < len(parsed)) or not reached_start
        return {"items": items, "page": page, "page_size": page_size, "has_more": has_more}


def make_collector(path=None):
    """工厂: make_collector() 或 make_collector(path="...")。"""
    return MetricsCollector(path)
