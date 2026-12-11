# 一键验收: 编译 + 分方言 3 用例(DDL/DML/eval)。
#
# 用法:
#   .\run_all.ps1 -Dialect pg,mysql
#   .\run_all.ps1 -Dialect oracle,pg,mysql,sqlserver,spark -OraclePassword <oracle密码> -SqlServerPassword <sa密码>
#   .\run_all.ps1 -Dialect spark -SparkCli /usr/local/bin/spark-sql
#
# 驱动: acceptance/lib/*.jar(缺失时从 Maven Central 自动下载)。Oracle 驱动同样
#       从 Maven Central 取(com.oracle.database.jdbc:ojdbc11);如已有本地 jar,
#       用 -OracleJar <path> 直接指定并跳过下载。
#
# 口径: 本脚本跑的是**执行侧目标**——4 类 JDBC(pg / mysql / oracle / sqlserver)
#       + Spark CLI(spark-sql 子进程);编译器侧的方言实现是 2 个(Spark / PostgreSQL)。
param(
    [string]$Dialect = "pg",
    [string]$OraclePassword = "",
    [string]$SqlServerPassword = "",
    [string]$SparkCli = "spark-sql",
    [string]$OracleJar = ""
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$build = Join-Path $root "build"
$lib = Join-Path $root "lib"

$dialects = @($Dialect.Split(",") | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ -ne "" })

# 只有真的要跑 oracle 时才要求密码。
# (原实现无条件 exit 2,导致 `-Dialect pg` 这类不需要 Oracle 的调用也跑不起来。)
if ($dialects -contains "oracle" -and $OraclePassword -eq "") {
    Write-Host "usage: -Dialect oracle 需同时提供 -OraclePassword <oracle-test-db-password> (no default, pass your own)" -ForegroundColor Yellow
    exit 2
}

# 驱动缺失时自动下载(Maven Central)
$drivers = @(
    @{ url = "https://repo1.maven.org/maven2/org/postgresql/postgresql/42.7.4/postgresql-42.7.4.jar"; file = "postgresql-jdbc.jar" },
    @{ url = "https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/9.1.0/mysql-connector-j-9.1.0.jar"; file = "mysql-connector-j.jar" },
    @{ url = "https://repo1.maven.org/maven2/com/microsoft/sqlserver/mssql-jdbc/12.8.1.jre11/mssql-jdbc-12.8.1.jre11.jar"; file = "mssql-jdbc.jar" }
)
foreach ($d in $drivers) {
    $f = Join-Path $lib $d.file
    if (!(Test-Path $f)) {
        Write-Host "downloading $($d.file) ..."
        Invoke-WebRequest -Uri $d.url -OutFile $f
    }
}

# Oracle 驱动:优先用 -OracleJar 指定的本地 jar;否则从 Maven Central 取。
# (原实现硬编码本机路径 E:\Oracle\sqlcl\lib\ojdbc11.jar,换机器即失效。)
$ojdbc = ""
if ($OracleJar -ne "") {
    if (Test-Path $OracleJar) {
        $ojdbc = $OracleJar
    } else {
        Write-Host "oracle: -OracleJar 指向的 jar 不存在: $OracleJar" -ForegroundColor Yellow
    }
} else {
    $ojdbcVer = "23.9.0.25.07"
    $ojdbcFile = Join-Path $lib "ojdbc11.jar"
    if (!(Test-Path $ojdbcFile)) {
        $ojdbcUrl = "https://repo1.maven.org/maven2/com/oracle/database/jdbc/ojdbc11/$ojdbcVer/ojdbc11-$ojdbcVer.jar"
        Write-Host "downloading ojdbc11.jar ($ojdbcVer) ..."
        try {
            Invoke-WebRequest -Uri $ojdbcUrl -OutFile $ojdbcFile
        } catch {
            Write-Host "oracle 驱动下载失败:$($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
    if (Test-Path $ojdbcFile) { $ojdbc = $ojdbcFile }
}

# 编译(增量)
New-Item -ItemType Directory -Force -Path $build | Out-Null
$src = Get-ChildItem "$root\..\src\main\java\vsql\runtime\*.java", "$root\*.java" | ForEach-Object { $_.FullName }
$cp = "$build;$lib\postgresql-jdbc.jar;$lib\mysql-connector-j.jar;$lib\mssql-jdbc.jar"
if ($ojdbc -ne "") { $cp = "$cp;$ojdbc" }
Set-Location $root
javac -encoding UTF-8 -cp $cp -d $build $src
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

# 分方言验收
foreach ($dia in $dialects) {
    Write-Host "=== acceptance: $dia ==="
    switch ($dia) {
        "oracle" {
            if ($ojdbc -eq "") {
                Write-Host "oracle: 缺少 ojdbc11 驱动(用 -OracleJar 指定,或允许从 Maven Central 下载)" -ForegroundColor Yellow
                continue
            }
            java -cp $cp OracleAcceptance $OraclePassword
        }
        "pg" {
            java -cp $cp PgAcceptance
        }
        "mysql" {
            java -cp $cp MysqlAcceptance
        }
        "sqlserver" {
            # sa 密码由参数传入(无默认值); Windows 认证路径见 SqlServerAcceptance 头注释
            if ($SqlServerPassword -eq "") {
                Write-Host "sqlserver: -SqlServerPassword <sa-password> required (or use Windows auth)" -ForegroundColor Yellow
                continue
            }
            # Windows 认证: DLL 版本名须匹配驱动版本(mssql-jdbc_auth-<ver>.x64.dll)
            $authDll = Join-Path $lib "mssql-jdbc_auth-12.8.1.x64.dll"
            if (!(Test-Path $authDll)) {
                $authSrc = Join-Path $lib "mssql-jdbc_auth-x64.dll"
                if (Test-Path $authSrc) { Copy-Item $authSrc $authDll }
            }
            java "-Djava.library.path=$lib" -cp "$build;$lib\mssql-jdbc.jar" SqlServerAcceptance $SqlServerPassword
        }
        "spark" {
            # Spark 走 spark-sql CLI 子进程(不是 JDBC);CLI 路径可由 -SparkCli 指定
            java -cp $cp SparkAcceptance $SparkCli
        }
        default {
            Write-Host "unknown dialect: $dia (oracle|pg|mysql|sqlserver|spark)"
        }
    }
}
