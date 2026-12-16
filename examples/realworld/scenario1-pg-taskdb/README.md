# scenario1-pg-taskdb — PG 任务数据库预编排

编译期产出多用户任务库 DDL + plan.json，部署到任意 PostgreSQL 实例即得任务库。

## 自治契约（copy 即用）

本目录自包含，无需父仓。唯一外部依赖：vsql CLI（编译前端，与 moon 工具链无关）。
获取途径二选一：

1. 解压 `vsql-cli-{ver}-js.zip`（mooncakes / GitHub Releases 分发）到本目录或子目录 `vsql-cli/`；
2. 设置环境变量 `VSQL_CLI_JS` 指向 cli.js。

## 冒烟

    node cli.js emit-sql taskdb.vsql --dialect postgres -o taskdb.sql
    # 产物 taskdb.sql 为多用户任务库 DDL，psql -f taskdb.sql 部署即用

## 文件

- taskdb.vsql — 任务库预编排工作流（多用户 DDL）
