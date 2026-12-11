# vsql-mbt

> **Annotated SQL → Plan.** AI 时代的数据工作流里，SQL 不是"一条裸 SQL"——它带变量、循环、到达检查、落盘路径，还要在 Spark / PostgreSQL 等方言之间迁移。vsql-mbt 把这些语义收敛成一层**注解 DSL**，用 [MoonBit](https://moonbitlang.com) 实现一个纯编译前端：注解 SQL 进，目标方言 SQL / 执行计划 JSON / 表级依赖 / 血缘图 / lint 诊断出。

- **不做执行器、不连数据库服务**：零连接、零私有数据进仓；执行与编排交给下游 runtime 矩阵（jvm-runtime / pg-runtime / oracle-runtime / mysql-runtime）。**唯一内置执行例外：sqlite**（嵌入式库，native FFI / js sql.js，编译+执行一体）。
- **core 零第三方依赖**：`js` / `native` / `wasm` / `wasm-gc` 均可编；对外交付 JS CLI、浏览器 playground 与 MCP server，对内作为 fist-mbt 的包级依赖。CLI 的 sqlite `@run` 评估只在 native 后端真做实，其余后端返回可诊断错误（见 `adapters/cli/sqlite_ffi.*.mbt`）。
- **透传原则**：未识别语句原样输出并打 `pass_through` 标记——宁可少解析，不可阻断真实工作流。
- **示例全部脱敏**；许可证 Apache-2.0；`v0.1.1` 已发布 [mooncakes](https://mooncakes.io/packages/vicTop-cw/vsql-mbt)；仓库 GitHub：`vicTop-cw/vsql-mbt`。

## 命名：vsql 的 v = virtual（虚拟）

SQL = **Structured Query Language**（结构化查询语言；前身是 IBM System R 的 SEQUEL，因商标问题改名）。不是 "Search Query Language"。

vsql = **virtual SQL**：写模板的机器上**没有数据库，也不连接任何数据库**——`.vsql` 注解 SQL 不是"去执行的语句"，而是**已经排好的任务计划**。编译器离线把工程排成 DAG（plan.json / plan.db），执行由下游运行时在真实引擎上发生：

> **plan.db 说明**：编译器产出 `plan.sql`（sqlite 视图脚本，`SYNTAX` 同内容契约）；`plan.db` 由消费方对 `plan.sql` 执行 sqlite 得到，编译器本身不内嵌执行。

```text
无库机器（编译期）：.vsql 工程 ──编译──> plan（DAG 任务表）     ← 虚拟：纯字符串进出，零连接
有库引擎（执行期）：plan ──拓扑序──> 逐节点执行  ← 虚拟落为真实

runtime 矩阵（同一 plan 契约）：**jvm-runtime**（Spark SQL，jar 内捆绑 mbt CLI）/
**pg-runtime** / **oracle-runtime** / **mysql-runtime**（JVM 执行核 + JDBC，一核三发行）；
**sqlite** 由本仓内置（native FFI libsqlite3 / js sql.js，native 与 js 双后端实现）。
```

## 快速开始（quickstart）

```sh
moon test --target js --target native   # 双后端全量测试（js 337 例 / native 347 例，含 golden 用例 124 条）
moon build --target js                  # 构建 JS CLI
node _build/js/debug/build/adapters/cli/cli.js emit-sql examples/daily_etl.vsql
```

浏览器 playground（零构建依赖，纯静态页 + moon 产出的 js）：

```sh
cd playground && ./build.sh   # = moon build --target js + 拷贝 bundle
# 然后用浏览器打开 playground/index.html，或 python -m http.server
```

粘贴 `.vsql` 即可实时查看 Spark / PostgreSQL 双侧 emit、deps、mermaid 依赖图、plan.json 与 lint。

## 子命令一览

`emit-sql` / `emit-plan` / `deps` / `graph` / `lint` / `dialect` / `dialect-diff` / `preflight` / `run`（内嵌 sqlite 执行 `@run` 家族，见 USAGE §10）
（直接传 `.vsql` 路径时默认走 `emit-sql`，保持 W1 兼容）。完整参数与示例见 [USAGE.md](USAGE.md)。

```sh
node _build/js/debug/build/adapters/cli/cli.js emit-sql  examples/daily_etl.vsql -o out.sql
node _build/js/debug/build/adapters/cli/cli.js emit-plan examples/daily_etl.vsql
node _build/js/debug/build/adapters/cli/cli.js deps      examples/daily_etl.vsql
node _build/js/debug/build/adapters/cli/cli.js graph     examples/daily_etl.vsql
node _build/js/debug/build/adapters/cli/cli.js lint      examples/daily_etl.vsql
node _build/js/debug/build/adapters/cli/cli.js dialect   examples/daily_etl.vsql --dialect postgres
```

## 注解 DSL

| 注解 | 语义 |
|---|---|
| `--@var name value` | 定义变量，SQL 中以 `${name}` 引用 |
| `--@loop name in start..end` / `--@endloop` | 单层循环展开 |
| `--@check spec` | 到达检查（透传渲染，结构化进 plan 与 lint） |
| `--@sql path` | 内联 SQL 片段（相对模板目录） |
| `--@save path` | 渲染结果落盘路径 |

## 方言支持矩阵

| 方言 | 状态 | 标识符转义 | 分区语法 | INSERT OVERWRITE | 占位符约定 |
|---|---|---|---|---|---|
| Spark SQL | 默认 | 反引号 | `PARTITION (k='v')` | 支持（透传） | `${name}` 渲染期替换 |
| PostgreSQL | W3 可插拔实现 | 双引号（内嵌翻倍） | 透传 | 无 → 透传并标注 | 位置参数 `$1…`（文档化差异） |

`transform_statement` 的方言差异锁定在**标识符转义 / 占位符约定 / 类型映射 / 语句级改写**四处（PG 侧 `INSERT OVERWRITE TABLE` → DELETE+INSERT 等价式），由 `dialect-diff` 子命令输出对照报告（golden 415 锁定）。新增方言只需实现 `Dialect` trait，不动 core。

## 架构一页图

```mermaid
graph TD
  T[.vsql 模板<br/>--@var/--@loop/--@check/--@sql/--@save] --> S[core.scan<br/>行级注解扫描 → Document]
  S --> R[core.render<br/>变量替换 · 循环展开 · 片段内联 · pass_through]
  R --> D1[SparkDialect]
  R --> D2[PostgresDialect]
  R --> A[analyze<br/>extract_deps · lint · preflight]
  D1 --> E1[emit: 目标方言 SQL]
  D2 --> E1
  R --> P[emit.build_plan<br/>plan.json schema v1]
  A --> E2[deps 文本报告]
  A --> E3[emit_mermaid 依赖图]
  A --> E4[lint 诊断]
  E1 & P & E2 & E3 & E4 --> AD[adapters]
  AD --> C1[JS CLI · 8 子命令]
  AD --> C2[MCP server · vsql_* 四工具 stdio]
  AD --> C3[playground · 浏览器单页]
  AD --> C4[fist-mbt 包级 import · preflight 门]
```

## 目录结构

| 目录 | 职责 |
|---|---|
| `core/` | 注解词法 / AST / render / 错误定位（零第三方依赖，双后端） |
| `dialect/` | `Dialect` trait + `SparkDialect` + `PostgresDialect` + 差异报告 |
| `analyze/` | 依赖反演（deps）/ lint v0 / preflight / 透传报告 |
| `emit/` | emit-sql 管线 / plan.json / mermaid 输出 |
| `adapters/cli/` | JS/native CLI（8 子命令） |
| `adapters/mcp/` | MCP 协议层（纯函数，双后端可测）+ `mcp_stdio` stdio 入口 |
| `adapters/playground/` | 浏览器 JS API（JS-only 包，`supported_targets = "js"`） |
| `playground/` | 静态单页（粘贴 `.vsql` → Spark/PG 对照 + lint） |
| `examples/` | 脱敏模板 |
| `tests/golden/` | golden 套件：134 个 `.vsql` 输入 + 同名期望输出（emit / plan / deps / lint 四类），124 条 golden 用例 |
| `docs/` | 架构说明 / 演示脚本 |

依赖方向单向：`core` 不 import `cli` / `mcp`，方言实现只依赖 trait 与 core 类型；详见 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。

## 状态（2026-12-11）

- [x] W1–W4：注解扫描器 + Spark emit-sql + CLI；plan IR + 依赖反演 + lint v0 + mermaid；PostgresDialect + 方言差异 + MCP server + fist-mbt preflight spike；README / USAGE / 架构说明 / 演示脚本 + 浏览器 playground
- [x] W7–W8：`run` 子命令内嵌 sqlite 真执行（native FFI + vendored amalgamation 3.45.1）、jvm-runtime 消费方（`runtime/jvm/`）、JDBC 执行目标验收程序（pg / mysql / oracle / sqlserver 各 3 用例 + Spark CLI 3 用例，验收程序见 `runtime/jvm/acceptance/`）
- [x] 方言能力：dot 输出（依赖图第二格式，`emit/dot.mbt`）、语句级方言改写（INSERT OVERWRITE → PG 等价式，`dialect/postgres.mbt`）。**编译器方言实现 2 个**（Spark / PostgreSQL）；MySQL / Oracle / SQL Server 是 runtime 侧 JDBC 执行目标，不是编译器方言
- [x] 实战场景 4 个（`examples/realworld/`）：PG 任务库预编排、Spark 跑批（WSL Spark 3.5.1 真跑，产出行数与金额核对）、抽象分层（lenient 透传未绑定占位符）、任务表触发器动态编译执行（base64+gzip → 临时 MoonBit 工程 → `moon build --target js` → node 执行 → 结果回写）
- [x] 子项目孵化 R1–R13：资源治理与批量时间预算、并发安全与进程组隔离、依赖元数据 codec v2、目标路由（js/native）、结构化结果回写、任务类型分发等，每轮配回归用例
- [x] CI：`.github/workflows/stable_check.yml`（`moon check --deny-warn` + `moon build` + `moon test --target all` 与 `--release`，ubuntu / macos / windows 矩阵）；`.github/workflows/musl-static.yml`（Linux musl 静态链接冒烟，当前非阻断）
- [ ] 后续：MCP HTTP/SSE 传输层、musl CLI jar 内嵌打包、第三个编译器方言

> **口径约定**：本文不写死"golden 条数"这类会随提交漂移的数字。金样规模以 `tests/golden/` 下的实文件为准（当前 134 个 `.vsql` 输入、124 条 golden 用例），测试总数以 `moon test --target <target>` 的实时输出为准。

## 许可

[Apache-2.0](LICENSE)。
