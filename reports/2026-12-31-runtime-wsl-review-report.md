# runtime/jvm 真库复核报告（R293 / fist-mbt T0r46）

- 日期：2026-12-31｜执行者：openseek｜fist-mbt 任务：T0r46（已发布/认领）
- 基线：`6d92945`（v0.1.8 + docs 回填后）
- 范围：`runtime/jvm/`（jvm-runtime 实验骨架）与 `runtime/jvm/acceptance/`；编译器本体不变（仍只产 plan，R1/R2 不变）。

## 寻虫（发现）

利用本机 WSL（Ubuntu 22.04.5，javac 17、Spark 3.5.1 `spark-sql`、node）与主机数据库（PostgreSQL 18.1@5432、Oracle@1521 FREEPDB1、SQL Server 1433 端口可达；MySQL 无服务）实跑复核，发现：

1. **验收源编译失败（阻断）**：`acceptance/JsonMiniTest.java` 6 处 `check(...)` 缺右括号（31/35/41/51/52/61），`run_all.ps1` 全量 javac 必然失败；且 `JsonMini` 为包私有，默认包测试引用它另致 10 处编译错误。仓库文档中的“5 目标 3 用例通过”来自旧环境，当前 HEAD 的验收程序实际编不过。
2. **JsonMiniTest 测试数据错误**：嵌套用例输入 `{"a":{"b":[...]}}` 却把 `a` 强转 `List`，首跑 `ClassCastException`。
3. **SparkExec 丢弃非数字字符串取值**：`parseSparkOutput` 只接受数字/负号开头行；实测 `spark-sql -f` stdout 是裸值行（`42`/`asia`/`NULL`/`hello world`；日志走 stderr ~1.1KB），字符串列值被当噪音丢弃；同时 `evalViaCli` 先 `readAllBytes` stdout 再读 stderr 存在管道写满死锁风险。
4. **Pg/MySQL 验收非幂等**：README 写“幂等:先 DROP 旧表再建”，实际用 `CREATE TABLE IF NOT EXISTS` + 无条件 INSERT，二次运行 `multi=42,42` 会失败（或与文档不符）。
5. **SqlServer 验收忽略密码参数 + 脚本阻断 Windows 认证**：`SqlServerAcceptance` 注释称 `[sa密码]` 但代码恒走 `integratedSecurity=true`；`run_all.ps1` 在密码为空时直接 `continue`，Windows 认证分支不可达。
6. **VsqlRuntime 提示过期**：`PENDING` 仍列已实现的 plan 解析/JDBC 核/CLI 接线/3 用例。

## 修复（改动）

- `runtime/jvm/acceptance/JsonMiniTest.java`：补 6 处右括号；嵌套用例 JSON 改为 `{"a":[1,2,{"c":true}]}`。
- `runtime/jvm/src/main/java/vsql/runtime/JsonMini.java`：`JsonMini` 与 `parseObject` 改 `public`。
- `runtime/jvm/src/main/java/vsql/runtime/SparkExec.java`：`parseSparkOutput` 改为“去行尾 CR 后非空且非 `NULL` 的行即数据行”（保留字符串/日期等任意单列值）；`evalViaCli` 将 stderr 重定向到临时文件后再 `waitFor`，消除死锁风险并保留失败信息。
- `runtime/jvm/acceptance/SparkAcceptance.java`：补字符串列断言（`SELECT note ...` == `acceptance`）。
- `runtime/jvm/acceptance/PgAcceptance.java`、`MysqlAcceptance.java`：`DROP TABLE IF EXISTS` + `CREATE TABLE` 幂等；支持 `VSQL_PG_URL` / `VSQL_MYSQL_URL` 覆写。
- `runtime/jvm/acceptance/OracleAcceptance.java`：支持 `VSQL_ORACLE_URL` 覆写。
- `runtime/jvm/acceptance/SqlServerAcceptance.java`：传密码 → SQL 认证（sa）；不传 → integratedSecurity；支持 `VSQL_SQLSERVER_URL` 覆写。
- `runtime/jvm/acceptance/run_all.ps1`：sqlserver 分支不再因密码为空 continue：有密码走 sa、无密码走 Windows 认证。
- `runtime/jvm/src/main/java/vsql/runtime/VsqlRuntime.java`：类注释与 `PENDING` 更新为剩余 W8 项（musl CLI 内嵌 jar、SparkExec Java SparkSession 路径、MySQL 复跑）。
- 文档/记录：`docs/acceptance/20261231-runtime-wsl.md`（新）、`runtime/jvm/README.md`、`runtime/jvm/acceptance/README.md`、`README.md`、`docs/acceptance/20261229.md`、`docs/competition/项目申报书.md`、`CHANGELOG.md`（[Unreleased] R293）、`memory/bugs.md`（BUG-149/150/151）、`memory/thinking.md`。

## 打磨

- 验收程序统一支持部署侧 URL 环境变量覆写（密码不再硬编码在代码里；缺省保持既有本地测试约定）。
- `VsqlRuntime` doctor 输出不再宣称已实现项为 pending；记录文件把“未验证/未复跑”边界写清（SQL Server 未验证、MySQL 未复跑、Spark Java SparkSession 路径仍 TODO、musl CLI 内嵌 jar 未做）。
- WSL 复核用一次性 PostgreSQL 集群（`initdb --auth=trust` 到 `/var/tmp/vsql-rt`，port 5433，测试后停止），不触碰系统集群与仓库外持久配置。

## 验证

WSL Ubuntu 22.04.5（kernel 6.6.87.2-microsoft-standard-WSL2，javac 17.0.21.1，Spark 3.5.1）：

- `javac -encoding UTF-8 -d build src/main/java/vsql/runtime/*.java acceptance/*.java` → rc=0
- `JsonMiniTest: pass=15 fail=0`、`PlanJsonTest: pass=26 fail=0`
- PostgreSQL 14.25（WSL 一次性集群 @5433）：`PgAcceptance` ×2 → 两次 `eval-value=42 multi=42` / `PG_ACCEPTANCE_OK (3 cases: DDL/DML/eval)`（幂等）
- PostgreSQL 18.1（主机 @5432）：`PgAcceptance` → `eval-value=42 multi=42` / `PG_ACCEPTANCE_OK`
- Oracle（主机 @1521 FREEPDB1，ojdbc11 23.9.0.25.07）：`OracleAcceptance 123456` → `eval-value=42` / `ORACLE_ACCEPTANCE_OK`
- Spark 3.5.1（WSL `spark-sql` CLI）：`SparkAcceptance` ×2 → 两次 `eval-value=42 string=acceptance` / `SPARK_ACCEPTANCE_OK (3 cases: DDL/DML/eval)`
- 端到端：`VsqlRuntime --cli <node cli.js 包装> --file select42.vsql --exec-url jdbc:postgresql://127.0.0.1:5433/postgres?...` → `plan loaded (445 bytes)` → `version: 1` / `statements: 1` / `segments: 1` → `exec dialect: pg` → `exec[1]> 42` → `exec done: 1 statement(s)` exit 0
- SQL Server（主机 @1433）：端口可达，`SqlServerAcceptance 123456/sa/password` 均 `用户 'sa' 登录失败`（无可用口令；Windows 集成认证需 Windows JVM + auth DLL，WSL 无法跑）→ **未验证**，仅验证了代码路径与端口连通性
- MySQL：WSL/主机无 3306/3307 监听、无 mysqld、无本地镜像 → **未复跑**

## 清整

- 临时脚本与 `temp/e2e/*` 仅用于本轮验证，提交前删除；`/var/tmp/vsql-rt` 在 WSL 内可留作复跑缓存（不入仓）。
- 记录/台账：`docs/acceptance/20261231-runtime-wsl.md`、`reports/2026-12-31-runtime-wsl-review-report.md`（本文件）、`memory/bugs.md`（BUG-149/150/151）、`memory/thinking.md`（R293）、`CHANGELOG.md`（[Unreleased]；R293 未随 v0.1.8 发布，v0.1.8 已于 2026-12-31 发布到 mooncakes）。
- 提交与 CI：`bbed5aa` 已推送 GitHub/GitCode main；GitHub Actions run `52974178128` conclusion success。
- fist-mbt T0r46：claim → execute → run_check(passed) → submit → verify(docs_check，状态已完成；首轮因“建议入档位置”段头缺失被 docs_check 打回，补齐后通过)。
