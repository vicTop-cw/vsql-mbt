# vsql-mbt 项目立项卡

> 版本：v0.2（2026-12-11）
> 用途：立项背景与决策留档。**对外提交件是同目录的 [项目申报书.md](项目申报书.md)**，本卡不直接提交。
> 口径以仓库实况为准：编译器方言实现 Spark / PostgreSQL / MySQL 三个（MySQL 为 R222 扩展实现，验收重点为前两个）；执行侧目标为 4 类 JDBC（PG / MySQL / Oracle / SQL Server）+ Spark CLI。

## 1. 项目名称

**vsql-mbt：MoonBit 实现的方言无关 SQL 工作流编译器**

副标题：Annotated SQL → Plan。把带注解的 SQL 工作流编译成目标方言 SQL、执行计划 JSON、依赖图与血缘图。

## 2. 项目简介

数据工程里的 SQL 很少是"一条裸 SQL"：它通常带变量、循环、到达检查、落盘路径，还要在 Spark 与 PostgreSQL 等方言之间迁移。现有做法是把这些语义散落在调度脚本、Python 模板和人工约定里，无法静态检查，也无法复用。

vsql-mbt 把这些语义收敛成一层**注解 DSL**，用 MoonBit 实现一个纯编译前端：

- 输入：带注解的 SQL 文本（`--@var` / `--@loop` / `--@check` / `--@sql` / `--@save`）。
- 处理：解析注解与顶层语句结构 → 方言无关 IR → 目标方言 emit。
- 输出：目标方言 SQL、版本化执行计划 JSON、表级依赖/血缘、lint 诊断。

项目**不做执行器**，不碰 Spark/JVM；执行仍由下游 runtime 负责。core 不依赖任何 JS API，`js` / `native` / `wasm` / `wasm-gc` 均可编：对外交付 CLI、浏览器 playground 与 MCP server，对内作为 fist-mbt 的包级依赖——编译前端产出计划契约，编排后端消费计划契约，两侧职责不重叠。

## 3. 项目方向与通用性

**方向**：MoonBit 原生开发工具链、SQL 编译前端、数据工程、MCP 生态。

**通用性**：不绑定任何内部平台或私有元数据。输入是文本 SQL，输出是标准 SQL / JSON / Mermaid / DOT，任何数据团队、CI 流水线或 AI Agent 都可以消费。

**分层解耦**：

| 层 | 职责 | 可替换性 |
|---|---|---|
| core | 注解词法/语法、AST、IR、渲染 | 零第三方依赖，多后端 |
| dialect | 方言 trait 与实现（Spark / PostgreSQL / MySQL） | 新增方言只加一个实现 |
| analyze | 依赖反演、血缘、`@check` 计划 | 可独立作为库使用 |
| emit | SQL / plan JSON / mermaid / dot | 输出格式可扩展 |
| adapters | JS/native CLI、WASM、MCP server | 与 core 解耦 |

## 4. 预期使用场景

1. **多方言迁移**：把 Spark SQL 工作流迁移到 PostgreSQL，注解、分区谓词、变量语义保留，人工只复核 `dialect-diff` 输出的四处差异。
2. **Agent 生成 SQL 的可执行前预检**：在 Agent 把 SQL 提交到生产前，做注解合法性、表依赖、危险语句、分区谓词检查，失败带行号与修复建议。
3. **工作流依赖与血缘**：从 SQL 反演表级依赖，输出 mermaid/dot，直接接入 fist-mbt 的任务 DAG 视图。
4. **CI 静态检查**：注解缺失、方言不兼容、依赖断链、全表扫描提示，在合并前拦截。
5. **浏览器演示/教学**：playground 里粘贴 SQL，实时看方言转换、依赖图与计划 JSON。

## 5. 拟实现的核心功能

| 模块 | 功能 | 优先级 |
|---|---|---|
| 注解解析 | `@var` / `@loop` / `@check` / `@sql` / `@save`，保留行号与错误定位 | P0 |
| 方言 trait | 统一 `Dialect` 接口；Spark 默认，PostgreSQL 第二实现 | P0 |
| 转义渲染 | 变量替换、循环展开、文件片段内联、保存路径 | P0 |
| 计划 IR | `plan.json` schema v1：语句、变量、依赖、检查、分区 | P0 |
| 依赖/血缘 | 表级依赖 + 分区谓词，输出 mermaid/dot | P1 |
| lint | 注解缺失、方言不兼容、危险语句、全表扫描提示 | P1 |
| CLI | `emit-sql` / `emit-plan` / `deps` / `lint` 等子命令 | P0 |
| MCP server | `vsql_emit` / `vsql_plan` / `vsql_deps` / `vsql_lint` | P1 |
| pass-through | 未识别的 SQL 语句原样输出，不阻断流程 | P0 |
| WASM playground | 浏览器内方言转换与依赖图 | P2（加分项） |

**明确不做**：

- 不做 SQL 执行器，不连接数据库服务（唯一例外：内嵌 sqlite 的 `@run` 家族，仅在 render / run 期发生）。
- 不承诺完整 Spark SQL 语法；只解析注解与顶层语句结构，其余透传。
- 不内置任何业务表名、字段、口径；示例数据全部脱敏。
- 不做调度、不做任务编排（那是 fist-mbt 的职责）。

## 6. 项目性质

**原创自研**。注解 DSL、AST/IR、方言 trait、依赖反演、计划 schema、CLI 与 MCP 适配层均为本仓库实现。

**依赖**：

- `moonbitlang/x`（JSON / 基础工具）
- `moonbitlang/async`（CLI 文件与进程 IO，仅 adapter 层）
- core 包不依赖第三方库。

**参考思路**：sqlglot 的方言分层与 AST 设计（MIT，不复制代码）；fist-mbt / mcp-watcher 的工程结构与申报书体例。

**许可证**：Apache-2.0（与 fist-mbt、mcp-watcher 保持一致；与内部 GPL 代码做 clean-room 隔离）。

## 7. 参考项目

| 项目 | 链接 | 参考点 | 许可证 |
|---|---|---|---|
| sqlglot | https://github.com/tobymao/sqlglot | 方言分层、AST 转写思路（仅思路，未复制代码） | MIT |
| moonbitlang/x | https://github.com/moonbitlang/x | JSON 与基础库（依赖） | Apache-2.0 |
| mcp-watcher | https://github.com/vicTop-cw/mcp-watcher | 申报书体例、双后端工程结构 | Apache-2.0 |
| FIST-Mbt | https://github.com/vicTop-cw/FIST-Mbt | 集成方与依赖方 | Apache-2.0 |

## 8. GitHub 仓库

`https://github.com/vicTop-cw/vsql-mbt`（公开，Apache-2.0；当前 tag `v0.1.8`；mooncakes 最新已发布 v0.1.7，v0.1.8 待发布）

## 附 A：与 fist-mbt 的依赖关系

目标不是"概念联动"，而是可验证的依赖：

1. **包级**：fist-mbt 的 `moon.mod` 增加 `vicTop-cw/vsql-mbt`，在任务发布/执行前调用 core：
   - SQL 任务先做注解与依赖检查，不合法直接拒绝；
   - 从 SQL 自动抽取 `deps` 补全 `depends_on`；
   - 失败原因结构化（行号 + 注解 + 期望）。
2. **进程级**：通过 MCP server 暴露给其他 Agent，mcp-watcher 的 `mcp_tool_call` 也可触发。
3. **数据流**：`deps` / `lineage` 输出直接喂 fist-mbt 的 DAG 视图。

> 关键约束：core 必须后端无关。若 core 依赖 JS API，native 的 fist-mbt 无法 import，所谓"依赖"就只能停留在进程调用。

## 附 B：赛事组合策略

| 项目 | 定位 | 目标 |
|---|---|---|
| fist-mbt | 旗舰：任务编排与自治运行时 | 主项目，独立参赛 |
| mcp-watcher | 卫星：工作区自治与文件治理 | 上月申报（初审未通过，已按驳回点整改） |
| **vsql-mbt** | 卫星：数据工作流编译前端 | 12 月参赛 |
| moonbit-mcp | 候选卫星：MCP SDK 抽取 | 后续赛事 |

对外叙事是"FIST 生态"：编排（fist-mbt）+ 运行治理（mcp-watcher）+ 编译前端（vsql-mbt），三者有真实依赖关系，不是三个孤立 demo。

## 附 C：成功判据（2026-12-14 保守校准）

> 本节是历史立项的参考指标，不是本期验收承诺。当前承诺与实测以 `project-proposal.md`、`../acceptance/20261214.md` 为准；不沿用旧的 337/347、wasm 全绿或性能数字。

- 本期只要求：`moon check --deny-warn`、`moon fmt --check`、JS 构建、JS/native 全量测试、至少一个可运行示例、公开 CI success、mooncakes 版本一致。
- 编译器范围为 Spark/PostgreSQL 两个必验方言及文档列出的有限差异（MySQL 为 R222 扩展实现）；不把 wasm、release、全 target 或性能指标写成已验收。
- 金样数量以当次测试输出和受控文件统计为准，不手工固定会漂移的总数。
- 20 张表人工标注、fist-mbt preflight 拦截、性能阈值和真实生产接入若无当次证据，均属于后续目标而非本期保证。
- 编译期不连接数据库；native SQLite `@run` 是唯一内置求值例外，JS/WASM 不支持。

---

## 附 D：执行边界（2026-12-01 补充）

- 项目定位为**不做执行器、不连数据库服务**，本文「明确不做」一节据此生效。
- **唯一例外（豁免）**：内置 `sqlite` 方言（`@run` 的默认方言）。该例外**仅在 `render` / `run` 子命令或 runtime 侧**发生；
  `build` 子命令**永不执行任何 SQL**。
- 参见 `PLAN_DAG_MODES_20261201.md` §12（运行时分发架构）与 §14.1（sqlite 求值时机定稿）。
