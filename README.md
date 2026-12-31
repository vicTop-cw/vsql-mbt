# vsql-mbt

> **Annotated SQL → Plan.** AI 时代的数据工作流里，SQL 不是"一条裸 SQL"——它带变量、循环、到达检查、落盘路径，还要在 Spark / PostgreSQL 等方言之间迁移。vsql-mbt 把这些语义收敛成一层**注解 DSL**，用 [MoonBit](https://moonbitlang.com) 实现一个纯编译前端：注解 SQL 进，目标方言 SQL / 执行计划 JSON / 表级依赖 / 血缘图 / lint 诊断出。

- **编译前端，不连接数据库服务**：编译期只处理 SQL 文本、plan 和诊断；执行与编排属于独立 runtime，不属于本次基础验收承诺。**唯一内置执行例外是 native 构建中的 SQLite `@run` 求值；JS/WASM 构建会明确提示需要 native build，不存在已交付的 js sql.js 执行路径。**
- **core 零第三方依赖**：本轮承诺并验证 `js` 与 `native` 两条测试轴；浏览器 playground 与 MCP 为附加能力，不作为本次验收的必要条件。
- **透传原则**：未识别语句原样输出并打 `pass_through` 标记——宁可少解析，不可阻断真实工作流。
- **示例全部脱敏**；许可证 Apache-2.0；[mooncakes](https://mooncakes.io/packages/vicTop-cw/vsql-mbt) 当前可安装 `v0.1.7`（本仓 `moon.mod` 与 tag 已到 `v0.1.8`，包含 R282–R292 巡检、验收前收尾与 6 轮组合链修复；0.1.8 待发布到 mooncakes）。仓库 GitHub：`vicTop-cw/vsql-mbt`。

## 命名：vsql 的 v = virtual（虚拟）

SQL = **Structured Query Language**（结构化查询语言；前身是 IBM System R 的 SEQUEL，因商标问题改名）。不是 "Search Query Language"。

vsql = **virtual SQL**：写模板的机器上**没有数据库，也不连接任何数据库**——`.vsql` 注解 SQL 不是"去执行的语句"，而是**已经排好的任务计划**。编译器离线把工程排成 DAG（plan.json / plan.db），执行由下游运行时在真实引擎上发生：

> **plan.db 说明**：编译器产出 `plan.sql`（sqlite 视图脚本，`SYNTAX` 同内容契约）；`plan.db` 由消费方对 `plan.sql` 执行 sqlite 得到，编译器本身不内嵌执行。

```text
无库机器（编译期）：.vsql 工程 ──编译──> plan（DAG 任务表）     ← 虚拟：纯字符串进出，零连接
有库引擎（执行期）：plan ──拓扑序──> 逐节点执行  ← 虚拟落为真实

runtime 矩阵（同一 plan 契约）：**jvm-runtime**（Spark SQL，jar 内捆绑 mbt CLI）/
**pg-runtime** / **oracle-runtime** / **mysql-runtime**（JVM 执行核 + JDBC，一核三发行）；
**sqlite** 的 `@run` 变量求值仅在 native 构建提供；JS/WASM 为明确的能力缺口，不做静默降级。
```

## 快速开始（quickstart）

```sh
moon test --target js                   # JS 全量测试
moon test --target native               # native 全量测试
moon build --target js                  # 构建 JS CLI
node _build/js/debug/build/adapters/cli/cli.js doctor
node _build/js/debug/build/adapters/cli/cli.js emit-sql examples/daily_etl.vsql --dialect spark
```

`doctor` 不读写用户目录中的样例文件，精确检查 Spark/PG 输出、plan JSON 和 lint error 闸门。上述命令需要 MoonBit 工具链；**工具链版本要求（对齐官方验收门槛）：`moonc ≥ 1.0.0-rc3`（配套 `moon ≥ 0.1.20261207`）**；本仓库 GitHub Actions 在 `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9` 上实测 `check` 通过（run 52444969080；v0.1.6 发布提交 run 52457042669、v0.1.7 发布提交 run 52495259870 均 success），低于该门槛未验证。**解压即用的多平台黑盒包、p3 普通账号和 Linux 静态二进制仍在实验阶段，不是本文承诺的已验证能力。**

浏览器 playground（零构建依赖，纯静态页 + moon 产出的 js）：

```sh
cd playground && ./build.sh   # = moon build --target js + 拷贝 bundle
# 然后用浏览器打开 playground/index.html，或 python -m http.server
```

粘贴 `.vsql` 即可实时查看 Spark / PostgreSQL 双侧 emit、deps、mermaid 依赖图、plan.json 与 lint。

## 子命令一览

`emit-sql` / `emit-plan` / `emit-plan-db` / `deps` / `graph` / `lint` / `dialect` / `dialect-diff` / `preflight` / `run`（内嵌 sqlite 执行 `@run` 家族，见 USAGE §10）
（直接传 `.vsql` 路径时默认走 `emit-sql`，保持 W1 兼容）。完整参数与示例见 [USAGE.md](USAGE.md)。

```sh
node _build/js/debug/build/adapters/cli/cli.js emit-sql  examples/daily_etl.vsql -o out.sql
node _build/js/debug/build/adapters/cli/cli.js emit-plan examples/daily_etl.vsql
node _build/js/debug/build/adapters/cli/cli.js deps      examples/daily_etl.vsql
node _build/js/debug/build/adapters/cli/cli.js graph     examples/daily_etl.vsql
node _build/js/debug/build/adapters/cli/cli.js lint      examples/daily_etl.vsql
node _build/js/debug/build/adapters/cli/cli.js emit-sql examples/daily_etl.vsql --dialect postgres
```

`emit-sql` 与 `dialect` 都支持 `--dialect spark|postgres|mysql`（`pg` 为 postgres 别名）；未支持的名称会返回 `E_DIALECT_UNSUPPORTED` 并非 0 退出，不会静默按 Spark 处理。

## 注解 DSL

| 注解 | 语义 |
|---|---|
| `--@var name value` | 定义变量，SQL 中以 `${name}` 引用 |
| `--@loop name in start..end` / `--@endloop`，或块式 `--@loop name in start..end { … --}` | 单层循环；字面范围 ≤100 时 `--expand-loops` 可编译期静态展开 |
| `--@check spec` | 到达检查（透传渲染，结构化进 plan 与 lint） |
| `--@sql name` | 给语句段命名（文件内唯一；片段内联请用 `--@include`） |
| `--@include path` | 内联 SQL 片段（相对模板目录） |
| `--@save path` | 渲染结果落盘路径 |

## 方言支持矩阵

| 方言 | 状态 | 标识符转义 | 分区语法 | INSERT OVERWRITE | 占位符约定 |
|---|---|---|---|---|---|
| Spark SQL | 默认 | 反引号 | `PARTITION (k='v')` | 支持（透传） | `${name}` 渲染期替换 |
| PostgreSQL | W3 可插拔实现 | 双引号（内嵌翻倍） | 透传 | `INSERT OVERWRITE TABLE` → DELETE+INSERT（有限形态） | 位置参数 `$1…`（文档化差异） |
| MySQL | R222 扩展实现（非本期必验承诺） | 反引号（内嵌翻倍） | 透传 | 透传（无等价改写） | `?` / `%s` 位置占位约定（文档化差异） |

`transform_statement` 的方言差异锁定在**标识符转义 / 占位符约定 / 类型映射 / 语句级改写**四处（PG 侧 `INSERT OVERWRITE TABLE` → DELETE+INSERT 等价式），由 `dialect-diff` 子命令输出对照报告（golden 415 锁定）。新增方言只需实现 `Dialect` trait，不动 core。

## 架构一页图

```mermaid
graph TD
  T[.vsql 模板<br/>--@var/--@loop/--@check/--@sql/--@save] --> S[core.scan<br/>行级注解扫描 → Document]
  S --> R[core.render<br/>变量替换 · 循环展开 · 片段内联 · pass_through]
  R --> D1[SparkDialect]
  R --> D2[PostgresDialect]
  R --> D3[MysqlDialect]
  R --> A[analyze<br/>extract_deps · lint · preflight]
  D1 --> E1[emit: 目标方言 SQL]
  D2 --> E1
  D3 --> E1
  R --> P[emit.build_plan<br/>plan.json schema v1]
  A --> E2[deps 文本报告]
  A --> E3[emit_mermaid 依赖图]
  A --> E4[lint 诊断]
  E1 & P & E2 & E3 & E4 --> AD[adapters]
  AD --> C1[JS CLI · 10 子命令]
  AD --> C2[MCP server · vsql_* 四工具 stdio]
  AD --> C3[playground · 浏览器单页]
  AD --> C4[fist-mbt 包级 import · preflight 门]
```

## 目录结构

| 目录 | 职责 |
|---|---|
| `core/` | 注解词法 / AST / render / 错误定位（零第三方依赖，双后端） |
| `dialect/` | `Dialect` trait + `SparkDialect` + `PostgresDialect` + `MysqlDialect` + 差异报告 |
| `analyze/` | 依赖反演（deps）/ lint v0 / preflight / 透传报告 |
| `emit/` | emit-sql 管线 / plan.json / mermaid 输出 |
| `adapters/cli/` | JS/native CLI（10 子命令，含 doctor） |
| `adapters/mcp/` | MCP 协议层（纯函数，双后端可测）+ `mcp_stdio` stdio 入口 |
| `adapters/playground/` | 浏览器 JS API（JS-only 包，`supported_targets = "js"`） |
| `playground/` | 静态单页（粘贴 `.vsql` → Spark/PG 对照 + lint） |
| `examples/` | 脱敏模板 |
| `tests/golden/` | golden 输入与 emit/plan/deps/lint 期望输出（数量以测试实际结果为准） |
| `docs/` | 架构说明 / 演示脚本 |

依赖方向单向：`core` 不 import `cli` / `mcp`，方言实现只依赖 trait 与 core 类型；详见 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。

## 实战子项目（自治契约）

`examples/realworld/` 下的实战子项目遵循**自治契约**（详见 [docs/subproject_autonomy_plan_20261216.md](docs/subproject_autonomy_plan_20261216.md)）：copy 整个文件夹即可独立编译运行，父项目绝不依赖子项目。

| 子项目 | 形态 | 说明 |
|---|---|---|
| scenario1-pg-taskdb | 纯工作流 | PG 任务库预编排 DDL |
| scenario2-spark-batch | 纯工作流 | run_date 跑批时间渲染，Spark 真跑验证 |
| scenario3-abstract-layer | 纯工作流 | 两阶段渲染（上层 lenient/执行层 strict） |
| scenario4-task-trigger | Python 子项目 | 任务表触发器 + 动态编译执行（pyproject 自包含） |
| scenario5-file-runtime | MoonBit 子项目 | xlsx/csv 数据文件 → SQL 可查（消费 plan.json） |

编译器获取途径（子项目内二选一）：`VSQL_CLI_JS` 环境变量指向 cli.js，或解压 `vsql-cli-*-js.zip` 黑盒包到子项目目录。

**cli.js 运行时兼容承诺**：随包分发之 cli.js 承诺在 Node.js 18 LTS 及以上运行（本机实测 Node v25.2.1；Node 18 本轮未现场复验）；不依赖任何 npm 依赖，Node 25+ 出现 breaking change 时按主版本评估修复。

## 状态与验收边界（2026-12-29）

**本次基础验收承诺**：MoonBit 编译前端库、Spark/PostgreSQL 两个编译器方言（另附 R222 扩展的 MySQL 第三实现，范围见方言矩阵）、变量/循环等已覆盖的注解渲染、`emit-sql`/`emit-plan`/`deps`/`graph`/`lint`/`preflight`、金样与测试、可复现 README、CI、mooncakes 发布。具体范围以 `docs/competition/项目申报书.md` 和 `docs/acceptance/20261229.md` 的当次证据为准。

**已有实现但不作为本次验收保证**：

- MCP、playground、dot 输出和 task-executor：作为附加能力展示，未在本轮逐项复验。
- native SQLite `@run`：有 FFI 与回归；JS/WASM 不支持。
- `runtime/jvm/` 与 `runtime/jvm/acceptance/`：JDBC/Spark 的独立 runtime 和验收程序，不是统一 CLI 的多数据库执行能力；2026-12-31 在 WSL 对真实数据库复跑（PostgreSQL 14/18、Oracle、Spark CLI 通过；SQL Server 仅端口可达；MySQL 本机无服务未复跑），详见 `docs/acceptance/20261231-runtime-wsl.md`；剩余 W8 项（musl CLI 内嵌 jar、SparkExec Java SparkSession 路径）仍在 `runtime/jvm/README.md` 明示。
- Linux musl 静态二进制、CentOS 7/p3 普通账号、Node 环境、Java 8/Spark 2.4.3 兼容、通用黑盒 zip：实验或后续工作，未完成本轮验收。
- 不承诺完整 Spark SQL AST、任意 SQL 无损迁移、调度编排或生产落地。

**已知限制（明示，不纳入本期验收承诺）**：

- MCP 仅 stdio 传输，HTTP/SSE 未实现（`docs/ARCHITECTURE.md` §6）。
- `--@var` 字符串函数 `pad` / `pad_left` / `pad_right` 仅支持 `(s, w)` 两参形态，三参自定义填充形态会按 lenient 原样透传（`USAGE.md` §4）。
- `run` 子命令只内嵌执行 sqlite（默认方言）；`@run_pg` / `@run_mysql` / `@run_oracle` / `@run_spark` 按契约交对应 runtime 求值。
- 不传 `--date` 时日期表达式原样下沉，由执行层/调用方注入基准日（不内建系统 T-1 时钟；见 `USAGE.md` §1 与 `docs/py_mbt_evidence_matrix_20261224.md` 的 2026-12-29 裁决）。
- `--@include` 片段内联的血缘覆盖仍为部分（见 `docs/py_mbt_feature_matrix_20261223.md` §16）；跨文件节点可用 `--@after` 显式建边。
- 性能 50ms 是 release 目标准线而非阻断门禁；`tests/perf_test.mbt` 只记录基准，不参与验收断言（见 `docs/ARCHITECTURE.md` §4）。

CI 的必需检查固定为 Ubuntu + MoonBit latest（CN 镜像安装）的 `moon check --deny-warn`、JS/native 构建与测试、CLI doctor；格式检查为 advisory（权威门禁在提交钩子 `.githooks/pre-commit`）；musl workflow 为手动实验，不是验收门禁。实际通过情况以 GitHub Actions 的目标提交记录和 `docs/acceptance/20261229.md` 为准。

## 许可

[Apache-2.0](LICENSE)。
