"""vsql_task_executor: 任务表触发器动态编译执行执行器(场景4 孵化).

为 fist-mbt 项目作为依赖做准备: 任务行写 blob → 拾取 → 编译执行 → 结果回写。

公共 API(阶段一冻结面):
- codec.compress/decompress: blob 编解码(v2 版本化格式)
- executor.process_pending/run_once/watch: 任务拾取与执行
- executor.TaskResult: 结构化结果(status/error_code/exit_code/duration_ms)
"""
from . import codec  # noqa: F401
from . import executor  # noqa: F401
from . import templates  # noqa: F401
from . import audit  # noqa: F401
from . import notifier  # noqa: F401
from . import health  # noqa: F401
from . import config  # noqa: F401
from . import bench  # noqa: F401
from . import chaos  # noqa: F401
from . import distlock  # noqa: F401
from . import ratelimit  # noqa: F401
# R127 修复: __all__ 声明了以下模块但此前从未导入(声明≠可用)
from . import rotation  # noqa: F401
from . import quota  # noqa: F401
from . import slowalert  # noqa: F401
from . import workerpool  # noqa: F401
from . import lineage  # noqa: F401
from . import backup  # noqa: F401
from . import soak  # noqa: F401

__version__ = "0.11.0"
__all__ = ["codec", "executor", "templates", "audit", "notifier", "health", "config", "bench", "chaos", "distlock", "ratelimit", "rotation", "quota", "slowalert", "workerpool", "lineage", "backup", "soak", "__version__"]
