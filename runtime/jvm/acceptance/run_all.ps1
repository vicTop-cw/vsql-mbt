# 一键验收: 编译 + 分方言 JDBC 3 用例(DDL/DML/eval)。
# 用法: .\run_all.ps1 -Dialect oracle,pg,mysql [-OraclePassword <你的测试库密码>]
# 驱动: acceptance/lib/*.jar(缺失时从 Maven Central 自动下载)。
param(
    [string]$Dialect = "oracle",
    [string]$OraclePassword = ""
)
if ($OraclePassword -eq "") {
    Write-Host "usage: -OraclePassword <oracle-test-db-password> (no default, pass your own)" -ForegroundColor Yellow
    exit 2
}

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$build = Join-Path $root "build"
$lib = Join-Path $root "lib"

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

# 编译(增量)
New-Item -ItemType Directory -Force -Path $build | Out-Null
$src = Get-ChildItem "$root\..\src\main\java\vsql\runtime\*.java", "$root\*.java" | ForEach-Object { $_.FullName }
$cp = "$build;$lib\postgresql-jdbc.jar;$lib\mysql-connector-j.jar;$lib\mssql-jdbc.jar"
# oracle 驱动: 本地 sqlcl 自带(不下载); 存在才加入 classpath
$ojdbc = "E:\Oracle\sqlcl\lib\ojdbc11.jar"
if (Test-Path $ojdbc) { $cp = "$cp;$ojdbc" }
Set-Location $root
javac -encoding UTF-8 -cp $cp -d $build $src
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

# 分方言验收
$dialects = $Dialect.Split(",")
foreach ($dia in $dialects) {
    $dia = $dia.Trim().ToLower()
    Write-Host "=== acceptance: $dia ==="
    switch ($dia) {
        "oracle" {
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
                $src = Join-Path $lib "mssql-jdbc_auth-x64.dll"
                if (Test-Path $src) { Copy-Item $src $authDll }
            }
            java "-Djava.library.path=$lib" -cp "$build;$lib\mssql-jdbc.jar" SqlServerAcceptance $SqlServerPassword
        }
        default {
            Write-Host "unknown dialect: $dia (oracle|pg|mysql|sqlserver)"
        }
    }
}
