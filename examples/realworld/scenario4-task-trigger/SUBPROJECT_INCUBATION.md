# 场景 4 子项目孵化评估（2026-12-10）

> 评估对象：`examples/realworld/scenario4-task-trigger/`（任务表触发器动态编译执行执行器）
> 评估目的：判断是否可孵化为独立子项目，作为 fist-mbt 的依赖（任务执行后端）。

## 1. 资产盘点

| 文件 | 行数 | 职责 |
|---|---|---|
| `codec.py` | 179 | blob 编解码（v2 版本化格式：CRC32+SHA256 校验/元数据/v1 向后兼容） |
| `run_task_executor.py` | 372 | 执行器（原子拾取/进程组隔离/资源治理/结构化回写/五方言 target 路由） |
| `regression_check.py` | 295 | 回归体系（25 断言，Bug1-Bug13 全固化） |
| `task_trigger.sql` | 57 | PG schema（code_tasks 表 + 双触发器 + 结构化列） |
| **合计** | **903** | 完整可运行闭环 |

## 2. 成熟度评估（fist-mbt 依赖视角）

### 2.1 已具备（可作依赖）

- **契约稳定**：codec v2 版本化格式（ver/algo/crc32/sha256/target/lang/task_type/annotations/dependencies/dialect/src十字段）——fist-mbt 任务行可直接写 blob，执行器无状态消费
- **任务类型分派**：moonbit（代码任务，编译执行）/ vsql（注解 SQL 任务，走主项目编译链）——fist-mbt 的两类任务（代码生成/SQL 编排）都有执行路径
- **并发安全**：原子拾取（UPDATE...RETURNING）/进程组隔离（孤儿回收）/竞态守卫——多执行器实例可并行
- **资源治理**：批量上限 50/单轮总时长闸 30min/磁盘配额 10GB/泄漏清扫——生产可长跑
- **结构化回写**：status/result/error_code/exit_code/duration_ms/retry_count——fist-mbt 验收门可直接消费
- **回归体系**：25 断言全固化——演化有安全网

### 2.2 缺口（孵化前需补）

- **无独立包结构**：当前是脚本目录（无 `__init__.py`/`pyproject.toml`），fist-mbt 无法 `import`——需打包为 Python 包（`vsql_task_executor`）
- **无 CLI 入口**：执行器只能 `python run_task_executor.py --watch`——需 `console_scripts` 入口（`vsql-executor` 命令）
- **PG 强耦合**：schema/触发器/DSN 硬编码——需抽象 StoreBackend（fist-mbt 有 SQLite+PG 双后端，执行器应同构）
- **无监控指标**：duration_ms 有但无 Prometheus/JSONL 指标导出——fist-mbt 看板需消费
- **无安全沙箱**：任务代码直接编译执行（无容器/gVisor 隔离）——生产需沙箱层（fist-mbt 的 run_check 有同类缺口 BUG-4）

### 2.3 孵化路径建议

```
阶段一（本周可完成）：打包为 Python 包 + CLI 入口
  vsql_task_executor/
    __init__.py        (codec + executor 公共 API)
    codec.py
    executor.py        (run_task_executor 重构)
    cli.py             (console_scripts: vsql-executor)
  pyproject.toml      (pip install -e . → vsql-executor 命令)

阶段二（fist-mbt 集成）：StoreBackend 抽象
  executor 消费 fist-mbt 的 StoreBackend（SQLite/PG 双后端）
  任务行契约对齐 fist-mbt 的 task 模型（task_id/namespace/status）

阶段三（生产硬化）：沙箱 + 监控
  容器/gVisor 沙箱层（任务代码隔离）
  JSONL 指标导出（fist-mbt 看板消费）
```

## 3. 结论

**可孵化，建议阶段一先行**（打包 + CLI，本周可完成）。当前 903 行代码 + 25 断言回归 + 五方言真跑验证已证明执行核健壮；fist-mbt 作为依赖的核心诉求（契约稳定/并发安全/资源治理/结构化回写）全部满足。缺口（包结构/StoreBackend/沙箱）是孵化路径的明确里程碑，非阻塞项。

**对 fist-mbt 的价值**：fist-mbt 当前是任务编排（197 工具/七状态机/DAG），缺任务执行后端——场景 4 执行器恰好补位（任务行写 blob → 触发器/拾取 → 编译执行 → 结果回写），形成"编排 + 执行"闭环。这正是"编译前端 + 编排后端 + 执行核"三层架构的执行核层。
