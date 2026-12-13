"""vsql_task_executor.notifier: 任务状态变更事件通知(R31).

为 fist-mbt 依赖做准备: fist-mbt 的任务状态变更(待验收/已完成)需主动通知下游——
本模块提供 webhook(HTTP POST JSON)与回调(进程内函数)双形态,
与 audit 事件类型对齐(8 类状态变迁均可触发通知)。

形态:
  - webhook:  POST JSON 到配置的 URL(urllib 标准库, 零依赖)
  - callback: 进程内函数回调(注册制, 同步调用)

订阅过滤:
  - 可按事件类型订阅(只通知 done/failed 等关心的事件)
  - 可按 namespace 过滤(只通知关心的租户)

失败语义:
  - webhook 失败(网络/非 2xx)记录到失败计数, 不阻断任务主链(与 metrics/audit 容错同构)
  - callback 异常捕获记录, 不传播

JSON payload(webhook POST body):
  {"event": "done", "task_id": N, "namespace": "...", "from_status": "running",
   "to_status": "done", "reason": "...", "ts": "...", "extra": {...}}
"""
import os
import io
import json
import time
import urllib.request
import urllib.error

WEBHOOK_URL_ENV = "VSQL_WEBHOOK_URL"
NOTIFY_TIMEOUT_S = 5  # webhook 超时(秒, 防挂起)
WEBHOOK_RETRIES = 3   # R75: webhook 重试次数(指数退避 0.5s/1s, 瞬时故障自愈)

# 通知事件类型(与 audit.EVENTS 对齐)
# R57: 新增 "slow"——慢任务告警(duration 超阈, 慢任务专项通知)
NOTIFY_EVENTS = ("inserted", "picked", "done", "failed", "retried",
                 "reverted", "stuck_recovered", "canceled", "slow")


class Notifier:
    """任务状态变更通知器(webhook + callback 双形态)。"""

    def __init__(self, webhook_url=None, events=None, namespace=None):
        """
        webhook_url:  webhook POST 目标(缺省读 VSQL_WEBHOOK_URL 环境变量)
        events:       订阅事件类型元组(缺省全部 NOTIFY_EVENTS)
        namespace:    租户过滤(缺省 None=全部租户)
        """
        self.webhook_url = webhook_url or os.environ.get(WEBHOOK_URL_ENV, "")
        self.events = tuple(events) if events else NOTIFY_EVENTS
        self.namespace = namespace
        self._callbacks = []
        self.failed_count = 0
        self.sent_count = 0

    def on_event(self, func):
        """注册进程内回调(同步调用, 异常捕获不传播)。

        用法:
            @notifier.on_event
            def my_handler(payload): ...
        """
        self._callbacks.append(func)
        return func

    def notify(self, event, task_id, namespace, from_status, to_status,
               reason="", extra=None):
        """发布一次状态变更通知(按订阅过滤后分发)。

        返回 True=至少一个通道成功投递; False=全部失败或无订阅。
        失败不抛异常(记录 failed_count, 与 metrics/audit 容错同构)。
        """
        if event not in NOTIFY_EVENTS:
            raise ValueError("unknown notify event: %s (valid: %s)" % (event, ", ".join(NOTIFY_EVENTS)))
        # 订阅过滤(事件类型 + namespace)
        if event not in self.events:
            return False
        if self.namespace is not None and namespace != self.namespace:
            return False
        payload = {
            "event": event,
            "task_id": task_id,
            "namespace": namespace,
            "from_status": from_status,
            "to_status": to_status,
            "reason": reason,
            "ts": time.strftime("%Y-%m-%dT%H:%M:%S"),
            "extra": extra or {},
        }
        delivered = False
        # 通道1: webhook(POST JSON)
        if self.webhook_url:
            if self._post_webhook(payload):
                delivered = True
            else:
                self.failed_count += 1
        # 通道2: callback(进程内函数)
        for func in self._callbacks:
            try:
                func(payload)
                delivered = True
            except Exception:
                self.failed_count += 1  # 回调异常捕获不传播
        if delivered:
            self.sent_count += 1
        return delivered

    def _post_webhook(self, payload):
        """POST JSON 到 webhook_url(urllib 标准库, 零依赖)。返回 True=2xx。

        R75: 指数退避重试——最多 WEBHOOK_RETRIES 次尝试(间隔 0.5s/1s/2s...),
        瞬时故障(网络抖动/对端重启)自动恢复; 全部失败返回 False(计数, 不抛)。
        """
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        for attempt in range(WEBHOOK_RETRIES):
            req = urllib.request.Request(
                self.webhook_url,
                data=body,
                headers={"Content-Type": "application/json", "User-Agent": "vsql-task-executor/0.1"},
                method="POST",
            )
            try:
                with urllib.request.urlopen(req, timeout=NOTIFY_TIMEOUT_S) as resp:
                    return 200 <= resp.status < 300
            except (urllib.error.URLError, urllib.error.HTTPError, OSError, ValueError):
                # 网络/非 2xx/URL 非法 → 失败(不抛); 非末次尝试则退避后重试
                if attempt < WEBHOOK_RETRIES - 1:
                    time.sleep(0.5 * (2 ** attempt))
        return False

    def stats(self):
        """投递统计(sent/failed/ callbacks/webhook 配置)。"""
        return {
            "sent": self.sent_count,
            "failed": self.failed_count,
            "callbacks": len(self._callbacks),
            "webhook_configured": bool(self.webhook_url),
            "subscribed_events": list(self.events),
        }


_shared_notifier = None


def make_notifier(webhook_url=None, events=None, namespace=None):
    """工厂: make_notifier() 或 make_notifier(webhook_url="http://...")。

    R74: 无参调用返回模块级共享单例——executor 每次拾取都 make_notifier()，
    若每次新建实例，on_event 注册的回调在下一轮拾取即丢失(正确性缺陷)。
    带参调用(webhook_url/events/namespace 任一)仍返回独立实例(订阅隔离)。
    """
    global _shared_notifier
    if webhook_url is None and events is None and namespace is None:
        if _shared_notifier is None:
            _shared_notifier = Notifier()
        return _shared_notifier
    return Notifier(webhook_url=webhook_url, events=events, namespace=namespace)
