# vsql-mbt 使用指南（USAGE）

CLI 入口（JS 后端，随包 cli.js 承诺 Node.js 18 LTS 及以上；本机实测 Node 25）：

```sh
moon build --target js
node _build/js/debug/build/adapters/cli/cli.js <子命令> <template.vsql> [选项]
```

native 后端可同样构建：`moon build --target native`（产物为可执行文件）。

**通用参数**（所有子命令共享，顺序无关）：

| 参数 | 说明 |
|---|---|
| `<template.vsql>` | 输入模板（必须，`.vsql` 后缀） |
| `-o <path>` | 输出文件；缺省打印到 stdout（自动创建父目录） |
| `--dialect spark\|postgres`（兼容 `pg` 别名） | 目标编译器方言，缺省 `spark`；`emit-sql` 与 `dialect` 均使用，其他名称非 0 退出 |

**退出码**（R198 契约，不再 abort/SIGABRT）：`0` = 成功；`1` = 诊断 error（扫描 / 渲染 / lint / preflight 的 error 级发现）；`2` = 用法错误（缺模板、未知子命令、未知 flag、flag 缺值、非法取值如 `--render-mode strcit` / `--date 20261301` 等）；`3` = IO / 环境错误（读模板失败等）。`lint` 与 `preflight` 在存在 error 级发现时退出 1（诊断先打印到 stdout，便于 CI 抓取）。

**flag 白名单**（R247）：已知选项之外的一切 `-` 开头参数都按用法错误退出 2，不再静默忽略；拼错 flag 不会拿到「成功但未渲染」的假绿输出。

**管线**：所有子命令共享 读模板 → `core.scan` → 解析 `--@include` 片段（相对模板目录）→ `core.render`（变量替换 / 片段内联）。`--expand-loops` 才会编译期静态展开 loop；`emit-sql` 额外套用方言 transform；`emit-plan` / `deps` / `lint` 跑在渲染后的文本上。直接传 `.vsql` 路径（不写子命令名）默认走 `emit-sql`（W1 兼容）。

下文示例均使用仓库自带脱敏模板 `examples/daily_etl.vsql`（输出节选）。

---

## 1. `emit-sql` — 渲染为目标方言 SQL

```sh
vsql emit-sql <template.vsql> [-o out.sql] [--dialect spark|postgres]
```

- 渲染注解（`${var}` 替换、`--@include` 片段内联），再套用 `--dialect` 指定的编译器方言（默认 `spark`，`postgres`/`pg` 为 PostgreSQL）。`--@sql <段名>` 只命名段，不负责文件内联。
- **PostgreSQL `INSERT OVERWRITE` 改写**：`--dialect postgres|pg` 会把每条（多语句逐条）`INSERT OVERWRITE TABLE <t> [PARTITION (col = val)]` 改写成 `DELETE FROM <t> [WHERE col = val];` + `INSERT INTO <t> ...`。PARTITION 子句从原文原样保留大小写与引号——`PARTITION (region='EU-West')` 得到 `WHERE region='EU-West'`（不会被小写化），引号内的 `)` 不会截断子句。逐条改写的切分口径与语句边界一致：双引号标识符（`"a;b"`）与 `/* … */` 块注释内的 `;` 不切；文档里没有可改写语句时输出逐字节原样（连语句间空行都不动）。
- **多列 PARTITION 与语句上方注释**：`PARTITION (dt='x', region='y')` 按顶层逗号拆成 `WHERE dt='x' AND region='y'`（旧实现直接拼逗号，产出非法 SQL）；语句上方的前导 `--` / `/* */` 注释不再让改写整体失效（旧实现只在语句首字符匹配前缀，注释在头就跳过改写，Spark 语法会漏进 PG 产物）。
- **loop 展开边界**：默认 `emit-sql` 不展开 `--@loop`（循环体保留原样注解透传，供执行层/调度消费）；需要编译期静态展开（字面范围 ≤100 且两端可落进 Int32）时显式加 `--expand-loops`。这与 executor/dag 层的 `expand_loops()` 契约一致——文档即实现。实例数上限 5000（`lint` 报 `E_LOOP_LIMIT`）：负下界（`-1..1000000`）与超出 Int32 的字面量（`0..4294967296`）同样计入，不会被跳过或回绕成小范围。**展开的迭代体继承 `--date` 与 `--render-mode`**：循环体内的 `${run_date-1}` 与 `{run_date}` 照样按基准日求值，strict 模式下循环体内的未绑定变量同样报错（循环内/外口径一致）。
- **单行区块形态**：`--@block b { SET x=1; --}` 与 `--@loop i in 1..2 { SELECT …; --}` 与多行形态语义完全一致（一个节点、字面量范围照常判 `static`）。渲染时它们会规范化为「头部 / 块体 / `--}`」三行，块体只输出一次；终结符行尾的 SQL（`SELECT 2; --}`）也只出现一次。
- `--@save` 声明的落盘路径会被写入（与 `-o` 并存）。
- 未识别语句原样透传（`pass_through`）。
- 两阶段渲染（可选）：`--date YYYYMMDD` 注入基准日期（日期表达式如 `${run_date-1}`、`{run_month-1&1}` 在编译期算掉）；`--render-mode lenient|strict` 选渲染严格度（默认 lenient——未绑定占位符原样透传留给执行层；strict 模拟执行层,未绑定即报错）。不传 `--date` 时日期表达式原样下沉。选项可放在模板路径前或后（含首位）；偏移/计数超出 Int32 的日期表达式按非法处理（lenient 透传、strict 报错），不会回绕成小偏移。日期按 proleptic Gregorian 换算，`1970` 年前与 `2000` 年前的历史基准日同样准确（`--date 19991231` → `19991231`，1970 年前的 `run_week_begin` / `run_week_end` 正确落在 ISO 周一到周日）。
  - 基准日只接受 `yyyyMMdd` 与 `yyyy-MM-dd` 两种形式（后者要求位置 4/7 是 `-`、三段全数字）；`2026/12/03`、`20261301` 这类非法值直接退出 2，不会被静默丢掉基准日再输出未渲染文本。
  - 语句切分口径：行尾 `--` 注释先剥离再判定（单引号字面量、双引号标识符与 `/* … */` 块注释内的 `--` 都不算注释），只有「括号深度 0 且不在引号/块注释内」的 `;` 才是终结符——多行字面量里的 `;`、注释里的撇号都不会改变语句边界。块注释可跨行。
- `--@var` 字符串函数（块式 `NAME <- func(args)`，bind 期求值）：参数为单引号字面量、已绑定变量或嵌套函数调用（引号内逗号/括号不参与切参）。已知函数：
  - 大小写/修剪：`upper` `lower` `trim` `ltrim` `rtrim` `length`
  - 替换/切分：`replace`（全量替换）`split`（结果按 `,` 拼接）
  - 格式化/拼接：`concat` `format`/`sprintf`（`{0}/{1}` 位号）`join` `pad`/`pad_left` `pad_right` `repeat` `substr`
  - `pad`/`pad_left`/`pad_right` 只接受 `(s, w)` 两个实参（按字符数补 `0`；`pad`/`pad_left` 补在左侧、`pad_right` 补在右侧，宽度已够则原样返回）；三参形态（自定义填充字符）未实现，会按 lenient 原样透传。
  - `join(list, sep)`：`list` 按 `split` 的逗号列表语义切分，再用 `sep` 拼接（`join('a,b', ';')` → `a;b`）。
  - `format`/`sprintf` 的模板文本按整段复制，emoji 等非 BMP 字符原样保留（`format('😀{0}', 'x')` → `😀x`）。
  - 提取/判断（返回 `true`/`false` 或数值字符串）：`contains` `startswith` `endswith` `indexof`（未命中 `-1`）`count`
  - 坐标口径统一为**字符（Unicode 码点）**：`length('😀')` → `1`，`substr('😀abc','0','1')` → `😀`，`indexof('😀a','a')` → `1`，`pad('😀','3')` → `00😀`（emoji 不按 UTF-16 码元算两次宽度）。
  - 求值失败（未知函数名 / 参数数量不符 / 括号不配对）时按 lenient 语义**原样透传**，不阻断编译。金样：`tests/golden/project/365_strfunc.{vsql,sql}`。
  - `substr(s, start[, len])`：负 `start` 从串尾计；`start` 越界（含负向越界）返回空串；`len` 必须非负（负值按 `BadArg` 处理，不阻断、原样透传）；`len` 超出「起点到串尾」时钳到串尾（`substr('abc','1','2147483647')` → `bc`）。
  - 整型参数（长度/起点/宽度/`repeat` 次数等）必须落在 Int32 范围内：越界（如 `repeat('ab','4294967297')`、`2147483648`）记 `BadArg`，不再静默回绕成错值。
  - `--@var` 引号值里的 `;` 属于值本身（`A <- 'x;y'` 是一个条目）；只有引号外的 `;` 才分隔条目。值可含任意 Unicode（含 emoji）。

输入 `examples/daily_etl.vsql`（节选）：

```vsql
--@var dt 2026-11-28
--@var schema dwh
--@include fragments/order_items.sql
--@check rows_loaded > 0
--@save out/daily_etl.sql

INSERT OVERWRITE TABLE ${schema}.order_items PARTITION (dt='${dt}')
...
```

输出（`emit-sql`，节选）：

```sql
INSERT OVERWRITE TABLE dwh.order_items_stg PARTITION (dt='2026-11-28')
SELECT item_id, order_id, qty
FROM ods.items_raw
WHERE dt = '2026-11-28'
--@check rows_loaded > 0

INSERT OVERWRITE TABLE dwh.order_items PARTITION (dt='2026-11-28')
...
```

---

## 2. `emit-plan` — 版本化执行计划 JSON

```sh
vsql emit-plan <template.vsql> [-o plan.json]
```

- 输出 `plan.json` schema v1：`version` / `template` / `vars` / `loops` / `checks` / `statements`（每语句含 `line`、`deps`、`partitions`、`full_table_scan`、`text`）/ `saves`。
- 供 fist-mbt 任务 DAG、CI 静态检查与人工复核消费。

输出（`emit-plan examples/daily_etl.vsql`，节选）：

```json
{
  "version": 1,
  "template": "examples/daily_etl.vsql",
  "vars": [
    { "name": "dt", "value": "2026-11-28", "line": 1 },
    { "name": "schema", "value": "dwh", "line": 2 }
  ],
  "checks": [
    { "target": "rows_loaded", "op": ">", "expected": "0", "spec": "rows_loaded > 0", "line": 4 }
  ],
  "statements": [
    {
      "line": 1,
      "deps": [
        { "kind": "read",  "table": "ods.items_raw",      "line": 3 },
        { "kind": "write", "table": "dwh.order_items_stg", "line": 1 }
      ],
      "partitions": [ { "column": "dt", "value": "2026-11-28" } ],
      "full_table_scan": false
    }
  ]
}
```

---

## 2.1 `emit-plan-db` — plan 同内容 sqlite 视图

```sh
vsql emit-plan-db <template.vsql> [-o plan.sql]
```

- 输出确定性 SQL 脚本（`CREATE TABLE` + `INSERT`），物化 `__plan_meta` / `vars` / `loops` / `checks` / `statements` / `saves` / `segments` 七表——任何 sqlite runner apply 该文本即得 `plan.db`。
- 与 `emit-plan` 同源：同一 `build_plan` 派生，两视图一致（§2 输出契约）。
- 字符串值按单引号翻倍转义；表序与列序固定（可复现）。

---

## 3. `deps` — 表级依赖报告

```sh
vsql deps <template.vsql> [-o deps.txt]
```

- 从渲染后 SQL 反演表级依赖：每条语句的 read / write 边（含分区谓词与行号），再列出汇总边。
- 依赖方向单向：写表 ← 读表。
- 表名支持反引号与双引号标识符（`FROM "ods"."t"` → `ods.t`，`""` 转义折叠）；语句内 CTE 别名（`WITH c AS (…) … FROM c`）不计入 read 边。

输出（`deps examples/daily_etl.vsql`）：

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

---

## 4. `graph` — mermaid 依赖图

```sh
vsql graph <template.vsql> [-o graph.mmd]
```

- 把 `deps` 的表级边渲染为 mermaid `graph LR`，可直接贴进文档 / fist-mbt DAG 视图。
- 节点 id 由表名清洗（非标识符字符→`_`）；清洗后撞车（`a.b` 与 `a_b`）时自动追加确定性哈希后缀，两张表都保留。标签里的双引号（PG/Spark `"a""b"` 折叠为 `a"b`）写成 mermaid 实体 `#quot;`，保证输出始终可解析。同源的 `emit_dot()`（DOT `digraph`）与之结构一致，标签按 `\"` / `\\` 转义。

输出（`graph examples/daily_etl.vsql`）：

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

---

## 5. `lint` — 注解 / 依赖诊断

```sh
vsql lint <template.vsql> [-o lint.txt]
```

- **`--@check` 规格校验**：未知选项（`--@check bogus=1`）、非整数取值（`min=abc`、`wait(interval=x)`）、不兼容组合（如 `assert skip`）都按 error 级 `E_CHECK_PARAM` / `E_CHECK_INT` / `E_CHECK_CONFLICT` 报出；`scan` 本身不因此失败，闸门由 `lint` / `preflight` 拦截（exit 1）。
- 规则（每条发现带 1-based 行号与可读原因）：

| 码 | 级别 | 触发 |
|---|---|---|
| `E_LOOP_UNCLOSED` | error | `--@loop` 没有匹配的 `--@endloop` |
| `E_LOOP_DANGLING` | error | `--@endloop` 没有对应开启的 `--@loop` |
| `E_VAR_UNDEFINED` | error | `${name}` 被引用但没有 `--@var` 定义 |
| `W_DANGEROUS` | warning | 渲染 SQL 含 DROP / TRUNCATE / DELETE / ALTER |
| `W_FULL_TABLE_SCAN` | warning | 读语句未过滤分区类列（dt/ds/pt） |
| `W_MISSING_ANNOTATION` | warning | 文档有 SQL 但无任何 vsql 注解 |

- 渲染失败时退回透传文本做结构检查（未定义变量等仍能报）。
- 退出码：存在 error 级发现 → 1（诊断在 stdout，摘要摘到 stderr）。
- **severity 覆盖**：模板同目录的 `project.yaml` 可写 `lint:` 块把某条码升降级（`W_DANGEROUS: error` 后 `DELETE` 直接让 `lint` / `preflight` 退出 1）。level 只认 `error` / `warning`（可带行尾注释）；写成 `Error` / `err` / 空值或缺冒号的行一律 `E_RUN_CONFIG` fail-closed（退出 1），不再静默丢弃——否则「以为升级了 severity、实际仍是 warning」的假绿会直接放过危险语句。

脱敏示例——未闭合循环 + 全表扫描：

输入 `/tmp/lint_demo.vsql`：

```vsql
--@var dt 2026-11-28
--@loop i in 1..3
SELECT x FROM dwh.t1;
```

输出（`lint`，exit=1）：

```text
E:2 E_LOOP_UNCLOSED loop `i` opened at line 2 is not closed with --@endloop
W:1 W_FULL_TABLE_SCAN statement reads a table without a partition-like predicate (dt/ds/pt)
```

干净模板（`lint examples/daily_etl.vsql`，exit=0）：

```text
ok
```

---

## 6. `dialect` — 指定方言渲染

```sh
vsql dialect <template.vsql> --dialect postgres [-o out.sql]
```

- 与 `emit-sql` 共用同一方言选择函数（`spark` 默认 / `postgres` 或 `pg`）；未知方言返回 `E_DIALECT_UNSUPPORTED` 并非 0 退出。`emit-sql --dialect postgres` 与 `dialect ... --dialect postgres` 输出一致。
- 方言差异锁定在标识符转义 / 占位符约定 / 类型映射 / 语句级改写（PG 侧 `INSERT OVERWRITE TABLE` → DELETE+INSERT），见 `dialect-diff`。

---

## 7. `dialect-diff` — 方言差异报告

```sh
vsql dialect-diff <template.vsql> [-o diff.md]
```

- 同一模板在 Spark / PostgreSQL 下的 emit 差异对照（markdown）：标识符转义、参数占位符、类型映射、双侧 emit 输出。
- 锁定"差异仅在三处"这一 W3 结论，供迁移复核。

输出（`dialect-diff examples/daily_etl.vsql`，节选）：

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

---

## 8. `preflight` — 结构化预检（fist-mbt 接入门）

```sh
vsql preflight <template.vsql> [-o preflight.txt]
```

- 在**原始文本**上运行（不因扫描错误中止），把扫描错误 + lint 发现结构化输出，并附表级依赖。
- 这是 fist-mbt 在任务 publish / execute 前的拦截门：`ok() == false`（存在 error）→ 非 0 退出，任务被拒。
- 与 `lint` 的区别：`preflight` 不依赖渲染成功（渲染失败也能报扫描级错误），更适合作为 CI / 编排的前置闸。

脱敏示例（与 lint 相同输入 `/tmp/lint_demo.vsql`，exit=1）：

```text
E:2 E_LOOP_UNCLOSED loop `i` opened at line 2 is not closed with --@endloop
W:1 W_FULL_TABLE_SCAN statement reads a table without a partition-like predicate (dt/ds/pt)
```

---

## 9. `--@transform` / `--@sink` / `--@dialect` — 变形、出口与方言（静态对齐）

三个**段修饰**注解，只作用于紧随其后的那一段 SQL（吸附后清空）：

```text
--@transform py:<module>.<func>        # 声明链式变形（结构化,不导入不执行）
--@transform col=<name> type=<dtype>   # type 与 as 互斥
--@transform col=<name> as=<new_name>

--@sink hive:<db.tb>                   # 结构化出口声明,不连库不写文件
--@sink pg:<table> [mode=overwrite|append]
--@sink mail:<pg_table> [algo=lzma|gzip|bz2] [name=<file.csv>]
--@sink parquet:<path>

--@dialect spark | pg | sqlite | mysql | oracle   # 别名:sparksql→spark,postgres|postgresql→pg
```

`--@render`(渲染守卫,段级)与上述三个注解同格式,三态声明:

```text
--@render auto          # 缺省,无守卫
--@render none          # 断言本段无任何渲染引用(纯 DDL/静态段)
--@render vars=a,b      # 白名单断言: 实际渲染引用集合 == {a,b}
```

- 守卫只加断言,不改替换行为——与 lenient/strict 正交;不一致时渲染被拒绝(`E_RENDER_GUARD`,消息含 missing/extra 双向明细)。
- 与 lint 的 `W_VAR_UNBOUND`(事后提示)互补:render guard 是事前拒绝。

- 本仓只做**识别 + 结构化 + lint**:plan.json 段级含 `transforms` / `sinks` / `dialect`,执行由下游 runtime 负责。
- 错误码:`E_TRANSFORM_EMPTY/PARAM/VALUE`、`E_SINK_EMPTY/UNKNOWN/MODE`、`E_DIALECT_SYNTAX/UNKNOWN/UNSUPPORTED`;lint 另有 `W_DIALECT_UNSUPPORTED` / `E_DANGLING_MODIFIER`(悬挂,error) / `W_MULTI_DIALECT`。
- **不支持 `--@etl`**(历史注解已废弃):历史文件按未知注解原样透传,不报错。

## 10. `run` — 内嵌 sqlite 执行(`@run` 家族真跑)

```sh
vsql run <template.vsql> --db data.db [--date YYYYMMDD] [--render-mode lenient|strict]
```

- `--db <sqlite 文件>`：启用内嵌 sqlite 执行。`@run`（缺省）与 `@run_sqlite` 的取值查询在该库上真执行（白名单 SQL、单列、limit 1000、NULL 跳过、`,` 拼接），结果内联渲染进输出 SQL。
- 方言守卫：`@run_pg` / `@run_mysql` / `@run_oracle` / `@run_spark` 遇 `--db` 报 `E_RUN_CONFIG`（各自方言的执行器在对应 runtime，见 `runtime/jvm/`）。

### `@run` 家族与 runtime-bound 归属（R225 汇总）

| 注解 | 执行归属 | 编译期行为 |
|---|---|---|
| `@run` / `@run_sqlite` | 内嵌 sqlite（`--db` 启用） | 白名单 SQL 真执行，结果内联渲染 |
| `@run_pg` | runtime-bound（JDBC runtime / scenario4 执行器） | 取值查询不执行；变量透传或按 runtime 契约内联 |
| `@run_mysql` / `@run_oracle` / `@run_spark` | runtime-bound | 同上 |

统一边界（R1/R2 红线）：编译器只在 `--db` 显式启用时执行 sqlite 方言的取值查询；
其余 `@run_*` 家族的取值执行一律归属对应 runtime。声明方式统一为
`NAME <- @run_xxx 'SQL'`（块式 `--@var` 内，见 §3）；plan.json 中 `vars` 保留声明
供 runtime 消费，运行期取值函数（get_months 等）属执行器语义，不在编译器承诺内。
- 不传 `--db` 时 `@run` 变量原样透传（同 lenient 语义）。
- R1 合规：执行只发生在 `run` 子命令；`build` 路径（emit-sql / emit-plan / deps / graph / lint）永不执行任何 SQL。

## MCP server（进程级接入）

`adapters/mcp_stdio` 暴露 JSON-RPC（stdio）MCP server，四工具：

| 工具 | 参数 | 返回 |
|---|---|---|
| `vsql_emit` | `{template, dialect?, fragments?}` | 目标方言 SQL |
| `vsql_plan` | `{template, fragments?}` | plan.json |
| `vsql_deps` | `{template, fragments?}` | 依赖报告 |
| `vsql_lint` | `{template, fragments?}` | lint 诊断 |

`template` 为自包含注解 SQL 文本；`fragments` 为可选 `{path: content}` 对象（替代文件加载）。供外部 Agent / mcp-watcher 的 `mcp_tool_call` 触发。

---

## 浏览器 playground（零构建）

`playground/` 单页：粘贴 `.vsql` → 左侧编辑，右侧 Spark / PostgreSQL / deps / graph / plan / lint 六标签实时切换。纯静态页 + `moon build --target js` 产出的 `playground.js`，无 npm / 无打包。构建与打开方式见 [playground/README.md](playground/README.md)。

> 浏览器无文件系统，`--@include` 片段无法解析——playground 输入需自包含（用 `--@var` / 内联 SQL）。
