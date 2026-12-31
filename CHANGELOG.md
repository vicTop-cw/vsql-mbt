# Changelog

本项目遵循语义化版本。mooncakes.io 的发布版本与仓库 tag 一一对应：`vX.Y.Z` tag 指向该版本实际发布时的提交。

## [Unreleased]

### 巡检修复（2026-12-31，R293 / runtime 真库复核）

- **runtime/jvm 验收源编译失败（阻断）**：`runtime/jvm/acceptance/JsonMiniTest.java` 6 处 `check(...)` 缺右括号，且 `JsonMini` 为包私有导致 10 处编译错误 → `run_all.ps1` 全量 javac 必然失败；修括号、`JsonMini` 改 `public`、修正嵌套用例 JSON 形状。修复后 `JsonMiniTest` 15/15、`PlanJsonTest` 26/26 全绿。
- **SparkExec 丢弃字符串取值 + stderr 管道死锁风险**：`parseSparkOutput` 只接受数字/负号开头行，实测 `spark-sql -f` stdout 为裸值行（`42`/`asia`/`NULL`/`hello world`），字符串值被当噪音丢弃；现改“非空且非 NULL 行即数据行”，`SparkAcceptance` 补字符串列断言；`evalViaCli` 把 stderr 重定向到临时文件避免管道写满死锁。
- **Pg/MySQL 验收非幂等；SqlServer 忽略密码参数且脚本阻断 Windows 认证**：`PgAcceptance`/`MysqlAcceptance` 改为 `DROP TABLE IF EXISTS` + `CREATE TABLE` 并支持 `VSQL_PG_URL`/`VSQL_MYSQL_URL`；`SqlServerAcceptance` 传密码走 sa SQL 认证、不传走 integratedSecurity（支持 `VSQL_SQLSERVER_URL`），`run_all.ps1` 两分支均可走；`OracleAcceptance` 支持 `VSQL_ORACLE_URL`。
- **VsqlRuntime 提示过期**：`PENDING` 改为剩余 W8 项（musl CLI 内嵌 jar、SparkExec Java SparkSession 路径、MySQL 复跑）并更新类注释。
- 验证（WSL Ubuntu 22.04 + 主机数据库）：javac 17 编译通过；JsonMiniTest 15/15、PlanJsonTest 26/26；PostgreSQL 14.25（WSL 一次性集群 @5433，×2 幂等）与 18.1（主机 @5432）`PG_ACCEPTANCE_OK`；Oracle（主机 @1521 FREEPDB1）`ORACLE_ACCEPTANCE_OK`；Spark 3.5.1 CLI（×2 含字符串断言）`SPARK_ACCEPTANCE_OK`；端到端 `VsqlRuntime --cli(真实 cli.js 包装) --file --exec-url` → `exec[1]> 42` exit 0；SQL Server 端口可达但 sa 登录失败未验证，MySQL 本机无服务未复跑。记录：`docs/acceptance/20261231-runtime-wsl.md`。

## [0.1.8] - 2026-12-29

### 巡检修复（2026-12-29，R292 / 组合链第 3 轮）

- **分发打包缺 Apache-2.0 LICENSE 且 JS zip 无 manifest/SHA256**：`scripts/pack.py` 的 JS/Linux zip 都只打入 cli.js/README/DEMO，未包含 LICENSE（与仓库 Apache-2.0 合规口径不符）；JS zip 还没有 Linux zip 已有的 manifest.json 与逐文件 SHA256。现两个 zip 均纳入 LICENSE；JS zip 新增 manifest.json（version/target/commit/sha256，覆盖 cli.js/package.json/README-DEPLOY.md/examples/demo.vsql/LICENSE）；README_JS 补许可证节。
- **版本发布 v0.1.8**：R290（run_dag_check 显式 --target js + 验收清单 v0.1.7）、R291（USAGE daily_etl lint 输出补齐）与本轮 R292 随 0.1.8 打标（tag `v0.1.8` = `c82589e`）；`moon.mod`/`CLI_VERSION`/CHANGELOG/tag/pack fallback 一致；mooncakes 0.1.8 于 2026-12-31 在 tag `v0.1.8` 工作树发布（Server status 200 OK；`moon search vsql-mbt` 返回 @0.1.8；全新消费项目 `moon add ...@0.1.8` 验证通过；发布前以 `moonc v1.0.0-rc3+59b6157b9` 复跑门禁全绿）。
- 验证：`moon fmt --check`、`moon check --deny-warn`、`moon test --target all` = wasm/wasm-gc/js 599 + native 612 全绿、`moon test --target js --release` 599/599、build js+native、JS/native doctor（0.1.8）全绿；CI run 52509874373 success、本地 workspace 消费项目和已知边界见 `docs/acceptance/20261229.md` §6。

### 巡检修复（2026-12-29，R291 / 组合链第 2 轮）

- **USAGE `lint examples/daily_etl.vsql` 示例输出过期**：文档只列 1 条 `W_UNCOVERED_DEP`，实际还输出两条 `W_VAR_LINE_DEPRECATED`（模板仍用弃用的行式 `--@var`）。现按 CLI 实跑补齐 3 行输出，并说明两路 warning 来源。
- 验证：文档改动，`moon fmt --check`/`moon check --deny-warn`/`moon test --target js` 仍全绿；报告 `reports/2026-12-29-combo-round5-report.md`。

### 巡检修复（2026-12-29，R290 / 组合链第 1 轮）

- **`scripts/run_dag_check.sh` 测试目标与注释不一致（高，假绿风险）**：脚本注释写“js 后端为权威门禁”，但实际 `moon test` 不带 `--target`；而 `moon.mod` 的 `preferred_target = "wasm"`，所以默认只跑 wasm，js 权威门禁未执行。现改为 `moon test --target js` 并在注释说明。
- **验收计划清单停留在 v0.1.6 证据**：`docs/competition/vsql_contest_conservative_acceptance_plan.md` §五仍引用 run 52457042669 / mooncakes 0.1.6 / tag 8d41b7d / CHANGELOG 0.1.6；现更新为 v0.1.7（run 52495259870 + docs run 52495682579、tag `v0.1.7` = `d88f31b`、消费项目 0.1.7、CHANGELOG 0.1.7，黑盒 zip 保留未做并注明本机无 python）。
- 验证：`moon fmt --check`/`moon check --deny-warn`/`moon test --target all` 全绿；`moon test --target js` 599/599；`moon build --target js` 通过；报告 `reports/2026-12-29-combo-round4-report.md`。

## [0.1.7] - 2026-12-29

### 巡检修复（2026-12-29，R289 / 组合链第 3 轮）

- **USAGE lint/preflight 示例路径与输出过期**：`USAGE.md` §5/§8 仍引用不存在的 `/tmp/lint_demo.vsql`，且输出缺少当前会报的 `W_UNCOVERED_DEP` / `W_VAR_LINE_DEPRECATED`（preflight 还缺 `sink: 0 / transform: 0 / dialect:` 尾行）。现改用已入库的 `examples/demo_bad.vsql` 并补齐实测输出。
- **版本发布 v0.1.7**：R287（脚本/钩子可执行位 + pack README 对齐）与 R288（whitebox 测试迁移消告警 + Unicode 分区值回归锁）随 0.1.7 发布；`moon.mod`/`CLI_VERSION`/CHANGELOG/tag/mooncakes 一致，pack fallback 同步 0.1.7。
- 验证：`moon fmt --check`、`moon check --deny-warn`、`moon test --target all` = wasm/wasm-gc/js 599/599 + native 612/612 全绿、`moon test --target js --release` 599/599、build js+native、JS/native doctor（0.1.7）全绿；发布与消费项目验证见 `docs/acceptance/20261229.md` §6。

### 巡检修复（2026-12-29，R288 / 组合链第 2 轮）

- **main 包 blackbox 测试布局告警（可维护性）**：`adapters/cli/sqlite_ffi_test.native.mbt` 以 blackbox 形态放在可执行 main 包内，`moon test` 持续告警“Main packages will stop generating blackbox tests in a future release”。现 `git mv` 为 `adapters/cli/sqlite_ffi_wbtest.native.mbt`（whitebox），13 处 `@cli.sqlite_eval`/`@cli.run_eval` 改为包内直呼 `sqlite_eval`/`run_eval`；native sqlite 测试仍全部运行，告警消失。
- **分区值 unescape 补 Unicode 回归锁**：R286 将 `analyze/deps.mbt::strip_quotes` 改为 Char 迭代，但原 R266 测试只覆盖 ASCII `a''b`；新增 `partition value unescape preserves unicode (R288)`（`label='中''文-é🙂'` → `中'文-é🙂`）。
- 验证：`moon fmt --check`、`moon check --deny-warn`、`moon test --target all` = wasm/wasm-gc/js 599/599 + native 612/612 全绿、build js+native、JS/native doctor 全绿；原 blackbox 布局告警不再出现。

### 巡检修复（2026-12-29，R287 / 组合链第 1 轮）

- **脚本/提交钩子缺可执行位**：`.githooks/pre-commit`、`playground/build.sh`、`scripts/run_dag_check.sh`、`scripts/build-musl-static.sh` 均为 `100644`，README 让用户 `cd playground && ./build.sh` 在 Linux/macOS 会 `Permission denied`，提交钩子在 Unix 也无法被 git 调用。四文件改为 `100755`。
- **打包内 README 方言/子命令过期**：`scripts/pack.py` 的 README_JS/README_LINUX 仍写“只提供 Spark/PostgreSQL”，未覆盖已实现的 MySQL 扩展实现，且子命令列表缺 `emit-plan-db`；fallback 版本仍 0.1.1。现对齐 v0.1.6（补 `--dialect mysql` 示例、`emit-plan-db`、fallback 0.1.6）。
- **提交钩子未零告警门**：`.githooks/pre-commit` 只跑 `moon check`，与 AGENTS/CI 的 `moon check --deny-warn` 不一致；现改为 `--deny-warn`。
- 验证：`moon fmt --check` / `moon check --deny-warn` / `moon test --target all`（598/598/598/611）/ `moon build --target js|native` / JS+native doctor 全绿；本轮只改脚本、钩子与文档。

## [0.1.6] - 2026-12-29

### 验收前收尾（2026-12-29，R286 / 官方验收门槛对齐）

- **playground 跟踪产物过期**：`playground/playground.js` 停留在 R276（211 KB），与当前源码构建产物（675 KB）不一致，直开 `index.html` 会运行旧逻辑（缺 R277–R284 的 PG fail-closed/段方言作用域等修复）。现按当前源码重新构建并提交 bundle，`playground/build.sh` 产物与之一致。
- **演示模板补齐**：新增 `examples/demo_cte.vsql`、`examples/demo_bad.vsql`；`docs/demo-script.md` 的命令路径、checklist 与真实输出按实跑对齐（含 W_UNCOVERED_DEP / W_VAR_LINE_DEPRECATED / preflight 尾部行）。
- **历史文档防误导**：`docs/acceptance/20261214.md`、`docs/competition/review-gap-report-20261211.md`、`docs/competition/初审缺口诊断报告-20261211.md` 顶部加历史快照 banner；`docs/competition/vsql_contest_conservative_acceptance_plan.md` §五 清单按 2026-12-29 实测回写（未完成项保留并注明原因）。
- **工具链与运行时口径**：README 对齐官方验收门槛 `moonc ≥ 1.0.0-rc3`（CI 实测 `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9`，见 run 52444969080）；AGENTS/README/USAGE/demo-script 的 Node 口径统一（对外承诺 Node.js 18 LTS+，本机实测 v25.2.1，Node 18 未现场复验）；README 增补「已知限制」节（MCP stdio-only / pad 三参未实现 / run 只内嵌 sqlite / 无 --date 不取 T-1 / include 血缘 partial / 50ms 非门禁）。
- **性能输出去噪**：`tests/perf_test.mbt` 只记录基线，不再在普通测试输出打印 `[ALARM]`（改为描述性 `within/above-50ms-target(non-gating)`）；2026-12-29 release js 实测 pipeline mean≈57.6ms / no-json≈46.9ms，`docs/ARCHITECTURE.md` 明确 50ms 是 release 目标准线、未宣称达标。
- **runtime/jvm 边界明示**：`runtime/jvm/README.md` 顶部标注实验骨架、不在本期验收承诺；未勾项（JDBC 真跑验收、musl mbt CLI 内嵌 jar 打包、SparkExec TODO(W8)）留后续；AGENTS §9 加验收范围注记。
- **Clip 对齐遗留裁决**：`docs/py_mbt_evidence_matrix_20261224.md` / `feature_matrix_20261223.md` 记录 2026-12-29 裁决——并行/串行 loop 双上限不补（编译期 >100 降 dynamic + >5000 E_LOOP_LIMIT 已覆盖，串行 100 是运行期保护归 runtime）；`_default_run_date` T-1 缺省日归 runtime-only（无 `--date` 原样下沉，USAGE §1 已文档化）；`--@include` 跨文件血缘 partial 明示为已知限制。
- **警告与静态扫描候选**：`adapters/cli/sqlite_ffi_test.native.mbt` 8 处未限定 `sqlite_eval` 改为 `@cli.sqlite_eval` 消除 warning 0025；`core/render.mbt` / `core/scan.mbt` / `analyze/deps.mbt` / `analyze/lint.mbt` / `emit/mermaid.mbt` 5 处 `to_char().unwrap()` 改 `unwrap_or` 或字符迭代（fist-mbt issue_scan 自研包 0 high）。
- 发布：版本 0.1.6（`moon.mod` / `CLI_VERSION` / CHANGELOG 首段一致，tag `v0.1.6`，mooncakes 发布）；全量门 fmt/check/test --target all/build js+native/doctor 见 `docs/acceptance/20261229.md`。

### 验收前收尾（2026-12-29，R285）

- **合并冲突残留（高）**：`00e7945` 并入 decl 分支后 `.gitignore` 保留了两处 `<<<<<<< HEAD ... ======= ... >>>>>>>` 冲突标记；`.github/workflows/stable_check.yml` 出现两次 toolchain 安装、阻断与 advisory 两份 `moon fmt --check`、两次 build，`musl-static.yml` 重复 `name:`/`runs-on:` 键。现恢复为单一可读配置：阻断门禁 = `moon check --deny-warn` + `moon build --target js/native` + `moon test --target js/native` + JS CLI doctor；格式检查仅 advisory（权威在 `.githooks/pre-commit`）；musl 保持手动实验；`.gitignore` 合并两侧忽略规则。
- **验收材料与实现漂移（中）**：仓库已实现 MySQL 第三编译器方言（R222，doctor 输出 `dialects: spark, postgres, mysql`），但 README/USAGE/申报材料仍写“两个方言”，USAGE 的 `--dialect` 准入也漏 mysql；README/USAGE/ARCHITECTURE/申报书还写死过时测试数（337/347）、金样数（112/134）、旧版本（0.1.1/0.1.2）、`js sql.js`、`--release` CI 矩阵等。现统一按 2026-12-29 实测对齐（`moon test --target all` = wasm 598/598、wasm-gc 598/598、js 598/598、native 611/611；JS/native doctor all checks passed）；MySQL 标为 R222 扩展实现、不纳入本期必验承诺；根目录 `项目申报书.md` / `项目立项卡.md` 改为指向 `docs/competition/` 权威件的指针，消除重复正文漂移。
- 端到端复核：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` 全绿、`moon build --target js|native` rc=0、JS/native `doctor` all checks passed、`emit-sql --dialect oracle` 非 0 退出 `E_DIALECT_UNSUPPORTED`、`emit-sql --dialect mysql` rc=0。全量记录见 `docs/acceptance/20261229.md`。

### 巡检修复（2026-12-29，R284 / T0r785）

- **PG 改写关键字之间只认单个空格：合法排版整条漏改（高）**：`dialect/postgres.mbt::rewrite_insert_overwrite_checked` 用固定前缀 `"insert overwrite table "` 做 `has_prefix`，扫描表名虽早已按任意空白收口（R269），关键字自身之间却仍只认一个 ASCII 空格。实测（`emit-sql --dialect postgres`，rc=0）：`INSERT\nOVERWRITE TABLE dwd.t\nSELECT 1;` 与 `INSERT  OVERWRITE TABLE dwd.t\nSELECT 1;` 原样输出 Spark 语法、无诊断。现新增 `insert_overwrite_head_end`（词边界 + 任意空白游标匹配 `INSERT OVERWRITE TABLE`，与 CTE 路径同一判据），并保留 `EXPLAIN …` 不匹配。`starts_with_ci_word` 参数放宽为 `StringView` 以便切片后复用。（锁：`dialect/dialect_test.mbt`「rewrite_insert_overwrite: whitespace-flexible keyword head (R284)」——换行 / 双空格+TAB / CTE 换行头 / EXPLAIN 反证）
- **有 `Result` 错误通道的方言入口仍走非 checked 形态（高，fail-open）**：R277 把 CLI / MCP / playground 切到 `transform_document_checked`，但 `dialect/render.mbt::render_dialect` 与 `emit/emit.mbt::emit_sql` 仍调用旧的吞错版 `transform_document`。实测：`--@dialect pg` 段内 `INSERT OVERWRITE TABLE dwd.t PARTITION (dt) SELECT 1;` 原样透传 Spark 语法、不报 `E_DIALECT_PARTITION`。现两处改走 checked：`render_dialect` 返回 `VsqlError("E_DIALECT_PARTITION", seg_line, message)`，`emit_sql` 返回同码错误。（锁：`dialect/dialect_test.mbt`「render_dialect: dynamic partition fails closed (R284)」+ `emit/emit_test.mbt`「emit_sql dynamic partition fails closed (R284)」）
- **dialect-diff 仍走吞错版改写，动态分区原样进「Emit under postgres」（中）**：`dialect/diff.mbt::render_under` 调 `transform_document`，`.vsql` 含动态分区时 `dialect-diff` 在 postgres 栏原样打印 Spark 语法、rc=0。现改走 `transform_document_checked`，失败按既有错误约定输出 `dialect error: [E_DIALECT_PARTITION] …`。（锁：`dialect/dialect_test.mbt`「render_diff_report: dynamic partition fails closed (R284)」）
- 端到端复核：`emit-sql --dialect postgres` 对换行 / 双空格夹具均输出 `DELETE FROM dwd.t;\nINSERT INTO dwd.t SELECT 1;`；`cli doctor` all checks passed；全量门 `moon fmt` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 598/598/598/611 全绿（基线 594，js +4）、`moon build --target js|native` rc=0、`moon info` 无 `.mbti` diff。

### 巡检修复（2026-12-25，R282 / T0r39）

- **无 SQL 的块被当成语句：`plan.statements[]` 幽灵节点（高）**：`analyze/sqltext.mbt::is_directive_only` 的收尾是 `!seen`——它**只对空文本**返回真，而两个调用点都已先排除空文本，于是这道「纯注解块不是语句」的守卫**从未生效**。实测（`emit-plan`，rc=0）：`--@check rowcount >= 1` + `--@depgate need=ods.dim` 与后面的 `SELECT` 之间隔一个空行时，plan 多出一条 `"text": "--@check rowcount >= 1\n--@depgate need=ods.dim"`、`deps: []` 的语句节点（plan.db / `deps` 同样多一条，按语句派发的执行器会拿到一个只含注释的 no-op 节点）；悬空的 `--}` / `--@endloop` 独立成段时同样中招。纯注释块（`-- 说明` + 空行 + SQL）也是同一个幽灵形状——旧判据只认 `--@` 行。现改为 `is_sql_free`：非空行要么是注解行（仍走 `is_directive_line`，`--@block b { SET x=1; --}` 这类带 SQL 的注解行照旧算 SQL，BUG-8 口径不变），要么经 `@core.scan_sql_line` 剥掉注释后无剩余代码，才算「无 SQL 块」。（锁：`analyze/analyze_test.mbt`「R282: directive-only block is not a statement」/「R282: comment-only block is not a statement」/「R282: lone terminator dropped, inline SQL kept」+ `emit/plan_test.mbt`「R282: no ghost statement for a directive-only block」；变异把守卫改回「永不放行」→ 四锁全红，实测 `2 != 1`）
- **`--@dialect` 的作用域一路带到文档结尾（高，声明面与执行面分叉）**：`dialect/render.mbt::render_dialect` 命中 `Dialect` 段后把 `has_renderer` / `renderer_name` 一直带到末尾，于是**第 2 段起全部**按同一方言渲染。实测：`--@dialect pg` 后跟两条 `INSERT OVERWRITE TABLE`，两条都被改写成 `DELETE + INSERT`，而 `plan.json` 的 `segments[].dialect` 只给第一段记了 `pg`——SYNTAX §4 前言 / USAGE §9 明写「段修饰符只作用于紧随其后的那一段 SQL（吸附后清空）」，实现却是「吸附后粘住」。现按「一个逻辑段」计作用域：段修饰符随该段渲染完即清空，`--@block` / `--@loop` 整块是一个节点（体内多行同属一段），区块深度归零才清空。（锁：`dialect/dialect_test.mbt`「R282: modifier scope ends with the segment it binds」/「R282: modifier covers a whole loop then ends」；变异关掉清空 → 两锁红）
- 两处变异对照均在仓内 `temp/mut`（`.bak` → 改 → 看红 → 整文件还原 → SHA256 核对一致 → 删）：守卫改回 `&& true`（等价旧 `!seen`）、`region_depth == 0` 的清空块改成 `if false`。端到端复核：`--@check` / `--@depgate` 组与纯注释块不再是语句（`emit-plan` 语句数 5 → 3，`lint` 读数不变）、`examples/daily_etl.vsql` 六行读写与 USAGE §3 逐字一致、`cli doctor` all checks passed。全量门：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 593/593/593/606 全绿（基线 587/587/587/600，+6 全目标）、`moon build --target js|native` rc=0。

### 巡检修复（2026-12-25，R281 / T0r38）

- **`INSERT` 修饰符被当成表名：幽灵写边 + 真写表消失（高）**：`insert_target` 只跳过 `OVERWRITE` / `INTO` / `TABLE`，`INSERT` 与表名之间的方言修饰符于是被读成表名。实测（`deps`，rc=0）：`INSERT IGNORE INTO dwd.i1 SELECT …`（MySQL）→ `write IGNORE`（`dwd.i1` 无写边）；`INSERT OR REPLACE INTO dwd.r2 SELECT …`（SQLite，本仓**内嵌默认方言**）→ `write OR`。后果：`graph` 多出不存在的节点、`lineage` 指向它、`lint` 对它报假 `W_UNCOVERED_DEP`，真写表在下游血缘里彻底不可见，且 rc=0 无诊断。现按白名单跳过修饰符（`OR` / `IGNORE` / `REPLACE` / `ABORT` / `FAIL` / `ROLLBACK` / `LOW_PRIORITY` / `HIGH_PRIORITY` / `DELAYED`），且**只在它后面还跟着子句关键字或另一个修饰符时才跳过**——`INSERT INTO ignore` 里那张真叫 `ignore` 的表因此不会被吃掉。（锁：`analyze/deps_test.mbt`「R281: insert modifiers are not write targets」四形性 + 「R281: a table named ignore survives the modifier skip」；变异退回跳过逻辑 → 两条锁红，实测 `"IGNORE" != "dwd.i1"`）
- **MySQL `REPLACE INTO t` 完全没有写边（高）**：`REPLACE [INTO] <t>` 是 MySQL 的 upsert（插入并覆盖，`dialect/mysql.mbt` 已实现该方言），旧实现只收它的 `SELECT` 读源、整条写边消失——同一份文件里的 `INSERT … SELECT` 却有写边。现新增 `replace_target`，语句头是 `REPLACE` 时按 `Insert` 类记写边（数据流向相同，plan schema 的写 kind 保持闭集）。（锁：`analyze/deps_test.mbt`「R281: REPLACE INTO writes its target」——`REPLACE INTO` 与省略 `INTO` 的 `REPLACE` 两形性；变异把语句头关键字写错 → 锁红 `0 != 1`）
- **mermaid/DOT 节点 id 冲突消解不闭合（中）**：`resolve_node_ids` 的冲突检测只比**base id**，当某张表的 base id 恰好等于另一张表**追加后缀后的 id** 时两遍式仍给出重复 id。实测（`graph`，rc=0）：`ods.users` + `ods_users`（base 撞车 → `ods_users__50yd` / `ods_users__kj3w`）+ 第三张真叫 `ods_users__50yd` 的表 → 输出两行**相同 id** 的节点，mermaid/DOT 把两张真表画成一个节点（正是 USAGE 承诺「两张表都保留」所禁止的）。现在追加**收敛环**：只要还有重复 id 就给卷入者加盐重算，直到无重复或到护栏上限。（锁：`tests/w3_golden_test.mbt`「emit dot/mermaid: suffixed id cannot collide with a real table name (R281)」——四个节点 id 两两不同 + 两张表都在；变异关掉收敛环 → 锁红）
- 三处变异对照均在仓内 `temp/mut`（`.bak` → 改 → 看红 → 整文件还原 → SHA256 核对一致 → 删）：`skip_insert_modifiers` 的 `while rounds < 8` 关成 `< 0`、`replace_target` 的语句头关键字改成 `replacex`、`resolve_node_ids` 的收敛环关成 `while false`。端到端复核：`deps` 三形性 js 与 native 输出逐字节相同、`write` 目标全部正确；`graph` 四条节点 id 互不相同且 js/native 一致；`lint` 不再点名 `IGNORE` / `OR`；`examples/daily_etl.vsql` 六行读写与 USAGE §3 逐字一致；`cli doctor` all checks passed。全量门：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 587/587/587/600 全绿（基线 583/583/583/596，+4 全目标）、`moon build --target js|native` rc=0。

### 巡检修复（2026-12-25，R280 / T0r37）

- **`JOIN` 扫描绕过表项读取器：表函数 / `LATERAL` 造幽灵读边（高）**：R279 把 `FROM` 路径换成了 `walk_from_clause` / `parse_table_item`（排除表函数、`LATERAL`、括号组），但 `extract_block_deps` 里那条**独立的** `join` 循环仍是裸 `table_token`——位置判对了、表项没判，正是 BUG-124 的同族。实测（`deps`，rc=0）：`FROM ods.a CROSS JOIN UNNEST(arr)` → `read UNNEST`，`JOIN EXPLODE(arr)` → `read EXPLODE`，`JOIN TABLE(flatten(…))` → `read TABLE`，`LEFT JOIN LATERAL (SELECT …)` → `read LATERAL`；`graph` 因此产出 6 个节点（含这 4 个不存在的表），`lint` 对每个各报一条假 `W_UNCOVERED_DEP`。现该循环复用 `parse_table_item`（并按每项自己的 `via_join` 定 read/join，与 FROM 路径落在同一 `(table, kind)` 上，不重复计数）。（锁：`analyze/deps_test.mbt`「R280: JOIN of a table function or LATERAL is not a read edge」——UNNEST / EXPLODE / TABLE(…) / LATERAL 子查询真表仍收边 / 首个 `ON` 之后的 JOIN 链照收 / 括号 JOIN 组不重复 / JOIN 路径上的动态表名只进 `dynamic_reads`）
- **edges 去重键缺语句标签：跨语句吞边（高）**：`add_edge` 去重键是 `(table, kind)`、**不含 `stmt`**，而 `flatten_graph` 用它汇总全局 edges ⇒ 第一条读某表的语句独占该读边，后续语句静默无边：`SELECT * FROM ods.a;` ×2 在 statements 里两条 `read ods.a` 都在、edges 里只有一条（报告自相矛盾）；两条 `INSERT INTO dwd.t` 只出一条 `write dwd.t` 边。现键改为 `(stmt, table, kind)`——语句内标签恒定，语句内的 FROM + JOIN 双路重复仍照旧折叠。（锁：`analyze/deps_test.mbt`「R280: edges are per statement, not per table」——两读一表 2 边、两写一表 4 边、同语句内重复仍 1 边、nodes 仍按表去重）
- **`FROM` 列表 64 轮上限静默截断（高）**：`walk_from_clause` 的 `rounds < 64` 与每张表约 3 轮（表项 + `,` + 别名）相除 ⇒ 23 张表以上被静默砍掉。实测 `SELECT * FROM ods.t1 a1, …, ods.t40 a40 WHERE 1=1;` 只报 22 条读边（t23..t40 全丢），rc=0、无任何诊断，`graph` 少 18 个节点、lineage 与 `W_UNCOVERED_DEP` 随之失明。循环各分支都单调推进 `pos` 或 break（自终止），上限只该是病态输入护栏，现提到 100000。（锁：`analyze/deps_test.mbt`「R280: a wide FROM list is not truncated at the round cap」——40 张带别名 + 60 张裸表）
- **CTE 别名扫描 64 上限：第 65 个起别名变幽灵读边（中）**：`cte_scan` 的 `round < 64`，70 个 CTE 的 `WITH … SELECT * FROM c70` 里 `c70` 没被收集成别名，于是成为 `read c70`（幽灵节点 + 假 `W_UNCOVERED_DEP`）。每轮至少消耗别名（自终止），现提到 4096。（锁：`analyze/deps_test.mbt`「R280: a CTE list longer than 64 aliases is fully collected」——70 个别名 + `FROM c70` 无幽灵边）
- 四处变异对照均在仓内 `temp/r35/mut`（`deps.mbt.bak` → 四处回退 → 看 5 红（4 条新锁 + R275 连带）→ 整文件还原 → SHA256 核对一致 `38BD8557…`）：JOIN 循环退回 `table_token` / 去重键去掉 `e.stmt` / `rounds < 100000` 回 64 / `round < 4096` 回 64。端到端复核：`probe2` 四条 JOIN 表函数语句无幽灵边、`graph` 只剩真表、`lint` 不再点名 UNNEST/LATERAL/EXPLODE/TABLE；40 表收 40 条、70 CTE 收 71 条且无 `c70`、两次 INSERT 两条写边、`JOIN (b JOIN c)` 三条不重复。全量门：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 583/583/583/596 全绿（基线 579/579/579/592，+4 全目标）、`moon build --target js` rc=0。

### 巡检修复（2026-12-24，R279 / T0r36）

- **`FROM` 子句被当单表：逗号表列表里的后续表全部丢失（高，静默血缘缺失）**：`analyze/deps.mbt::extract_block_deps` 在 `from` / `join` 后只取一个 `table_token`，表列表语义从未实现。实测（`deps`，rc=0）：`SELECT * FROM ods.a, ods.b WHERE 1=1;` → 只有 `read ods.a`；`SELECT * FROM ods.a, ods.b GROUP BY k, k2 ORDER BY 1, 2;`、`INSERT INTO dwd.t SELECT * FROM ods.s1, ods.s2`、`WITH c AS (…) SELECT * FROM c, ods.other` 全部同样丢边。deps 是 plan statements / lineage / DAG 节点 / `W_UNCOVERED_DEP` 的共同输入，缺边等于下游全体失明且无任何诊断（`graph` 也因此少节点）。现新增 `walk_from_clause`（逗号列表 + JOIN 链 + 括号表引用 + 表函数/派生表排除 + 子句关键字终止）并复用于 `from` / `join` / `DELETE … USING` 三处。（锁：`analyze/deps_test.mbt`「R279: comma-separated FROM list reads every table」（三表 / 别名 / GROUP BY 与 ORDER BY 的逗号不误切 / 同 clause JOIN 链不重复 / `IN (1,2)` 与函数实参不造边 / CTE + 列表））
- **括号表引用 `(t)` / `JOIN (t1 JOIN t2 …)` 整体零读边（高）**：`FROM ( table_ref )` 是 PostgreSQL / Spark 的合法文法，旧实现因 `table_token` 对首个 `(` 返回空串、且该括号组被判成 expression group（组内关键字一律不算结构）而完全看不见——`SELECT * FROM (ods.a)` **无任何输出**（连 `full_table_scan` 都没有，它只在 reads 非空时判），`SELECT * FROM ods.a JOIN (ods.b JOIN ods.c ON …) ON …` 只剩 `read ods.a`。现表位上的 `(` 按 `group_starts_query` 分流：查询组（`select` / `with` / **`values`**）跳过，其余递归枚举；`UNNEST` / `EXPLODE` / `TABLE(…)` / `LATERAL (…)` / `ONLY` 不算表。（锁：`analyze/deps_test.mbt`「R279: parenthesized table reference and its inner joins are reads」（单层 / 双层 / 括号内 JOIN / 派生表与 VALUES 0 边 / 表函数与 LATERAL / 子查询真表仍收边））
- **`DELETE … USING <表>` 的读源不记边（中）**：PostgreSQL 允许借另一张表过滤删除，旧实现只报写目标——`DELETE FROM dwd.t USING ods.s WHERE dwd.t.id = ods.s.id;` 只剩 `write dwd.t`，「借事实表删除」在血缘里看起来什么都没读。现仅当语句头是 `DELETE` 时，取首个词边界的 `using`（引号/注释/括号组感知），其后第一个非空白字符不是 `(`（那是 `JOIN … USING (cols)` 的列清单）即按表列表枚举。（锁：`analyze/deps_test.mbt`「R279: DELETE ... USING reads its source tables, JOIN USING does not」）
- **MCP 把 `"id": null` 当通知（高，合法请求零回帧）**：JSON-RPC 2.0 §4 的 id 可以是 `null`（含 id 必须回同一值），只有「没有 id 成员」才是通知；旧 `request_id_text` 只有 Number/String 两支，`null` 落到通知分支。native stdio 实测（修复前）：`{"jsonrpc":"2.0","id":null,"method":"tools/list"}` → **0 字节**，客户端悬挂到超时（R277 修的是 String id 的同族症状，`null` 被漏掉）。现 id 成员存在即回帧：`null` 原样回 `"id":null`，其它非法形状（object/array/bool）也回 `"id":null` 而非吞掉请求。（锁：`adapters/mcp/mcp_test.mbt`「mcp handle_line echoes every legal id shape verbatim (R279)」）
- **数字 id 经 Int32 饱和且丢词形（中，回执 id 与请求不符）**：R277 注释声称「顺带修好超 Int32 的数字 id 回显失真」，实现却是 `n.to_int().to_string()`（Int 是 32 位，转换饱和）。native 实测（修复前）：`4294967297` → `"id":2147483647`、`1.5` → `"id":1`、`1.50` → `"id":1.5`、`1e3` → `"id":1000`。帧确实发了，但携带客户端从未用过的 id，请求/响应无法配对（日志里看着「有响应」，比不回帧更难查）。现 `handle_line` 用 `@json.parse(…, preserve_number_repr=true)` 保留原词形，`request_id_text` 优先逐字回显。（锁：同上）
- 五处变异对照均在仓内 `temp/r34/mut`（`.bak` → 改 → 看红 → 整文件还原 → SHA256 核对一致 → 删）：关掉逗号续接 → 逗号锁红 `1 != 3`；关掉括号递归 → 括号锁红 `0 != 1`；关掉 DELETE USING 判据 → USING 锁红；`request_id_text` 退回 `n.to_int()` 且去掉 `Null` 分支 → id 锁红；去掉 `preserve_number_repr` → id 锁红（`1.50` / `1e3` 词形）。端到端复核：`deps` 对 `FROM a, b` / `FROM (a)` / `JOIN (b JOIN c)` / `DELETE … USING` 全部收齐，`UNNEST` / `LATERAL` / `(VALUES …)` / `JOIN … USING (id)` 均无幽灵边，`graph` 节点齐全，`lint` 对两表都点名 `W_UNCOVERED_DEP`。全量门：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 579/579/579/592 全绿（基线 575/575/575/588，+4 全目标）、`moon build --target js|native` rc=0。
### 巡检修复（2026-12-24，R278 / T0r34）

- **`plan.db` 的 `saves` 表缺 `mode`（高，两视图分叉）**：G3 把写模式加进 `plan.json` 的 `saves[]`（`{path, line, mode}`）时只改了 JSON 一侧，sqlite 视图停在 `(path, line)`。AGENTS §1 要求两个视图同内容（§AA 已为 `vars` / `checks` 立过同一条律），于是读 `plan.db` 的执行器拿到的写模式是**空串**——「覆盖还是追加」无从判断，写表语义退回未声明。现 `saves` 表补齐 `(path, line, mode, kind)`，与 JSON 逐列对齐（`kind` 见下一条）。（锁：`emit/plan_db_test.mbt`「R278: plan db saves carry mode and kind (two views agree)」——静态 SQL 断言 + 两视图字段对照。）
- **`--@save dir:'目录'` 是 canonical 形态却完全不可用（高，文档承诺 / 实现只做解析）**：SYNTAX §4.7 承诺「每段出一个文件」，实际链路四处只做前半截——scan 校验引号后把 `dir:'out'` **原样**存进 `SaveSpec.path`（`plan.json` 因此携带一个不是路径的字符串）、CLI 把它当文件名 `write_or_die` 直接 rc=3 且一个文件都产不出、lint 用 file 形态规则把 `dir:'out'` 判成 `E_SAVE_LOOP_FIXED`。现 `SaveSpec` 显式带 `kind ∈ file|dir`，`dir:` 在 scan 层剥前缀与引号只留目录；`core/render.mbt::render_segments_named` 按段命名（无名段 `seg<idx>.sql`、静态展开循环 `<循环名>=<值>.sql`），CLI `emit-sql` 逐段落盘；`mode=dynamic` 循环编译期枚举不出迭代值，**不猜名字**（猜出来的会被后一次迭代覆盖，正是 `dir:` 要防的事）而是 fail-closed `E_SAVE_DIR_LOOP`（CLI + lint 同判，循环内建议改用引号全路径 `--@save 'out/m_${m}.sql'`）。（锁：`core/core_test.mbt`「R278: render_segments_named names one file per segment」+「R278: render_segments_named expands static loops, rejects dynamic」+「scan A3: save dir form validated」；`analyze/lint_test.mbt`「lint dir save inside loop checks expandability, not the path variable (R278)」。）
- **合法路径 `out/mode=1.sql` 被判成写模式（中，假拒）**：`--@save` 的 `mode=` 解析用 `path.find("mode=")` 任意位置匹配，路径里出现这三个字符就报 `E_SAVE_MODE`（rc=1）。现只在**最后一个非引号空白后的尾 token** 以 `mode=` 开头时才当写模式（引号内空白不是分隔）。（锁：`core/core_test.mbt`「R278: save path containing mode= is not a save mode」。）
- 两处变异对照均在仓内 `temp/r33/mut`（`.bak` → 改 → 看红 → 整文件还原 → SHA256 核对一致 → 删）：`saves` 表回退 `(path, line)` → 2 红（含新锁）；`dir:` 路径回退原样存储 → 3 红。端到端复核：`dir:` 两段模板产出 `seg1.sql`；静态 range 循环产出 `months=1..3.sql`；dynamic 循环 rc=1 `E_SAVE_DIR_LOOP`；`--@save out/mode=1.sql` rc=0 且真写入。全量门：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 575/575/575/588 全绿（基线 570/570/570/583，+5 全目标）、`moon build --target js|native` rc=0。

### 巡检修复（2026-12-24，R277 / T0r33）

- **MCP 适配器丢弃 String id 请求（高，一个字节都不回）**：`adapters/mcp/mcp.mbt::handle_line` 用 `{ "id": Number(n, ..), .. }` 抽 id，其它形态一律落到「通知」分支（无响应）。JSON-RPC 2.0 / MCP 明确允许 String id，于是 `{"jsonrpc":"2.0","id":"abc-1","method":"tools/list"}` **完全不回帧**，客户端 `initialize` / `tools/list` / `tools/call` 全部悬挂等超时（native stdio 实测：0 字节输出，同请求换 `"id":1` 正常）。现抽取 `request_id_text`（数字 → 整数文本、字符串 → 转义后的引号文本），id 按线上原样回显（顺带修好超 Int32 的数字 id 回显失真）；`initialize/tools_list/tools_call/error` 各增 `*_response_raw`，Int32 版本退化为薄包装，旧的 `rpc_response` / `content_response` / `error_response` 三个继任者删除（不留两份实现）。（锁：`adapters/mcp/mcp_test.mbt`「mcp handle_line answers String-id requests (R277)」——initialize / tools-list / tools-call / 未知方法 / 需转义 id 五形态 + 真通知仍 0 帧。）
- **PG 改写把动态分区列拼进 `WHERE`（高，非法 SQL + rc=0）**：`dialect/postgres.mbt::rewrite_insert_overwrite` 把 `PARTITION(...)` 每项原样拼进 `WHERE … AND …`。Spark 的**动态分区**写作裸列名（`PARTITION (dt)` / `PARTITION (dt='x', hr)`），拼出来是 `DELETE FROM t WHERE dt;` / `DELETE FROM t WHERE dt='x' AND hr;`——缺 boolean 表达式，非法 PostgreSQL，却 rc=0 交给调用方（「接受即生效」假绿）。补 `IS NOT NULL` 之类会删错行（数据丢失），静态 DELETE 也表达不了动态分区语义。现新增 `rewrite_insert_overwrite_checked` / `transform_document_checked` / `is_static_partition_predicate`（引号/括号感知，`dt='a=b'` 不算动态），动态分区 fail-closed 报 `E_DIALECT_PARTITION`；CLI `emit-sql --dialect postgres` 与 MCP `vsql_emit` 走 checked（rc=1 / `isError`），playground 标签页报 `dialect error: …`；旧 String 接口对不可改写者保持**原样透传**（绝不产出半改写文档）。（锁：`dialect/dialect_test.mbt`「rewrite_insert_overwrite: dynamic partition key is rejected, not pasted into WHERE (R277)」——纯动态 / 静态+动态混合 / 旧 String 形态透传 / 文档级 checked 报错 / 静态 `dt='a=b'` 正对照。）
- 两处变异对照均在仓内 `temp/r32/mut`（`.bak` → 改 → 看红 → 整文件还原 → SHA256 核对一致 → 删）：String id 分支改回 `None` → mcp 锁红（`"" != "{…id:"abc-1"…}"`）；动态分区拒判置 `&& false` → dialect 锁红（`DELETE FROM dwd.t WHERE dt`）。全量门：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 570/570/570/583 全绿（基线 568/568/568/581，+2 全目标）、`moon build --target js|native` rc=0。

### 巡检修复（2026-12-23，R276 / T0r32 M3+M4+M5）

- **段修饰挂 `--@block` 是 fail-open（高，与 Python 真源分叉）**：`--@sink` / `--@transform` / `--@dialect` 都锚定**单条语句**，挂在多语句 `--@block` 上语义不明。Python 真源抛错（`vsql.py:549/551`），vsql-mbt 旧实现 `ok RC=0` 静默放行——plan 里产出带 sink/transform/dialect 的多语句段，消费侧无法判断这些元数据该作用于哪条语句。现由 `core/scan.mbt::block_modifier_error` 在 segments 平面流上按 `group_segments` 的 pending 吸附规则重放判定，fail-closed 报 `E_SINK_BLOCK` / `E_TRANSFORM_BLOCK` / `E_DIALECT_BLOCK`（错误码已补进 `SYNTAX/vsql_syntax.md` §6 码表 + §4.9 边界说明）。（锁：`core/block_modifier_test.mbt` 五条——三个正例各自点名错误码 + 两条负例：修饰符挂单条语句合法 / 修饰符已被前一条 SQL 段消费后再开 block 合法；金样 `421/422/423_preflight_*_block`。）
- **只注解无 SQL 段的文档静默产空 plan（中，可见性）**：var-only 文档 `emit-plan` 直通空 plan、`rc=0` 无任何诊断，而 Python 判 `E_NO_NODE`。裁决：编译期比 Python 宽是合理的（header-only 模板产空 plan 合法），但必须**可见**——新增 `W_NO_SEGMENT`（warning，不硬拒），由 `analyze/lint.mbt::no_segment_findings` 在 `doc.doc_segs` 为空时发出。（锁：`analyze/lint_test.mbt`「M4: annotation-only document warns W_NO_SEGMENT (no error)」+ 金样 `424_preflight_no_segment`。）
- **lint 把注释当代码：注释里的 `${X}` 误报 `W_VAR_UNBOUND`（高，假阳性噪音）**：`analyze/lint.mbt::var_findings` 逐行拿**裸文本**提取占位符，于是整行注释 / 行尾注释 / 多行块注释里提到的 `${OTHER_BIZ_DATE}` 被判成未绑定变量（M3 合成样本的说明性注释直接触发，`vsql lint` 实测 `W:10 W_VAR_UNBOUND`）。现改走 `code_lines_of`：`Raw` 段送 `@core.scan_sql_line`（与 R273 `W_DANGEROUS` 同一数据区间口径——注释与美元引用体剥掉、单/双/反引号字符串内容保留），词法状态跨行推进；`--@…` 注解段仍是语义注解，保原样。（锁：`analyze/lint_test.mbt`「R276: comment text is not a variable reference」——三种注释形态 0 报 + 单引号字符串内真引用仍报 1 条；金样 `project/366_m3_realworld_synth`。）
- **M3 fixtures（合成脱敏）**：`project/366_m3_realworld_synth.vsql` 覆盖 T0r32 清单七点（月份串 / `${DSS}` / 未知变量保留 / 动态表分区 / INSERT 列顺序 / sink+transform+depgate 元数据 / `parallel_work_id`），锁 4 条诊断（1 `W_VAR_UNBOUND` + 3 `W_DYNAMIC_TABLE`）；`project/367_m3_cross_file/` 锁跨文件 `--@after file#<名>` 与 `file#N` 两种寻址 → 真实 DAG 边。⚠ 两个指定真源（`vic_cust_month_profit_wide.vsql` / `vic_fact_acct_loan_ds.vsql`）在仓外，本轮受「只在本仓工作区内操作」硬约束不得读取，故按特性清单**合成**同构样本。
- 三处变异对照均在仓内 `temp/mut/`（备份 → 改 → 看红 → 整文件还原 → 哈希核对一致 → 删目录）：`block_modifier_error` 拒判置不可达 → 红 6；`code_lines_of` 退回裸文本 → 红 2；`no_segment_findings` 摘线 → 红 2。全量门：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 568/568/568/581 全绿（基线 555/555/555/568，+13 js / +13 native）、`moon build --target js|native` rc=0、`moon info` 无 `.mbti` diff（新增函数全为私有，对外接口未变）。

## [0.1.5] - 2026-12-22

`v0.1.4` 之后到本轮发布前的全部仓库变更（R260–R275 巡检修复 + W7/W8 功能面收尾）。

### 巡检修复（2026-12-23，R275）

- **`E_PARALLEL_VAR` 只认「整串 `${X}`」（高，error 门禁 fail-open）**：`analyze/lint.mbt::loop_save_findings` 的判据是「`parallel_work_id` 整串以 `${` 开头、以 `}` 结尾」，于是常见写法 `parallel_work_id="job-${nope}"`（固定前缀 + 变量）整段不匹配 ⇒ **不报 error**（lint rc=0，只剩 advisory 的 `W_VAR_UNBOUND`），而同一个名字写成 `${nope}` 才报错——`SYNTAX` 错误码表承诺的 error 对用户输入失效。现改用 `@core.render_sites`（渲染守卫的同一词法真源）：内嵌引用同样报错，`$${nope}` 转义后是字面量不报（escape-wins），日期表达式仍归 `W_DATE_WITHOUT_BIND` 的 warning 口径。（锁：`analyze/lint_test.mbt`「R275: parallel_work_id checks embedded refs and honors $$ escape」三条：内嵌报错 / 已绑定不误报 / `$$` 不报；仓内 temp 变异回退整串判据 → 锁红。）
- **deps 动态表名只认首字符 ⇒ 幽灵读边（高）**：`analyze/deps.mbt::is_dynamic_table_placeholder` 只看 `FROM`/`JOIN` 后 token 的首字符，于是 `FROM dwd.t_${sfx}`、`FROM "${db}".orders` 走 `table_token`（`is_tbl_char` 不含 `$`/`{`）在占位符处截断，产出**幽灵读边 `dwd.t_`**——不存在的表进 deps / plan statements / lineage / DAG 节点，lint 还给它配一条假 `W_UNCOVERED_DEP`，且不报 `W_DYNAMIC_TABLE`（G1 要消灭的正是这类边）。现按整段表表达式（标识符字符 / `.` / 引号 / `$` / `{` / `}`）判 `{`，前缀与内嵌、加引号与不加引号同一口径；注释起始 `/`、字符串起始 `'`、`,`、`;`、`)` 即止（不把注释/字面量里的 `{` 当表名）。（锁：`analyze/deps_test.mbt`「R275: placeholder inside a dotted table name is dynamic, not a phantom read」，含 JOIN / 引号前缀 / 块注释 / 字面量四类边界对照。）
- **`--json` 转义漏 C0 控制字符 ⇒ 非法 JSON（中）**：`adapters/cli/cli.mbt::json_escape` 只转义 `" \ \n \r \t`，其余 C0（0x00–0x1F）原样写出；诊断消息会回显用户输入（`E_SINK_UNKNOWN` 回显整条 `--@sink` spec），于是 `lint --json` / `preflight --json` 产出非法 JSON，`JSON.parse` 抛 `Bad control character in string literal`，runner 的结构化诊断通道整体失效。`adapters/mcp` 的同名转义器 R248 已补 `c < 0x20 → \u00XX`，CLI 侧漏了同一半，现补齐。（锁：`adapters/cli/cli_wbtest.mbt`「R275: json_escape escapes every C0 control character」，含既有口径不回退对照。）
- 三处变异对照均在仓内 `temp/p30/mut`（`.bak` → 改 → 看红 → 整文件还原 → 跑绿，已删）；CLI 端到端复核：`E_PARALLEL_VAR` rc=1、`dwd.t_${sfx}` 只出 `dynamic_table` 无读边、`--json` 可 `JSON.parse`。

### 巡检修复（2026-12-23，R274）

- **`@run` 只读白名单此前是死代码（高，可写用户库）**：`@core.run_query_allowed` 自 W6 就有判据、也有用例，但**全仓零调用**——`adapters/cli/sqlite_ffi.native.mbt::sqlite_eval` 直接把 SQL 送进 C 桥，C 注释写着「already whitelisted」。实测（native `run --db`，rc=0）：`@run_sqlite 'PRAGMA journal_mode = WAL'` 真的执行并落库（再读仍是 `wal`）；唯一的兜底是 C 桥「0 列 → -4」的巧合（挡掉 `CREATE/INSERT/DROP`），但 `DELETE/UPDATE/INSERT … RETURNING`（≥1 列）与返回列的 `PRAGMA` 照样真执行。现在白名单落在**唯一真正执行的那一层**：`sqlite_eval` 先判 `run_query_allowed`，拒绝返回新码 `E_RUN_DENIED`（策略拒绝，不是 config/FFI 失败）；FFI 失败码改为逐码 message（打不开库 / step / prepare / 无列 / 多列 / 缓冲不足）。（锁：`adapters/cli/sqlite_ffi_test.native.mbt`「R274: 非只读语句被拒(实测过的 PRAGMA 写落库)」三条 + 「R274: 多语句 @run 值被拒(E_RUN_DENIED), 不再「只执行首条」」；仓内 temp 变异 `if false &&` 门禁 → native 锁红，还原全绿。）
- **首词判在 code 上、且必须是词（中）**：`run_query_allowed` 用原始文本前缀判 `select`/`with`，于是以注释开头的合法只读单句（`/* nightly */ SELECT 1`、`-- daily` 换行后的 `SELECT 1`）被拒，而 `selectx` / `withhold` 反而通过（只能在 sqlite prepare 阶段才失败）。现在先消费前导 trivia（空白 + `--` 行注释 + `/* */` 块注释，未闭合块注释 = 无代码）再按**词边界**比关键字；语句数判定仍复用 `split_statements` + `scan_sql_line`（R271 数据区间口径不变）。（锁：`core/core_test.mbt`「run_query_allowed: leading comments skipped, keyword must be a word (R274)」+ native「R274: 前导注释后的 SELECT 正常取值」；变异回退原始前缀版 → js 锁红。）
- **多列 `@run` 结果不再静默取第 0 列（中）**：文档（AGENTS §4 / §2.2）写着「必须单列」，C 桥只判「无列」——`SELECT 1 AS a, 2 AS b` 实测返回 `1`、无诊断。现在 `sqlite3_prepare_v2`（不执行）之后按 `column_count > 1` 拒绝（-6 → `E_RUN_CONFIG` + `multi-column result; @run must select exactly one column`），零副作用；单列对照仍正常取值。（锁：native「R274: 多列结果被拒(§2.2 单列要求)」，含单列正对照。）
- 三处变异对照均在仓内 `temp/p29/mut`（备份 `sqlite_ffi.native.mbt.bak` / `render.mbt.bak` → 改 → 看红 → 整文件还原 → 跑绿，跑完即删）；全量门：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 530/530/530/543 全绿（基线 529/529/529/539，+1 全目标 + 4 native）、`moon build --target native/js` rc=0。

### 巡检修复（2026-12-23，R273）

- **CTE 扫描不再被前导注释/指令行废掉（高）**：`analyze/deps.mbt::cte_scan` 用 `skip_ws` 之后判 `with` 前缀，只跳空白不跳注释；而语句块会保留前导 `--` 注释 / `/* */` / `--@sql` 指令行，于是 `--@sql s1` + `WITH c AS (SELECT * FROM ods.t1) SELECT * FROM c;` 一个 CTE 别名都没收集到，`FROM c` 变成**幻灵读边**（plan/lineage 多一个 DAG 节点，lint 多一条假 `W_UNCOVERED_DEP ... c`）。现在起始改 `skip_ws_comments`，与同族的 `lead_kw_pos` 同口径。（锁：`analyze/deps_test.mbt`「comment before WITH does not turn a CTE alias into a read edge (R273)」，含 `--` / `/* */` / `--@sql` 三种前置 + JOIN 位过滤。）
- **`W_DANGEROUS` / `has_sql` 改按行 code 扫描（中）**：两处都逐行拿裸文本做词扫描，行级扫描没有跨行状态——多行块注释（`/* note` / `DROP TABLE x` / `still note */`）或多行字符串字面量里的危险词被当代码，报**假 `W_DANGEROUS`**（纯注释文档里提到 `SELECT` 也会被判「像 SQL」）。现在改用 `@core.scan_sql_line` 取该行 code，并新增 `@core.SqlScanState::in_data_region()`（引号 / 反引号 / 美元引用 / 块注释任一非空，忽略 paren 深度）对「本行起始已在数据区间内」整行跳过。（锁：`analyze/lint_test.mbt`「lint: multi-line comment body is not a dangerous statement (R273)」，含多行块注释、多行字面量各 0 条 + 真 `DROP` 仍 1 条正对照。）
- **PG 改写认领 CTE 前缀的 `INSERT OVERWRITE`（高）**：`dialect/postgres.mbt::rewrite_insert_overwrite` 只在 trivia 之后的首个位置检查 `insert overwrite table ` 前缀，`WITH src AS (...) INSERT OVERWRITE TABLE dwd.t SELECT ...` 的前缀是 `with`，整条语句原样透传——**Spark 语法静默漏进 PostgreSQL 产物**（`emit-sql --dialect postgres` 实测 rc=0、无诊断；BUG-102 的同族又深一层）。新增 `starts_with_ci_word` / `find_top_level_insert_overwrite`（paren + 引号 + 注释感知），语句头是 `with` 时定位顶层 `insert overwrite table`，拆出 CTE 子句后输出 `DELETE FROM t[WHERE ...];` + CTE 子句 + `INSERT INTO t <select_body>`（PG 里 CTE 属于 INSERT，故 DELETE 独立在前）。`EXPLAIN …` 与字面量/注释里的同形文本一律不匹配，旧透传行为保持。（锁：`dialect/dialect_test.mbt`「rewrite_insert_overwrite: CTE-prefixed statement is rewritten (R273)」，含 CTE、CTE+PARTITION、EXPLAIN 与字面量不误改、`transform_document` 文档级。）
- 三处变异对照均在仓内 `temp/r28`（备份 `deps.mbt.bak` / `lint.mbt.bak` / `postgres.mbt.bak` → 改 → 看红 → 还原 → 跑绿，跑完即删）；全量门：`moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = 529/529/529/539 全绿（基线 526/526/526/536，+3 条）。

### 巡检修复（2026-12-23，R272）
- **deps 的括号组分类先跳过注释 trivia（高）**：`analyze/deps.mbt::group_starts_query` 用「组内首个词是不是 `SELECT`/`WITH`」区分查询组与表达式组，但旧实现只跳空白 —— `FROM (/* note */ SELECT id FROM ods.inner_tbl) x`、`FROM (\n-- note\nSELECT …)` 的首词是注释，整组被判表达式组，组内 `FROM`/`JOIN` 一律不计结构，**子查询真实表从 deps/plan/lint 整体消失（rc=0）**。现分类前把空白、`--` 行注释、`/* … */` 块注释都当 trivia 消费（`/*` 未闭合吞到结尾）。（锁：`analyze/deps_test.mbt`「comment before SELECT does not hide a subquery read edge (R272)」，含两种注释形态 + 函数实参 `FROM` 仍不算读的对照；仓内 temp 变异禁掉注释分支 → 红 `0 != 1`，还原全绿。）
- **MCP `vsql_emit` 的 `dialect` 归一后要求有渲染器（中）**：旧分支只认精确字符串 `"postgres"`，其余（`"pg"`、`"PostgreSQL"`、拼错 `"sprak"`）全部静默按 Spark 渲染并返回成功 —— 调用方要 PG 却拿到未改写的 `INSERT OVERWRITE TABLE`，无任何诊断。现与 CLI 共用 `@core.parse_dialect_spec` 归一，再经 `@dialect.select_dialect` 要求确有渲染器；未知/无渲染器返回显式工具错误。（锁：`adapters/mcp/mcp_test.mbt`「mcp vsql_emit dialect alias / unknown (R272)」，含 pg/PostgreSQL 真走 PG 改写、`sprak` 报 `E_DIALECT_UNKNOWN` 的对照；仓内 temp 变异恒 spark → 红 1 条，还原全绿。）

### 巡检修复（2026-12-23，R271）
- **deps 的 `FROM` 按括号组分流：函数实参里的 `FROM` 不是表引用（高）**：`analyze/deps.mbt::find_all_words_in` 原先只认数据区间（引号/注释/美元引用/反引号），没有括号模型 —— `EXTRACT(YEAR FROM dt)`、`SUBSTRING(name FROM 2 FOR 3)`、`TRIM(x FROM y)` 里的 `FROM` 各造一条**幽灵读边**（实测 `read dt` / `read 2`），而 deps 是 plan / lineage / lint 的共同输入，幽灵边会一路污染 DAG 节点与 `W_UNCOVERED_DEP`。现按「括号组首个词是不是 `SELECT`/`WITH`」分流：查询组（子查询/派生表，含 `EXISTS (…)` / `IN (…)`）里的 `FROM` 仍算真读边，表达式组（函数实参列表）里的不算 —— 故意不用「函数名黑名单」，否则 `EXISTS (SELECT …)` 的真实读会被误删。（锁：`analyze/deps_test.mbt`「expression FROM inside a function call is not a read edge (R271)」，含子查询/`EXISTS`/`IN` 仍读 2 张表、分区谓词仍生效的对照；变异关掉该分支 → 红 1 条 `3 != 1`。）
- **PG 重写的前缀 trivia 按字符消费：同行块注释不再吞掉整条语句（高）**：`dialect/postgres.mbt::split_leading_trivia` 原先按**整行**判定注释，`/* note */ INSERT OVERWRITE TABLE dwd.t SELECT 1;` 这一行被整行当 trivia 吞掉，前缀检查看不到 `insert overwrite table`，于是 **Spark 语法原样漏进 PostgreSQL 产物**（`emit-sql --dialect postgres` 实测 rc=0、无任何诊断）；多行块注释的收尾行同样吞代码。现按字符游标消耗 trivia（空白 / `--` 至行尾 / `/* … */` 整段），代码从第一个真实字符开始，注释前缀逐字保留。（锁：`dialect/dialect_test.mbt`「rewrite_insert_overwrite: same-line block comment does not disable it (R271)」，含多行注释收尾行带代码 + `transform_document` 文档级路径；变异恢复「跳到行尾」→ 红 1 条。）
- **`run_query_allowed` 的分号判定走数据区间（中）**：`@run` 取值白名单用 `t.contains(";")` 判多语句，于是字符串/注释/美元引用/反引号里的分号也把合法单句判成多句 —— `SELECT ';' AS sep`、`SELECT 1 -- a; b` 一律被拒（合法 `@run` 取不到值）。现改用 `split_statements`（唯一真源）数语句块，并忽略**只有注释**的尾块（`SELECT 1; -- done` 仍是一句）。（锁：`core/core_test.mbt`「run_query_allowed: semicolons inside data are not statement boundaries (R271)」，含真多语句仍拒的对照；变异加回 `contains(";")` → 红 2 条。）

### 巡检修复（2026-12-23，R270）
- **绑定期 `repeat` / `pad` / `pad_right` 不再无界物化（挂死级）**：`repeat('ab','2147483647')` / `pad('x','2147483647')` 旧实现把 Int32 内的次数/宽度直接当循环上限，逐字符写 2^31 次——`emit-sql` 实测 8 s 不返回（Start-Job 判 HANG，退出码永远不来；`pad_right` 同路径）。绑定期变量只承载日期/标识/分隔符等元数据，输出规模超过 1,000,000 字符必是笔误：现在 `repeat` 用 Int64 先算 `字符数 × 次数`、`pad*` 先判宽度，超限记 `BadArg`（lenient 上层回退原样透传，不再挂死）。（锁：`core/strfunc_test.mbt`「eval_str_func: oversized repeat/pad output is rejected, not materialized (R270)」；变异把上限改成 5 → 红 2 条，还原后全绿；挂死路径用 CLI `Start-Job` 8 s 超时实测：修复前 HANG / 修复后瞬时返回。）
- **inline `--@loop` 的分隔符里可以有 `{`**：`--@loop l(x, '{') { … --}` 旧实现用 `trimmed.find("{")` 定位体内 `{`，命中引号内那个 `{` 后把头部截断在引号里，头部丢了 `)`，整行判 `E_LOOP_SYNTAX`——合法构造无法表达（与 R268 的 `find(")")` 同族：同一个「定界符必须引号感知」没落到 `{` 上）。现新增 `find_unquoted_char`（引号感知 + `''` 转义）。（锁：`core/core_test.mbt`「scan R270: inline loop sep may contain a brace」，含无引号 `{` 的普通 inline 形态对照；变异关掉引号分支 → 红 1 条。）
- **`$${X}` 转义不再被 lint 当引用**：渲染层对 `$${X}` 输出字面量 `${X}`（escape-wins），但 `analyze/lint.mbt::each_subst_ref` 只吞 `$$`、随后把 `{X}` 当单花括号形态提取——对一段渲染器根本不替换的文本报 `W_VAR_UNBOUND`（`$${nope}`）/ `W_DATE_WITHOUT_BIND`（`$${run_date+1}`）。现在吞 `$$` 后连整个 `{…}` 一并消费（与 render.mbt 同一口径）。（锁：`analyze/lint_test.mbt`「lint: $$ escape suppresses placeholder refs (R270)」，含非转义 `${nope}` 仍报的对照；变异把该分支置 false → 红 1 条。）

### 巡检修复（2026-12-22，R269）

- **日期表达式算出的日期必须落在输出域内（年 1..9999 / 月 1..12）**：R244 只堵了「偏移字面量溢出 Int32」，算式溢出与域外日期仍被无条件下格式化——`emit-sql --date 20260101` 对 `${run_date+2147483647}` 输出 `-58775850622`、`${run_date-1000000}` 输出 `-7120204`、`${run_date_std+3000000}` 输出 `10239-09-22`，rc 全 0。日/周系改在 Int64 里相加并经新增的 `fmt_z` 唯一漏斗（`min/max_day_number` + `civil_from_days`）校验，越界 `InvalidExpr`：lenient 原样透传、strict 报 `E_DATE_EXPR`（前者复现了渲染器自己 `is_valid_base_date` 会拒绝的日期）。（锁：`core/datefmt_test.mbt`「out-of-domain arithmetic is rejected, not formatted (R269)」；变异拆掉 `fmt_z` 域闸 → 红 2 条。）
- **`add_months` 年/月双域校验**：`run_month-24313`（total = -1）输出 `00000001`（年 0 月 0 日 1）、`run_month+100000` 输出 `103590501`（5 位年）。现 Int64 计算 + 年 `1..9999`、月 `0..11` 双闸，`run_month*` 单日期与月份列表共用。（锁：同名用例 +「month offsets across years stay correct (R269)」；变异拆掉域闸 → 红 2 条。）
- **日期列表先判远端再物化**：`run_days>2147483647` 此前要跑几个小时（先按 count 造数组、再排序），现在瞬时 `InvalidExpr`（lenient 透传）——定步长列表先算 `anchor + dir*count*step`、月列表先 `add_months(dir*count)` 探一次。
- **PostgreSQL `INSERT OVERWRITE` 重写的表名扫描只认空格 → 吞下一行（数据丢失级）**：`INSERT OVERWRITE TABLE dwd.t` 换行接 `SELECT` 时输出 `DELETE FROM dwd.t\nSELECT;\nINSERT INTO dwd.t …`——无条件 DELETE 整表且语法错；`<TAB>PARTITION (dt='x')` 输出 `DELETE FROM dwd.t<TAB>PARTITION;`（谓词整段丢失）。表名改为以任意空白结束（`is_space_code`）。MCP/playground 的 `transform_document` 走同一函数，自动收口。（锁：`dialect/dialect_test.mbt`「newline/TAB after table name (R269)」；变异回退 `!= 32` → 红 1 条。）
- **`strip_ident_quotes` 只剥开启该 run 的定界符**：`` SELECT * FROM `tbl"x` `` 此前反演成 `read tblx`、`FROM "a`b"` 成 `read ab`（另一种引号被当外壳剥掉），可与真实表撞名；CTE 别名同样受影响（`WITH "c`x" AS …` 与 `FROM "c`x"` 不匹配 → 幽灵读边）。现按「当前定界符」状态机逐 run 处理，成对定界符仍还原成一个字面引号，run 整段复制（非 BMP 安全）。（锁：`analyze/deps_test.mbt`「quote chars inside the other identifier style are data (R269)」；变异回退旧行为 → 红 1 条。）

### 巡检修复（2026-12-22，R268）

- **反引号标识符在依赖反演里是数据**：`analyze/deps.mbt::find_all_words_in` 跳过单/双引号、注释、美元引用，却不认 `@core.scan_sql_line`（语句切分/段计数）早已认的反引号数据区——同一段 MySQL/Spark SQL 在 plan 里两种结构。三种真实症状：`` SELECT `x from phantom` `` 产出幽灵读边；`` SELECT `it's` AS c FROM real_tbl `` 里撇号翻掉引号状态、把真正的 `FROM` **整条吞掉**（`plan.deps` 为空，rc=0）；`` `a--b` `` 里的 `--` 被当行注释、吞掉行尾真实依赖。现按与 `strip_ident_quotes` 同一规则（`` `` `` = 一个反引号）整段越界。（锁：`analyze/deps_test.mbt`「backtick identifiers are data for the keyword scan (R268)」；变异把该分支置 false → 红 1 条。）
- **引号分区列仍是分区谓词**：`has_partition_predicate` 把 `WHERE `dt` = 'x'` / `WHERE "dt" = 'x'` 里的列名连壳一起比，`is_partition_like("\`dt\`")` 恒假 → 假报 `full_table_scan`（`W_FULL_TABLE_SCAN` 误报；同一语句去掉引号就不报）。现新增 `read_quoted_ident` / `predicate_op_follows`，壳内名字参与判定，`BETWEEN` / `IN` / 后缀形态（`order_dt`）同样生效。（锁：`analyze/deps_test.mbt`「quoted partition column is still a partition predicate (R268)」；变异关掉该分支 → 红 1 条。）
- **`--@sql <名>` 不再漏给后面的段**：`--@sql frag` 后跟 `--@block` / `--@loop` 时，块/循环段自带名字（`pending_name` 未被消费），名字一路漏到再下一个普通 SQL 段——于是 `--@after f#frag` 静默指到**另一段**（DAG 错边）。现块/循环分支消费掉待定名。（锁：`tests/seg_name_test.mbt` 三条；变异前实测 `frag` 落在下一段。）
- **`--@loop [名](var[, '<sep>'])` 的右括号按引号感知定位**：旧实现 `after.find(")")`，分隔符本身含 `)`（`--@loop l(x, ')')`）时头部被提前截断，整行 `E_LOOP_SYNTAX`——语法允许的 `<sep>` 无法表达。顺带 `<sep>` 里的 `''` 改为一个引号（此前原样保留两个）。（锁：`core/core_test.mbt`「scan R268: paren sep may contain a closing paren」；变异关掉引号分支 → 红 1 条。）
- **`split_sql_lines` 不再多出一行幽灵空行**：跳过尾空串的判据写成 `i + 1 == count_lines(text)`（永不成立），凡以 `\n` 结尾的渲染文本都会多出末行——尾语句（无 `;`）的 `end_line` 指向真实末行之后一行。现以 `count_lines` 为准截断。（锁：`analyze/analyze_test.mbt`「split_sql_lines: trailing newline adds no phantom line (R268)」；变异前实测 `"a\nb\n"` 得 3 行。）
- **`dialects.default` 真正生效，且不再注册成方言**：`parse_config` 原先把 `default:` 条目当普通方言名塞进注册表——文档写的「`@run` 走 `dialects.default`」从未生效（plain `@run` 恒 sqlite），同时多出一个幽灵方言 `default`（`@run_default` 能通过）。现新增 `VsqlConfig.default_dialect`，`resolve_run_dialect` 对空后缀按它解析（缺省仍 sqlite，指向未注册方言仍 `E_RUN_CONFIG`，空值为 `E_RUN_CONFIG`）。（锁：`core/config_test.mbt`「dialects.default drives plain @run, is not a dialect name」；变异关掉该分支 → 红 1 条。）
- 已知缺口：`parse_config` 的消费面目前只有 CLI 的 `lint:` severity；`dialects.default` 已按契约在 `resolve_run_dialect` 生效，但 `run` 子命令的 `@run` 求值链（W8 runtime）尚未接该解析结果。

### 巡检修复（2026-12-22，R267）

- **语句边界收口到唯一词法真源 `core/sqlscan.mbt`**：`dollar_quote_open` / `dollar_quote_end` / `scan_sql_line` / `count_stmt_blocks` 一份状态机，供语句切分（`core/split_statements`）、段内语句块（`analyze/split_stmt_blocks`）、段语句计数（`DocSeg.stmts`）与 deps 的美元引用跳过共用。此前四处各写一份，同一段 SQL 在 plan 里 1 条、在计数里 2 条。（锁：`core/core_test.mbt`「sqlscan: dollar-quote and backtick boundaries are data (R267)」；变异把 `dollar_quote_open` 置 `None` → 6 条红，含既有 R266 三条。）
- **美元引用体内的撇号不再是引号开始**：`SELECT $tag$ it's ; $tag$ AS x;` + `SELECT 2;` 此前被并成一段（plan 只 1 条 statement、deps 只 1 条且同时读两张表）。现在 2 条，`line` 各就各位。（锁：`analyze/analyze_test.mbt`「split_stmt_blocks: dollar-quoted body is data (R267)」。）
- **段语句计数与切分器同口径（含空行分隔）**：`DocSeg.stmts` 改由 `count_stmt_blocks` 给出（顶层 `;` 与空行都算边界；美元引用/反引号/注释是数据）。此前只数 `;`，空行分隔的无分号模板恒得 0，`lint` 按段归属的游标不前进——`W_UNCOVERED_DEP` 整类静默漏报（实测 `SELECT x FROM a_tbl` 空行 `SELECT y FROM b_tbl` 从 0 条变 2 条）。（锁：`analyze/lint_test.mbt`「w7: blank-line separated statements each report W_UNCOVERED_DEP (R267)」+「split_stmt_blocks and count_stmt_blocks agree (R267)」；变异改回 `count_top_semis` → 1 条红。）
- **`--@block` 段按 1 条参与依赖归属**：块的 `stmts` 仍报体内语句数（信息量），但 deps 把整个 `--@block … --}` 区域当 1 条语句；`lint` 归属时按 1 计（体内为空按 0）。此前按体内条数计，块段会吞掉下一段的语句——`x3` 的 `W_UNCOVERED_DEP` 报到第 1 行（块起始行）。（锁：`analyze/lint_test.mbt`「w7: block segment does not swallow the next segment's statement (R267)」；变异改回 `seg.stmts` → 行号 1≠5 红。）
- **`split_statements` 认反引号与美元引用**：方言改写（`dialect/postgres.mbt`）不再把 `` `a;b` `` 或 `$body$ … $body$` 切成两条语句。（锁：`core/core_test.mbt`「split_statements: dollar-quoted and backtick regions never split (R267)」；变异关掉反引号分支 → 1 条红。）
- 行为变更：`lint examples/daily_etl.vsql` 现在会报 1 条 `W_UNCOVERED_DEP`（include 进来的 fragment 读 `ods.items_raw`，文件本身无 `--@after`）——这正是旧归属漂移藏起来的真实缺口，USAGE 示例已同步。

### 巡检修复（2026-12-22，R266）
- **PG 美元引用（`$$ … $$` / `$tag$ … $tag$`）在依赖反演里是数据，不是 SQL**：`analyze/deps.mbt::find_all_words_in` 只跳单引号/双引号标识符/注释，字符串体被当代码扫——`SELECT $tag$ from fake_tbl $tag$ AS c;` 产出幽灵读边 `fake_tbl`（rc=0），字面量里的 `partition` 还会被当分区子句。新增 `dollar_quote_end`（PG 标签规则：首字符字母/下划线，故 `$1` 不开口；未闭合不当字符串），跳过区间并按区间内换行数推进行号。锁 `analyze/deps_test.mbt`（R266：`$tag$` / `$$` 各零边 + `$1`/`$2` 对照仍读 `real_tbl`）；变异把该分支置 false → 红 1 条。
- **`closing_paren_at` 跳过双/反引号标识符、块注释、行注释、美元引用**：此前只认单引号，CTE 体里这些区间中的 `)` 会被当闭合括号，`cte_scan` 的 body end 错位后 `lead_kw_pos` 看不到真正的语句头——`WITH c AS (SELECT ")") INSERT INTO t SELECT * FROM c;` 的 deps 输出为空（`t` 的 write 边彻底丢失，rc=0）。四种形态（`")"`、`/* ) */`、`$tag$) $tag$`、`` `a)b` ``）现均保留 `write t`。锁 `analyze/deps_test.mbt`（R266：四形态逐一断言 write 边 + CTE 别名不算读）；变异退回旧单引号实现 → 红 1 条。
- **分区值反转义 `''`**：`strip_quotes` 只剥外层引号，`PARTITION (label='a''b')` 报成 `a''b`（真实字面量 `a'b`），按分区值比对日期/标签的消费方永远不匹配。锁 `analyze/deps_test.mbt`（R266）；变异退回朴素切片 → 红 1 条。
- **`has_partition_predicate` 跳过美元引用**：`WHERE note = $tag$ dt = 'x' $tag$` 里的 `dt = 'x'` 曾把真实全表扫描报成 `full_table_scan=false`（分区裁剪审计假绿，与 R256 同族）。锁 `analyze/deps_test.mbt`（R266）；变异关掉该跳过 → 红 1 条。

### R260–R265 与 W7/W8 功能面

详见 0.1.4 节下追加的 R265/R264/R263/R262/R261/R260 各小节（发布后归集，本轮一并发布）——
core 扫描器归一/渲染守卫/日期格式/配置/sink/transform（R260-R265）+ emit-plan-db/severity/credential_refs
（W7/W8）+ analyze/dialect/emit/adapters 配套加固。

## [0.1.4] - 2026-12-21

`v0.1.3` 之后到本轮发布前的全部仓库变更（R242–R259 巡检修复 + W6/W7/W8 功能面）。

### 巡检修复（2026-12-22，R265）
- **`emit-plan-db` 的 `checks` 表补齐 `spec` / `opts`**：表停在 `(rule, target, op, expected, line, mode)`，而 `plan.json` 的 `checks[]` 还有 `spec` + `opts`。结构化门禁（`--@depgate need=…` / `--@check assert expect=>0` / `resgate` / `tb`）把整条规则放在这两项里，`target/op/expected` 只承载 v0 legacy 三元组（结构化模式恒空），于是 `--@depgate need=20261112` 在 sqlite 视图里退化成 `('','','','',2,'dep')`——两视图不再同内容（AGENTS §1）。现列序与 JSON 对齐，`opts` 以 JSON 文本落库（解析序、空 `{}`、引号/反斜杠转义）。锁 `emit/plan_db_test.mbt`（R265：depgate/assert/legacy 三形态 + 转义边界）；变异把 spec/opts 写空 → 红 2 条。
- **裸标识符 `{X}` 不再算渲染引用**：`core/render_guard.mbt::render_sites` 的单花括号分支只保留日期算术（`is_date_expr`），去掉 `is_ident`。渲染层 `substitute_vars → write_brace_escaped` 对 `{col}` 逐字原样输出，守卫却按文法列表把它计入，于是 `--@render none` 对合法 SQL `SELECT '{col}' FROM t` 报 `E_RENDER_GUARD` 硬错（与 R261 修掉的 `$X`/`$1`/`$tag$` 同族，是 2026-12-02 裁定的另一半）。`{run_date±N}` 仍计入（BUG-55）。锁 `core/core_test.mbt`（R265：边界语料 `{a}`/`{col}`/`SELECT '{col}'` 翻为不计入 + 端到端 `--@render none` 通过 + `vars=col` 仍报 extra）；变异恢复 `is_ident(t) ||` → 红 2 条。
- **PG 美元引用 `$tag$ … $tag$` 不再报 `W_VAR_UNBOUND`**：`analyze/lint.mbt::each_subst_ref` 把开标记的 tag 当裸 `$X`、闭标记又当一次，于是 `SELECT $tag$ hi $tag$;` 一次报两条一模一样的「variable `tag` is not bound」——一个字符串字面量被判成两个未绑定变量。现按区间消费：找到配对的闭标记整段吞掉，找不到只越过开标记（仍不报）。裸 `$X` / `{X}` 的提醒保留。锁 `analyze/lint_test.mbt`（R265：字面量 0 条 + 裸 `$nope` 仍报 1 条对照）；变异把开标记判定置不可达 → 红 1 条。
- `TODO_R19_each_subst_ref.md` 标注为**已落地**（三形态单遍扫描早已实现，本轮补上 `$tag$` 区间消费）；文档四联：GRAMMAR_NOTES 新增 §AA、USAGE §2.1/§5/§9 同步列与口径、`emit/plan_db.mbt` 头注释重写 `checks` 说明。

### 巡检修复（2026-12-22，R264）
- **plan.json 的 `vars[]` 补齐 `kind` / `dialect` / `run_form`**：SYNTAX §7 早就这么写、`plan.db` 的 `vars` 表也一直是六列，只有 JSON 视图丢掉这三个键——于是 `ids <- @run_pg 'select id from t'`（value = 要在 pg runtime 上执行的 SQL）与字面量 `ids <- 'select id from t'` 在**唯一交换契约**里不可区分，消费方把整段 SQL 文本当值绑下去。锁 `emit/plan_test.mbt`（R264：run 变量带 `kind=run`/`dialect=pg`/`run_form=sql` + plan.db 列对照）；变异删掉三行 push → 红 2 条（含 schema 逐字断言）。
- **plan.json 的 `loops[]` 补齐 `parallel_work_id`**：range 款按 §7 必带、paren 款按 §4.2 语义一并补（plan.db 的 loops 表一直有该列）。串行钉定是纯调度属性（不建边、不改图），plan 里没有它就等于执行器只能并行跑。21 个 `*.plan.json` 金样按新增字段重生成并逐条复核（纯增量，无值变化）。锁 `emit/plan_test.mbt`（R264：range/paren/缺省空串三断言）。
- **`--@loop` 规范形态的 `parallel_work_id` 不再被拒**：SYNTAX §4.2 写的是 `--@loop [名](<VAR>[, '<sep>']) [parallel_work_id="…"] {`，方括号是「可省」标记（与 `[名]` 同惯例）；旧解析把它当字面量，于是**规范写法 `--@loop lp1(i) parallel_work_id="w1" {` 报 `E_LOOP_PARAM`，非规范的 `[parallel_work_id="w1"]` 反而通过**（三方规范形态解析失败 = §8 最高优先级对齐项）。两形态现由同一 `parse_loop_tail_param` 解析，未知/畸形尾仍 fail-closed。锁 `core/scan_wbtest.mbt`（R264：paren 两形态 + range 三形态 + 三条 fail-closed）；变异退回「只认方括号」→ 红 2 条。
- **range 形态的 `parallel_work_id` 不再被静默吞进 `end`**：`--@loop r1 in 1..2 parallel_work_id="w2" {` 只在 `" ["` 处切参数，裸写形态整段落进 `end`——plan 里 `end` = `2 parallel_work_id="w2"`、mode 从 `static` 静默降成 `dynamic`、id 丢失且 rc=0。现按首个空白切参数（`<TAB>` 同样算），range 里多余文本一律 `E_LOOP_PARAM`。锁同上（含 `<TAB>` 分隔断言）。
- **`--@sink` / `--@transform` 的参数表按空白（空格/`<TAB>`）切分**：注解名后本来就允许 `<TAB>`（`is_annotation`），但两个 spec 解析器只切 `" "`——`--@sink pg:t<TAB>mode=bogus` 把 `mode=bogus` 粘在 target 上（mode 未设）并 exit 0，`E_SINK_MODE` / `E_TRANSFORM_PARAM` 全部跳过，而同一输入的**空格写法却被拒**。新增 `split_first_ws` / `split_ws_tokens`（core 内私有）统一切分。锁 `analyze/lint_test.mbt`（R264：空格/`<TAB>` 各两例 + 合法形态仍 clean）；变异改回 `split(" ")` → 红 1 条。
- 文档四联：SYNTAX §7 的 paren 款 loops 补 `parallel_work_id`（追加字段，version 仍为 1）；GRAMMAR_NOTES 新增 §Z；USAGE §2 的 plan 契约与 `--@loop` 段同步；`emit-plan-db` 与 `emit-plan` 的「同内容」口径重新对齐。

### 巡检修复（2026-12-22，R263）
- **`--@var` 块首行条目不再被静默丢弃**：`--@var { x <- 'a' ;` 后接 `--}` 时，块解析从下一行才开始，opener 行 `{` 之后的条目从未绑定——`${x}` 在 lenient 下原样透传且 exit 0（lint 还报 `W_MISSING_ANNOTATION`，看起来像根本没写注解）。现在非行内终结分支先解析 opener 行 `{` 之后的文本；行内终结形态 `--@var { x <- 'a' --}` 与空 opener 两形态零回归。锁 `core/scan_wbtest.mbt`（R263：绑定 + 渲染断言，含两形态对照）；变异删掉 opener 行解析 → 红。
- **`--help` / `--version` 任意位置生效**：此前只在「唯一参数」时处理，交给子命令时被 `flag_honored` 的 command-agnostic 分支接受却从不读取——`emit-sql --help t.vsql` 渲染 SQL 并 exit 0。现在命中即打印 usage / 版本号并 exit 0。锁 `adapters/cli/cli_wbtest.mbt`（R263：`wants_help` / `wants_version` 正反例）；变异置 false → 红。
- **多模板路径 fail-closed**：`emit-sql a.vsql b.vsql` 只渲染 `a` 且 exit 0（`locate_template` 静默跳过后续路径）。新增 `extra_template_error`：未被 flag 消费的 `.vsql` 位置参数 >1 → `more than one template path: …` + usage + exit 2。锁 `adapters/cli/cli_wbtest.mbt`（R263，含 `-o out.vsql` 不计入的对照）；变异置 false → 红。
- **`normalize_source` 成为原始文本的唯一归一入口**：`core.normalize_source`（BOM 只剥前缀 + CRLF→LF，幂等）由 `scan` 复用；CLI 在读取边界归一；`dialect-diff` 报告此前原样嵌入模板文本，BOM 会以 U+FEFF 出现在 ```` ```vsql ```` 之后、CRLF 模板产出混行报告——现已归一（库调用方同样受益）。锁 `dialect/dialect_test.mbt`（R263：报告无 BOM/无 CR + 代码块首行断言）+ `core/scan_wbtest.mbt`（R263：BOM 一次 / 单独 CR 是内容 / 幂等）；变异去掉归一 → 红（BOM/CRLF 相关共 5 条）。
- **`@run` 家族的 RHS 必须单引号**：`@run_pg "SELECT …"` 的双引号不被 `quoted` 判定识别，引号字符留在绑定值里，`run` / `emit-plan` 输出 `SELECT '"SELECT …"'`（非法 SQL，rc=0）。现以 `E_VAR_ENTRY` fail-closed 并指引 `'SELECT …'` 形态，不新增第二种引号语法。锁 `core/scan_wbtest.mbt`（R263：拒绝 + 单引号对照）；变异关掉判定 → 红。

### 巡检修复（2026-12-22，R262）
- **模板首字节的 UTF-8 BOM 不再污染产物**：`core/scan.mbt::scan` 在扫描边界剥掉首个 U+FEFF（与 R260 的 CR 归一同处）。PowerShell 5.1 / 记事本写的 `.vsql` 带 BOM，而 `trim()` 不认 U+FEFF，BOM 会留在第一段 `Raw` 里——`emit-sql` 输出的 SQL 以 `EF BB BF` 开头（部分数据库判语法错误），`plan.json` 的 `statements[].text` 与 `plan.db` 内嵌 BOM，同一模板带/不带 BOM 产出的 plan 不再逐字节相等。只剥前缀：文件中部的 U+FEFF 是内容，原样保留。锁 `core/scan_wbtest.mbt`（R262，含「中部 U+FEFF 是内容」断言）+ `emit/plan_test.mbt`（R262：带 BOM 与不带 BOM 的 plan 逐字节相同）；变异把 strip 条件置 false → 2 条红。
- **`--dialect` 按子命令准入**：`flag_honored` 的 `_ => true` 兜底让 `emit-plan` / `emit-plan-db` / `deps` / `graph` / `lint` / `run` 静默接受 `--dialect`——`emit-plan --dialect pg` 乃至 `--dialect bogus` 都 exit 0 且输出不变（R260 已收口的同一类假绿）。现在只有真正消费它的 `emit-sql` / `dialect` / `dialect-diff` / `preflight` 接受，其余 exit 2 + `option --dialect is not supported by '<cmd>'`。锁 `adapters/cli/cli_wbtest.mbt`（R262）；变异把分支改回 `true` → 1 条红。USAGE 的 flag 矩阵与「通用参数」表同步改口径。
- **诊断只写一行**：`scan_or_die` / `render_or_die` / `read_or_die` / `write_or_die` / `resolve_fragments` / `load_project_severity` / `doctor` / 方言校验都先 `eprintln` 详情再调 `die_*` 打印简短版，于是每处故障两行、用法错误两份 `usage:`。统一由 `diag_at_line` 组一行（`scan error at line N: [CODE] …`），用法错误是「一句原因 + 一次 usage」。锁 `adapters/cli/cli_wbtest.mbt`（R262：`diag_at_line` 单行契约）。
### 巡检修复（2026-12-21，R261）

- **`project.yaml` 首行 UTF-8 BOM 不再吞掉整份配置**：`core/config.mbt::parse_config` 剥离首行 U+FEFF。PowerShell 5.1 / 部分 Windows 编辑器写出的配置首行是 `\u{FEFF}lint:`，`trim()` 不剥 BOM，首个键变成未知的 `"\u{FEFF}lint"`，其下缩进条目（`lint:` severity 覆盖、`dialects` 注册表、`credential_refs`）全部静默丢弃且无诊断——升级后的门禁退回 advisory（fail-open）。锁 `core/config_test.mbt`（R261，2 条；变异把 strip 条件置 false 红 2 条）。
- **扫描错误不可被 severity 覆盖降级**：`analyze/preflight.mbt::preflight_with_severity` 在 `scan_error` 非空时直接返回 base——`lint:` 块只作用于 lint findings。此前 `E_BLOCK_UNMATCHED: warning` 能把语法错误降成 warning，让刚被扫描器拒绝的文档 `ok=true` exit 0（门禁 fail-open）。锁 `tests/w3_golden_test.mbt`（R261，2 条：扫描错误不可降级 + lint finding 仍可覆盖的对照；变异去掉 early return 红 1 条）。
- **裸 `$X` 不算渲染引用**：`core/render_guard.mbt::render_sites` 不再把 `$X` 计入 refs（渲染器对裸 `$` 只写字面量，见 GRAMMAR_NOTES §4 2026-12-02 裁定）。此前 `--@render none` 会对合法 SQL 里的 PG 位置参数 `$1` / 美元引用 `$tag$ … $tag$` 报 `E_RENDER_GUARD` 硬错；`${X}` 与日期表达式 `{run_date±N}` 的守卫口径不变。锁 `core/core_test.mbt`（R261，边界语料新增 `$a`/`$1`/`$2`/`$tag$` + 端到端 1 条；变异恢复 `push_ref` 红 2 条）。

### 巡检修复（2026-12-21，R260）

- **`run_week&K` / `run_month&K`（无偏移）恢复为合法日期表达式**：`core/datefmt.mbt::parse_date_expr` 的单日期分支要求 `week`/`month` 必须带 `[+-]N` 才收，`vsql_syntax §3` 的 `([+-]N)?(&K)?` 两组本就都可省，求值器也早已按 `spec.wd` 解算。结果 `run_week&1`、`run_month&15` 被判 `InvalidExpr`：lenient 渲染留占位符、strict 渲染报 `E_DATE_EXPR`。现按 `has_off || be != 0 || wd != -1` 判「是否定型」，裸 `run_week` / `run_month` 仍拒。锁 `core/datefmt_test.mbt`（R260，含 `&0/&8/&32` 仍非法的边界断言）。
- **plan 的 `saves[].path` 统一 POSIX**：`emit/plan.mbt::build_plan` 新增 saves 归一（R253 只归了 `template` / `segments[].key`）。`--@save out\daily\a.sql` 从 `"path": "out\\daily\\a.sql"` 修正为 `out/daily/a.sql`，同一模板在 Win/Linux 下 plan.json / plan.db 逐字节一致；CLI 自身写盘仍用 `doc.saves` 原样路径。锁 `emit/plan_test.mbt`（R260）。
- **CLI flag 按子命令准入 + 渲染口径统一**：新增 `flag_honored` 表——`emit-plan --expand-loops`、`emit-sql --db`、`deps --json` 等「接受但从不读取」的组合由静默 no-op 改为 stderr + usage + exit 2（R247 未知 flag 门同口径）。同时 `dialect` / `emit-plan(-db)` / `deps` / `graph` / `lint` 统一经 `render_with_flags` 取 `--date` / `--render-mode`：`dialect --date 20260101` 由输出未渲染的 `${run_date}` 改为与 `emit-sql --date` 逐字节一致，`dialect --render-mode strict` 由 exit 0 变为 `E_VAR_UNDEFINED` exit 1。锁 `adapters/cli/cli_wbtest.mbt`（R260，两条：准入门矩阵 + 共享渲染助手）。
- **CRLF 输入在 scan 边界归一为 LF**：`core/scan.mbt::scan` 逐行剥掉一个行尾 `\r`。此前 `\r` 混进 `Raw`/SQL 段，同一模板用 CRLF 与 LF 会产出不同的 `statements[].text` 与 emit 输出（AGENTS §7.3 要求 plan_hash / 金样逐字节比对以 LF 为准）。锁 `core/scan_wbtest.mbt`（R260）。


- **`emit-plan-db` 子命令**：plan 同内容 sqlite 视图（`__plan_meta`/`vars`/`loops`/`checks`/`statements`/`saves`/`segments` 七表脚本，§2 输出契约——apply 即得 plan.db）。
- **lint/preflight severity 接线**：模板同目录 `project.yaml` 的 `lint:` 块升降级（`W_UNCOVERED_DEP: error` 后 `lint`/`preflight` 退出 1）；非法 level（`Error`/`err`/空值/缺冒号）一律 `E_RUN_CONFIG` fail-closed。
- **`credential_refs` 凭据引用解析**：dialect 内 `*_ref` 收集（键名 `<dialect>.<key>` 保序）+ `env:`/`file:` 前缀校验（明文/空值 `E_RUN_CONFIG`）——§13 凭据只引用约束首次进 parse_config。
- **CLI 加固**：`emit-plan-db` 入 `is_known_command` 白名单 + doctor 自检项（meta+vars+segments 三锚点）；R247 flag 白名单延续。

### 巡检修复（2026-12-21，R259）

- **渲染守卫补收单花括号日期算术**：`core/render_guard.mbt::render_sites` 对 `{X}` 只收标识符，`{run_date-1}` 因此逃过 `--@render none` / `vars=` 断言——而渲染层对同一形态真求值（`--date 20260101` 输出 `20251231`），「声明不渲染」的段静默被替换（与 R258 的 lint 缺口同族、另一调用点）。收集条件改为 `is_ident(X) || is_date_expr(X)`。锁 `core/core_test.mbt`（R259，2 条：`--@render none` 报 `E_RENDER_GUARD` + 同段 `auto` 渲染出 `20251231` 的对照断言；变异退回 `is_ident` 红 2 条）。
- **`lint:` 块 severity 覆盖 fail-closed**：`core/config.mbt::parse_config` 旧实现对非法 level 静默丢弃整条覆盖——`W_DANGEROUS: Error`（大小写错）/ `W_DANGEROUS:`（空值）/ 缺冒号行都「看起来升级了 severity，实际仍是 warning」，门禁假绿（与 BUG-48 的「配置静默丢注册」同族）。现改为 `E_RUN_CONFIG` 显式拒绝，level 先剥行尾注释再判定（`error  # note` 仍合法）。
- **`pad_left`/`pad` 的 3 参形态**：`core/strfunc.mbt` 只接受 `(s, w)`，文档（USAGE「补齐」一行）未声明填充字符，本轮不改行为；已在 USAGE 标注实参形态，避免按 3 参调用时被静默透传。

### 巡检修复（2026-12-21，R258）

- **静态展开循环体继承渲染参数**：`expand_loops` 的 static 分支原先只传位置参数，迭代体按 `Lenient` + 无基准日渲染——`--expand-loops --date` 在循环体内被丢弃（`{run_date}` 原样透传），`--render-mode strict` 也不再拦截未绑定变量。锁 `core/core_test.mbt`（R258，2 条；变异删 `mode~/base~` 两条红）。
- **lint 补报单花括号日期算术**：`{run_date-1}` 不是标识符，旧扫描只收标识符形态的 `{X}`，于是渲染层会求值、执行层会 `E_DATE_UNBOUND` 的形态恰是 lint 沉默的形态。锁 `analyze/lint_test.mbt`（R258，含 `{0}` 不误报断言；变异退回 `is_ident` 红 1 条）。
- **`graph`（mermaid）标签转义**：表名含双引号（PG/Spark `"a""b"` ≙ `a"b`）时不再输出非法 `["a"b"]`，改写 mermaid 实体 `#quot;`。锁 `tests/w3_golden_test.mbt`（R258；变异令转义早退红 1 条）。
- **`emit_dot` 与 `emit_mermaid` 同源**：不再按清洗后 id 去重（`a.b` 与 `a_b` 曾塌成一个节点并留 `a_b -> a_b` 自环），改用两遍式冲突消解 + 标签转义（`\`、`"`）。锁 `tests/w3_golden_test.mbt`（R258，2 条；变异退回单遍 id 红 1 条）。
- **plan.db 同源用例自相矛盾**：`tests/w2_golden_test.mbt` 传 `t.vsql` 却断言脚本含 golden 路径（不可能通过，且从未被编进测试二进制）；改为传被测模板路径，重编后转绿。

### 巡检修复（2026-12-21，R257）

- **PG 改写多列分区**：`PARTITION (dt='x', region='y')` 由 `WHERE dt='x', region='y'`（非法 SQL）修正为 `AND` 连接；表名后多空格同样识别分区子句。锁 `dialect/dialect_test.mbt`（R257，变异 `AND`→`,` 红 1 条）。
- **PG 改写前导注释**：`INSERT OVERWRITE` 上方有 `--` / `/* */` 注释时不再整体跳过改写（原先 Spark 语法静默漏进 PG 产物、exit 0）。锁 `dialect/dialect_test.mbt`（R257，变异去掉 trivia 剥离红 1 条）。
- **`dialect-diff` 与 `@emit.emit_sql` 改用 `transform_document`**：多语句模板的 postgres 段落不再只改首条（报告不再展示非法 PG）。锁 `dialect/dialect_test.mbt` / `emit/emit_test.mbt`（R257）。
- **config 区块头识别**：`dialects:  # 注释` / `dialects :` 不再丢方言注册；`dialects: pg` 这类带非空值的区块头改为 fail-closed。锁 `core/config_test.mbt`（R257，4 条）。
- **`--@check` 解析码接入 lint/preflight**：未知选项 / 非整数取值 / 不兼容组合不再静默通过闸门。锁 `analyze/lint_test.mbt`（R257，2 条）。

### `--@var` 字符串函数（R232–R238）

- `--@var` 块内 `NAME <- func(args)` 支持 bind 期字符串函数求值，参数可为单引号字面量、已绑定变量或嵌套调用（引号内逗号/括号不参与切参）。覆盖 `upper/lower/trim/ltrim/rtrim/length/replace/split/concat/format/sprintf/join/pad/pad_left/pad_right/repeat/substr/contains/startswith/endswith/indexof/count`；语义与函数清单见 `USAGE.md` / `docs/GRAMMAR_NOTES.md §G`，金样 `tests/golden/project/365_strfunc.{vsql,sql}`。
- 未识别函数名 / 参数不匹配 / 括号不配对按 lenient 语义原样透传（保留 runtime 函数如 `get_months(...)` 的下沉能力），不阻断编译。
- 巡检修复（2026-12-17）三处真实缺陷并加回归锁：① 引号内右括号（`concat('abc)', 'x')`）被误计入括号深度致配对失败；② `substr` 负长度/起点越界致切片端点倒置（曾静默返回错值，native 有 panic 风险）；③ 自引用变量（`A <- upper(A)`）因递归深度未递增而无限递归。锁在 `core/strfunc_wbtest.mbt`、`core/strfunc_test.mbt`。
- 巡检修复（2026-12-18，R239）：整型参数越界不再回绕——`str_parse_int` 先比后乘，`repeat('ab','4294967297')` 由静默产出 `ab` 改为显式 `BadArg`；锁 `core/strfunc_test.mbt`。

### 区块单节点 / plan 文本边界（R240–R241）

- `analyze/sqltext.mbt`：`--@block … { … --}` 与 `--@loop … --@endloop` / `--@loop … { … --}` 整块作为**单节点**切分，体内顶层 `;`、空行不再切段；`--}` / `--@endloop` 终结行不再成为独立语句（旧行为会在 plan 里留下幽灵 `--@endloop` 节点）。
- `emit/plan.mbt`：`stmt_text` 按语句块自身的 `[start,end]` 行界取文本，不再「扫到下一个空行」——旧实现会把下一条语句的文本重复并入上一条（金样 `109_plan_dollar_passthrough` 曾出现双份文本）。
- 单行区块形态（`--@block b { SET x=1; --}` / `SELECT 1 --}`）不再被误判为「纯注解」整块丢弃：先剥行尾 `--}` 再分类，`--@var` 块体仍按注解处理（其正文是 `<-` 表达式，不是 SQL）。
- 金样 `105b_plan_loops_paren` / `109_plan_dollar_passthrough` 同步为单节点口径；回归锁在 `analyze/analyze_test.mbt`（4 条：内联终结、单行 block、终结行非语句、块内空行）。

### 巡检修复（2026-12-18，R242）

- `--@loop` 上限判定改为 Int64 计数 + 整数形状识别：旧实现用只收数字的 Int32 解析器，负下界（`-1..1000000`，100 万实例）整段跳过 `E_LOOP_LIMIT`，溢出字面量（`0..4294967296`）回绕成 1 实例并被标为 `static`——`--expand-loops` 会试图展开 42 亿次。现在两种都正确报 `E_LOOP_LIMIT` / 降级 `dynamic`；锁在 `core/scan_wbtest.mbt`、`analyze/lint_test.mbt`。
- `--@var` 引号字面量中的 `;` 不再切分条目（`A <- 'x;y'` 是一个条目；此前块式与内联式都报 `E_VAR_ENTRY`），且条目按整段子串切分：旧的逐字符重建会拆散代理对，含 emoji / 生僻字的变量值被静默丢弃。锁在 `core/scan_wbtest.mbt`。
- plan 的 legacy check `target` 保留非 BMP 字符：`emit/plan.mbt` 的 `split_words` 同样改为整段切分，`--@check 表😀 > 0` 不再把 target 截成 `表`（`spec` 原本完整，两字段互相矛盾）。锁 `emit/plan_test.mbt`。

### 巡检修复（2026-12-19，R243）

- `join(list, sep)` 参数不再用反：`list` 按 `split` 的逗号列表语义切分，再用 `sep` 拼接；`join('a,b', ';')` 由错误的 `a,b` 修正为 `a;b`。锁 `core/strfunc_test.mbt`。
- `substr` 超大长度不再 Int32 回绕：先把 `len` 钳到「起点到串尾」的余量再相加，`substr('abc','1','2147483647')` 由空串修正为 `bc`（`start=0` 时为整串）。锁 `core/strfunc_test.mbt`。
- `format`/`sprintf` 模板文本改为整段复制：逐字符重建会丢弃非 BMP 字符，`format('😀{0}', 'x')` 由 `x` 修正为 `😀x`；未闭合 `{` 的剩余文本同样原样保留。锁 `core/strfunc_test.mbt`。

### 巡检修复（2026-12-19，R244）

- CLI 首个参数位的 `--date` / `--db` / `--render-mode` 不再被忽略：三个 flag helper 与 `dialect_flag` 对齐，统一从 index 0 起扫（`rest` 本就是子命令后的 argv）。`emit-sql --date 20260101 t.vsql` 现在会按基准日求值，`run --db x.db t.vsql` 不再丢库。锁 `adapters/cli/cli_wbtest.mbt`。
- `--@loop` 字面量界溢出 Int32 不再回绕成 `static`：`parse_int_lit` 先比后乘，超界返回 `None` → `dynamic` 透传；`--@loop i in 4294967297..4294967297 --expand-loops` 由静默展开 `1` 修正为原样保留。锁 `core/scan_wbtest.mbt` / `core/core_test.mbt`。
- check 选项值保留非 BMP 字符：`core/check_parse.mbt` 的 `split_words` 改整段切分，`--@check need=表😀` 不再被截成 `表`（plan `opts.need` 与 `spec` 一致）。锁 `core/check_parse_test.mbt`。
- 日期表达式偏移/计数溢出 Int32 不再静默回绕：`take_signed` / `take_int` 走 `parse_int_checked`，`run_date+4294967297` 由「等同 +1」改为 `InvalidExpr`（lenient 透传、strict 报错）。锁 `core/datefmt_test.mbt`。

### 巡检修复（2026-12-20，R245–R247）

- 反引号表名不再被截断：`analyze/deps.mbt::table_token` 把反引号区间整体消费（任意字符），`strip_backticks` 改整段子串复制；`FROM `t😀x`` 的血缘表名由 `t`（会与真实表 `t` 撞名）修正为 `t😀x`，`FROM `表😀`` 由「无 deps」修正为正常命中。点分名 `库`.`表😀` 仍按段拼接。锁 `analyze/deps_test.mbt`（R245）。
- 语句切分不再被字面量/注释误导：`analyze/sqltext.mbt` 新增 `strip_line_comment`（引号内的 `--` 不算注释）并按 code 判定边界，要求 `depth==0` 且 `in_squote` 为假——① 多行字面量里的 `;`（`SELECT 'a;` 换行 `b' AS x;`）不再劈成两条；② `SELECT 1; -- 注释` 的终止符不再被注释挡住（此前与下一条合并）；③ 注释里的撇号（`-- don't`）不再污染引号状态。锁 `analyze/analyze_test.mbt`（R246，3 条）。
- CLI 不再静默吞 flag：新增 `cli_flag_error` 白名单校验，`--dtae` / `--nope` / `--render-mode strcit` / `--date 20261301` 一律 stderr + usage + exit 2（此前全部 rc=0 且输出未渲染模板），与 R198 未知子命令门同口径。锁 `adapters/cli/cli_wbtest.mbt`（R247）。
- 基准日解析严格化：`core/datefmt.mbt::parse_base` 校验 8 位全数字、10 位 `-` 分隔且三段全数字，`--date 2026/12/03` 不再被接受；新增 `core.is_valid_base_date` 供 CLI 前置校验。锁 `core/datefmt_test.mbt`（R247）。
### 巡检修复（2026-12-20，R249）

- **字符串函数改用字符（码点）坐标**：`core/strfunc.mbt` 的 `length` / `substr` / `indexof` / `pad` / `pad_left` / `pad_right` 从 UTF-16 码元口径改为 Unicode 码点口径——`length('😀')` 由 `2` 修正为 `1`，`substr('😀abc','0','1')` 由空串（切出孤立代理项后被静默丢弃）修正为 `😀`，`substr('😀abc','1')` 由 `""` 修正为 `abc`，`indexof('😀a','a')` 由 `2` 修正为 `1`，`pad('😀','3')` 由 `0😀` 修正为 `00😀`。锁 `core/strfunc_test.mbt`（R249，8 断言）。
- **行式 `--@var` 的 value 含 `{` 不再吞掉语句切分**：`analyze/sqltext.mbt::region_opens` 只把 `--@var {` 认作区块头，`--@var payload {"a":1}` / 拼错的 `--@var: …` 不再被当作区块开启，后续 `;` 恢复切分（此前整份文件并成一个 plan 节点、`emit-plan` 只出 1 条 statement）。锁 `analyze/analyze_test.mbt`（R249，2 条）。

### 巡检修复（2026-12-20，R255）

- **`split_statements` 认双引号标识符与块注释**：`core/split.mbt` 只跟踪单引号与 `--` 行注释，双引号标识符（PG/Spark 可合法含 `;`，如 `"a;b"`）与 `/* keep ; inside */` 内的 `;` 都被当顶层切分点——`emit-sql --dialect postgres` 实测把标识符断成两行并拆开块注释，SQL 静默损坏且 exit 0。现增加 dquote（`""` 转义）与跨行块注释状态。锁 `core/core_test.mbt`「split_statements: double-quoted identifiers and block comments (R255)」、`dialect/dialect_test.mbt`（R255）。
- **`emit-sql --dialect postgres` 保持 identity**：CLI pg 分支旧实现自行 split+re-join，无需改写的文档也会丢空行（`SELECT 1;\n\nSELECT 2;\n` → 单 `\n`），与 `transform_document` 的「identity 必须保持 identity」契约冲突。改调 `@dialect.transform_document`（单一真源），删除本地 `join_lines`。锁 `adapters/cli/cli_wbtest.mbt`（R255）。
- **deps 认双引号表名 + CTE 别名不算表**：`table_token` 遇 `"` 立即止步，`FROM "ods"."t"` 产出零依赖边（静默血缘丢失）；`WITH c AS (...) ... FROM c` 把别名报成 read 边（幽灵节点，金样 117 曾锁住）。现支持双引号（`""` 转义、成对引号折叠为一个）、双引号内关键字跳过，并解析前导 WITH 的 CTE 别名过滤 from/join 边。锁 `analyze/deps_test.mbt`（R255）；金样 `117_plan_cte.plan.json` 删除 `base` 幽灵边（人工审计：diff 仅此一条）。

### 巡检修复（2026-12-20，R254）

- **单行 `--@block` 块体切分错位 8 字符**：`core/scan.mbt` 的单行内联分支里 `brace` 是 `rest`（`trimmed[8:]`）内的下标，却被拿去切 `trimmed`，块体因此变成 `lock b1 { SET x = 1;`——`emit-sql` 把垃圾文本当 SQL 渲染、`emit-plan` 对 1 行源码产出 3 条幽灵语句并把同一行输出三次。改为从 `rest` 切块体，并把内联区块归一成「头部 / 块体 / `--}`」三段，每段只输出一次。锁 `core/core_test.mbt`「block: inline form renders the body once (R254)」。
- **单行 `--@loop … { body --}` 被整体吞进 `end`**：loop 分支只剥行尾 `{`，内联块体被拼进范围文本（`end = "2 { SELECT … --}"`），字面量范围被误判为非字面量（`mode=dynamic`）、`end_line` 停在 -1、`doc_segs` 里没有 loop 段。改为与内联 `--@block` 同口径归一（头部 / 块体 / `--}`），`1..2` 恢复 `mode=static` 且可 `--expand-loops`。锁 `core/core_test.mbt`「block loop: inline body keeps a literal range and one loop node (R254)」。
- **终结符行尾的 SQL 被渲染两次**：`SELECT 2; --}` 的块体作为独立 `Raw` 抽出后，终结段仍以整行原文为 raw，`emit-sql` 输出两遍该语句（下游执行两次）。SQL 非空时终结段 raw 只承载 `--}`。锁 `core/core_test.mbt`「block: SQL before --} is rendered once (R254)」。
- **语句切分状态机补双引号与块注释**：`analyze/sqltext.mbt::scan_line`（替代 `strip_line_comment` + `scan_line_state`）同时跟踪单引号、双引号标识符与可跨行的 `/* … */`；`"a--b"` 的破折号与 `/* don't */` 的撇号不再改动状态（此前这两种输入会漏掉下一条语句的 `;`，plan 节点与 deps 静默合并）。锁 `analyze/analyze_test.mbt`（R254，3 条）。

### 巡检修复（2026-12-20，R251–R253）

- **MCP / playground / 按段 `--@dialect` 逐语句改写（R251）**：`adapters/mcp/mcp.mbt::run_emit`、`adapters/playground/playground.mbt::vsql_emit`、`dialect/render.mbt::render_dialect` 旧实现把整份文档交给 statement-level 的 `transform_statement`，多语句时只有首条 `INSERT OVERWRITE` 被改写成 DELETE+INSERT（与 R250 的 CLI 缺口同类、未覆盖路径）。新增 `dialect.transform_document`（按 `@core.split_statements` 逐条改写，无改动时逐字节原样返回），三处统一改用。锁 `dialect/dialect_test.mbt`（R251，2 条）。
- **deps 分区值不再被逗号/右括号切碎（R252）**：`analyze/deps.mbt::extract_partition_specs` 旧实现用纯数括号的 `until_close` + `inner.split(",")`，`PARTITION (label='a,b')` 报成 `label=''a`、`PARTITION (label='a)b')` 同样被截断（plan.json 的 `partitions[]` 与 deps 文本同时失真）。`until_close` 改引号感知（`''` 转义）+ 括号配对，新增 `split_partition_pairs` 按顶层逗号切分。锁 `analyze/deps_test.mbt`（R252）。
- **`CREATE` 修饰词不再被当表名（R252）**：`create_target` 的可选关键字表扩充为 `EXTERNAL / TEMPORARY / TEMP / TRANSIENT / GLOBAL / LOCAL / UNLOGGED / MATERIALIZED / VIEW`，`CREATE EXTERNAL TABLE ext_t` 由 `write EXTERNAL` 修正为 `write ext_t`，`CREATE VIEW v1` 由 `write VIEW` 修正为 `write v1`。锁 `analyze/deps_test.mbt`（R252）。
- **deps 关键字扫描跳过字面量与注释（R252）**：`find_all_words_in` 不再在单引号字符串与 `--` 行注释里匹配 `from` / `join` / `insert` / `create`；`SELECT 'from fake_tbl' AS x;` 由「幽灵读表 fake_tbl + full_table_scan」修正为无依赖。锁 `analyze/deps_test.mbt`（R252）。
- **plan 路径统一 POSIX 形态（R253）**：`emit/plan.mbt::build_plan` 新增 `posix_path`，Windows 下 `emit-plan temp\p.vsql` 不再写出 `"template": "temp\\p.vsql"`（`segments[].key` 同源），同一模板在 Win/Linux 上 plan.json 逐字节一致（AGENTS §7.2 / 再渲染等性）。锁 `emit/plan_test.mbt`（R253）。

### 巡检修复（2026-12-20，R250）

- **PostgreSQL `INSERT OVERWRITE` 改写的 PARTITION 子句保留大小写**：`dialect/postgres.mbt::rewrite_insert_overwrite` 旧实现从 `stmt.to_lower()` 副本切 PARTITION 子句，`PARTITION (region='EU-West')` 被改写成 `DELETE ... WHERE region='eu-west'`（删错分区、列名也被小写）。改为从原始 `stmt` 切片。锁 `dialect/dialect_test.mbt`（R250，大小写用例）。
- **PARTITION 闭合括号改引号感知**：旧实现取首个 `)`，`PARTITION (label='a)b')` 被截断成 `WHERE label='a` 并把后半截 `INSERT` 拼坏（产出非法 SQL）。新增 `closing_paren`（括号配对 + 跳过 `''` 转义的单引号字面量）。锁 `dialect/dialect_test.mbt`（R250，引号内 `)` + `''` 转义）。
- **多语句模板逐条改写**：`adapters/cli/cli.mbt::emit_sql_with_dialect` 旧实现把整份渲染文本一次交给 statement-level 的 `transform_statement`，多语句里只有首条 `INSERT OVERWRITE` 被改写、其余原样透传成非法 PG 语法。改为 pg 分支按 `@core.split_statements` 逐语句改写再拼回（单语句保持原字节路径）。锁 `adapters/cli/cli_wbtest.mbt`（R250）。

### 巡检修复（2026-12-20，R248）

- **历史日期解码修正**：`core/datefmt.mbt::civil_from_days` 把闰年修正项写成 `yoe / 36524`（应为 `yoe / 100`），凡 year-of-era ≥ 100 的日期都提前最多 3 天——`--date 19991231` 输出 `19991228`、`19600101` 输出 `19591229`。现有 2026 夹具因 `yoe = 26` 两个除数同为 0 而漏检。锁 `core/datefmt_test.mbt`（R248，历史基准 + 跨年 +1）。
- **1970 年前 ISO 周修正**：`iso_week` 的 `(z + 3) % 7` 在负日序上取模为负，`run_week` 被判 `InvalidExpr`，`run_week_begin` / `run_week_end` 按错误锚点计算（1969-12-27 周六的"周一"算成 12-28）。改为先把余数归一到 0..6。锁 `core/datefmt_test.mbt`。
- **`--@after` 目标保留非 BMP 字符**：`core/scan.mbt::split_comma` 不再逐码元重建，`--@after 表😀.vsql#1` 由 `表.vsql`（指向不存在的文件）修正为完整文件名；`[...]` 段列表与多目标逗号切分不变。锁 `core/core_test.mbt`。
- **MCP JSON 输出保留非 BMP 字符**：`adapters/mcp/mcp.mbt::json_escape` 改为按码点转义，`表😀x` 不再被丢成 `表x`。锁 `adapters/mcp/mcp_test.mbt`。

### 巡检修复（2026-12-16）

- `--@loop ... {` 块式头部的 `{` 不再混入范围文本：`end` 保持 `2`、`mode` 正确判为 `static`，`--expand-loops` 恢复编译期静态展开（此前静默失效）；`core_test.mbt` 增回归锁。
- CLI usage 门（R198）：首参既非已知子命令、也非 `.vsql` 路径或 `-` 选项时退出 2。此前拼错的子命令（如 `lnt`）会被静默当成 `emit-sql` 并 rc=0 输出 SQL，CI 假绿；`cli_wbtest.mbt` 锁住白名单。
- `adapters/cli/sqlite_ffi.wasm-gc.mbt` 已实际落仓：wasm-gc 目标此前缺 sqlite FFI 桩，`moon test --target all` 编译失败（`run_eval` unbound）；四后端现已全绿。
- 文档即事实：README `--@sql` 行改为段命名并补 `--@include`，子命令数 8→10；USAGE 退出码细化为 1/2/3、Node 说明统一为随包 cli.js 18 LTS+；`core/scan.mbt` 头注释同步；清理重复测试夹具子目录与 Spark/metastore 等过期临时残留。
`v0.1.1` 发布之后的仓库变更，**尚未**发布到 mooncakes.io（下次发布需把 `moon.mod` 的 version 递增到 0.1.2）。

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
