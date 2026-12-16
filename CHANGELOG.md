# Changelog

本项目遵循语义化版本。mooncakes.io 的发布版本与仓库 tag 一一对应：`vX.Y.Z` tag 指向该版本实际发布时的提交。

## [0.1.3] - 2026-12-16

### CLI 加固（R160/R161/R187）

- `preflight` 与 `dialect-diff` 补齐 `--dialect` 校验：未知方言显式返回 `E_DIALECT_UNSUPPORTED` 并非 0 退出（与 `emit-sql` 对齐，不再静默忽略）。
- `doctor` 新增 `@sql`/`@save` 注解扫描样例检查（`annotations scan`）。
- 文档：README 增补子项目自治契约与 cli.js Node 兼容承诺。

### 子项目

- `examples/realworld/scenario5-file-runtime`：xlsx/csv 数据文件 → 装载 SQL + plan.json 消费执行（独立 moon.mod，拷走即编译，不随本包发布）。

## [0.1.2] - 2026-12-15

### 验收修正 R147

- 修复 `emit-sql --dialect postgres` 仍固定走 Spark 的问题；`emit-sql` 与 `dialect` 共用严格选择逻辑，未知方言返回 `E_DIALECT_UNSUPPORTED` 并非 0 退出。
- `--dialect` 支持模板路径前后的任意位置；`postgres` 与 `pg` 均可用。
- `doctor` 改为纯内存精确自检：Spark 原样输出、PG DELETE+INSERT、plan JSON version=1、lint `E_LOOP_UNCLOSED`；不再覆盖或删除当前目录的固定样例文件。
- CI 必需检查固定为 Ubuntu + MoonBit 0.1.20261126 的 check、格式、JS 构建、JS/native 测试和 CLI doctor；musl-static 改为手动实验任务。
- 文档统一为两个编译器方言的离线编译/静态检查范围；p3、Linux 静态包、多数据库执行和完整 JVM runtime 不进入本期验收承诺。

## [Unreleased]

`v0.1.1` 发布之后、R147 之前的仓库变更，尚未全部发布到 mooncakes.io。

### 巡检修复（2026-12-16）

- `--@loop ... {` 块式头部的 `{` 不再混入范围文本：`end` 保持 `2`、`mode` 正确判为 `static`，`--expand-loops` 恢复编译期静态展开（此前静默失效）；`core_test.mbt` 增回归锁。
- CLI usage 门（R198）：首参既非已知子命令、也非 `.vsql` 路径或 `-` 选项时退出 2。此前拼错的子命令（如 `lnt`）会被静默当成 `emit-sql` 并 rc=0 输出 SQL，CI 假绿；`cli_wbtest.mbt` 锁住白名单。
- `adapters/cli/sqlite_ffi.wasm-gc.mbt` 已实际落仓：wasm-gc 目标此前缺 sqlite FFI 桩，`moon test --target all` 编译失败（`run_eval` unbound）；四后端现已全绿。
- 文档即事实：README `--@sql` 行改为段命名并补 `--@include`，子命令数 8→10；USAGE 退出码细化为 1/2/3、Node 说明统一为随包 cli.js 18 LTS+；`core/scan.mbt` 头注释同步；清理重复测试夹具子目录与 Spark/metastore 等过期临时残留。

### 子项目孵化 R1–R13（面向 fist-mbt 的集成方向）

- R1–R5：PG 连接缺陷修正；原子领取与并发安全（唯一领取、卡死恢复、体积上限）；codec v2（版本化 blob + CRC/SHA256 + 元数据 v1 兼容）；目标路由（js / native 分派，取代硬编码 js）；批量上限与资源守卫
- R6–R8：task_type 元数据与执行器分发骨架；依赖元数据 codec v2 与临时工程 `moon.mod` import 回归；结构化结果回写（error_code / exit_code / duration_ms / retry_count）
- R9–R11：vsql 任务落地（经 CLI `emit-sql` 编译并带方言元数据）；资源治理与批量总时间预算、磁盘配额守卫；并发安全（进程组隔离、孤儿进程回收、工作目录强制清理、陈旧清扫）
- R12–R13：子项目孵化评估与场景4 执行器（903 LOC / 25 断言，fist-mbt 依赖就绪）；python 包化（`pyproject.toml` + `vsql_task_executor` 包）

### 工程与文档收口

- **CI**：补 `adapters/cli/sqlite_ffi.wasm-gc.mbt`——此前 wasm-gc 缺 sqlite FFI 桩，`moon test --target all` 直接编译失败（`run_eval` 未绑定）；格式门禁从 CI 移到提交钩子 `.githooks/pre-commit`（CI 侧工具链只能走 latest/nightly 通道，精确版本归档不可得，格式化器版本会漂移）；CI 增加显式 `moon build` 步骤；musl 静态链接 job 暂改为非阻断（glibc 专有符号别名已补，未在真实 musl 环境验证）；Windows runner 的 `core.autocrlf=true` 把 LF 金样检出成 CRLF、致 68 条金样逐字节比对全红——加 `.gitattributes` 锁定 LF 行尾，并把金样读取侧统一 LF 归一（不依赖检出行为，评审/用户本地 git 配置不可控）
- **验收脚本** `runtime/jvm/acceptance/run_all.ps1`：补 `-SqlServerPassword`（此前 sqlserver 分支读取未声明变量，永远跑不起来）与 `-SparkCli`；补 spark 分支（此前落入 unknown dialect）；Oracle 驱动改从 Maven Central 获取（此前硬编码本机 `E:\Oracle\sqlcl\lib\ojdbc11.jar`）；仅在真的要跑 oracle 时才要求 Oracle 密码
- **文档**：README / 验收指南 / AGENTS 的方言口径统一为"编译器方言 2 个 + 执行目标 4 类 JDBC + Spark CLI"；写死的金样数字（112）改为实测可复算口径（134 个 `.vsql` 输入、124 条 golden 用例）；README 状态段更新到 2026-12-11
- **申报材料入库** `docs/competition/`：项目申报书（对外提交件）、项目立项卡、初审缺口诊断报告

## [0.1.1] - 2026-12-10

- mooncakes.io 发布 v0.1.1（tag `v0.1.1`）
- W7–W8：`run` 子命令内嵌 sqlite 真执行（native FFI + vendored amalgamation 3.45.1）；jvm-runtime 消费方（`runtime/jvm/`）；JDBC 执行目标验收程序（pg / mysql / oracle / sqlserver 各 3 用例 + Spark CLI 3 用例）；musl 静态构建 CI
- 方言能力：dot 依赖图输出（依赖图第二格式）；语句级方言改写（`INSERT OVERWRITE TABLE` → PG 的 DELETE+INSERT 等价式）
- 四个实战场景入库：PG 任务库预编排、Spark 跑批（WSL Spark 3.5.1 真跑，产出行数与金额核对）、抽象分层（lenient 透传未绑定占位符）、任务表触发器动态编译执行（base64+gzip → 临时 MoonBit 工程 → `moon build --target js` → node 执行 → 结果回写）
- 实战暴露的 9 个缺陷全部固化为回归用例（提交 `2e615d3` / `ad7cebe` / `2348d3e`），改动不带回归不进主干

## [0.1.0] - 2026-11-28

- mooncakes.io 首次发布 v0.1.0（发布点未精确记录，未打 tag）
- W1：注解扫描器 + Spark emit-sql + CLI
- W2：plan IR + 依赖反演 + lint v0 + mermaid 血缘图
- W3：PostgresDialect + 方言差异报告 + MCP server + fist-mbt preflight spike
- W4：README / USAGE / 架构说明 / 演示脚本 + 浏览器 playground
