"""vsql_task_executor.workerpool: 多工作线程并行拾取(R58).

为 fist-mbt 依赖做准备: 单执行器串行拾取吞吐不足——本模块提供 N 个工作线程
并行拾取执行(Windows 无 fork, 线程 + 每线程独立 PG 连接等价安全):

- 并发安全: PG 后端拾取用 FOR UPDATE SKIP LOCKED(R22)——多 worker 抢同一批
  pending 任务时, 已被拾取的行自动跳过, 无重复执行
- 每线程独立连接: 禁止跨线程共享 psycopg2 连接(线程不安全)
- 优雅关停: stop() 置位 Event, 各 worker 完成当前任务后退出(drain 语义)
- 统计: 每 worker 拾取轮数/执行数(诊断)

用法:
    wp = WorkerPool(num_workers=4, dsn=DSN, namespace="default")
    wp.start()
    ...
    wp.stop(timeout_s=30)   # drain + join
"""
import os
import threading
import time

DEFAULT_NUM_WORKERS = 4
DEFAULT_INTERVAL_S = 5

NUM_WORKERS_ENV = "VSQL_NUM_WORKERS"


class WorkerPool:
    """多工作线程并行拾取器(N 线程 × 独立连接 × SKIP LOCKED 并发安全)。"""

    def __init__(self, num_workers=None, dsn=None, namespace="default",
                 interval_s=DEFAULT_INTERVAL_S, once=False):
        """
        num_workers: 工作线程数(None=VSQL_NUM_WORKERS > 4)
        dsn:         PG DSN(None=环境变量 PG_DSN > 缺省 5433)
        namespace:   拾取命名空间
        interval_s:  单轮拾取间隔秒(once=True 时忽略——只跑一轮)
        once:        True=每 worker 只执行一轮(测试/批处理); False=循环
        """
        if num_workers is None:
            env_val = os.environ.get(NUM_WORKERS_ENV)
            num_workers = int(env_val) if env_val and env_val.isdigit() else DEFAULT_NUM_WORKERS
        num_workers = max(1, int(num_workers))
        self.num_workers = num_workers
        self.dsn = dsn or os.environ.get(
            "PG_DSN", "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres")
        self.namespace = namespace
        self.interval_s = interval_s
        self.once = once
        # R81: 池标识(每 worker 心跳 executor_id 前缀: host:pid)
        import socket
        self.pool_id = f"{socket.gethostname()}:{os.getpid()}"
        self._stop = threading.Event()
        self._threads = []
        # 每 worker 统计: {idx: {"cycles": N, "picked": M}}
        self._stats = {i: {"cycles": 0, "picked": 0} for i in range(num_workers)}
        self._stats_lock = threading.Lock()

    def _worker(self, idx):
        """工作线程主循环: 独立连接 + process_pending 拾取(SKIP LOCKED 并发安全)。

        R81: 每 worker 独立心跳上报(executor_id 带 w{idx} 后缀, 多实例可区分)。
        """
        from .backends import make_backend
        from .executor import process_pending
        from .health import make_health_checker
        try:
            b = make_backend("pg", dsn=self.dsn)
        except Exception as e:
            # 连接失败线程退出(容错, 不拖垮其它 worker)——错误上报 stats 便于诊断
            with self._stats_lock:
                self._stats[idx]["error"] = "connect: " + str(e)[:80]
            return
        # R81: per-worker 心跳器(executor_id 后缀 w{idx}; 共享心跳文件经 R61 锁安全)
        hc = make_health_checker(executor_id=f"{self.pool_id}:w{idx}")
        try:
            # R58: once 模式保证至少执行一轮(stop 竞态不吞首拾取);
            # loop 模式每轮间检查 stop(drain 语义: 完成当前轮再退)
            while True:
                try:
                    n = process_pending(b.conn, quiet=True, namespace=self.namespace)
                except Exception as e:
                    # 单轮失败(网络抖动/锁冲突)不杀线程, 下轮重试——错误上报 stats
                    with self._stats_lock:
                        self._stats[idx]["error"] = "cycle: " + str(e)[:80]
                    n = 0
                with self._stats_lock:
                    self._stats[idx]["cycles"] += 1
                    self._stats[idx]["picked"] += len(n) if isinstance(n, (list, tuple)) else 0
                # R81: 每轮心跳打点(存活上报; 失败不阻断)
                try:
                    hc.beat()
                    with self._stats_lock:
                        self._stats[idx]["last_beat"] = time.time()
                except Exception:
                    pass
                if self.once or self._stop.is_set():
                    break
                # 可中断 sleep(interval_s)
                self._stop.wait(self.interval_s)
        finally:
            try:
                b.close()
            except Exception:
                pass

    def start(self):
        """启动全部 worker 线程。"""
        for i in range(self.num_workers):
            t = threading.Thread(target=self._worker, args=(i,), daemon=True,
                                 name=f"vsql-worker-{i}")
            t.start()
            self._threads.append(t)

    def stop(self, timeout_s=30):
        """优雅关停: 置位停止事件 → 各 worker 完成当前任务后 join(drain)。"""
        self._stop.set()
        deadline = time.time() + timeout_s
        for t in self._threads:
            t.join(max(0.1, deadline - time.time()))
        return [t for t in self._threads if t.is_alive()]  # 未退出线程(诊断)

    def stats(self):
        """池统计(诊断): 线程数/各 worker cycles+picked/停机状态。"""
        with self._stats_lock:
            per = {i: dict(v) for i, v in self._stats.items()}
        return {
            "num_workers": self.num_workers,
            "workers": per,
            "running": not self._stop.is_set(),
        }


def make_worker_pool(num_workers=None, dsn=None, namespace="default",
                     interval_s=DEFAULT_INTERVAL_S, once=False):
    """工厂: make_worker_pool(num_workers=4) / make_worker_pool(once=True)。"""
    return WorkerPool(num_workers=num_workers, dsn=dsn, namespace=namespace,
                      interval_s=interval_s, once=once)
