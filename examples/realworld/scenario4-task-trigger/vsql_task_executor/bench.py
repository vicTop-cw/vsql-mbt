"""vsql_task_executor.bench: 性能基线(R34).

为 fist-mbt 依赖做准备: fist-mbt 的成本/进度门禁需性能基线数据——
本模块提供两类基准:

1. 真实负载基准(从 metrics JSONL 聚合): 历史任务执行的吞吐/延迟分布
   - 吞吐: 任务/小时(完成时间窗内)
   - 延迟: duration_ms 的 p50/p95/p99/max(与 metrics.aggregate 同构但更细)
   - 错误率: failed/total(性能退化早期信号)

2. 合成负载基准(内存压测, 零外部依赖): 核心路径微基准
   - codec 压缩/解压往返(吞吐 MB/s)
   - audit/metrics/heartbeat 写入(追加 IOPS)
   - notifier callback 分发(事件/秒)

用法:
  from vsql_task_executor.bench import run_real_bench, run_synth_bench, BenchReport
  real = run_real_bench(metrics_path="vsql_tasks_metrics.jsonl")   # 真实负载
  synth = run_synth_bench()                                       # 合成负载
  print(real.format())                                            # 报告文本

JSONL 报告格式(与 metrics/audit 同构, 可被看板 tail 消费):
  {"ts": "...", "bench": "real|synth", "metric": "...", "value": N, "unit": "..."}
"""
import os
import io
import json
import time
import tempfile
import statistics

# 基准报告文件(可选落盘, 缺省仅返回)
BENCH_FILE_ENV = "VSQL_BENCH_FILE"

# 合成基准参数
SYNTH_ITERATIONS = 200        # 每基准迭代次数(统计稳定性 vs 运行时长平衡)
SYNTH_PAYLOAD_SIZE = 4096     # 合成负载大小(字节, 4KB 典型源码块)


class BenchReport:
    """基准报告(结构化结果 + 文本/JSONL 格式化)。"""

    def __init__(self, kind):
        """kind: "real"(真实负载) | "synth"(合成负载)。"""
        self.kind = kind
        self.results = {}  # metric → {"value": N, "unit": "...", "detail": {...}}

    def record(self, metric, value, unit="", **detail):
        """记录一项基准结果。"""
        self.results[metric] = {"value": value, "unit": unit, "detail": detail}
        return self

    def format(self):
        """文本报告(人读)。"""
        lines = [f"=== BenchReport ({self.kind}) ==="]
        for metric, r in sorted(self.results.items()):
            lines.append(f"  {metric}: {r['value']} {r['unit']}".rstrip())
        return "\n".join(lines)

    def to_jsonl(self, path=None):
        """JSONL 落盘(看板消费; 每 metric 一行)。返回行数。"""
        path = path or os.environ.get(BENCH_FILE_ENV, "")
        if not path:
            return 0
        n = 0
        with io.open(path, "a", encoding="utf-8", newline="\n") as f:
            for metric, r in self.results.items():
                f.write(json.dumps({
                    "ts": time.strftime("%Y-%m-%dT%H:%M:%S"),
                    "bench": self.kind,
                    "metric": metric,
                    "value": r["value"],
                    "unit": r["unit"],
                    "detail": r["detail"],
                }, ensure_ascii=False) + "\n")
                n += 1
        return n

    def __repr__(self):
        return f"BenchReport(kind={self.kind!r}, metrics={len(self.results)})"


def _percentile(sorted_vals, p):
    """百分位(排序后索引法, 与 metrics.aggregate 同构)。"""
    if not sorted_vals:
        return None
    idx = min(int(len(sorted_vals) * p), len(sorted_vals) - 1)
    return sorted_vals[idx]


def run_real_bench(metrics_path=None, window_hours=None):
    """真实负载基准: 从 metrics JSONL 聚合吞吐/延迟/错误率。

    metrics_path: 指标文件路径(缺省 vsql_tasks_metrics.jsonl)
    window_hours: 时间窗(小时, 缺省全量)
    返回 BenchReport(kind="real")。
    """
    from .metrics import DEFAULT_METRICS_FILE
    path = metrics_path or os.environ.get("VSQL_METRICS_FILE", DEFAULT_METRICS_FILE)
    report = BenchReport("real")
    if not os.path.exists(path):
        report.record("tasks_total", 0, "tasks", note="no metrics file")
        return report
    # 解析 metrics JSONL(容错: 损坏行跳过)
    records = []
    with io.open(path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                records.append(json.loads(line))
            except json.JSONDecodeError:
                pass
    total = len(records)
    done = [r for r in records if r.get("status") == "done"]
    failed = [r for r in records if r.get("status") == "failed"]
    durations = sorted(r.get("duration_ms") or 0 for r in done if r.get("duration_ms"))
    # 吞吐(完成时间窗): 首末 done 任务时间差 → 任务/小时
    throughput = None
    if len(done) >= 2:
        # metrics 行有 ts(秒精度字符串)——近似用 duration 累计 vs 墙钟无法精确,
        # 用简化口径: 任务数 / (max(ts)-min(ts) 秒) * 3600
        ts_list = []
        for r in done:
            ts_str = r.get("ts", "")
            try:
                ts_list.append(time.mktime(time.strptime(ts_str, "%Y-%m-%dT%H:%M:%S")))
            except (ValueError, TypeError):
                pass
        if len(ts_list) >= 2:
            span_s = max(ts_list) - min(ts_list)
            if span_s > 0:
                throughput = round(len(done) / span_s * 3600, 2)
    report.record("tasks_total", total, "tasks")
    report.record("tasks_done", len(done), "tasks")
    report.record("tasks_failed", len(failed), "tasks")
    if total:
        report.record("error_rate", round(len(failed) / total * 100, 2), "%")
    if throughput is not None:
        report.record("throughput", throughput, "tasks/hour")
    if durations:
        report.record("latency_p50", _percentile(durations, 0.5), "ms")
        report.record("latency_p95", _percentile(durations, 0.95), "ms")
        report.record("latency_p99", _percentile(durations, 0.99), "ms")
        report.record("latency_max", durations[-1], "ms")
        report.record("latency_mean", round(statistics.mean(durations), 1), "ms")
    return report


def run_synth_bench(iterations=None, payload_size=None):
    """合成负载基准: 核心路径微基准(codec/audit/metrics/notifier)。

    零外部依赖(内存/临时文件), 可进 CI。
    返回 BenchReport(kind="synth")。
    """
    iters = iterations or SYNTH_ITERATIONS
    payload = payload_size or SYNTH_PAYLOAD_SIZE
    report = BenchReport("synth")
    from .codec import compress, decompress
    from .audit import AuditLogger
    from .metrics import MetricsCollector
    from .notifier import make_notifier

    # 1. codec 压缩/解压往返(吞吐 MB/s)
    src_block = ("fn main {\n" + "  println(\"x\")\n" * (payload // 16) + "}\n").encode("utf-8")
    tmp_src = os.path.join(tempfile.mkdtemp(prefix="bench-"), "bench.mbt")
    with io.open(tmp_src, "w", encoding="utf-8") as f:
        f.write(src_block.decode("utf-8"))
    t0 = time.perf_counter()
    for _ in range(iters):
        blob = compress(tmp_src)
    t_compress = (time.perf_counter() - t0) / iters
    t0 = time.perf_counter()
    for _ in range(iters):
        decompress(blob)
    t_decompress = (time.perf_counter() - t0) / iters
    mb = len(src_block) / 1024 / 1024
    report.record("codec_compress", round(mb / max(t_compress, 1e-9), 2), "MB/s",
                  iterations=1, payload_bytes=len(src_block))
    report.record("codec_decompress", round(mb / max(t_decompress, 1e-9), 2), "MB/s",
                  iterations=iters, payload_bytes=len(src_block))
    # 2. audit 追加写入(IOPS)
    audit_path = os.path.join(tempfile.gettempdir(), "bench-audit.jsonl")
    al = AuditLogger(path=audit_path)
    t0 = time.perf_counter()
    for i in range(iters):
        al.log(i, "bench", "done", "running", "done", reason="bench")
    t_audit = time.perf_counter() - t0
    report.record("audit_append_iops", round(iters / max(t_audit, 1e-9), 1), "writes/s",
                  iterations=iters)
    try:
        os.unlink(audit_path)
    except OSError:
        pass
    # 3. metrics 追加写入(IOPS)
    metrics_path = os.path.join(tempfile.gettempdir(), "bench-metrics.jsonl")
    mc = MetricsCollector(path=metrics_path)
    t0 = time.perf_counter()
    for i in range(iters):
        mc.emit(i, f"bench-{i}", "done", "none", 0, 10 + i)
    t_metrics = time.perf_counter() - t0
    report.record("metrics_append_iops", round(iters / max(t_metrics, 1e-9), 1), "writes/s",
                  iterations=iters)
    try:
        os.unlink(metrics_path)
    except OSError:
        pass
    # 4. notifier callback 分发(事件/秒)
    nt = make_notifier()
    recv_count = [0]
    nt.on_event(lambda pl: recv_count.__setitem__(0, recv_count[0] + 1))
    t0 = time.perf_counter()
    for i in range(iters):
        nt.notify("done", i, "bench", "running", "done")
    t_notify = time.perf_counter() - t0
    report.record("notifier_callback_eps", round(iters / max(t_notify, 1e-9), 1), "events/s",
                  iterations=iters, delivered=recv_count[0])
    # 5. audit history 查询(查询延迟)
    al2 = AuditLogger(path=audit_path) if os.path.exists(audit_path) else None
    # (audit_path 已删, 跳过查询基准——IOPS 已覆盖写入路径)
    # 清理合成源文件
    try:
        os.unlink(tmp_src)
        os.rmdir(os.path.dirname(tmp_src))
    except OSError:
        pass
    return report


def make_bench_runner(real_path=None, synth_iterations=None):
    """工厂: 返回 bench 运行器(真实+合成双基准)。"""
    def runner():
        real = run_real_bench(metrics_path=real_path)
        synth = run_synth_bench(iterations=synth_iterations)
        return real, synth
    return runner
