# vsql-mbt 项目申报书

> 一页 Markdown；申报书七段式对应章程 §阶段一。

## 1. 项目名称

**vsql-mbt：MoonBit 实现的方言无关 SQL 工作流编译器**

## 2. 项目简介

数据工程里的 SQL 很少是"一条裸 SQL"：它带变量、循环、到达检查、落盘路径，还要在 Spark、PostgreSQL 等方言之间迁移。现有做法把这些语义散落在调度脚本、Python 模板和人工约定里——无法静态检查，无法复用，方言迁移靠人肉。

vsql-mbt 把这些语义收敛成一层**注解 DSL**，用 MoonBit 实现纯编译前端：注解 SQL 进，目标方言 SQL / 执行计划 JSON / 表级依赖 / 血缘图 / lint 诊断出。**不做执行器、不连数据库**——零连接、零私有数据进仓；执行交给下游 runtime 矩阵。

## 3. 项目方向与通用性

方向：MoonBit 原生开发工具链、SQL 编译前端、数据工程、MCP 生态。

通用性：不绑定任何内部平台或私有元数据。输入是文本 SQL，输出是标准 SQL / JSON / Mermaid / DOT，任何数据团队、CI 流水线或 AI Agent 都可以消费。core 零第三方依赖，js/native/wasm 三后端可编。

## 4. 预期使用场景（≥3）

1. **多方言迁移**：Spark SQL 工作流迁 PostgreSQL/Trino，注解、分区谓词、变量语义保留，人工只复核差异。
2. **Agent 生成 SQL 的可执行前预检**：注解合法性、表依赖、危险语句、分区谓词检查，失败带行号与修复建议。
3. **工作流依赖与血缘**：从 SQL 反演表级依赖，输出 mermaid/dot，接入任务 DAG 视图。
4. **CI 静态检查**：注解缺失、方言不兼容、依赖断链、全表扫描提示，合并前拦截。

## 5. 拟实现的核心功能

| 模块 | 功能 | 状态 |
|---|---|---|
| 注解解析 | `@var`/`@loop`/`@check`/`@sql`/`@save`，行号与错误定位 | ✅ |
| 方言 trait | 统一 `Dialect` 接口；Spark + PostgreSQL 双实现 | ✅ |
| 渲染守卫 | `--@render auto/none/vars=` 段级白名单断言 | ✅ |
| 计划 IR | plan.json schema v1：语句/变量/依赖/检查/分区 | ✅ |
| 依赖/血缘 | 表级依赖 + mermaid/dot 双格式 | ✅ |
| lint | 注解缺失、方言不兼容、危险语句、全表扫描 | ✅ |
| CLI | emit-sql/emit-plan/deps/lint/preflight 等 8 子命令 | ✅ |
| MCP server | vsql_emit/vsql_plan/vsql_deps/vsql_lint | ✅ |
| WASM playground | 浏览器内方言转换与依赖图 | ✅ |
| 内置 sqlite 执行 | `@run` 家族（native FFI / js sql.js） | ✅ |

**明确不做**：不做 SQL 执行器（sqlite 嵌入式例外）；不承诺完整 Spark 语法（透传原则）；不内置业务表名；不做调度编排。

## 6. 原创性声明

**原创自研**。注解 DSL、AST/IR、方言 trait、依赖反演、计划 schema、CLI 与 MCP 适配层均为本仓库实现。

## 7. 参考项目说明

参考思路：sqlglot 的方言分层与 AST 设计（MIT，不复制代码）。无移植。

## 附：已验证的工程成果

- **五方言真跑验收**：pg/mysql/oracle/sqlserver/spark 各 3 用例（DDL/DML/查询取值）全通过
- **测试**：332(js)+342(native) 全绿，112 金样
- **生产对拍**：与 Clip/vools 生产代码逐行对拍，7 条语义裁定记录在案
- **许可证**：Apache-2.0
