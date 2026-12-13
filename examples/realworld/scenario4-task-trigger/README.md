# vsql-task-executor（场景4：任务表触发器）

> vsql-mbt 的实战子项目：任务表触发器 + 动态编译执行器。当前版本 **0.11.0**。
> 作为将来 fist-mbt 项目的依赖而打磨——API 冻结面见 `vsql_task_executor/API.md`。

## 功能模块（21 个）

| 模块 | 职责 | 引入 |
|---|---|---|
| codec | 代码 blob 压缩/解压（v2 十字段格式） | R10 |
| executor | 拾取/编译/执行/回写主循环 | R1 |
| templates | 临时工程模板渲染 | R5 |
| audit | 生命周期审计（9 事件 JSONL） | R15 |
| notifier | webhook+callback 双形态通知（含 slow） | R31/R57 |
| health | 心跳/liveness/readiness | R32 |
| config | env+TOML 双源配置（热重载） | R33/R46 |
| distlock | PG advisory+SQLite 文件锁 | R40 |
| ratelimit | token bucket+sliding window | R42 |
| **rotation** | JSONL size-based 轮转 + 线程安全追加 | R52/R61 |
| **quota** | per-tenant 动态配额（三级优先+热重载） | R56/R62 |
| **slowalert** | 慢任务告警（超阈+冷却防风暴） | R57 |
| **workerpool** | 多线程并行拾取（SKIP LOCKED 安全） | R58 |
| **lineage** | 任务血缘（拓扑排序/环检测/mermaid/dot） | R55 |
| **backup** | JSONL 备份恢复（全量+增量+幂等回放） | R59/R67 |
| cli/bench/chaos | 运维工具链 | R14/R37 |

加粗为 0.4.0 新增模块。

## CLI 子命令（11 个）

```sh
vsql-executor --once/--watch            # 执行模式（单次/持续轮询）
vsql-executor health                    # 健康探测
vsql-executor bench [--real|--synth]    # 性能基准
vsql-executor chaos                     # 混沌测试（6 故障注入）
vsql-executor config [--snapshot]       # 配置查看（脱敏）
vsql-executor batch <file.jsonl>        # 批量插入任务
vsql-executor list [--status/--tag]     # 任务查询（过滤+分页）
vsql-executor tags <tid> t1,t2 [--remove]  # 标签管理
vsql-executor export [--namespace]      # 任务导出 DB→JSONL
vsql-executor stats [--namespace]       # 状态分布统计面板
vsql-executor replay [--task-id]        # 死信重放 dead→pending
vsql-executor lineage [--fmt mermaid|dot]  # 依赖链可视化
```

约定：数据输出走 stdout，错误走 **stderr**（机器消费友好）；DB 不可达返回码 1。

## 关键语义（0.4.x 新增）

- **JSONL 并发安全**：所有 JSONL 写入器经进程级锁追加（多 worker 并发零丢失）。
- **配额动态调整**：`QuotaManager` 三级优先（运行时覆盖 > TOML `[quotas]` > 默认），
  工厂返回缓存单例（mtime 热重载，运行时覆盖跨拾取保留）。
- **慢任务告警**：`VSQL_SLOW_TASK_MS` 阈值（默认 60s），per-namespace 冷却窗防告警风暴。
- **增量备份**：服务器墙钟水位（与 `created_at` 同源防时区偏移漏采），meta 头行 +
  `restore_tasks(..., update_existing=True)` 增量回放；全量恢复保持幂等跳过语义。
- **write_back 回写 `finished_at`**：任务完成时间可追溯，同时是增量备份的捕获源。
- **血缘可视化**：`depends_on` 链 → 拓扑排序（heapq Kahn，3000 节点 <5ms）→
  mermaid/dot；成环报 `LineageError` 拒绝渲染。
- **JSONL 修复**：`rotation.scan_and_repair(path)` 截断保留干净前缀（崩溃半行修复）。

## 验证

```sh
python vsql_task_executor/regression_check.py   # 回归 300 断言（Bug1-Bug127 全固化）
python e2e_integration.py                       # 16 场景集成（真实编译负载，较慢）
python e2e_new_modules.py                       # 六新模块整合流（0.4.x）
```

前置：PG 5433（zonky bin / `PG_DSN` 可配）。`init_schema()` 幂等。
