"""vsql_task_executor.quota: per-tenant 配额动态调整(R56).

为 fist-mbt 依赖做准备: R30 配额是静态的(max_pending=100 硬编码 + 单一全局
环境变量 VSQL_TENANT_QUOTA)——本模块提供 per-tenant 运行时配额:

- 默认配额: 全局缺省(100, 可经 VSQL_TENANT_QUOTA 或 TOML 覆盖)
- per-tenant 覆盖: TOML [quotas] 段按 namespace 指定(运行时可调, 热重载)
- 查询 API: get_quota(namespace) → 该租户生效配额(覆盖优先于默认)
- 设置 API: set_quota(namespace, value)(运行时覆盖, 内存级, 重启失效——持久化靠 TOML)

TOML 配置格式([quotas] 段):
    [quotas]
    default = 100
    tenant-a = 500      # tenant-a 专属配额 500
    tenant-b = 50       # tenant-b 专属配额 50

优先级(高→低):
  1. 运行时覆盖(set_quota 内存级, 本进程生命周期内有效)
  2. TOML [quotas] per-tenant 覆盖
  3. TOML [quotas] default / VSQL_TENANT_QUOTA 环境变量
  4. 内置默认 100
"""
import os
import io

try:
    import tomllib
except ImportError:
    tomllib = None

QUOTA_CONFIG_ENV = "VSQL_QUOTA_CONFIG"
DEFAULT_CONFIG_FILE = "vsql.toml"  # 与 config.py 同文件(共用 TOML)
BUILTIN_DEFAULT_QUOTA = 100  # 内置缺省配额

# 环境变量名(与 config.py ENV_MAP 对齐)
TENANT_QUOTA_ENV = "VSQL_TENANT_QUOTA"


class QuotaManager:
    """per-tenant 配额管理器(默认+覆盖两级, TOML 持久化 + 运行时内存覆盖)。"""

    def __init__(self, config_path=None):
        """
        config_path: TOML 配置文件路径(缺省读 VSQL_QUOTA_CONFIG 环境变量,
                     再缺省 vsql.toml; 文件不存在时静默降级为默认+环境变量)
        """
        self.config_path = config_path or os.environ.get(QUOTA_CONFIG_ENV, DEFAULT_CONFIG_FILE)
        self._toml_quotas = self._load_toml_quotas()
        # 运行时覆盖(内存级, set_quota 写入, 重启失效——持久化靠 TOML)
        self._runtime_overrides = {}
        # 默认配额(TOML default > 环境变量 > 内置)
        self._default_quota = self._resolve_default()

    def _load_toml_quotas(self):
        """加载 TOML [quotas] 段(不存在/解析失败 → 空 dict 静默降级)。"""
        if tomllib is None:
            return {}
        if not os.path.exists(self.config_path):
            return {}
        try:
            with io.open(self.config_path, "rb") as f:
                data = tomllib.load(f)
            quotas = data.get("quotas", {})
            if not isinstance(quotas, dict):
                return {}
            # 只保留 int 值(非 int 项跳过, 容错)
            return {k: int(v) for k, v in quotas.items()
                    if isinstance(v, (int, float)) and not isinstance(v, bool)}
        except Exception:
            return {}  # 解析失败静默降级

    def _resolve_default(self):
        """解析默认配额(TOML default > VSQL_TENANT_QUOTA 环境变量 > 内置 100)。"""
        # 1. TOML [quotas] default
        if "default" in self._toml_quotas:
            return self._toml_quotas["default"]
        # 2. 环境变量 VSQL_TENANT_QUOTA
        env_val = os.environ.get(TENANT_QUOTA_ENV)
        if env_val is not None:
            try:
                return int(env_val)
            except ValueError:
                pass
        # 3. 内置默认
        return BUILTIN_DEFAULT_QUOTA

    def reload(self):
        """热重载: 重读 TOML [quotas] 段 + 重解析默认(运行时覆盖保留)。

        返回重载后的配额快照(诊断用)。
        """
        self._toml_quotas = self._load_toml_quotas()
        self._default_quota = self._resolve_default()
        return self.snapshot()

    def get_quota(self, namespace):
        """取该 namespace 生效配额(运行时覆盖 > TOML per-tenant > 默认)。

        namespace="default" 或缺省 namespace 时直接返回默认配额。
        """
        # 1. 运行时覆盖(最高优先, 内存级)
        if namespace in self._runtime_overrides:
            return self._runtime_overrides[namespace]
        # 2. TOML per-tenant 覆盖
        if namespace in self._toml_quotas:
            return self._toml_quotas[namespace]
        # 3. 默认配额
        return self._default_quota

    def set_quota(self, namespace, value):
        """运行时覆盖配额(内存级, 本进程生命周期内有效; 持久化靠 TOML)。

        value <= 0 视为清除覆盖(回落 TOML/默认)。
        返回生效配额值。
        """
        if value <= 0:
            # 清除覆盖
            self._runtime_overrides.pop(namespace, None)
        else:
            self._runtime_overrides[namespace] = int(value)
        return self.get_quota(namespace)

    def snapshot(self):
        """配额快照(诊断/审计用): 默认/per-tenant/运行时覆盖/来源。"""
        # 收集所有已知 namespace(TOML + 运行时覆盖 + default)
        all_ns = set(self._toml_quotas.keys()) | set(self._runtime_overrides.keys())
        all_ns.discard("default")  # default 单独列
        per_tenant = {}
        for ns in sorted(all_ns):
            per_tenant[ns] = {
                "effective": self.get_quota(ns),
                "source": ("runtime" if ns in self._runtime_overrides
                          else "toml" if ns in self._toml_quotas else "default"),
            }
        return {
            "default": self._default_quota,
            "default_source": ("toml" if "default" in self._toml_quotas
                              else "env" if TENANT_QUOTA_ENV in os.environ else "builtin"),
            "per_tenant": per_tenant,
            "config_file": self.config_path if os.path.exists(self.config_path) else "(not found)",
        }


def make_quota_manager(config_path=None):
    """工厂: make_quota_manager() 或 make_quota_manager(config_path="vsql.toml")。

    R62: 模块级缓存单例——process_pending 每次拾取都调本工厂, 若每次新建实例,
    set_quota 的运行时覆盖会在下一轮拾取丢失(正确性缺陷), 且每轮重读解析 TOML。
    缓存语义: 同 config_path 且文件 mtime 未变 → 返回缓存实例(保留运行时覆盖);
    mtime 变化 → 对缓存实例 reload()(热重载 TOML, 覆盖仍保留);
    config_path=None 时按当前环境解析出的路径参与缓存键(环境变量变更换实例)。
    """
    import io as _io
    path = config_path or os.environ.get(QUOTA_CONFIG_ENV, DEFAULT_CONFIG_FILE)
    try:
        mtime = os.path.getmtime(path) if os.path.exists(path) else None
    except OSError:
        mtime = None
    global _qcache
    cached = _qcache.get(path)
    if cached is not None and cached[0] == mtime:
        return cached[1]
    if cached is not None and cached[0] != mtime and cached[0] is not None and mtime is not None:
        inst = cached[1]
        inst.reload()  # 热重载 TOML(运行时覆盖保留)
        _qcache[path] = (mtime, inst)
        return inst
    inst = QuotaManager(config_path=config_path)
    _qcache[path] = (mtime, inst)
    return inst

# R62: 工厂缓存 {path: (mtime, instance)}
_qcache = {}
