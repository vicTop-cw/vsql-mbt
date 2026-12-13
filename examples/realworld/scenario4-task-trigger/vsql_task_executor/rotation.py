"""vsql_task_executor.rotation: JSONL 日志轮转(R52).

为 fist-mbt 依赖做准备: audit/metrics/health 三个 JSONL 写入器无限追加——
长期运行文件膨胀(GB 级)→ 读取聚合全量扫描 I/O 风暴 + 磁盘占满。

本模块提供 size-based 轮转:
  - 写入前检查文件大小, 超 max_bytes 则轮转(当前文件 → .1, .1 → .2, ...)
  - 保留最近 max_backups 个备份(更旧的自动删除)
  - 轮转是原子的(rename, 不丢数据: 先写满再轮转, 新写入从空文件开始)

用法(独立函数, 供各写入器调用):
    from vsql_task_executor.rotation import rotate_if_needed
    rotate_if_needed(self.path, max_bytes=10*1024*1024, max_backups=5)

或 mixin(继承即用):
    class RotatingAuditLogger(AuditLogger, RotatingJsonlMixin):
        def __init__(self, path, max_bytes=..., max_backups=...):
            RotatingJsonlMixin.__init__(self, max_bytes, max_backups)
            AuditLogger.__init__(self, path)
        # log() 内写文件前调 self._rotate_check()
"""
import os
import io
import glob
import threading

# R61: 进程级写入锁——JSONL 追加跨线程互斥(workerpool 多 worker 并发写同一文件
# 时, 无锁 append 会丢行/行交错: 实测 8 线程×200 行丢 53 行+5 行损坏)
_jsonl_lock = threading.Lock()

# 追加行长度上限诊断阈值(超过记录 warning 计数, 不阻断)
MAX_SAFE_LINE = 10 * 1024 * 1024


def append_line_safe(path, line):
    """R61: 线程安全 JSONL 追加(单行写入跨线程互斥, 防丢行/交错)。

    workerpool 多 worker 各建收集器写同一文件路径——O_APPEND 单 write 在
    Windows/Linux 均不保证跨线程原子(Python 缓冲写入可拆分), 必须进程级锁。
    """
    with _jsonl_lock:
        with io.open(path, "a", encoding="utf-8", newline="\n") as f:
            f.write(line + "\n")


def read_tail_lines(path, max_bytes=262144):
    """R80: 尾部读取原语——返回 (lines, reached_start)。

    lines: 文件末尾 max_bytes 内的完整行列表(不含换行, 已去空行, 文件顺序);
    reached_start: True 表示尾部窗口已覆盖到文件头(没有更早数据)。
    跨块边界的残缺首行自动丢弃(仅当未到文件头)。
    """
    if not os.path.exists(path):
        return [], True
    size = os.path.getsize(path)
    start = max(0, size - max_bytes)
    with io.open(path, "rb") as f:
        f.seek(start)
        data = f.read(size - start)
    lines = data.decode("utf-8", errors="replace").split("\n")
    if start > 0:
        lines = lines[1:]  # 首元素是跨界残缺行, 丢弃
    return [l for l in lines if l.strip()], start == 0


def scan_and_repair(path, validator=None):
    """R64: JSONL 损坏行扫描修复——截断保留干净前缀, 原子重写。

    用途: 进程崩溃/断电可致 JSONL 尾部出现半行(rotation 轮转瞬间/缓冲未刷)，
    aggregate/tail 等消费端虽容错跳过，但坏行会永久残留并逐轮累积。
    语义:
      - 逐行 validator(line)->bool(缺省=JSON 可解析); 首个坏行起全部丢弃
        (JSONL 追加语义: 坏行之后的行不可信——可能同属崩溃窗口)
      - 干净前缀原子重写(os.replace 临时文件), 返回统计
    返回 {"total": N, "valid": M, "dropped": K}(文件不存在返回全 0)。
    """
    import json as _json
    if validator is None:
        def validator(line):
            try:
                _json.loads(line)
                return True
            except Exception:
                return False
    if not os.path.exists(path):
        return {"total": 0, "valid": 0, "dropped": 0}
    with io.open(path, "r", encoding="utf-8") as f:
        lines = f.read().splitlines()
    total = len(lines)
    valid_lines = []
    dropped = 0
    broken = False
    for line in lines:
        if not line.strip():
            continue  # 空行=无害噪声, 跳过不计数
        if not broken and validator(line):
            valid_lines.append(line)
        else:
            if not broken:
                broken = True  # 首个坏行起全部丢弃(尾部半行语义)
            dropped += 1
    if dropped:
        tmp = path + ".repair"
        with io.open(tmp, "w", encoding="utf-8", newline="\n") as f:
            for line in valid_lines:
                f.write(line + "\n")
        os.replace(tmp, path)  # 原子替换(不丢干净前缀)
    return {"total": total, "valid": len(valid_lines), "dropped": dropped}


DEFAULT_MAX_BYTES = 10 * 1024 * 1024  # 10MB(典型 JSONL 日志轮转阈值)
DEFAULT_MAX_BACKUPS = 5               # 保留 5 个备份(5×10MB=50MB 上限)


def rotate_if_needed(path, max_bytes=DEFAULT_MAX_BYTES, max_backups=DEFAULT_MAX_BACKUPS):
    """size-based 轮转: 文件超 max_bytes 则轮转(rename 链)。

    轮转语义:
      - path → path.1(最新备份), path.1 → path.2, ...(最旧备份删除若超 max_backups)
      - 轮转后 path 不存在(下次写入自动创建空文件)
      - 文件不存在或未超阈值 → no-op(返回 False)

    返回 True=发生了轮转; False=未轮转(文件小/不存在)。
    """
    if not os.path.exists(path):
        return False
    try:
        size = os.path.getsize(path)
    except OSError:
        return False
    if size < max_bytes:
        return False
    # 轮转链: 从最旧备份开始逐级 rename(避免覆盖)
    # path.N → path.N+1(N 从 max_backups-1 递减到 1), path → path.1
    # 超龄备份(max_backups+1 及更旧)删除
    oldest = path + "." + str(max_backups + 1)
    if os.path.exists(oldest):
        try:
            os.unlink(oldest)  # 删除最旧备份(超保留数)
        except OSError:
            pass
    for i in range(max_backups, 0, -1):
        src = path if i == 1 else path + "." + str(i - 1)
        dst = path + "." + str(i)
        try:
            if os.path.exists(src):
                os.replace(src, dst)  # 原子 rename(不丢数据)
        except OSError:
            pass  # rename 失败(权限/占用)——跳过该级, 不阻断
    return True


class RotatingJsonlMixin:
    """JSONL 写入器轮转 mixin(继承即用)。

    子类在 __init__ 调 RotatingJsonlMixin.__init__(self, max_bytes, max_backups),
    在写文件前调 self._rotate_check()。

    属性:
      _rot_max_bytes:   轮转阈值(字节, 缺省 10MB)
      _rot_max_backups: 备份保留数(缺省 5)
    """

    def __init__(self, max_bytes=DEFAULT_MAX_BYTES, max_backups=DEFAULT_MAX_BACKUPS):
        self._rot_max_bytes = max_bytes
        self._rot_max_backups = max_backups

    def _rotate_check(self, path=None):
        """写文件前检查轮转(缺省用 self.path; 子类可覆盖传入其它路径)。"""
        p = path or getattr(self, "path", None)
        if p is None:
            return False
        return rotate_if_needed(p, self._rot_max_bytes, self._rot_max_backups)

    def rotation_stats(self, path=None):
        """轮转状态(当前大小/备份数/阈值——诊断用)。"""
        p = path or getattr(self, "path", None)
        if p is None or not os.path.exists(p):
            return {"exists": False, "size": 0, "backups": 0, "max_bytes": self._rot_max_bytes}
        try:
            size = os.path.getsize(p)
        except OSError:
            size = 0
        backups = len(glob.glob(p + ".*"))
        return {"exists": True, "size": size, "backups": backups,
                "max_bytes": self._rot_max_bytes, "will_rotate": size >= self._rot_max_bytes}
