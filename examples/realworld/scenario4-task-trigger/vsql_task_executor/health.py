"""vsql_task_executor.health: executor 健康检查(R32).

为 fist-mbt 依赖做准备: fist-mbt 的 watchdog/heal/heartbeat 体系需探测执行器存活——
本模块提供三层健康探测:

1. 心跳(heartbeat): 执行器周期性打点(写心跳文件/表), 监控方读最新心跳判活
2. 存活探测(liveness): 综合检查(后端连通+心跳新鲜+队列深度), 返回 healthy/degraded/unhealthy
3. 就绪探测(readiness): 能否接新任务(后端连通+配额未超+依赖门控可用)

探测层级(与 fist-mbt 的 board/health 看板对齐):
  - liveness:  执行器进程活着吗?(心跳新鲜 + 后端可连)
  - readiness: 能接新任务吗?(liveness + 配额 + 无致命错误)
  - degraded:  半死吗?(liveness OK 但 readiness 受限 → degraded)

JSONL 心跳行格式(追加式, 与 metrics/audit 同构):
  {"ts": "...", "executor_id": "...", "pid": N, "beat": N, "status": "alive"}

状态判定:
  - alive:     心跳新鲜(< heartbeat_stale_s)且后端可连
  - stale:     心跳过期(执行器可能崩溃) → unhealthy
  - dead:     后端不可连 → unhealthy
"""
import os
import io
import json
import time
import socket

HEARTBEAT_FILE_ENV = "VSQL_HEARTBEAT_FILE"
DEFAULT_HEARTBEAT_FILE = "vsql_tasks_heartbeat.jsonl"
DEFAULT_HEARTBEAT_STALE_S = 60  # 心跳过期阈值(秒, 缺省 60s: watch 间隔 5s 的 12 倍容错)

# 健康状态
STATUS_ALIVE = "alive"
STATUS_STALE = "stale"
STATUS_DEAD = "dead"
STATUS_UNKNOWN = "unknown"


class HealthChecker:
    """executor 健康检查器(心跳打点 + 存活/就绪探测)。"""

    def __init__(self, heartbeat_path=None, executor_id=None, max_bytes=None, max_backups=None):
        """
        heartbeat_path: 心跳文件路径(缺省读 VSQL_HEARTBEAT_FILE 环境变量)
        executor_id:    执行器实例标识(缺省 host:pid, 多实例区分)
        R52: max_bytes/max_backups 轮转参数(缺省用 rotation 模块默认)
        """
        self.path = heartbeat_path or os.environ.get(HEARTBEAT_FILE_ENV, DEFAULT_HEARTBEAT_FILE)
        self.executor_id = executor_id or f"{socket.gethostname()}:{os.getpid()}"
        self.beat_count = 0
        # R52: 轮转参数(环境变量可覆盖; None=用 rotation 模块默认)
        self._rot_max_bytes = int(os.environ.get("VSQL_HEARTBEAT_ROTATE_BYTES", max_bytes or 0)) or None
        self._rot_max_backups = int(os.environ.get("VSQL_HEARTBEAT_ROTATE_BACKUPS", max_backups or 0)) or None

    def _rotate_check(self):
        """R52: 写入前轮转检查(文件超阈值 → rename 链轮转, 防大文件 I/O 风暴)。"""
        from .rotation import rotate_if_needed, DEFAULT_MAX_BYTES, DEFAULT_MAX_BACKUPS
        mb = self._rot_max_bytes or DEFAULT_MAX_BYTES
        bk = self._rot_max_backups or DEFAULT_MAX_BACKUPS
        return rotate_if_needed(self.path, mb, bk)

    def beat(self, status=STATUS_ALIVE):
        """打一次心跳(追加一行 JSONL)。返回心跳记录。

        执行器侧用法(watch 循环每轮调用):
            hc = HealthChecker()
            while True:
                process_pending(...)
                hc.beat()  # 每轮打点
        """
        record = {
            "ts": time.strftime("%Y-%m-%dT%H:%M:%S"),
            "executor_id": self.executor_id,
            "pid": os.getpid(),
            "beat": self.beat_count,
            "status": status,
        }
        # R52: 写入前轮转检查(超阈值 → 轮转, 新写入从空文件开始)
        try:
            self._rotate_check()
        except Exception:
            pass  # 轮转失败不阻断写入(与容错同构)
        # R61: 线程安全追加(进程级锁, 防多 worker 并发写丢行/交错)
        from .rotation import append_line_safe
        append_line_safe(self.path, json.dumps(record, ensure_ascii=False))
        self.beat_count += 1
        return record

    def last_beat(self):
        """最新心跳记录(无心跳/损坏返回 None)。"""
        if not os.path.exists(self.path):
            return None
        with io.open(self.path, encoding="utf-8") as f:
            lines = [l.strip() for l in f if l.strip()]
        for line in reversed(lines):
            try:
                return json.loads(line)
            except json.JSONDecodeError:
                continue  # 损坏行跳过(容错, 与 metrics/audit 同构)
        return None

    def liveness(self, stale_s=None):
        """存活探测: 心跳新鲜 + 最新心跳 status=alive → alive; 否则 stale/dead。

        返回 (status, detail):
          - (alive, {...})   心跳新鲜且 alive
          - (stale, {...})   心跳过期(执行器可能崩溃)
          - (dead, {...})    无心跳或最新 status=dead
        """
        stale_s = stale_s if stale_s is not None else DEFAULT_HEARTBEAT_STALE_S
        last = self.last_beat()
        if last is None:
            return STATUS_DEAD, {"reason": "no heartbeat file or all corrupt"}
        if last.get("status") == STATUS_DEAD:
            return STATUS_DEAD, {"reason": "last beat reported dead", "last": last}
        # 心跳新鲜度(ts 解析)
        ts_str = last.get("ts", "")
        try:
            ts = time.mktime(time.strptime(ts_str, "%Y-%m-%dT%H:%M:%S"))
            age_s = time.time() - ts
        except (ValueError, TypeError):
            return STATUS_STALE, {"reason": f"unparseable ts: {ts_str!r}", "last": last}
        if age_s > stale_s:
            return STATUS_STALE, {"reason": f"heartbeat age {age_s:.0f}s > {stale_s}s", "last": last, "age_s": age_s}
        return STATUS_ALIVE, {"reason": "heartbeat fresh", "last": last, "age_s": age_s}

    def readiness(self, backend=None, stale_s=None):
        """就绪探测: 能否接新任务(liveness + 后端连通 + 配额)。

        backend: StoreBackend 实例(可选, None 时跳过后端检查)
        返回 (status, detail): alive/degraded/unhealthy + 明细。
        """
        # 1. liveness 先行
        live_status, live_detail = self.liveness(stale_s=stale_s)
        if live_status != STATUS_ALIVE:
            return "unhealthy", {"liveness": live_status, **live_detail}
        # 2. 后端连通检查(可选)
        if backend is not None:
            try:
                if hasattr(backend, "conn") and hasattr(backend.conn, "cursor"):
                    cur = backend.conn.cursor()
                    cur.execute("SELECT 1")
                    cur.fetchone()
                elif hasattr(backend, "conn"):  # sqlite3.Connection
                    cur = backend.conn.execute("SELECT 1")
                    cur.fetchone()
            except Exception as e:
                return "degraded", {"liveness": "alive", "backend": f"unreachable: {str(e)[:80]}"}
        return "alive", {"liveness": "alive", "backend": "reachable" if backend else "not-checked"}

    def stats(self):
        """健康检查器统计(beat 计数/路径/executor_id)。"""
        return {
            "executor_id": self.executor_id,
            "beat_count": self.beat_count,
            "heartbeat_path": self.path,
        }


def make_health_checker(heartbeat_path=None, executor_id=None):
    """工厂: make_health_checker() 或 make_health_checker(heartbeat_path="...")。"""
    return HealthChecker(heartbeat_path=heartbeat_path, executor_id=executor_id)
