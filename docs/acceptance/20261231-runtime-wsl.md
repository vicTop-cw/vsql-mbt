# 2026-12-31 runtime/jvm 真库复核记录（WSL + 本机数据库）

> 范围：`runtime/jvm/`（实验性 jvm-runtime，执行侧）与 `runtime/jvm/acceptance/` 验收程序。
> 编译器本体仍只产出 plan（R1/R2 不变）；本记录只报告当次实测结果，未跑通/未复跑的目标明确标注。

## 1. 环境

- 日期：2026-12-31｜主机 Windows + WSL Ubuntu 22.04.5 LTS（kernel `6.6.87.2-microsoft-standard-WSL2`，x86_64）
- 工具链：WSL `javac 17.0.21.1` / `java 17`、`node`（PlanEmitter 的 CLI 包装，跑真实 `adapters/cli/cli.js`）、Spark 3.5.1（`/usr/local/bin/spark-sql`）；JDBC 驱动从 Maven Central 取：postgresql 42.7.4、ojdbc11 23.9.0.25.07、mssql-jdbc 12.8.1.jre11。
- 数据库：
  - WSL 内**一次性 PostgreSQL 14.25 集群**（`initdb --auth=trust` 到 `/var/tmp/vsql-rt/pgdata`，port 5433；测试后已停止；未改动系统 `/var/lib/postgresql` 集群）。
  - 主机 PostgreSQL **18.1**（x86_64-windows，port 5432，经 WSL `127.0.0.1` 可达）。
  - 主机 Oracle（port 1521，服务名 `FREEPDB1`，经 WSL 用 ojdbc11 直连）。
  - 主机 SQL Server（port 1433，TCP 可达）。
  - WSL Spark **3.5.1**（`spark-sql` CLI 子进程路径）。
  - MySQL：本机 WSL/宿主无 3306/3307 监听、无 mysqld 二进制、无本地 MySQL 镜像 → **未复跑**。
- 说明：本地测试口令（`postgres`、Oracle `123456`）是仓库既有本地一次性测试环境约定，不含生产凭据；不依赖固定口令时可用 `VSQL_PG_URL` / `VSQL_MYSQL_URL` / `VSQL_SQLSERVER_URL` 覆写 URL。WSL 每次调用会清空 `/tmp`（tmpfs），临时资产放 `/var/tmp`。

## 2. 发现并修复的缺陷（R293）

1. **验收源编译失败（阻断）**：`runtime/jvm/acceptance/JsonMiniTest.java` 6 处 `check(...)` 缺右括号（31/35/41/51/52/61 行），`run_all.ps1` 全量 javac `acceptance/*.java` 必然失败，整个验收脚本无法启动。
2. **JsonMini 可见性**：`JsonMini` 是包私有类/方法，默认包的 `JsonMiniTest` 引用它产生 10 处编译错误；改为 `public final class JsonMini` + `public static parseObject(...)`。
3. **JsonMiniTest 测试数据错误**：嵌套用例把对象当数组（输入 `{"a":{"b":[...]}}` 却强转 `List`），首跑即 `ClassCastException`；改为 `{"a":[1,2,{"c":true}]}`。修复后单测全绿。
4. **SparkExec 丢弃非数字字符串取值**：`parseSparkOutput` 只接受数字/负号开头行；实测 `spark-sql -f` 的 stdout 是裸值行（`42` / `asia` / `NULL` / `hello world`，日志在 stderr 约 1.1KB），字符串值（如 `acceptance`）会被当噪音丢掉。现改为“去除行尾 CR 后非空且不等于 `NULL` 的行即数据行”，并在 `SparkAcceptance` 增加字符串列断言；`evalViaCli` 将 stderr 重定向到临时文件，避免子进程日志写满管道导致 `readAllBytes` 死锁。
5. **Pg/MySQL 验收非幂等**：acceptance README 写“幂等:先 DROP 旧表再建”，但 `PgAcceptance`/`MysqlAcceptance` 用 `CREATE TABLE IF NOT EXISTS` + 无条件 INSERT，第二次运行 `SELECT ... ORDER BY id` 会得到 `42,42` 而失败。现改为 `DROP TABLE IF EXISTS` + `CREATE TABLE`，并支持 `VSQL_PG_URL` / `VSQL_MYSQL_URL` 部署侧覆写。
6. **SqlServer 验收忽略密码参数 / 脚本阻断 Windows 认证**：`SqlServerAcceptance` 头注释声明 `[sa密码]` 但代码从未读参数、恒走 `integratedSecurity=true`；`run_all.ps1` 又在密码为空时直接 `continue`（Windows 认证分支不可达）。现：传密码 → `user=sa;password=...` SQL 认证；不传 → Windows 认证；支持 `VSQL_SQLSERVER_URL`；脚本两分支均可走。
7. **VsqlRuntime 提示过期**：`PENDING` 仍列已实现的 plan 解析 / JDBC 核 / CLI 接线 / 3 用例；改为剩余 W8 项（musl CLI 内嵌 jar、SparkExec Java SparkSession 路径、MySQL 复跑），并更新类的说明注释。

## 3. 实测结果

| 目标 | 引擎 | 命令/路径 | 结果 |
|---|---|---|---|
| 编译 | javac 17 | `javac -encoding UTF-8 -d build $(find src/main/java -name '*.java') acceptance/*.java` | `javac_rc=0`（修 1/2 后） |
| 单测 | JsonMiniTest | `java -cp build JsonMiniTest` | `JsonMiniTest: pass=15 fail=0` |
| 单测 | PlanJsonTest | `java -cp build PlanJsonTest` | `PlanJsonTest: pass=26 fail=0` |
| PG 14 | WSL 14.25 @5433 | `VSQL_PG_URL=... PgAcceptance` ×2（幂等） | 两次 `eval-value=42 multi=42`，`PG_ACCEPTANCE_OK (3 cases: DDL/DML/eval)` |
| PG 18 | 主机 18.1 @5432 | `VSQL_PG_URL=... PgAcceptance` | `eval-value=42 multi=42`，`PG_ACCEPTANCE_OK (3 cases: DDL/DML/eval)` |
| Oracle | 主机 1521 / FREEPDB1 | `java -cp build:ojdbc11.jar OracleAcceptance 123456` | `eval-value=42`，`ORACLE_ACCEPTANCE_OK (3 cases: DDL/DML/eval)` |
| Spark | WSL Spark 3.5.1 CLI | `java -cp build SparkAcceptance /usr/local/bin/spark-sql` ×2 | 两次 `eval-value=42 string=acceptance`，`SPARK_ACCEPTANCE_OK (3 cases: DDL/DML/eval)` |
| SQL Server | 主机 1433 | `java -cp build:mssql-jdbc.jar SqlServerAcceptance <123456/sa/password>` | **未通过**：`用户 'sa' 登录失败`（SQL 认证未提供可用口令；Windows 集成认证需 Windows JVM + auth DLL，WSL 无法跑）→ 仅端口可达，目标未验证 |
| MySQL | — | 无服务 | **未复跑** |
| 端到端 | node 包装真实 `cli.js` 作 `--cli`，模板 `SELECT 42 AS answer;` | `java -cp build:postgresql.jar vsql.runtime.VsqlRuntime --cli vsql-cli --file select42.vsql --exec-url 'jdbc:postgresql://127.0.0.1:5433/postgres?user=postgres&password=postgres'` | `plan loaded`（445 字节）→ `version: 1` / `dialects: (default)=1` / `statements: 1` / `segments: 1` → `exec dialect: pg` → `exec[1]> 42` → `exec done: 1 statement(s)`，exit 0 |

未验证/边界：SQL Server 未跑通；MySQL 未复跑；`SparkExec` 的 Java SparkSession 路径仍是 `TODO(W8)`（本轮验证的是 `spark-sql` CLI 子进程路径）；jar 内嵌 musl CLI 打包未做；WSL 一次性集群/驱动在 `/var/tmp/vsql-rt`，不随仓库提交。

提交与 CI：修复/记录随提交 `bbed5aa` 入库并推送 GitHub/GitCode main；GitHub Actions run `52974178128` conclusion success；fist-mbt 任务 T0r46 已完成（run_check passed + docs_check 通过）。

## 4. 复跑要点

- 驱动由部署侧/验收机从 Maven Central 下载（`postgresql-42.7.4.jar`、`ojdbc11-23.9.0.25.07.jar`、`mssql-jdbc-12.8.1.jre11.jar`），运行期 classpath 提供（R2：编译器永不内嵌/连接数据库）。
- WSL 侧 `javac` 直接编译 `/mnt/e/.../runtime/jvm` 下源码到 `/var/tmp/vsql-rt/build`；单测与各验收程序用 `java -cp` 直接跑（见上表命令）。
- PostgreSQL 验收默认 URL 指向便携版 5433 约定；本机其他实例用 `VSQL_PG_URL` 覆写即可（如 WSL 一次性集群或主机 18.1）。WSL 一次性集群启动：`initdb --auth=trust` 后 `pg_ctl -D <dir> -l <dir>/pg14.log -o '-p 5433 -k <dir> -c listen_addresses=127.0.0.1' start`（目录需属 postgres 用户）。
