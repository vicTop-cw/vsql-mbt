# scenario2-spark-batch — Spark SQL 跑批工作流

run_date 引用绑定 + `--date` 基准日渲染，产出 Spark SQL 跑批脚本（WSL Spark 3.5.1 真跑验证）。

## 自治契约（copy 即用）

本目录自包含，无需父仓。唯一外部依赖：vsql CLI（编译前端，与 moon 工具链无关）。
获取途径二选一：

1. 解压 `vsql-cli-{ver}-js.zip`（mooncakes / GitHub Releases 分发）到本目录或子目录 `vsql-cli/`；
2. 设置环境变量 `VSQL_CLI_JS` 指向 cli.js。

## 冒烟

    node cli.js emit-sql batch.vsql --dialect spark --date 2026-01-01 -o batch.sql
    # 产物 batch.sql 交由 Spark 提交执行（sql spark-sql -f batch.sql）

## 文件

- batch.vsql — 跑批工作流（dwd/dws 分层）
- wsl_batch.sql / wsl_batch_clean.sql — WSL Spark 真跑留痕产物
- plan.json — 编译期计划快照
