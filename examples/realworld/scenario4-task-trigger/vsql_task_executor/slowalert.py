"""vsql_task_executor.slowalert: 慢任务告警(R57).

为 fist-mbt 依赖做准备: 任务超时靠 timeout_s 强杀(R41), 但"还没超时却异常慢"
的任务无感知——本模块在任务完成后检查 duration_ms, 超阈即发布 "slow" 通知:

- 阈值解析: 环境变量 VSQL_SLOW_TASK_MS > 内置默认 60000(60 秒)
- 冷却机制: 每 namespace 独立冷却窗(缺省 300s, VSQL_SLOW_COOLDOWN_S 可覆盖),
  防批量慢任务把通知通道打爆(alert storm)
- 通知通道: 复用 notifier(R31) 的 "slow" 事件(webhook + callback 双形态)
- 失败语义: 告警链路异常不阻断任务主链(与 metrics/audit/notifier 容错同构)

用法(executor 任务完成后):
    alerter = SlowTaskAlerter()
    payload = alerter.check(duration_ms, namespace, task_id, task_name)
    if payload:
        notifier.notify("slow", task_id, namespace, "running", status,
                        reason="slow task", extra=payload)
"""
import os
import time

SLOW_TASK_MS_ENV = "VSQL_SLOW_TASK_MS"       # 阈值(毫秒)
SLOW_COOLDOWN_S_ENV = "VSQL_SLOW_COOLDOWN_S" # 冷却窗(秒, per-namespace)
DEFAULT_SLOW_TASK_MS = 60000                 # 内置默认 60 秒
DEFAULT_COOLDOWN_S = 300                     # 冷却窗缺省 5 分钟


class SlowTaskAlerter:
    """慢任务告警器(duration 超阈检测 + per-namespace 冷却防风暴)。"""

    def __init__(self, threshold_ms=None, cooldown_s=None):
        """
        threshold_ms: 慢任务阈值毫秒(None=环境变量 VSQL_SLOW_TASK_MS > 60000)
        cooldown_s:   同 namespace 两次告警最小间隔秒(None=环境变量 > 300)
        """
        self.threshold_ms = self._resolve_int(SLOW_TASK_MS_ENV, threshold_ms, DEFAULT_SLOW_TASK_MS)
        self.cooldown_s = self._resolve_int(SLOW_COOLDOWN_S_ENV, cooldown_s, DEFAULT_COOLDOWN_S)
        # per-namespace 上次告警时刻(epoch 秒)
        self._last_alert = {}
        # 统计(诊断)
        self.checked = 0
        self.alerted = 0
        self.suppressed = 0

    @staticmethod
    def _resolve_int(env_name, explicit, default):
        """阈值解析优先级: 显式参数 > 环境变量 > 内置默认(非 int 环境值容错回退)。"""
        if explicit is not None:
            return int(explicit)
        env_val = os.environ.get(env_name)
        if env_val is not None:
            try:
                return int(env_val)
            except ValueError:
                pass
        return default

    def check(self, duration_ms, namespace, task_id, task_name=""):
        """检查一次任务耗时: 超阈且不在冷却窗 → 返回告警 payload; 否则 None。

        duration_ms: 任务耗时毫秒
        namespace:   租户命名空间(冷却窗按 namespace 隔离)
        task_id:     任务 ID
        task_name:   任务名(进 payload 便于定位)
        """
        self.checked += 1
        if duration_ms is None or duration_ms < self.threshold_ms:
            return None
        now = time.time()
        last = self._last_alert.get(namespace)
        if last is not None and (now - last) < self.cooldown_s:
            self.suppressed += 1  # 冷却窗内——抑制告警防风暴
            return None
        self._last_alert[namespace] = now
        self.alerted += 1
        return {
            "slow": True,
            "threshold_ms": self.threshold_ms,
            "duration_ms": duration_ms,
            "over_by_ms": duration_ms - self.threshold_ms,
            "task_id": task_id,
            "task_name": task_name,
            "cooldown_s": self.cooldown_s,
        }

    def stats(self):
        """告警器统计(诊断): 检查数/告警数/抑制数/阈值/冷却窗。"""
        return {
            "checked": self.checked,
            "alerted": self.alerted,
            "suppressed": self.suppressed,
            "threshold_ms": self.threshold_ms,
            "cooldown_s": self.cooldown_s,
        }


def make_slow_alerter(threshold_ms=None, cooldown_s=None):
    """工厂: make_slow_alerter() / make_slow_alerter(threshold_ms=5000)。"""
    return SlowTaskAlerter(threshold_ms=threshold_ms, cooldown_s=cooldown_s)
