# vsql-mbt 执行侧验收指南(runtime/jvm/acceptance)

4 类 JDBC 目标(pg / mysql / oracle / sqlserver)+ Spark CLI 的 3 用例验收(DDL / DML / 查询取值),全部真跑:
连接真实数据库引擎 → 执行 CREATE / INSERT → `JdbcExec.eval` 取值比对。

> **口径**:这里是**执行侧目标**。编译器侧的方言实现是 2 个(Spark / PostgreSQL);
> MySQL / Oracle / SQL Server 是 runtime 按 JDBC 执行的落点,不是编译器方言。

> **本地测试环境说明**:验收程序中的 `localhost` 连接与测试账号(postgres/root/sa)
> 均为本地一次性测试环境约定,不含任何生产凭据;密码一律参数化传入(`-OraclePassword`/`-SqlServerPassword`),无默认值。

## 快速开始

```powershell
cd runtime\jvm\acceptance
pwsh -File run_all.ps1 -Dialect pg,mysql
pwsh -File run_all.ps1 -Dialect oracle,pg,mysql,sqlserver,spark `
    -OraclePassword <oracle密码> -SqlServerPassword <sa密码> -SparkCli /usr/local/bin/spark-sql
```

`run_all.ps1` 自动完成:

1. 驱动下载:`acceptance/lib/*.jar` 缺失时从 Maven Central 拉取(pg 42.7.4 / mysql-connector-j 9.1.0 / mssql-jdbc 12.8.1 / ojdbc11 23.9.0.25.07;Oracle 也从 Maven Central 取,可用 `-OracleJar` 指向本地 jar 跳过下载)
2. 增量编译:`acceptance/build/`(`*.java` 全量源)
3. 分目标验收:`-Dialect oracle,pg,mysql,sqlserver,spark`(逗号分隔,逐个跑);`spark` 走 `spark-sql` CLI 子进程,路径由 `-SparkCli` 指定

## 执行目标环境

| 目标 | 环境 | 认证 | URL | 状态 |
|---|---|---|---|---|
| PostgreSQL | 便携版 16.4(zonky)@5433；2026-12-31 WSL 复跑：WSL 14.25@5433 与主机 18.1@5432 | 密码（`VSQL_PG_URL` 可覆写） | `jdbc:postgresql://host:port/db` | 3 用例通过（2026-12-31 两个实例均复跑通过，WSL 连续两跑幂等） |
| MySQL | 便携版 8.0.43 @3307 | 密码（`VSQL_MYSQL_URL` 可覆写） | `jdbc:mysql://host:port/db` | 历史 3 用例通过；**2026-12-31 本机无 MySQL 服务，未复跑** |
| Oracle | 23ai Free @1521 | 密码(orapwd 重置；`VSQL_ORACLE_URL` 可覆写) | `jdbc:oracle:thin:@//host:port/FREEPDB1` | 3 用例通过（2026-12-31 WSL 复跑通过） |
| SQL Server | 2025 Express @1433 | 密码→SQL 认证(sa)；不传→Windows 认证 + auth DLL（`VSQL_SQLSERVER_URL` 可覆写） | `jdbc:sqlserver://host:1433` | 历史 3 用例通过；**2026-12-31 仅端口可达，sa 登录失败（无可用口令），未验证** |
| Spark | WSL Spark 3.5.1(`spark-sql` CLI) | 无(本地) | `spark-sql -f <script>` | 3 用例通过（2026-12-31 WSL 连续两跑通过，含字符串列取值断言） |

> **2026-12-31 复核（详见 `docs/acceptance/20261231-runtime-wsl.md`）**：验收源此前存在阻断级编译错误（`JsonMiniTest.java` 缺右括号、`JsonMini` 包私有）与测试数据错误，`run_all.ps1` 全量 javac 实际跑不起来；本轮修复后 `JsonMiniTest` 15/15、`PlanJsonTest` 26/26 全绿，并修正了 `SparkExec` 丢弃字符串取值、`PgAcceptance`/`MysqlAcceptance` 非幂等、`SqlServerAcceptance` 忽略密码参数与脚本阻断 Windows 认证等问题。

### PostgreSQL(便携版)

- 下载 zonky embedded-postgres-binaries(windows-amd64)解压即可,无需安装
- initdb 初始化数据目录 → `pg_ctl start -o "-p 5433"` → `postgres` 用户
- 详见 `PGAcceptance.java` 头注释

### MySQL(便携版)

- MySQL Community zip 解压即可
- `mysqld --initialize-insecure --datadir=...` → `mysqld --port=3307 --console` → `root` 用户
- 详见 `MysqlAcceptance.java` 头注释

### Oracle(23ai Free)

- OracleServiceFREE 服务 + TNSListener 服务(启动方式:服务管理器或 `net start OracleOraDB23Home1TNSListener`)
- 密码文件重置:`orapwd file=<dbhomeFree>\database\PWDFREE.ora password=123456 entries=10 format=12` 后重启 OracleServiceFREE
- **坑**:混合模式(LoginMode=2)启用前,SQL 认证(sa/密码)全部被拒——仅 Windows 认证(ORA_DBA 组)可用
- 详见 `OracleAcceptance.java` 头注释

### SQL Server(2025 Express)

- SSEI 离线媒体下载 → setup.exe 静默安装(`/Q /Action=Install /FEATURES=SQLEngine ...`)
- **TCP/IP 默认禁用**:Configuration Manager → Protocols for SQLEXPRESS → TCP/IP Enabled → 重启服务
- **sa 登录**:`LoginMode=2`(混合认证)注册表修改后需重启服务;Basic 安装的 sa 密码随机生成,推荐改用 Windows 认证(`integratedSecurity=true` + `sqljdbc_auth` DLL)
- **DLL 版本名**:认证 DLL 必须命名匹配驱动版本(`mssql-jdbc_auth-12.8.1.x64.dll`),`System.loadLibrary` 按名查找
- 详见 `SqlServerAcceptance.java` 头注释

## 验收程序契约(统一 3 用例,与 `JdbcExec.eval` 同契约:单列 / NULL 跳过 / limit 1000 / 逗号拼接)

每个验收程序固定 3 用例,与 `JdbcExec.eval` 同契约(单列 / NULL 跳过 / limit 1000 / 逗号拼接):

1. **DDL**:`CREATE TABLE vsql_accept`(幂等:先 DROP 旧表再建)
2. **DML**:`INSERT INTO vsql_accept VALUES (42, 'acceptance')`(断言影响行数 = 1)
3. **查询取值**:`SELECT id FROM vsql_accept WHERE id = 42` → 期望 `42`;`SELECT id ... ORDER BY id` → 期望 `42`(multi)

## 故障排查(本批踩坑实录)

| 症状 | 根因 | 处置 |
|---|---|---|
| `No suitable driver found` | classpath 缺驱动 jar 或驱动 jar 被清理 | `run_all.ps1` 自动补下载;或确认 `acceptance/lib/` |
| SQL 认证全部被拒(18456) | `LoginMode=1`(仅 Windows 认证) | Configuration Manager 或注册表改 `LoginMode=2` 后重启服务 |
| `没有为集成身份验证配置驱动程序` | auth DLL 文件名与驱动版本不匹配 | 复制为 `mssql-jdbc_auth-<版本>.x64.dll` |
| 命名实例连接超时(UDP 1434) | SQL Browser 服务未启动 | 启动 SQLBrowser 服务(管理员) |
| `ORA-01017`(/ as sysdba) | 23ai Free 的 OS 认证链在部分环境下不可用 | `orapwd` 重建密码文件后重启实例 |
