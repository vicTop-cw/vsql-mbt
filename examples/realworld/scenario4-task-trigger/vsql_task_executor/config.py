"""vsql_task_executor.config: 配置体系(R33).

为 fist-mbt 依赖做准备: fist-mbt 的配置散落各处(PG_DSN/文件路径/URL 等)——
本模块统一收口: 环境变量 + 配置文件(TOML)双源, 环境变量优先(部署侧惯例),
配置文件提供基线默认值(开发侧便捷)。

配置项全集(与现有 os.environ.get 散落点一一对应):
  - pg_dsn:           PG 连接串(缺省 host=127.0.0.1 port=5433 ...)
  - metrics_file:     指标 JSONL 路径(缺省 vsql_tasks_metrics.jsonl)
  - audit_file:        审计 JSONL 路径(缺省 vsql_tasks_audit.jsonl)
  - heartbeat_file:    心跳 JSONL 路径(缺省 vsql_tasks_heartbeat.jsonl)
  - webhook_url:      通知 webhook URL(缺省空=仅 callback 通道)
  - tenant_quota:     per-tenant 配额(缺省 100)
  - mbt_version:     MoonBit 工具链版本(缺省 0.1.20261021)
  - cli_js:         vsql CLI js 路径(缺省空=按包位置推断)
  - batch_limit:     单轮拾取上限(缺省 50)
  - batch_budget_s:  单轮总时长闸(缺省 1800)
  - disk_quota_gb:   workdir 磁盘配额(缺省 10)
  - blob_limit:     blob 大小上限(缺省 1000000)
  - max_retry:        瞬时错误最大重试(缺省 3)
  - stuck_recovery_minutes: 悬挂回收阈值(缺省 10)

优先级(高→低):
  1. 显式参数(调用方传参, 如 make_notifier(webhook_url=...))
  2. 环境变量(VSQL_* / PG_DSN, 部署侧覆盖)
  3. 配置文件 TOML(开发侧基线, 路径经 VSQL_CONFIG_FILE 指定, 缺省 vsql.toml)
  4. 内置默认值(代码常量)

配置文件格式(TOML, 与 pyproject 同语法):
  # vsql.toml
  pg_dsn = "host=... port=5433 ..."
  tenant_quota = 200
  [limits]
  batch_limit = 100
  max_retry = 5
"""
import os
import io

try:
    import tomllib
except ImportError:  # Python < 3.11
    tomllib = None

CONFIG_FILE_ENV = "VSQL_CONFIG_FILE"
DEFAULT_CONFIG_FILE = "vsql.toml"

# 内置默认值(与现有散落常量对齐)
DEFAULTS = {
    "pg_dsn": "host=127.0.0.1 port=5433 dbname=postgres user=postgres password=postgres",
    "metrics_file": "vsql_tasks_metrics.jsonl",
    "audit_file": "vsql_tasks_audit.jsonl",
    "heartbeat_file": "vsql_tasks_heartbeat.jsonl",
    "webhook_url": "",
    "tenant_quota": 100,
    "mbt_version": "0.1.20261021",
    "cli_js": "",
    "batch_limit": 50,
    "batch_budget_s": 1800,
    "disk_quota_gb": 10,
    "blob_limit": 1_000_000,
    "max_retry": 3,
    "stuck_recovery_minutes": 10,
}

# 环境变量映射(配置项 → 环境变量名; 与现有散落点对齐)
ENV_MAP = {
    "pg_dsn": "PG_DSN",
    "metrics_file": "VSQL_METRICS_FILE",
    "audit_file": "VSQL_AUDIT_FILE",
    "heartbeat_file": "VSQL_HEARTBEAT_FILE",
    "webhook_url": "VSQL_WEBHOOK_URL",
    "tenant_quota": "VSQL_TENANT_QUOTA",
    "mbt_version": "VSQL_MBT_VERSION",
    "cli_js": "VSQL_CLI_JS",
}

# TOML 段映射(嵌套键 → 顶层键; [limits] 段收纳资源限制类)
_TOML_NESTED = {
    "limits.batch_limit": "batch_limit",
    "limits.batch_budget_s": "batch_budget_s",
    "limits.disk_quota_gb": "disk_quota_gb",
    "limits.blob_limit": "blob_limit",
    "limits.max_retry": "max_retry",
    "limits.stuck_recovery_minutes": "stuck_recovery_minutes",
}


class Config:
    """配置体系(环境变量+配置文件双源, 环境变量优先)。"""

    def __init__(self, config_path=None):
        """
        config_path: TOML 配置文件路径(缺省读 VSQL_CONFIG_FILE 环境变量, 再缺省 vsql.toml;
                     文件不存在时静默降级为仅环境变量+默认值)
        """
        self.config_path = config_path or os.environ.get(CONFIG_FILE_ENV, DEFAULT_CONFIG_FILE)
        self._toml_data = self._load_toml()
        self._cache = {}
        # R46: mtime 追踪(热重载检测——文件变更自动失效缓存)
        self._toml_mtime = self._current_mtime()

    def _current_mtime(self):
        """当前配置文件 mtime(不存在/不可读 → 0)。"""
        try:
            return os.path.getmtime(self.config_path)
        except OSError:
            return 0

    def _check_reload(self):
        """R46: mtime 变更检测——文件 mtime 变化时自动 reload(清缓存+重读 TOML)。

        返回 True=发生了重载(调用方可据此打日志); False=无变化。
        get()/get_int() 入口自动调用(惰性热重载, 无需显式 reload)。
        """
        cur_mtime = self._current_mtime()
        if cur_mtime != self._toml_mtime:
            self._toml_mtime = cur_mtime
            self._toml_data = self._load_toml()
            self._cache.clear()  # 缓存全失效(下次 get 重读三级优先)
            return True
        return False

    def reload(self):
        """R46: 显式热重载(强制清缓存+重读 TOML; SIGHUP 处理器/管理命令调用)。

        返回重载后的配置快照(脱敏, 便于审计确认生效值)。
        """
        self._toml_mtime = self._current_mtime()
        self._toml_data = self._load_toml()
        self._cache.clear()
        return self.snapshot()

    def _load_toml(self):
        """加载 TOML 配置文件(不存在/解析失败 → 空 dict 静默降级)。"""
        if tomllib is None:
            return {}  # Python < 3.11 无 tomllib
        if not os.path.exists(self.config_path):
            return {}
        try:
            with io.open(self.config_path, "rb") as f:
                return tomllib.load(f)
        except Exception:
            return {}  # 解析失败静默降级(配置错误不阻断启动, 与 notifier 容错同构)

    def _from_toml(self, key):
        """从 TOML 数据取键(支持嵌套 [limits] 段)。"""
        # 顶层键
        if key in self._toml_data:
            return self._toml_data[key]
        # 嵌套键(limits.batch_limit → _toml_data["limits"]["batch_limit"])
        for toml_key, flat_key in _TOML_NESTED.items():
            if flat_key == key:
                section, _, field = toml_key.partition(".")
                if section in self._toml_data and field in self._toml_data[section]:
                    return self._toml_data[section][field]
        return None

    def get(self, key, default=None):
        """取配置值(优先级: 环境变量 > 配置文件 > 内置默认 > 调用方 default)。

        类型保持: 环境变量一律 str(调用方自行 int() 转换, 与现有散落点一致);
        配置文件保 TOML 原生类型(int/str/bool)。
        R46: 入口惰性热重载(mtime 变更自动失效缓存, 无需显式 reload)。
        R46 修复: 环境变量不缓存(动态源——os.environ 运行时可变, 缓存会导致
        后设置的环境变量被旧缓存遮蔽; 每次先查环境变量再查缓存)。
        """
        # R46: 惰性热重载检测(mtime 变更 → 清缓存, 下面重走三级优先)
        self._check_reload()
        # 1. 环境变量(最高优先, R46 修复: 不缓存——动态源每次现查)
        env_name = ENV_MAP.get(key)
        if env_name and env_name in os.environ:
            return os.environ[env_name]
        # 缓存命中(TOML/默认值层——静态源, 可缓存)
        if key in self._cache:
            return self._cache[key]
        # 2. 配置文件(TOML 原生类型)
        toml_val = self._from_toml(key)
        if toml_val is not None:
            self._cache[key] = toml_val
            return toml_val
        # 3. 内置默认值
        if key in DEFAULTS:
            self._cache[key] = DEFAULTS[key]
            return self._cache[key]
        # 4. 调用方 default
        return default

    def get_int(self, key, default=None):
        """取整型配置(环境变量 str 自动转换; 转换失败回落 default)。"""
        val = self.get(key)
        if val is None:
            return default if default is not None else DEFAULTS.get(key)
        try:
            return int(val)
        except (ValueError, TypeError):
            return default if default is not None else DEFAULTS.get(key)

    def snapshot(self):
        """当前生效配置快照(调试/审计用; 敏感键脱敏)。"""
        snap = {}
        for key in DEFAULTS:
            val = self.get(key)
            # 敏感键脱敏(pg_dsn 含 password)
            if key == "pg_dsn" and isinstance(val, str) and "password=" in val:
                val = val.split("password=")[0] + "password=***"
            snap[key] = val
        snap["_config_file"] = self.config_path if os.path.exists(self.config_path) else "(not found)"
        return snap


def make_config(config_path=None):
    """工厂: make_config() 或 make_config(config_path="vsql.toml")。"""
    return Config(config_path=config_path)
