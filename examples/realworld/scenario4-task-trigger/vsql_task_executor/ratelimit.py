"""vsql_task_executor.ratelimit: 速率限制(R42).

为 fist-mbt 依赖做准备: fist-mbt 的成本/进度门禁需动态限速——
本模块提供两类限速算法:

1. 令牌桶(token_bucket): 容量桶+恒定补充速率——允许短时突发(burst),
   长期平均速率受限于 refill_rate(防抖主力算法)
2. 滑动窗口(sliding_window): 时间窗内计数上限——精确速率控制(无突发容忍)

限速对象(与 executor 资源治理对齐):
  - 任务拾取速率(任务/秒): 防单轮拾取过多压垮编译链
  - 通知发送速率(事件/秒): 防 webhook 风暴打挂下游
  - 审计写入速率(行/秒): 防 JSONL 追加 I/O 风暴

用法:
  from vsql_task_executor.ratelimit import make_rate_limiter, RateLimitExceeded
  rl = make_rate_limiter("token_bucket", capacity=10, refill_rate=5)  # 桶容量10, 每秒补5
  if rl.try_acquire():
      ...  # 允许
  else:
      ...  # 限速(拒绝或等待)
  # 阻塞等待版本:
  rl.acquire(timeout_s=2.0)  # 等待令牌, 超时抛 RateLimitExceeded
"""
import os
import io
import json
import time
import threading

DEFAULT_RATE_CONFIG_ENV = "VSQL_RATE_CONFIG"


class RateLimitExceeded(Exception):
    """阻塞获取超时(限速拒绝)。"""


class RateLimiter:
    """速率限制器基类(token_bucket/sliding_window 双算法)。"""

    def __init__(self, name="default"):
        self.name = name
        self._acquired_count = 0
        self._rejected_count = 0
        self._lock = threading.RLock()  # R42 修复: Lock→RLock(可重入)——try_acquire 持锁后调 _record 再取同一锁会自死锁

    def try_acquire(self, tokens=1):
        """非阻塞尝试获取(tokens 个许可)。返回 True=允许。"""
        raise NotImplementedError

    def acquire(self, tokens=1, timeout_s=60, poll_s=0.05):
        """阻塞获取(轮询等待至 timeout)。超时抛 RateLimitExceeded。"""
        deadline = time.time() + timeout_s
        while time.time() < deadline:
            if self.try_acquire(tokens):
                return True
            time.sleep(poll_s)
        raise RateLimitExceeded(f"acquire '{self.name}' timeout after {timeout_s}s")

    def stats(self):
        """限速统计(acquired/rejected 计数, 看板消费)。"""
        with self._lock:
            return {"name": self.name, "acquired": self._acquired_count,
                    "rejected": self._rejected_count}

    def _record(self, allowed):
        with self._lock:
            if allowed:
                self._acquired_count += 1
            else:
                self._rejected_count += 1


class TokenBucketRateLimiter(RateLimiter):
    """令牌桶限速器(容量桶+恒定补充——允许突发, 长期平均受限于 refill_rate)。

    capacity: 桶容量(最大突发量, 缺省 10)
    refill_rate: 每秒补充令牌数(长期平均速率上限, 缺省 5/s)
    初始满桶(启动即允许 capacity 个突发)。
    """

    def __init__(self, name="default", capacity=10, refill_rate=5.0):
        super().__init__(name)
        self.capacity = float(capacity)
        self.refill_rate = float(refill_rate)
        self._tokens = self.capacity  # 初始满桶
        self._last_refill = time.monotonic()

    def _refill(self):
        """按流逝时间补充令牌(不超过容量)。"""
        now = time.monotonic()
        elapsed = now - self._last_refill
        if elapsed > 0:
            self._tokens = min(self.capacity, self._tokens + elapsed * self.refill_rate)
            self._last_refill = now

    def try_acquire(self, tokens=1):
        with self._lock:
            self._refill()
            if self._tokens >= tokens:
                self._tokens -= tokens
                self._record(True)
                return True
            self._record(False)
            return False

    def wait_time(self, tokens=1):
        """等待 tokens 个令牌所需秒数(0=立即可用; 调度预判用)。"""
        self._refill()
        if self._tokens >= tokens:
            return 0.0
        deficit = tokens - self._tokens
        return deficit / self.refill_rate if self.refill_rate > 0 else float("inf")


class SlidingWindowRateLimiter(RateLimiter):
    """滑动窗口限速器(时间窗内计数上限——精确速率, 无突发容忍)。

    window_s: 窗口长度(秒, 缺省 60)
    max_requests: 窗口内最大请求数(缺省 100)
    窗口内计数达上限即拒绝(精确控制, 适合严格速率场景)。
    """

    def __init__(self, name="default", window_s=60, max_requests=100):
        super().__init__(name)
        self.window_s = float(window_s)
        self.max_requests = int(max_requests)
        self._timestamps = []  # 请求时间戳列表(滑动窗口)

    def _prune(self):
        """裁剪窗口外时间戳(滑动)。"""
        cutoff = time.monotonic() - self.window_s
        self._timestamps = [t for t in self._timestamps if t > cutoff]

    def try_acquire(self, tokens=1):
        # tokens>1 在滑动窗口语义下 = 一次占多个名额(简化: tokens 个时间戳)
        with self._lock:
            self._prune()
            if len(self._timestamps) + tokens <= self.max_requests:
                now = time.monotonic()
                for _ in range(tokens):
                    self._timestamps.append(now)
                self._record(True)
                return True
            self._record(False)
            return False

    def wait_time(self, tokens=1):
        """等待名额释放所需秒数(0=立即可用; 最早时间戳滑出窗口时)。"""
        self._prune()
        if len(self._timestamps) + tokens <= self.max_requests:
            return 0.0
        if not self._timestamps:
            return 0.0
        # 需等最早的时间戳滑出窗口
        oldest = min(self._timestamps)
        return max(0.0, self.window_s - (time.monotonic() - oldest))

    def current_count(self):
        """当前窗口内计数(监控用)。"""
        with self._lock:
            self._prune()
            return len(self._timestamps)


def make_rate_limiter(algorithm="token_bucket", name="default", **kwargs):
    """工厂: make_rate_limiter('token_bucket', capacity=10, refill_rate=5)
    或 make_rate_limiter('sliding_window', window_s=60, max_requests=100)。"""
    if algorithm == "token_bucket":
        return TokenBucketRateLimiter(name=name,
                                   capacity=kwargs.get("capacity", 10),
                                   refill_rate=kwargs.get("refill_rate", 5.0))
    if algorithm == "sliding_window":
        return SlidingWindowRateLimiter(name=name,
                                   window_s=kwargs.get("window_s", 60),
                                   max_requests=kwargs.get("max_requests", 100))
    raise ValueError(f"unknown algorithm: {algorithm} (token_bucket|sliding_window)")


def load_rate_config():
    """从 VSQL_RATE_CONFIG 环境变量加载 JSON 配置(缺省返回空 dict)。

    配置格式(JSON):
      {"task_pickup": {"algorithm": "token_bucket", "capacity": 10, "refill_rate": 5},
       "notify": {"algorithm": "sliding_window", "window_s": 60, "max_requests": 100}}
    """
    raw = os.environ.get(DEFAULT_RATE_CONFIG_ENV, "")
    if not raw:
        return {}
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        return {}  # 损坏配置静默降级(与 config/notifier 容错同构)


def make_limiter_from_config(config, name):
    """从配置 dict 构造指定名称的限速器(缺省 token_bucket 10/5)。"""
    cfg = config.get(name, {}) if isinstance(config, dict) else {}
    algorithm = cfg.get("algorithm", "token_bucket")
    if algorithm == "token_bucket":
        return TokenBucketRateLimiter(name=name,
                                   capacity=cfg.get("capacity", 10),
                                   refill_rate=cfg.get("refill_rate", 5.0))
    return SlidingWindowRateLimiter(name=name,
                             window_s=cfg.get("window_s", 60),
                             max_requests=cfg.get("max_requests", 100))
