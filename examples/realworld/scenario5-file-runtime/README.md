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

    ./target/release/.../main.exe <plan.json> <data.xlsx>

## 状态

- R174 骨架（参数管道）
- R175 表装载 / R176 执行器 / R177 端到端 — 进行中
