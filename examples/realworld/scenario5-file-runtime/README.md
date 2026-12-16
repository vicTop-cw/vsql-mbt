# scenario5-file-runtime — 文件数据运行时（xlsx/xls/csv → SQL 可查）

消费 vsql-mbt 编译产物 plan.json，把 xlsx/xls/csv 数据文件加载为 SQLite 表并执行，
输出查询结果。**runtime 角色**：执行发生在这里，vsql-mbt 本体保持纯编译前端。

## 自治契约（copy 即用）

本目录自包含，`moon install` 即解析全部依赖（mooncakes 声明，无需父仓）：

    moon install
    moon build --target native

依赖：
- vicTop-cw/vsql-mbt@0.1.2（plan schema 与 sqlite 方言约定）
- moonbitlang/mbtexcel@0.4.1（xlsx 读取）

## 用法

    ./src.exe <plan.json> <data1.xlsx> [data2.csv ...] [-o out.sql]

- 多数据文件：每个文件一张表（表名 = 文件名去后缀；多 sheet 自动加 `_sheet名` 后缀），plan 查询可直接 JOIN。
- CSV 走内置解析器（双引号/转义/NULL），xlsx 走 mbtexcel。
- `--json`：lint/preflight 的结构化诊断输出（code/level/line/message）。
- `--ignore-warn <A,B,...>`：按 code 忽略 warning 级告警（errors 门禁不受影响）。
- `--expand-loops`（emit-sql）：编译期静态展开 loop（字面范围 ≤100）。

## 结果执行（run_sqlite.py）

合并 SQL（数据装载 + plan 查询）用随附脚本执行，结果落 CSV：

    python run_sqlite.py out.sql result.csv

已知限制：xlsx 日期单元格当前输出 Excel 序列数（mbtexcel raw 值语义）。run_sqlite.py 已内建 `excel_date()` SQLite 函数（epoch 1899-12-30），查询中直接转换：

    SELECT id, excel_date(dt) AS iso_dt FROM types;

## 状态

- R174-R180：骨架/装载/执行器/端到端/打磨/分发（0.1.3 发布基线）
- R208-R210：多类型单元格探测（日期序列数已知限制）/多文件多表/run_sqlite.py 执行器
- R211：错误路径三路优雅降级确认（坏 csv/缺文件/空文件不崩溃）

