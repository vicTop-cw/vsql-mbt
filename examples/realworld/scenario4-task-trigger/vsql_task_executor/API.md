# vsql-task-executor API 参考

> Python 包 API 文档(R23)。为 fist-mbt 依赖做准备——本包是任务表触发器动态编译执行执行器,
> 提供"任务行写 blob → 拾取 → 编译执行 → 结果回写"完整闭环。

## 安装

```sh
pip install -e .          # 开发模式(仓库内)
pip install vsql-task-executor  # 发布后(待 mooncakes/PyPI)
```

依赖: `psycopg2-binary >= 2.9`(PG 后端必需); SQLite 后端用 Python 内置 `sqlite3`(零依赖)。

## 模块总览

| 模块 | 职责 | 公共 API |
|---|---|---|
| `codec` | blob 编解码(v2 版本化格式) | `compress` / `decompress` / `decompress_to_file` / `fingerprint` / `roundtrip` |
| `executor` | 任务拾取与执行 | `process_pending` / `run_once` / `watch` / `TaskResult` / `result_page` |
| `backends` | StoreBackend 抽象(PG/SQLite, R25-R30 扩展) | `make_backend` / `SqliteBackend` / `PgBackend` / `StoreBackend`(含 cancel_task/check_tenant_quota) |
| `metrics` | 监控指标(JSONL) | `make_collector` / `MetricsCollector` |
| `sandbox` | 安全沙箱(静态检查) | `check_source` / `scan_source` / `SandboxViolation` |
| `templates` | 任务模板库(6 预置) | `get_template` / `list_templates` / `templates_by_type` / `validate_all` |
| `audit` | 审计日志(8 事件生命周期, R28) | `make_audit_logger` / `AuditLogger`(log/tail/history/aggregate_events) |
| `notifier` | 事件通知(webhook+callback, R31) | `make_notifier` / `Notifier`(notify/on_event/stats) |
| `health` | 健康检查(心跳+探测, R32) | `make_health_checker` / `HealthChecker`(beat/liveness/readiness) |
| `config` | 配置体系(双源三级, R33) | `make_config` / `Config`(get/get_int/snapshot) / `DEFAULTS` / `ENV_MAP` |
| `bench` | 性能基线(真实+合成, R34) | `run_real_bench` / `run_synth_bench` / `make_bench_runner` / `BenchReport` |
| `chaos` | 混沌测试(6 故障注入, R35) | `run_chaos_suite` / `make_chaos_runner` / `ChaosReport` / `ALL_FAULTS` |
| `cli` | 命令行入口 | `main`(经 `vsql-executor` 命令) |

顶层导出(`vsql_task_executor.__all__`): `codec` / `executor` / `templates` / `audit` / `notifier` / `health` / `config` / `bench` / `chaos` / `__version__`。

## codec: blob 编解码

v2 版本化格式: `blob = "V2:" + base64(gzip(json({ver, algo, crc32, sha256, target, lang, task_type, annotations, dependencies, dialect, src})))`

```python
from vsql_task_executor import codec

# 压缩(源码文件 → blob)
blob = codec.compress("task.mbt", target="js", task_type="moonbit")

# 解压(blob → 元数据 dict, v2 带 CRC+SHA256 校验; v1 纯 base64(gzip) 向后兼容)
meta = codec.decompress(blob)
meta["src"]       # 源码本体
meta["target"]    # 编译目标(js|native)
meta["task_type"] # 任务类型(moonbit|vsql)
meta["dialect"]   # vsql 方言(postgres|spark|...)
meta["dependencies"]  # 依赖声明(moon.mod import 块)

# 解压到文件 + 返回元数据
meta = codec.decompress_to_file(blob, "out.mbt")

# 指纹(SHA256, 去重键)
sha = codec.fingerprint("task.mbt")

# 往返自检(压缩+解压+字节级比对)
ok = codec.roundtrip("task.mbt")
```

**完整性保证**: v2 blob 解压时 CRC32 + SHA256 双校验, 传输损坏抛 `ValueError`(可判别错误); v1 blob(无版本头)降级路径无校验。

## executor: 任务拾取与执行

```python
from vsql_task_executor import executor

# 单次拾取执行(连接复用)
results = executor.process_pending(conn, task_id=None, quiet=False)
# 返回 TaskResult 列表; task_id=None 时批量拾取(上限 BATCH_LIMIT=50)

# 便捷入口(自管连接)
results = executor.run_once(task_id=5, dsn="host=... port=5433 ...")

# 持续轮询(阻塞, Ctrl-C 停)
executor.watch(interval=5, dsn="...")

# 结果分页(大结果集消费, R21)
page_text = executor.result_page(result_text, page=0, page_size=None)
# 越界页抛 ValueError; page_size 缺省 RESULT_PAGE_SIZE=4000
```

### TaskResult(结构化结果, R7 五元组)

```python
r = results[0]
r.task_id      # 任务 ID
r.status        # pending|running|done|failed
r.output        # stdout/stderr 或错误文本(超 4000 字符截断带分页标记)
r.error_code    # none|build_fail|run_fail|timeout|sandbox_deny|executor_error|...
r.exit_code     # 子进程 returncode(int4 归一化, R17); None=未执行到
r.duration_ms   # 执行耗时毫秒
```

### 重试机制(R17)

- 可重试错误: `timeout` / `executor_error`(瞬时); 持久错误(`build_fail`/`run_fail`/`sandbox_deny`)不重试
- `MAX_RETRY=3`: 瞬时错误且 `retry_count < 3` 时回退 `pending` 自动重试(`retry_count` 递增)
- 悬挂回收: `running` 超 `STUCK_RECOVERY_MINUTES=10` 分钟自动回退 `pending`(执行器崩溃恢复)

### 资源治理(R5/R11)

- `BATCH_LIMIT=50`: 单轮拾取上限(防资源耗尽)
- `BATCH_TOTAL_BUDGET_S=1800`: 单轮总时长闸(30 分钟, 超预算回退 pending)
- `DISK_QUOTA_GB=10`: workdir 磁盘配额(超配额回退 pending)
- `BLOB_LIMIT=1_000_000`: blob 大小上限(1MB, 防解压 OOM)

## backends: StoreBackend 抽象(R15)

```python
from vsql_task_executor.backends import make_backend

# SQLite 后端(零依赖, 单写者模型)
b = make_backend("sqlite", db_path="tasks.db")
b.init_schema()

# PG 后端(生产路径, SKIP LOCKED 并发拾取)
b = make_backend("pg", dsn="host=... port=5433 ...")
b.init_schema()

# 统一接口(与 fist-mbt store.mbt 的 StoreBackend 同构)
b.recover_stuck(minutes=10)   # 悬挂回收
rows = b.pickup(limit=50)     # 原子拾取(PG: FOR UPDATE SKIP LOCKED)
b.mark_running(tid)
b.revert_pending(tid, error_code=None)
b.write_back(tid, status, result, error_code, exit_code, duration_ms)
b.schema_sql()                 # 建表 SQL(PG meta.code_tasks / SQLite code_tasks)
```

**双后端差异**: PG 用 `FOR UPDATE SKIP LOCKED`(并发执行器互不抢); SQLite 单写者无竞态(直接 SELECT+UPDATE)。

## metrics: 监控指标(R16)

```python
from vsql_task_executor.metrics import make_collector

mc = make_collector()  # 路径缺省 vsql_tasks_metrics.jsonl(环境变量 VSQL_METRICS_FILE 可覆盖)
mc.emit(task_id, task_name, status, error_code, exit_code, duration_ms, target="js", task_type="moonbit")
# 每任务执行后追加一行 JSONL(fist-mbt 看板 tail -f 即实时)

agg = mc.aggregate()
# {"total": N, "done": N, "failed": N, "error_codes": {...},
#  "duration_p50": N, "duration_p95": N, "duration_max": N,
#  "by_task_type": {...}, "by_target": {...}}

tail = mc.tail(n=10)  # 末尾 n 条记录(看板实时刷新)
```

**容错**: 损坏行(非法 JSON)跳过不崩; `emit` 的 `OSError` 不阻断任务主链。

## sandbox: 安全沙箱(R18)

```python
from vsql_task_executor.sandbox import check_source, scan_source, SandboxViolation

# 编译前静态检查(危险模式拒绝)
try:
    warnings = check_source(src)  # violation 抛 SandboxViolation; 否则返回 warnings
except SandboxViolation as e:
    print(e.reason)  # "network import" / "absolute path write" / "dynamic code execution" / ...

# 扫描(不抛异常, 返回 violations+warnings)
violations, warnings = scan_source(src)

# 危险模式(DENY, 命中即拒绝): 网络外联/文件系统越权/进程派生/动态代码/FFI unsafe
# 警告模式(WARN, 不阻断): process 引用/environment 访问/凭证字面量
```

**三层防护**: ① 源码静态检查(本模块) ② 临时目录隔离(每任务独立 mkdtemp) ③ 进程组隔离(`_run_isolated`, 超时 kill 整组)。容器/gVisor 级隔离是阶段三方向。

## templates: 任务模板库(R20)

```python
from vsql_task_executor.templates import get_template, list_templates, templates_by_type, validate_all

# 六预置模板
list_templates()
# ['mixed-vsql-call', 'moonbit-hello', 'moonbit-native', 'moonbit-sum', 'vsql-emit', 'vsql-spark']

tpl = get_template("moonbit-hello")
tpl.task_type   # moonbit|vsql
tpl.target      # js|native
tpl.lang         # moonbit|vsql
tpl.src         # 源码骨架(可直接编译执行)
tpl.desc         # 描述

# 按类型过滤
templates_by_type("moonbit")  # 4 个
templates_by_type("vsql")     # 2 个

# 全模板沙箱验证(质量门禁)
ok, violations = validate_all()  # (6, []) 全过
```

**沙箱门禁**: `get_template` 对 moonbit 模板自动过 `check_source`(模板自身须安全, violation 抛 `SandboxViolation`)。

## cli: 命令行入口

```sh
vsql-executor --once [--task-id N]     # 单次拾取执行
vsql-executor --watch [--interval 5]   # 持续轮询
vsql-executor --dsn <DSN>               # 自定义 PG DSN(缺省环境变量 PG_DSN)
vsql-executor --quiet                   # 抑制进度输出
```

## 版本与冻结面

- 当前版本: `0.11.0`(`vsql_task_executor.__version__`)
- **0.5.x 新增能力(R73-R82 十链)**: SQLite 显式 busy_timeout 15s 硬化(R73) / notifier 无参工厂共享单例 回调跨拾取保留(R74) / webhook 指数退避重试 3 次尝试瞬态自愈(R75) / health readiness DB 探针 CLI --dsn 接入+不可达 degraded(R76) / depends_on 拾取门控 NOT EXISTS 依赖未 done 跳过(R77) / backup 往返校验 sha256 checksum+count 对账 meta 头(R78) / metrics 窗口聚合尾部反向分块读取 8.9MB 1286ms→36ms(R79) / metrics+audit tail_page 分页消费 read_tail_lines 原语(R80) / workerpool per-worker 心跳 w{idx} 后缀+last_beat(R81) / quota_exceeded 审计事件 60s 节流(R82)
- **0.6.x 新增能力(R85-R94 十链)**: 双后端 pickup 门控对拍 `_deps_satisfied` 各自实现(R85) / codec 边界加固 非 UTF-8/截断/篡改统一清洁 ValueError+zlib.error 包装(R86) / write_back canceled 守卫 双后端 status != canceled(R87) / retry 耗尽边界 dead 路径+回退路径实测固化(R88) / stale workdir 清扫 per-entry OSError 容错实测(R89) / sandbox subprocess+网络客户端 deny 规则 8 项对抗全拦截(R90) / quota TOML 损坏降级+修复热重载恢复实测(R91) / distlock 崩溃恢复 PG advisory 会话级重取(R92) / metrics 分位边界空文件/单条实测(R93) / lineage mermaid/dot 反斜杠转义 名称逐字保留(R94)
- **0.7.x 新增能力(R97-R106 十链)**: recover_stuck 判据修正 created_at→COALESCE(started_at,created_at)+pickup 打点(老任务误回收真 bug, R97) / slowalert 阈值边界 >=语义+冷却抑制实测固化(R98) / rotation 多轮轮转链完整性实测 最旧删除+无丢失(R99) / PG 重复插入唯一冲突回滚 清洁 ValueError 不毒化事务(R100) / timeout_s per-task 边界 0=默认实测固化(R101) / tags 过滤边界 子串无误命中(R102) / audit aggregate_events 准确性实测(R103) / dead→replay→done 全链真 moon build 回归(R104) / bench 5 迭代采样全指标非零(R105) / CLI 运行时错误统一分发捕获 干净 stderr+rc=1(usage 保留 argparse rc=2)(R106)
- **0.8.x 新增能力(R109-R118 十链)**: health 探针 sqlite 路径 --db-path/VSQL_DB_PATH(不再 PG-only, R109) / codec v1 兼容路径 ver=1 往返+前缀判别+截断清洁错误实测(R110) / quota 运行时覆盖跨工厂调用保留(R111) / cancel 终态语义实测 拾取排除+幂等+replay 不复活(R112) / scan_and_repair 逐行丢弃修复 中部损坏不再误丢好行 尾半行同覆盖(R113) / lineage 环检测 2/3 节点环+自依赖全拦截(R114) / config env 动态源不缓存 变更即时生效+删除回落(R115) / metrics cardinality 防护 emit 期截断+开关实测(R116) / NOTIFY_EVENTS 白名单严格校验 未知事件清洁 ValueError(R117) / workerpool stop drain 实测 once 全 join+stats 稳定(R118)
- **0.9.x 新增能力(R121-R130 十链)**: timeout 强制执行实测 _run_isolated 超时杀直接子进程+三元默认接线(R121) / backup 增量水位 >= 语义修正 同秒写入不再漏采(R122) / notifier 回调异常隔离 坏回调不阻断投递(R123) / distlock sqlite 恢复 死 pid 陈旧清理+活 pid 保护+超龄清理(R124) / chaos 套件 6/6 注入恢复闭环(R125) / soak 并发拾取复验 4 worker×12 任务 duplicate_picks=0(R126) / **__all__ 一致性真 bug** 7 个声明模块从未导入 补全导入面(R127) / **CLI batch --file 双形态真 bug** 位置参数可选+sqlite init_schema 自建表(R128) / codec 2MB 性能回归 保真+预算内(R129) / lineage 外部依赖+环混合 外部容忍+环不被掩盖(R130)
- **0.10.x 新增能力(R133-R142 十链)**: ratelimit 双算法边界实测 令牌桶耗尽/补充+滑动窗口拒绝/滑动(R133) / health heartbeat 三态边界 alive/stale/dead/损坏容错(R134) / **stale 回退守卫真 bug** status=failed 守卫+原子 retry_count 递增(取消态不被踩踏/不丢增量, R135) / restore 幂等实测 重复回放跳过(R136) / metrics 尾窗口>文件大小边界 窗口全含+大块+窄窗(R137) / workerpool 统计准确性 picked 对账+无假错误(R138) / config 三级优先深验 TOML 嵌套+env 覆盖+默认+调用方 fallback(R139) / templates 注册表校验+按类型取模板(R140) / codec fingerprint 去重 同内容同指纹+空白敏感(R141) / CLI export/stats 空库边界 rc=0 无 traceback(R142)
- **0.5.0 新增能力(R61-R71 十一链)**: JSONL 并发安全追加 append_line_safe 进程级锁(实测无锁 8 线程×200 行丢 53 行+5 损坏, R61) / quota 工厂缓存单例 mtime 热重载+运行时覆盖跨拾取保留(R62) / 双后端 9 操作差分对拍(R63) / rotation.scan_and_repair JSONL 损坏行修复 首坏行窗口+空行噪声跳过(R64) / CLI 错误输出统一 stderr+rc=1(R65) / lineage 拓扑排序 heapq Kahn(3000 节点 33.7ms→3.8ms, R66) / backup 增量备份 服务器墙钟水位+meta 头行+update_existing 回放+write_back 回写 finished_at(R67) / e2e_new_modules 六模块整合流(R68) / soak 并行拾取压测 SKIP LOCKED 无重复(R70) / lineage 拓扑容忍外部依赖(R71)
- **0.4.0 新增能力(R49-R59 十一链)**: cli batch/list/tags 数据运维子命令(R49) / cli stats 状态分布面板(R50) / cli export JSONL 导出(R51) / rotation JSONL 轮转 audit/metrics/health 三写入器接线(R52) / metrics cardinality 防护 高基数截断+top-N 聚合(R53) / backends.replay_dead 死信重放+cli replay(R54) / lineage 血缘 depends_on 解析+拓扑排序+环检测+mermaid/dot+cli lineage(R55) / quota per-tenant 动态配额 三级优先+TOML 热重载+executor 接线(R56) / slowalert 慢任务告警 超阈+冷却防风暴+notifier slow 事件(R57) / workerpool 多线程并行拾取 SKIP LOCKED 安全+优雅关停(R58) / backup 纯 Python JSONL 备份恢复+幂等+pending 触发器绕行(R59)
- **0.3.0 新增能力(R37-R47 十一链)**: cli(health/bench/chaos/config 四运维子命令, R37) / batch_insert_tasks(批量插入+all-or-nothing 回滚, R38) / list_tasks(tag 过滤+分页, R39/R43) / distlock(PG advisory+SQLite 文件锁, R40) / timeout_s per-task 超时, R41) / ratelimit(token_bucket+sliding_window, R42) / tags 标签列+逗号边界过滤, R43) / dead 死信队列+dead 审计事件, R44) / metrics aggregate window_s 时间窗, R45) / config 热重载 mtime+env 动态修复, R46) / watch 优雅关停 SIGTERM drain, R47)
- **发布就绪**: pyproject.toml classifiers+urls 已完善; 回归 198/198 全绿; e2e 16/16
- **冻结面正式化(R60 扩展为十五面)**: 以下十五面为 fist-mbt 依赖契约, 变更需走 deprecation(至少一个 minor 版本过渡):
  1. `codec.compress/decompress/decompress_to_file` 签名与 blob 格式(v2 十字段)
  2. `TaskResult` 五元组(task_id/status/output/error_code/exit_code/duration_ms)
  3. `StoreBackend` 接口(recover_stuck/pickup/mark_running/revert_pending/write_back/cancel_task/check_tenant_quota/replay_dead/insert_task/batch_insert_tasks/list_tasks/schema_sql)
  4. `metrics.emit` JSONL 行格式(十字段, R53 高基数截断) + `aggregate(window_s)` 签名与 top-N 聚合(R45/R53)
  5. `audit.log` 10 事件类型(含 dead/quota_exceeded, R44/R82)与 JSONL 行格式 + 轮转参数(R52)
  6. `notifier.notify` 签名与 payload 十字段(R31) + NOTIFY_EVENTS 含 slow(R57)
  7. `health.beat/liveness/readiness` 签名与状态常量(R32, 含 dead 状态) + 轮转参数(R52)
  8. `config.get/get_int/reload` 签名与 ENV_MAP 8 键映射(R33, R46 热重载)
  9. `distlock.try_acquire/acquire/release` 签名与 make_dist_lock 工厂(R40)
  10. `ratelimit.try_acquire/acquire` 签名与 make_rate_limiter 工厂(R42)
  11. `executor.process_pending/run_once/watch` 签名(watch 含 drain_timeout, R47; 配额经 QuotaManager 动态, R56; 慢任务告警接线, R57)
  12. `cli.main` 子命令体系(health/bench/chaos/config/stats/batch/list/tags/export/replay/lineage, R37-R55)
  13. `quota.get_quota/set_quota/reload` 三级优先语义(R56)与 `VSQL_QUOTA_CONFIG`/`VSQL_TENANT_QUOTA` 环境变量
  14. `lineage.parse_depends_on/build_lineage/topological_order/render_lineage` 签名与 mermaid/dot 输出格式(R55); `slowalert.SlowTaskAlerter.check/stats` 与阈值/冷却环境变量(R57); `workerpool.WorkerPool.start/stop/stats` 与 once 语义(R58); `backup.dump_tasks/restore_tasks/verify_backup` JSONL 全列格式与幂等语义(R59); `rotation.rotate_if_needed` rename 链语义(R52)
  15. 回归断言体系 `regression_check.py`(Bug1-Bug127, 300 断言)——断言文本为机械判定契约
- 非冻结(内部实现): `_run_isolated`/`_rmtree_force`/`compile_and_run`/`compile_vsql`/`_deps_satisfied`/`_norm_exit_code`/`_paginate_result`/`_check_reload` 等下划线前缀函数

## 测试

```sh
# 单元回归(25+ 断言, Bug1-Bug21 全固化)
python vsql_task_executor/regression_check.py

# 端到端集成(4 场景, fist-mbt 模拟任务流, R22)
python e2e_integration.py   # 需 PG 5433 在跑
```
