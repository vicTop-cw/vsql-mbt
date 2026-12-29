# vsql-mbt 5 分钟演示脚本（docs/demo-script.md）

> 用途：赛事录屏。全新机器按 README 5 分钟内跑通。全程零执行、零数据库连接、示例全部脱敏。
> 前置：装好 MoonBit 工具链（`moonc ≥ 1.0.0-rc3`；`moon --version` 能跑）与 Node.js 18 LTS+（本机实测 v25.2.1）。仓库 clone 后先 `moon fetch`。
> 旁白节奏：每个镜头先说"我要看什么"，再敲命令，再点输出里的关键点。总时长约 5 分钟。

## 镜头 0（:00–:30）开场 + 定位

- 画面：仓库根目录 `ls`，鼠标悬停 `README.md` / `项目立项卡.md`。
- 旁白：
  > "数据工程里的 SQL 从来不是裸 SQL——它带变量、循环、到达检查、落盘路径，还要在 Spark、PostgreSQL 之间迁移。这些语义散落在调度脚本和人工约定里，没法静态检查。vsql-mbt 把它们收敛成一层注解 DSL，用 MoonBit 写成一个纯编译前端：注解 SQL 进，方言 SQL / 计划 JSON / 依赖图 / lint 出。它**不做执行器、不连数据库**。"
- 关键动作：`moon build --target js`（一次构建，后面所有镜头复用）。

## 镜头 1（:30–1:40）模板 A：日常 ETL（全注解）→ emit-sql + deps + graph

模板 A = 仓库自带 `examples/daily_etl.vsql`（脱敏）。先 `cat` 出来：

```vsql
--@var dt 2026-11-28
--@var schema dwh
--@include fragments/order_items.sql
--@check rows_loaded > 0
--@save out/daily_etl.sql

INSERT OVERWRITE TABLE ${schema}.order_items PARTITION (dt='${dt}')
SELECT item_id, order_id, qty
FROM ${schema}.order_items_stg
WHERE dt = '${dt}'

INSERT OVERWRITE TABLE ${schema}.orders_daily PARTITION (dt='${dt}')
SELECT order_id, customer_id, total_amount
FROM ${schema}.order_items
WHERE dt = '${dt}'
```

旁白：五个注解都用上了——两个变量、一个内联片段、一个到达检查、一个落盘路径。

命令 1：渲染成 Spark SQL。

```sh
node _build/js/debug/build/adapters/cli/cli.js emit-sql examples/daily_etl.vsql
```

真实输出（节选）：

```sql
INSERT OVERWRITE TABLE dwh.order_items_stg PARTITION (dt='2026-11-28')
SELECT item_id, order_id, qty
FROM ods.items_raw
WHERE dt = '2026-11-28'
--@check rows_loaded > 0

INSERT OVERWRITE TABLE dwh.order_items PARTITION (dt='2026-11-28')
SELECT item_id, order_id, qty
FROM dwh.order_items_stg
WHERE dt = '2026-11-28'

INSERT OVERWRITE TABLE dwh.orders_daily PARTITION (dt='2026-11-28')
SELECT order_id, customer_id, total_amount
FROM dwh.order_items
WHERE dt = '2026-11-28'
```

旁白：`${schema}`/`${dt}` 全部替换、内联片段展开、`--@check` 透传保留、未识别语句原样过。"这是**可执行前**的产物，下游 runtime 拿去跑。"

命令 2：表级依赖。

```sh
node _build/js/debug/build/adapters/cli/cli.js deps examples/daily_etl.vsql
```

真实输出：

```text
S1: read ods.items_raw
S1: write dwh.order_items_stg (dt='2026-11-28')
S7: read dwh.order_items_stg
S7: write dwh.order_items (dt='2026-11-28')
S12: read dwh.order_items
S12: write dwh.orders_daily (dt='2026-11-28')
S1 -> ods.items_raw [read]
S1 -> dwh.order_items_stg [write]
S7 -> dwh.order_items_stg [read]
S7 -> dwh.order_items [write]
S12 -> dwh.order_items [read]
S12 -> dwh.orders_daily [write]
```

旁白：每条语句的读/写边、分区谓词、行号都抽出来了。

命令 3：mermaid 依赖图（录屏时把输出贴进任意 mermaid 渲染器即可看到 DAG）。

```sh
node _build/js/debug/build/adapters/cli/cli.js graph examples/daily_etl.vsql
```

真实输出：

```mermaid
graph LR
  ods_items_raw["ods.items_raw"]
  dwh_order_items_stg["dwh.order_items_stg"]
  dwh_order_items["dwh.order_items"]
  dwh_orders_daily["dwh.orders_daily"]
  ods_items_raw --> dwh_order_items_stg
  dwh_order_items_stg --> dwh_order_items
  dwh_order_items --> dwh_orders_daily
```

旁白："这条四级依赖链就是 fist-mbt 任务 DAG 视图的输入。"

## 镜头 2（1:40–2:50）模板 B：CTE + CTAS（多方言迁移）→ dialect + dialect-diff

模板 B（脱敏，仓库自带 `examples/demo_cte.vsql`）：

```vsql
--@var dt 2026-11-28
WITH base AS (
  SELECT order_id, customer_id, total_amount FROM dwh.order_items WHERE dt = '${dt}'
)
CREATE TABLE dwh.orders_daily AS SELECT * FROM base WHERE total_amount > 0;
```

命令 1：同一模板，Spark 与 PostgreSQL 各渲染一次。

```sh
node _build/js/debug/build/adapters/cli/cli.js dialect examples/demo_cte.vsql --dialect spark
node _build/js/debug/build/adapters/cli/cli.js dialect examples/demo_cte.vsql --dialect postgres
```

真实输出（两方言 emit 相同——W3 的 transform 对两方言恒等）：

```sql
WITH base AS (
  SELECT order_id, customer_id, total_amount FROM dwh.order_items WHERE dt = '2026-11-28'
)
CREATE TABLE dwh.orders_daily AS SELECT * FROM base WHERE total_amount > 0;
```

命令 2：差异对照报告。

```sh
node _build/js/debug/build/adapters/cli/cli.js dialect-diff examples/demo_cte.vsql
```

真实输出（节选）：

```markdown
# vsql dialect diff: spark vs postgres

## 1. Identifier escaping
| identifier | spark | postgres |
|---|---|---|
| my_table | `my_table` | "my_table" |
| we`ird | `we``ird` | "we`ird" |

## 3. Type mapping (spark -> postgres)
| spark | postgres |
|---|---|
| string | text |
| bigint | int8 |
| binary | bytea |
```

旁白："迁移时人工只复核这三处——标识符转义、占位符约定、类型映射——emit 主体逐字一致。这就是方言 trait 可插拔的价值：新增一个方言只加一个实现，不动 core。"

## 镜头 3（2:50–4:00）模板 C：坏模板 → lint + preflight（错误定位）

模板 C（脱敏，仓库自带 `examples/demo_bad.vsql`）：

```vsql
--@var dt 2026-11-28
--@loop i in 1..3
SELECT x FROM dwh.t1;
```

命令 1：lint，故意暴露未闭合循环 + 全表扫描。

```sh
node _build/js/debug/build/adapters/cli/cli.js lint examples/demo_bad.vsql; echo "exit=$?"
```

真实输出（exit=1）：

```text
E:2 E_LOOP_UNCLOSED loop `i` opened at line 2 is not closed with --@endloop
W:1 W_FULL_TABLE_SCAN statement reads a table without a partition-like predicate (dt/ds/pt)
W:2 W_UNCOVERED_DEP table read but not covered by --@after chain: dwh.t1
W:1 W_VAR_LINE_DEPRECATED --@var line form is deprecated; use the block form `--@var { NAME <- 'value' --}`
```

旁白："行号、错误码、可读原因都给到了——未闭合的 `--@loop` 是 error 级，全表扫描是 warning 级。有 error 就非 0 退出，CI 能直接拦。"

命令 2：preflight（fist-mbt 接入门）。

```sh
node _build/js/debug/build/adapters/cli/cli.js preflight examples/demo_bad.vsql; echo "exit=$?"
```

真实输出（exit=1，与 lint 同源，但在**原始文本**上跑，不因渲染失败中止）：

```text
E:2 E_LOOP_UNCLOSED loop `i` opened at line 2 is not closed with --@endloop
W:1 W_FULL_TABLE_SCAN statement reads a table without a partition-like predicate (dt/ds/pt)
W:2 W_UNCOVERED_DEP table read but not covered by --@after chain: dwh.t1
W:1 W_VAR_LINE_DEPRECATED --@var line form is deprecated; use the block form `--@var { NAME <- 'value' --}`
sink: 0 / transform: 0 / dialect:
```

旁白："这正是 fist-mbt 在任务 publish 前的拦截门——非法注解任务在这里被结构化拒绝，原因带行号。"

## 镜头 4（4:00–5:00）浏览器 playground（零构建）收尾

```sh
cd playground && ./build.sh   # = moon build --target js + 拷贝 bundle
# 浏览器打开 playground/index.html
```

- 画面：单页打开，左侧粘贴模板 A，右侧六标签（Spark / PostgreSQL / deps / graph / plan / lint）逐个点一遍。
- 旁白："同一个编译前端，零 npm、零打包，直接跑在浏览器里——粘贴 `.vsql`，实时看方言转换、依赖图、计划 JSON 与 lint。对外是演示与教学，对内是同一套 core。"

## 结尾（5:00）

- 一句收口 + `moon test --target js --target native`（双后端全绿，112 条 golden）作为可信度背书。
- 落版：仓库地址、Apache-2.0、"零执行 · 零数据库连接 · 示例全部脱敏"。

---

## 附录：录屏前 checklist

- [ ] `moonc ≥ 1.0.0-rc3` 且 `moon --version` 正常；`node --version` 正常（Node.js 18 LTS+；本机实测 v25.2.1）。
- [ ] `moon fetch` 拉齐依赖（async / x）。
- [ ] `moon build --target js` 成功，`_build/js/debug/build/adapters/cli/cli.js` 存在。
- [ ] 三个 demo 模板就位：`examples/daily_etl.vsql`、`examples/demo_cte.vsql`、`examples/demo_bad.vsql`。
- [ ] `playground/build.sh` 跑通，`playground/index.html` 能在浏览器打开。
- [ ] mermaid 渲染器备好（graph 镜头用）。
- [ ] 镜头内所有表名/库名均为脱敏占位（`dwh` / `ods` / `t1` / `t0` 等），无生产库表字段。

## 附录：模板 B / C 文件内容（已入库 `examples/`，以下为内容对照）

`demo_cte.vsql`：

```vsql
--@var dt 2026-11-28
WITH base AS (
  SELECT order_id, customer_id, total_amount FROM dwh.order_items WHERE dt = '${dt}'
)
CREATE TABLE dwh.orders_daily AS SELECT * FROM base WHERE total_amount > 0;
```

`demo_bad.vsql`：

```vsql
--@var dt 2026-11-28
--@loop i in 1..3
SELECT x FROM dwh.t1;
```
