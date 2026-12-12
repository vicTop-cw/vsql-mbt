"""vsql_task_executor.distlock: 分布式锁(R40).

为 fist-mbt 依赖做准备: 多执行器实例部署时, 除 pickup 的 SKIP LOCKED 行级互斥外,
还需实例级协调——本模块提供两类锁:

1. 执行器实例锁(executor_lock): 同一 executor_id 同时只允许一个实例运行
   (防误启动双实例消费同一队列导致重复拾取竞争)
2. 命名资源锁(named_lock): 任意命名资源的互斥(如"全局维护窗口"——持锁期间
   其它实例让路), 供运维协调用

双后端:
  - PG:  advisory lock(会话级, pg_advisory_lock/unlock; 连接断自动释放——崩溃安全)
  - SQLite: 文件锁(O_EXCL 原子创建锁文件, 含 pid+ts; 陈旧锁自动清理)

锁语义:
  - try_acquire: 非阻塞尝试, 失败返回 False(不等待)
  - acquire(block=True): 阻塞等待(轮询间隔 poll_s, 超时 raise)
  - release: 显式释放(上下文管理器 with 语法糖)
  - 崩溃安全: PG 会话断自动释放; SQLite 陈旧锁(pid 不存在)自动清理

用法:
  from vsql_task_executor.distlock import make_dist_lock
  lock = make_dist_lock("pg", dsn=..., lock_name="executor-main")
  if lock.try_acquire():
      try:
          ...  # 持锁工作
      finally:
          lock.release()
  # 或上下文管理器:
  with make_dist_lock("sqlite", db_path="...").named("maintenance"):
      ...
"""
import os
import io
import json
import time
import sqlite3
import errno

try:
    import psycopg2
except ImportError:
    psycopg2 = None

DEFAULT_LOCK_KEY = 0x5653  # "VS" 的 hex(命名空间标识, 避免与其它 advisory 用户撞)
SQLITE_LOCK_STALE_S = 300  # SQLite 陈旧锁阈值(秒, 5 分钟无心跳视为陈旧)


class LockAcquireError(Exception):
    """阻塞获取超时。"""


class DistLock:
    """分布式锁基类(PG advisory / SQLite 文件锁双后端)。"""

    def __init__(self, lock_name, executor_id=None):
        self.lock_name = lock_name
        self.executor_id = executor_id or f"{os.getpid()}"
        self._held = False

    @property
    def held(self):
        return self._held

    def try_acquire(self):
        """非阻塞尝试获取锁。返回 True=获取成功。"""
        raise NotImplementedError

    def acquire(self, block=True, timeout_s=60, poll_s=1.0):
        """获取锁(block=False 等同 try_acquire; block=True 轮询等待至 timeout)。"""
        if not block:
            return self.try_acquire()
        deadline = time.time() + timeout_s
        while time.time() < deadline:
            if self.try_acquire():
                return True
            time.sleep(poll_s)
        raise LockAcquireError(f"acquire '{self.lock_name}' timeout after {timeout_s}s")

    def release(self):
        """显式释放锁(未持有时调用为 no-op, 幂等)。"""
        raise NotImplementedError

    def __enter__(self):
        if not self.try_acquire():
            raise LockAcquireError(f"cannot acquire '{self.lock_name}' (context manager)")
        return self

    def __exit__(self, exc_type, exc_val, exc_tb):
        self.release()
        return False  # 不吞异常


class PgDistLock(DistLock):
    """PG advisory lock 后端(会话级, 连接断自动释放——崩溃安全)。

    advisory lock key = (DEFAULT_LOCK_KEY, hash(lock_name) & 0x7FFFFFFF)
    —— 双 int key 空间, 避免跨命名空间撞锁。
    """

    def __init__(self, dsn, lock_name, executor_id=None):
        super().__init__(lock_name, executor_id)
        if psycopg2 is None:
            raise RuntimeError("psycopg2 not installed (pip install psycopg2-binary)")
        # 独立连接(锁会话与业务会话分离——业务事务回滚不影响锁持有)
        self.conn = psycopg2.connect(dsn)
        self.conn.autocommit = True
        name_hash = abs(hash(lock_name)) & 0x7FFFFFFF
        self._key1 = DEFAULT_LOCK_KEY
        self._key2 = name_hash

    def try_acquire(self):
        if self._held:
            return True  # 幂等: 已持有直接成功
        cur = self.conn.cursor()
        # pg_try_advisory_lock(key1, key2) → True=获取成功(非阻塞)
        cur.execute("SELECT pg_try_advisory_lock(%s, %s)", (self._key1, self._key2))
        ok = cur.fetchone()[0]
        self._held = bool(ok)
        return self._held

    def release(self):
        if not self._held:
            return  # 幂等
        cur = self.conn.cursor()
        cur.execute("SELECT pg_advisory_unlock(%s, %s)", (self._key1, self._key2))
        cur.fetchone()
        self._held = False

    def close(self):
        """关闭锁连接(持有时先释放)。"""
        if self._held:
            self.release()
        self.conn.close()


class SqliteDistLock(DistLock):
    """SQLite 文件锁后端(O_EXCL 原子创建, 陈旧锁自动清理)。

    锁文件: <db_path>.lock(与数据库同目录, 后缀 .lock)
    内容: JSON {pid, executor_id, ts}(诊断用; pid 不存在=持有者已死→陈旧清理)
    """

    def __init__(self, db_path, lock_name, executor_id=None):
        super().__init__(lock_name, executor_id)
        self.lock_path = db_path + "." + lock_name + ".lock"

    def _is_stale(self):
        """陈旧判定: 锁文件存在但持有者 pid 不存在(或超龄)。"""
        if not os.path.exists(self.lock_path):
            return False
        try:
            with io.open(self.lock_path, encoding="utf-8") as f:
                info = json.loads(f.read())
        except (json.JSONDecodeError, OSError):
            return True  # 损坏锁文件视为陈旧
        # pid 存活检查(Windows: tasklist 太重, 用 os.kill(pid, 0) 探测)
        pid = info.get("pid", -1)
        try:
            os.kill(pid, 0)  # signal 0 = 存活探测(不真发信号)
            alive = True
        except OSError as e:
            # ESrch: pid 不存在; EPERM: pid 存在但无权限(也算存活)
            alive = (e.errno == errno.EPERM)
        if not alive:
            return True
        # 超龄检查(防 pid 复用误判)
        ts = info.get("ts", 0)
        return (time.time() - ts) > SQLITE_LOCK_STALE_S

    def try_acquire(self):
        if self._held:
            return True  # 幂等
        # 陈旧锁清理(持有者已死 → 删锁文件重试一次)
        if self._is_stale():
            try:
                os.unlink(self.lock_path)
            except OSError:
                pass
        try:
            # O_EXCL 原子创建(并发安全: 只有一个创建者成功)
            fd = os.open(self.lock_path, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
            payload = json.dumps({"pid": os.getpid(), "executor_id": self.executor_id,
                            "ts": time.time()})
            os.write(fd, payload.encode("utf-8"))
            os.close(fd)
            self._held = True
            return True
        except FileExistsError:
            return False  # 锁被他人持有
        except OSError:
            return False

    def release(self):
        if not self._held:
            return  # 幂等
        try:
            os.unlink(self.lock_path)
        except OSError:
            pass  # 锁文件已被外部清理(陈旧清理竞争)
        self._held = False

    def close(self):
        if self._held:
            self.release()


def make_dist_lock(kind="sqlite", lock_name="default", **kwargs):
    """工厂: make_dist_lock('sqlite', db_path=..., lock_name=...) 或
    make_dist_lock('pg', dsn=..., lock_name=...)。"""
    if kind == "sqlite":
        return SqliteDistLock(kwargs.get("db_path", "vsql_tasks.db"), lock_name,
                        executor_id=kwargs.get("executor_id"))
    if kind == "pg":
        return PgDistLock(kwargs.get("dsn"), lock_name, executor_id=kwargs.get("executor_id"))
    raise ValueError(f"unknown lock kind: {kind} (sqlite|pg)")
