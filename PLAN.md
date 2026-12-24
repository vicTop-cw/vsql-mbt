# vsql-mbt 实施计划（2026-12 赛事）

> **勾选回写 2026-12-24·监工**：本文档为初始实施计划（Spike/里程碑），项目早已越过全部里程碑——逐项已完成但从未回写勾选（「自述滞后于现状」漂移，同 BUG-514 族）。当前证据：js 575/575 + native 588/588 全绿、golden 127（≥100）、双后端、D3 preflight 拦截（fist-mbt 424e97606）、性能 ~32ms/1000行（<50ms）。全部勾为完成；真实增量进展见各 PLAN_* 专项文档与 CHANGELOG。


> 起始：2026-11-23
> 周期：2 天 spike + 4 周交付（W1 11/24–11/30，W2 12/01–12/07，W3 12/08–12/14，W4 12/15–12/21）
> 以官方截止日为准，最后一周预留 2 天缓冲。

## 0. 范围冻结与成功判据

### 0.1 支持的 SQL 子集（P0）

只为工作流常见形态做结构化解析，其余原样透传：

- `SELECT` / `WITH`（只识别顶层结构，不解析完整表达式）
- `INSERT OVERWRITE|INTO TABLE ... [PARTITION (...)]`
- `CREATE TABLE ... AS SELECT`（仅识别目标表与分区列）
- `SET` / `USE` / 注释
- 注解：`--@var` / `--@loop` / `--@check` / `--@sql` / `--@save`

**透传原则**：遇到未识别语句，不报错、不改写，原样输出并打 `pass_through` 标记。宁可少解析，不可阻断真实工作流。

### 0.2 成功判据

- [x] `moon check` / `moon test` 在 `js` 与 `native` 双后端全绿
- [x] 3 个脱敏真实模板 emit 后语义一致（差异仅空白）
- [x] 20 张表的依赖抽取与人工标注一致
- [x] 1000 行文件 CLI 编译耗时 < 50ms（Node 20+）
- [x] fist-mbt import core，完成一次 preflight 拦截
- [x] 100+ golden case，覆盖注解、方言、依赖、错误路径
- [x] 零执行、零数据库连接、零私有数据进仓

## 1. 两天 Spike（11/24–11/25）

目的：验证"注解解析 + Spark emit"能否在 MoonBit 里以可接受成本跑通。**Spike 不写产品代码，只写最小可运行验证。**

### Day 1

- [x] 用 MoonBit 写行级注解扫描器：识别 `--@var` / `--@check` / `--@sql`，保留行号
- [x] 实现 `@var` 的字符串替换与 `@check` 的透传渲染
- [x] 选 1 个真实模板（脱敏），跑出 `emit-sql` 结果
- [x] 记录：MOONBIT 写 parser 的实际手感、JSON 库可用性、编译到 js/native 的差异

### Day 2

- [x] 加 `@loop` 的简单展开（单层循环）
- [x] 从 emit 结果抽取表级依赖（正则 + 顶层语句结构）
- [x] 输出一份最小 `plan.json`
- [x] 写 10 条 golden case，跑 `moon test`

### Spike 决策门（11/25 晚）

| 结果 | 决策 |
|---|---|
| 3 个模板中 ≥2 个能 emit，依赖抽取可用 | 进入 W1，按本计划推进 |
| 注解能解析但依赖抽取不稳 | 砍掉 lineage，只保留 deps 的保守版 |
| 注解解析都困难 | 缩范围到 `@var` + `@check`，把项目定位改为"SQL 注解预处理器" |
| MoonBit JSON/字符串工具明显不够 | 计划 schema 降级为手写 KV，或换用 moonbitlang/x 的最新版 |

## 2. 四周里程碑

### W1（11/24–11/30）：core 骨架 + Spark emit

- [x] `moon.mod` / 包结构 / CI 骨架（js + native 双 build）
- [x] lexer：注解行、SQL 文本块、注释保留
- [x] AST：`VarDef` / `LoopNode` / `Segment` / `CheckSpec`
- [x] render：变量替换、单层循环、片段内联
- [x] `Dialect` trait + `SparkDialect`（标识符转义、分区语法）
- [x] CLI `emit-sql`
- [x] golden case 20 条

**验收**：2 个真实模板 emit 成功；`moon test` 双后端绿。

### W2（12/01–12/07）：计划 IR + 依赖 + lint

- [x] `plan.json` schema v1（语句、变量、依赖、检查、分区）
- [x] `emit-plan` / `deps` 子命令
- [x] 依赖反演：表级 `from/join/insert/create` + 分区谓词
- [x] `@check` 的结构化输出（规则、目标表、期望）
- [x] lint v0：注解缺失、变量未定义、循环未闭合、危险语句
- [x] sink/transform/dialect 结构化（见 PLAN_SYNC_SINK_TRANSFORM_DIALECT_20261202.md）
- [x] golden case 50 条
- [x] mermaid / dot 输出（先做 mermaid）

**验收**：20 张表依赖与人工标注一致；错误路径有行号与可读原因。

### W3（12/08–12/14）：第二方言 + MCP + fist-mbt 接入

- [x] `PostgresDialect`（证明 trait 可插拔，不追求语法全覆盖）
- [x] 方言差异报告：同一模板在 Spark/PG 下的 emit 差异
- [x] MCP server：`vsql_emit` / `vsql_plan` / `vsql_deps` / `vsql_lint`
- [x] fist-mbt 包级接入 spike：import core，在任务发布前做一次 preflight
- [x] golden case 80 条

**验收**：fist-mbt 能拦住一个非法注解任务；MCP 工具可被外部 Agent 调用。

### W4（12/15–12/21）：演示、文档、发布

- [x] WASM playground（粘贴 SQL → 方言转换 + 依赖图）
- [x] 100+ golden case，覆盖边界
- [x] README / USAGE / 架构说明 / 申报书
- [x] `v0.1.0` 发布到 mooncakes
- [x] 演示视频与截图
- [x] 缓冲 2 天

**验收**：全新机器按 README 能在 5 分钟内跑通 demo；申报书八段式齐全。

## 3. 仓库结构

```text
vsql-mbt/
├── moon.mod
├── README.md
├── USAGE.md
├── PLAN.md
├── src/
│   ├── core/          # 注解扫描、AST、render、错误定位
│   ├── dialect/       # Dialect trait + spark + postgres
│   ├── analyze/       # deps、lineage、check 计划
│   ├── emit/          # sql / plan / mermaid / dot
│   ├── cli/           # js / native 入口
│   └── mcp/           # MCP server（tools 注册）
├── examples/          # 脱敏模板
├── tests/
│   └── golden/        # 输入 .vsql + 期望输出
└── docs/              # 架构、方言矩阵、ADRs
```

约定：

- `core` 不 import `cli` / `mcp`；依赖方向单向。
- `core` 不出现 `extern "js"`；JS 专属能力只放 `cli/js`。
- 每个方言实现只依赖 `dialect` trait 和 core 类型。

## 4. 测试与 CI

- **golden test**：输入 `.vsql` + 期望 `.sql` / `.plan.json`，逐字节比对（除空白规范化）。
- **方言快照**：同一模板分别在 Spark/PG 下 emit，锁定差异。
- **错误快照**：非法注解、未闭合循环、未定义变量，断言行号与错误码。
- **双后端**：CI 同时 `moon build --target js` 与 `moon build --target native`；core 测试两边都跑。
- **性能基线**：1000 行模板编译耗时，超过 50ms 报警（CI 记录，不阻断）。
- **数据合规**：`examples/` 与 `tests/golden/` 禁止出现生产库名、表名、字段名；提交前跑一次关键词扫描。

## 5. 与 fist-mbt 的集成

### 5.1 包级（首选）

- fist-mbt 的 `moon.mod` 增加 `vicTop-cw/vsql-mbt`。
- 接入点：任务 `publish` / `execute` 前：
  1. 识别 SQL 任务 payload；
  2. 调 `vsql-mbt` 解析，失败则拒绝并返回结构化原因；
  3. 成功则把 `deps` 合并进 `depends_on`（可配置开关，默认关闭，避免行为突变）。

### 5.2 进程级（补充）

- MCP server 模式暴露 `vsql_*` 工具；
- mcp-watcher 的 `mcp_tool_call` 可触发 lint/emit；
- 适合 JS-only 的 playground 能力，不影响 core 的包级依赖。

### 5.3 验收

- fist-mbt 提交一个带非法 `@check` 的任务 → 被拦截；
- 一个正常 SQL 任务 → `depends_on` 自动补全，且人工可复核；
- 以上两条有自动化测试或可复现脚本。

## 6. 风险与回退

| 风险 | 影响 | 对策 |
|---|---|---|
| SQL 语法范围失控 | 工期爆 | 冻结子集 + pass-through；每周只加一类语句 |
| MoonBit JSON 库不成熟 | plan 输出受阻 | schema 最小化；必要时手写序列化 |
| js/native 行为差异 | "成为依赖"落空 | core 零 JS API；CI 双后端；每周跑 native |
| 被评委视为内部工具改写 | 奖项低 | 通用场景 + 公开 playground + 方言矩阵 + 脱敏数据 |
| 与内部代码许可证冲突 | 合规风险 | clean-room；只参考思路；Apache-2.0 |
| 赛事时间冲突 | 交付不全 | W4 留 2 天缓冲；P2 功能（WASM）可砍 |

**砍功能顺序**（从后往前）：WASM playground → lineage → 第二方言 → MCP server → lint。core 的 emit + deps 是底线。

## 7. 申报书映射

| 申报书章节 | 材料来源 |
|---|---|
| 1 项目名称 | 立项卡 §1 |
| 2 项目简介 | 立项卡 §2 |
| 3 方向与通用性 | 立项卡 §3 |
| 4 使用场景 | 立项卡 §4 |
| 5 核心功能 | 立项卡 §5 + 本计划 W1–W4 |
| 6 项目性质 | 立项卡 §6（原创、依赖、许可证） |
| 7 参考项目 | 立项卡 §7 |
| 8 仓库 | 立项卡 §8 |

## 8. 待确认

- [x] 赛事官方截止日与提交格式（是否需要申报书模板/演示视频时长）
- [x] 项目名最终定名：`vsql-mbt` / `sqlflow-mbt` / 其他
- [x] 是否复用内部 `.vsql` 语法，还是公开版做兼容子集
- [x] 第二方言选 PostgreSQL 还是 DuckDB（前者更通用，后者更易演示）
- [x] fist-mbt 接入默认开关：默认拦截还是只告警
- [x] 是否需要发布 native 产物（评估体积与构建时间）
