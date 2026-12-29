# vsql-mbt 使用指南（USAGE）

CLI 入口（JS 后端，随包 cli.js 承诺 Node.js 18 LTS 及以上；本机实测 Node v25.2.1，Node 18 本轮未现场复验）：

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
| `--dialect spark\|postgres\|pg\|mysql`（`pg` 为 postgres 别名） | 目标编译器方言，缺省 `spark`；**仅** `emit-sql` / `dialect` / `dialect-diff` / `preflight` 接受（其余子命令按用法错误退出 2），其他名称非 0 退出 |
| `-h` / `--help` / `--version` | 任意位置生效（R263）：打印 usage / 版本号并退出 0；此前只在「唯一参数」时生效，交给子命令时被静默忽略 |

模板路径只能给一个（R263）：出现第二个 `.vsql` 位置参数（`-o out.vsql` 这类 flag 值不算）时按用法错误退出 2（`more than one template path: …`），不再静默只渲染第一个。

**退出码**（R198 契约，不再 abort/SIGABRT）：`0` = 成功；`1` = 诊断 error（扫描 / 渲染 / lint / preflight 的 error 级发现）；`2` = 用法错误（缺模板、未知子命令、未知 flag、flag 缺值、非法取值如 `--render-mode strcit` / `--date 20261301` 等）；`3` = IO / 环境错误（读模板失败等）。`lint` 与 `preflight` 在存在 error 级发现时退出 1（诊断先打印到 stdout，便于 CI 抓取）。

**flag 白名单**（R247）：已知选项之外的一切 `-` 开头参数都按用法错误退出 2，不再静默忽略；拼错 flag 不会拿到「成功但未渲染」的假绿输出。

**flag 按子命令准入**（R260）：flag 还必须被该子命令真正读取，否则同样按用法错误退出 2（`option <flag> is not supported by '<cmd>'`）。此前「接受但从不读取」的组合（`emit-plan --expand-loops`、`emit-sql --db`、`deps --json` 等）看起来生效、输出却没变。现行矩阵：

| flag | 生效子命令 |
|---|---|
| `-o` | 全部输出类子命令 |
| `--date` / `--render-mode` | `emit-sql` `run` `dialect` `emit-plan` `emit-plan-db` `deps` `graph` `lint` |
| `--dialect` | `emit-sql` `dialect` `dialect-diff` `preflight` |
| `--expand-loops` | `emit-sql` |
| `--db` | `run` |
| `--json` / `--ignore-warn` | `lint` `preflight` |

`--date` / `--render-mode` 由同一个渲染入口（`render_with_flags`）读取，所以 `dialect --date X` 与 `emit-sql --date X` 输出逐字节一致，`dialect --render-mode strict` 与 `emit-sql` 同样会拦截未绑定变量。

**换行与 BOM 归一**（R260/R262）：`core.scan` 在扫描边界把行尾 CRLF 归一为 LF，并剥掉文件**首个** U+FEFF（UTF-8 BOM——PowerShell 5.1 / 记事本默认写入）。CRLF 模板与 LF 模板、带 BOM 与不带 BOM 的同一模板，现在产出相同的 `plan.json`（`statements[].text`）与 emit 输出：BOM 不再混进 SQL 首字节（否则部分数据库把 EF BB BF 当语法错误），plan_hash / 金样逐字节比对也不会被编辑器前置物带偏。BOM 只剥前缀：文件中间出现的 U+FEFF 是内容，原样保留。

**诊断单行**（R262）：一次失败只写一行 stderr（`scan error at line N: [CODE] …` / `render error at line N: [CODE] …` / `cannot read template: …` 等），不再把同一条错误打印两遍；用法错误输出「一句原因 + 一次 usage」。

**管线**：所有子命令共享 读模板 → `core.scan` → 解析 `--@include` 片段（相对模板目录）→ `core.render`（变量替换 / 片段内联）。`--expand-loops` 才会编译期静态展开 loop；`emit-sql` 额外套用方言 transform；`emit-plan` / `deps` / `lint` 跑在渲染后的文本上。直接传 `.vsql` 路径（不写子命令名）默认走 `emit-sql`（W1 兼容）。

下文示例均使用仓库自带脱敏模板 `examples/daily_etl.vsql`（输出节选）。

---

## 1. `emit-sql` — 渲染为目标方言 SQL

```sh
vsql emit-sql <template.vsql> [-o out.sql] [--dialect spark|postgres|pg|mysql]
```

- 渲染注解（`${var}` 替换、`--@include` 片段内联），再套用 `--dialect` 指定的编译器方言（默认 `spark`，`postgres`/`pg` 为 PostgreSQL，`mysql` 为 MySQL 扩展实现）。`--@sql <段名>` 只命名段，不负责文件内联。
- **PostgreSQL `INSERT OVERWRITE` 改写**：`--dialect postgres|pg` 会把每条（多语句逐条）`INSERT OVERWRITE TABLE <t> [PARTITION (col = val)]` 改写成 `DELETE FROM <t> [WHERE col = val];` + `INSERT INTO <t> ...`。PARTITION 子句从原文原样保留大小写与引号——`PARTITION (region='EU-West')` 得到 `WHERE region='EU-West'`（不会被小写化），引号内的 `)` 不会截断子句。逐条改写的切分口径与语句边界一致：双引号标识符（`"a;b"`）与 `/* … */` 块注释内的 `;` 不切；文档里没有可改写语句时输出逐字节原样（连语句间空行都不动）。
- **多列 PARTITION 与语句上方注释**：`PARTITION (dt='x', region='y')` 按顶层逗号拆成 `WHERE dt='x' AND region='y'`（旧实现直接拼逗号，产出非法 SQL）；语句上方的前导 `--` / `/* */` 注释不再让改写整体失效（旧实现只在语句首字符匹配前缀，注释在头就跳过改写，Spark 语法会漏进 PG 产物）。
- **表名以任意空白结束（R269）**：`INSERT OVERWRITE TABLE dwd.t` 换行接 `SELECT` 是最常见的排版，旧扫描只认 ASCII 空格，把下一行吞进表名后产出 `DELETE FROM dwd.t\nSELECT;`——**无条件 DELETE 整表**且语法错；`<TAB>PARTITION (...)` 同理会丢掉谓词。现在换行 / TAB / CR 都会结束表名，`DELETE FROM dwd.t;` + `INSERT INTO dwd.t SELECT …` 与 `DELETE FROM dwd.t WHERE dt='x';` 各自正确。
- **同行块注释不吞语句（R271）**：`/* note */ INSERT OVERWRITE TABLE dwd.t SELECT 1;`（注释与语句同一行）此前按「整行是注释」处理，前缀检查看不到 `insert overwrite table`，于是 Spark 语法原样漏进 PostgreSQL 产物且 exit=0。现在前缀 trivia 逐字符消费（空白 / `--` 至行尾 / `/* … */` 整段），注释前缀逐字保留、代码照常改写；多行块注释的收尾行带代码同理。
- **CTE 前缀的写入也改写（R273）**：`WITH src AS (…) INSERT OVERWRITE TABLE dwd.t SELECT * FROM src;` 的语句头是 `with`，旧前缀检查看不到写入子句，整条语句原样透传（Spark 语法静默漏进 PG 产物、exit=0）。现在按「paren / 引号 / 注释感知」的扫描定位顶层 `insert overwrite table`，CTE 子句与 INSERT 一起保留：`DELETE FROM dwd.t;` + `WITH src AS (…) INSERT INTO dwd.t SELECT * FROM src;`（PG 里 CTE 属于 INSERT，故 DELETE 独立在前）。`PARTITION (…)` 仍转成 `WHERE`；`EXPLAIN …` 与字面量/注释里的同形文本不误改。
- **动态分区不再拼进 WHERE（R277）**：Spark 的 `PARTITION (dt)` / `PARTITION (dt='x', hr)`（裸列名 = 动态分区，按查询结果写分区）**无法**表达成 PG 的静态 `DELETE … WHERE`。旧实现把裸列名原样拼进 WHERE，产出 `DELETE FROM t WHERE dt;` / `DELETE FROM t WHERE dt='x' AND hr;`（非法 SQL）却 exit 0。现在只有带 `=` 的静态谓词会被改写（值里的 `=` 如 `dt='a=b'` 不算动态），动态分区 fail-closed：`emit-sql --dialect postgres` 打印 `E_DIALECT_PARTITION: …` 并 **exit 1**，MCP `vsql_emit` 返回 `isError`，playground 的 PostgreSQL 标签页显示 `dialect error: …`。补 `IS NOT NULL` 会删错行、退成全表 DELETE 会删错分区，两者都比报错更坏，故不做。
- **MySQL（R222 扩展实现）**：`--dialect mysql` 使用反引号标识符转义（内嵌反引号翻倍）与 Spark→MySQL 类型映射（`mysql_type`）；`INSERT OVERWRITE TABLE` 无等价改写，按透传原则原样输出。不承诺完整 MySQL 语法覆盖；`dialect-diff` 仍只对照 Spark/PostgreSQL。
- **loop 展开边界**：默认 `emit-sql` 不展开 `--@loop`（循环体保留原样注解透传，供执行层/调度消费）；需要编译期静态展开（字面范围 ≤100 且两端可落进 Int32）时显式加 `--expand-loops`。这与 executor/dag 层的 `expand_loops()` 契约一致——文档即实现。实例数上限 5000（`lint` 报 `E_LOOP_LIMIT`）：负下界（`-1..1000000`）与超出 Int32 的字面量（`0..4294967296`）同样计入，不会被跳过或回绕成小范围。**展开的迭代体继承 `--date` 与 `--render-mode`**：循环体内的 `${run_date-1}` 与 `{run_date}` 照样按基准日求值，strict 模式下循环体内的未绑定变量同样报错（循环内/外口径一致）。**`parallel_work_id` 两种写法都收**（R264）：规范形态 `--@loop lp1(i) parallel_work_id="w1" {` 与 range 形态 `--@loop r1 in 1..2 parallel_work_id="w1" {`（`<TAB>` 分隔同样算数），括号写法 `[parallel_work_id="w1"]` 作为兼容形态保留；未知/畸形参数一律 `E_LOOP_PARAM` fail-closed。该属性是纯调度属性（不改图），落在 `plan.json` 的 `loops[].parallel_work_id`。
- **单行区块形态**：`--@block b { SET x=1; --}` 与 `--@loop i in 1..2 { SELECT …; --}` 与多行形态语义完全一致（一个节点、字面量范围照常判 `static`）。渲染时它们会规范化为「头部 / 块体 / `--}`」三行，块体只输出一次；终结符行尾的 SQL（`SELECT 2; --}`）也只出现一次。`<sep>` 里含 `{` 的合法写法（`--@loop l(x, '{') { SELECT …; --}`）同样可用（R270：体起始 `{` 的定位按引号感知，不再命中分隔符里的 `{`）。
- `--@save` 声明的落盘路径会被写入（与 `-o` 并存）。plan 里的 `saves[].path` 按 POSIX 形态落库（`out\a.sql` → `out/a.sql`，与 `template` / `segments[].key` 同口径），CLI 自身仍写到原始路径。`saves[]` = `{path, line, mode, kind}`（`plan.db` 的 `saves` 表同列，R278）。
  - `--@save dir:'目录'`：目录形态，**每段一个文件**——无名段 `seg<段序号>.sql`，静态展开的循环每迭代一个 `<循环名>=<值>.sql`；`mode=dynamic` 循环编译期枚举不出迭代值，报 `E_SAVE_DIR_LOOP`（循环内改用引号全路径 `--@save 'out/m_${m}.sql'`，R278）。
  - 写模式 `mode=overwrite|append|ignore|error` 只认**空白分隔的尾 token**；路径里含 `mode=` 三个字符不算声明（`--@save out/mode=1.sql` 是合法路径，R278）。
- 未识别语句原样透传（`pass_through`）。
- 两阶段渲染（可选）：`--date YYYYMMDD` 注入基准日期（日期表达式如 `${run_date-1}`、`{run_month-1&1}`、`${run_week&1}` 在编译期算掉）；`--render-mode lenient|strict` 选渲染严格度（默认 lenient——未绑定占位符原样透传留给执行层；strict 模拟执行层,未绑定即报错）。单日期形如 `run_(week|month)(_begin|_end)?(_std)?([+-]N)?(&K)?`，`[+-]N` 与 `&K` 都可单独出现：`run_week&1` = 基准周周一、`run_month&15` = 基准月 15 日、`run_month-1&31` = 上月末（月短自动截断）；裸 `run_week` / `run_month`（既不偏移也不 `&K`）仍判非法。
不传 `--date` 时日期表达式原样下沉。选项可放在模板路径前或后（含首位）；偏移/计数超出 Int32 的日期表达式按非法处理（lenient 透传、strict 报错），不会回绕成小偏移。**算出的日期也必须在输出域内（年 1..9999）**：`${run_date+2147483647}`、`${run_month-24313}`、`${run_month+100000}` 一律按非法处理（lenient 透传、strict 报 `E_DATE_EXPR`），不会输出 `-58775850622` / `00000001` / `103590501` 这类非 `yyyyMMdd` 形态；`run_days>2147483647` 这类整表落在域外的列表同样立即判非法（不再先造 21 亿个元素）。日期按 proleptic Gregorian 换算，`1970` 年前与 `2000` 年前的历史基准日同样准确（`--date 19991231` → `19991231`，1970 年前的 `run_week_begin` / `run_week_end` 正确落在 ISO 周一到周日）。
  - 基准日只接受 `yyyyMMdd` 与 `yyyy-MM-dd` 两种形式（后者要求位置 4/7 是 `-`、三段全数字）；`2026/12/03`、`20261301` 这类非法值直接退出 2，不会被静默丢掉基准日再输出未渲染文本。
  - 语句切分口径：行尾 `--` 注释先剥离再判定（单引号字面量、双引号标识符与 `/* … */` 块注释内的 `--` 都不算注释），只有「括号深度 0 且不在引号/块注释内」的 `;` 才是终结符——多行字面量里的 `;`、注释里的撇号都不会改变语句边界。块注释可跨行。
- `--@var` 块式两种写法等价（R263）：opener 行直接带条目（`--@var { x <- 'a' ;` 后接 `--}`）与行内终结（`--@var { x <- 'a' --}`）都会绑定 `x`——前者此前被整行静默丢弃。`@run` 家族的 SQL 必须单引号（`@run_pg 'SELECT …'`）；双引号形态报 `E_VAR_ENTRY`，因为引号字符会原样留在绑定值里、产出非法 SQL。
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
  - **输出规模上限 1,000,000 字符**（R270）：`repeat` 的 `字符数 × 次数`、`pad`/`pad_right` 的宽度超过上限记 `BadArg`（lenient 原样透传）。这些数值本身是 Int32 内的合法整数，但 `repeat('ab','2147483647')` / `pad('x','2147483647')` 旧实现会逐字符写 21 亿次、**挂死渲染**（实测 8 s 无返回）；绑定期变量本只承载日期/标识/分隔符等元数据，超限即视为笔误。
  - lint 不再把 `$${X}` 当引用（R270）：渲染层 escape-wins，`$${X}` 输出字面量 `${X}`，因此 `$${nope}` / `$${run_date+1}` 不会再报 `W_VAR_UNBOUND` / `W_DATE_WITHOUT_BIND`；非转义的 `${nope}` 仍照常提示。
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
- `vars[]` = `{name, value, line, kind, dialect, run_form}`（R264）：`kind` ∈ `str`/`file`/`expr`/`run`/`run_file`，run 家族另带 `dialect`（`sqlite`/`pg`/…）与 `run_form`（`sql` / `file`）。缺了这三个键，消费方就分不清 `ids <- @run_pg 'select …'`（value 是要执行的 SQL）与字面量 `ids <- 'select …'`；`emit-plan-db` 的 `vars` 表一直有这三列，两视图必须同内容。
- `loops[]` 一律带 `parallel_work_id`（R264，纯调度属性；空串 = 并行）：paren 款 `{name, var, sep, line, end_line, parallel_work_id, mode}`，range 款 `{name, start, end, line, end_line, parallel_work_id, mode}`。
- 供 fist-mbt 任务 DAG、CI 静态检查与人工复核消费。
- **`statements[]` 只装真有 SQL 的块**（R282）：注解组（`--@check` / `--@depgate` 单独成段）与纯注释块不产语句节点——它们与后面的 SQL 之间隔空行时，旧实现会各自成为一条 `deps: []` 的「幽灵语句」（按语句派发的执行器会拿到一个只含注释的 no-op 节点）。带 SQL 的注解行不受影响（`--@block b { SET x=1; --}` 仍是语句，`SELECT 1 --}` 仍保留 SQL）。

输出（`emit-plan examples/daily_etl.vsql`，节选）：

```json
{
  "version": 1,
  "template": "examples/daily_etl.vsql",
  "vars": [
    { "name": "dt", "value": "2026-11-28", "line": 1, "kind": "str", "dialect": "", "run_form": "sql" },
    { "name": "schema", "value": "dwh", "line": 2, "kind": "str", "dialect": "", "run_form": "sql" }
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
- `checks` 表的列与 `plan.json` 的 `checks[]` 对齐：`(rule, target, op, expected, spec, line, mode, opts)`（R265）。`spec` 是整条门禁原文、`opts` 是同一份选项对象的 JSON 文本（按解析序、空为 `{}`）——结构化门禁（`--@depgate need=…` / `--@check assert expect=>0` / `resgate` / `tb`）**只把内容写在这两列**里，`target/op/expected` 三列仅承载 v0 legacy 三元组（结构化模式恒空）；缺了它们，视图里的门禁就退化成 `('','','','',2,'dep')`。
- 字符串值按单引号翻倍转义；表序与列序固定（可复现）。

---

## 3. `deps` — 表级依赖报告

```sh
vsql deps <template.vsql> [-o deps.txt]
```

- 从渲染后 SQL 反演表级依赖：每条语句的 read / write 边（含分区谓词与行号），再列出汇总边。
- 依赖方向单向：写表 ← 读表。
- 表名支持反引号与双引号标识符（`FROM "ods"."t"` → `ods.t`，`""` 转义折叠）；语句内 CTE 别名（`WITH c AS (…) … FROM c`）不计入 read 边。
- **另一种引号在标识符里是数据（R269）**：只剥真正开启该标识符的定界符——`FROM `tbl"x`` → `tbl"x`、`FROM "a`b"` → `a`b`（旧实现把两种引号一起剥，塌成 `tblx` / `ab`，可能与真实表撞名）；成对定界符仍折叠成一个字面引号（`"a""b"` → `a"b`），CTE 别名与 read 边用同一规则，不会多出幽灵读边。
- **反引号标识符是数据区（R268）**：`` SELECT `x from t` `` 不会产出 `t` 的读边，`` `it's` `` 里的撇号也不会吞掉真正的 `FROM`（与语句切分同一套词法边界）。分区列带壳同样算谓词：`WHERE `dt` = '2026-01-01'` / `WHERE "dt" = …` 不再误报 `full_table_scan`。
- **括号组前的注释是 trivia（R272）**：`FROM (/* note */ SELECT … FROM ods.t)`、`FROM (\n-- note\nSELECT …)` 仍按查询组解析，子查询的表照常算读边；注释不会被当成组的首个词（旧实现只跳空白，整组被判表达式组、读边全丢）。函数实参里的 `FROM`（`EXTRACT(YEAR FROM dt)`）依旧不算读边。
- **语句前的注释也是 trivia（R273）**：`--@sql s1` / `-- note` / `/* note */` 在前导行时，`WITH c AS (…) SELECT * FROM c` 的 CTE 别名照常被识别，不会多出 `c` 的幻灵读边与假 `W_UNCOVERED_DEP`（旧实现只跳空白，CTE 清单为空）。
- **占位符埋在表名里也算动态表（R275）**：判据是**整段表表达式**而不是 token 首字符，所以 `FROM dwd.t_${sfx}`、`FROM "${db}".orders` 与 `FROM ${tbl}` 一样只出 `dynamic_table` 行（不进 read 边、不报 `W_DYNAMIC_TABLE` 之外的东西）。旧实现只看首字符，`dwd.t_${sfx}` 会被截成**幽灵读边 `dwd.t_`**（不存在的表进 deps/plan/lineage/DAG，lint 还给它配一条假 `W_UNCOVERED_DEP`）。注释里的 `{`（`FROM ods.t/*{x}*/`）与字符串字面量里的 `{` 不算表名，真实读边照常保留。已知边界：动态**写**目标（`INSERT INTO dwd.t_${sfx}`）暂无载荷字段承载。
- **`JOIN` 与 `FROM` 共用同一个表项读取器；`S<n> -> table` 边按语句计（R280）**：`JOIN` 后的表项与 FROM 列表同口径，所以 `CROSS JOIN UNNEST(arr)`、`JOIN EXPLODE(arr)`、`JOIN TABLE(flatten(…))`、`LEFT JOIN LATERAL (…)` 都不出读边（旧实现只在 JOIN 这条路径上造出 `read UNNEST` / `read EXPLODE` / `read TABLE` / `read LATERAL`，`graph` 多出幽灵节点、`lint` 多出假 `W_UNCOVERED_DEP`）。末尾的 `S<n> -> table [read|write]` 边是**逐语句**的：两条语句读同一张表就是两条边、两条语句写同一张表也是两条（旧实现按表去重，第二条静默无边，与上面的 `S<n>: read …` 行自相矛盾）。另外表列表/CTE 别名的枚举没有「够用就停」的小上限——23 张表以上的 `FROM` 列表、65 个以上的 CTE 都不会被截断。
- **写语句的修饰符不是表名；`REPLACE` 也是写（R281）**：`INSERT` 与表名之间的方言修饰符按白名单跳过——`INSERT IGNORE [INTO] t`（MySQL）、`INSERT OR REPLACE|IGNORE|ABORT|FAIL|ROLLBACK [INTO] t`（SQLite，`@run` 的默认方言）、`INSERT [LOW|HIGH]_PRIORITY|DELAYED …` 都写出真实目标表；旧实现把 `IGNORE` / `OR` 当表名，产出**幽灵写边**（`write IGNORE`）而真表无写边。修饰符只在后面还跟着 `INTO` / `OVERWRITE` / `TABLE` 或另一个修饰符时才跳过，因此一张真叫 `ignore` 的表（`INSERT INTO ignore …`）不会被吃掉。MySQL 的 `REPLACE [INTO] <t>` 是 upsert（插入并覆盖），按 `Insert` 类记写边——旧实现只收它的 `SELECT` 读源、整条写边消失。
- **`FROM` 后面是表引用列表（R279）**：`deps` 按子句枚举整条表列表，不再「只取关键字后的第一个 token」。所以 `FROM ods.a, ods.b`（隐式连接）、`[LEFT|RIGHT|FULL|INNER|CROSS|NATURAL] JOIN` 链、括号表引用 `FROM (ods.a)` / `JOIN (ods.b JOIN ods.c ON …)`、以及 PostgreSQL 的 `DELETE FROM t USING s` 源表全部逐张收边；旧实现只收第一张（`FROM a, b` 里 `b` 从 deps/plan/lineage/DAG 里消失，`FROM (a)` 更是零读边，`DELETE … USING` 只剩写目标）。不是表的东西不造边：查询组 `(SELECT …)` / `(WITH …)` / `(VALUES …)`、表函数 `UNNEST(…)` / `EXPLODE(…)` / `TABLE(…)`、`LATERAL (…)` 包装、`ONLY`、`JOIN … USING (col, …)` 的列清单。子句关键字（`WHERE` / `GROUP` / `ORDER` / `ON` / `USING` / `UNION` …）终止列表，因此 `GROUP BY a, b`、`IN (1, 2)`、`f(x, y)` 里的逗号不会被当表分隔符。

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
- 节点 id 由表名清洗（非标识符字符→`_`）；清洗后撞车（`a.b` 与 `a_b`）时自动追加确定性哈希后缀，两张表都保留。消解跑到**不动点**（R281）：若某张表的清洗名恰好等于另一张表追加后缀后的 id（`ods.users` + `ods_users` 撞车得到 `ods_users__50yd`，再来一张真叫 `ods_users__50yd` 的表），仍会继续加盐重算直到**全部节点 id 两两不同**——旧实现只比 base id，这种情形仍会输出重复 id、把两张真表画成一个节点。标签里的双引号（PG/Spark `"a""b"` 折叠为 `a"b`）写成 mermaid 实体 `#quot;`，保证输出始终可解析。同源的 `emit_dot()`（DOT `digraph`）与之结构一致，标签按 `\"` / `\\` 转义。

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
| `W_DANGEROUS` | warning | 渲染 SQL 含 DROP / TRUNCATE / DELETE / ALTER（只认代码：多行注释/字面量正文不算，R273） |
| `W_FULL_TABLE_SCAN` | warning | 读语句未过滤分区类列（dt/ds/pt） |
| `W_MISSING_ANNOTATION` | warning | 文档有 SQL 但无任何 vsql 注解 |
| `W_VAR_UNBOUND` | warning | 引用了未绑定的变量名（`${x}` / 裸 `$x` / 裸 `{x}`），lenient 下原样透传给执行器 |

- **`E_PARALLEL_VAR` 判的是「引用」，不是「整串 `${X}`」（R275）**：`parallel_work_id="job-${nope}"` 这种「固定前缀 + 变量」的写法与 `"${nope}"` 同样报 error（退出 1）；`$${nope}` 是转义后的字面量，不报。旧实现只认整串形态，拼接写法里的未定义引用静默通过（只剩 advisory 的 `W_VAR_UNBOUND`）。
- **`--json` 是合法 JSON，含控制字符也一样（R275）**：诊断消息会回显用户输入（如 `--@sink` 的整条 spec），其中若有 C0 控制字符，一律按 `\u00XX` 转义，`JSON.parse` 可直接解析（旧实现只转义 `"` `\` `\n` `\r` `\t`，其余控制字符裸写 ⇒ 非法 JSON）。

- **`W_VAR_UNBOUND` 只对「名字」报，不对字符串字面量报**：PG 美元引用 `$tag$ … $tag$` 是**字符串**，开标记的 tag 不是变量名——旧实现把 `SELECT $tag$ hi $tag$;` 报成两条一模一样的 `W_VAR_UNBOUND variable \`tag\``（R265 已收口；配对的闭标记整段吞掉，不再逐字符重扫）。裸 `$x` / `{x}` 的提醒保留（渲染器不替换它们，见 §4 占位符裁定）。

- **依赖归属按语句块计（R267）**：`DocSeg.stmts` 与 plan 的语句切分同口径——顶层 `;` **和空行**都是语句边界，美元引用（`$tag$ … $tag$`）、反引号标识符与注释是数据。于是空行分隔（无分号）模板里的每条语句都参与 `W_UNCOVERED_DEP` / `E_ORDER_CONFLICT` 归属；`--@block` 整块按 1 条计。
- **函数实参里的 `FROM` 不是表引用（R271）**：`deps` 的读边按括号组分流——组内首个词是 `SELECT` / `WITH` 的是查询组（子查询、派生表，含 `EXISTS (…)` / `IN (…)`），其中的 `FROM` 是真读边；表达式组（函数实参列表）里的关键字不算 SQL 结构。所以 `SELECT EXTRACT(YEAR FROM dt), SUBSTRING(name FROM 2 FOR 3) FROM ods.t` 只报 `read ods.t` 一条（旧实现另造 `read dt` / `read 2` 两条幽灵依赖，连带污染 plan 节点与 `W_UNCOVERED_DEP`）。
- 渲染失败时退回透传文本做结构检查（未定义变量等仍能报）。
- 退出码：存在 error 级发现 → 1（诊断在 stdout，摘要摘到 stderr）。
- **severity 覆盖**：模板同目录的 `project.yaml` 可写 `lint:` 块把某条码升降级（`W_DANGEROUS: error` 后 `DELETE` 直接让 `lint` / `preflight` 退出 1）。level 只认 `error` / `warning`（可带行尾注释）；写成 `Error` / `err` / 空值或缺冒号的行一律 `E_RUN_CONFIG` fail-closed（退出 1），不再静默丢弃——否则「以为升级了 severity、实际仍是 warning」的假绿会直接放过危险语句。
- **覆盖范围只到 lint findings**：扫描阶段的语法错误（`E_BLOCK_UNMATCHED`、`E_LOOP_SYNTAX`、`E_VAR_*` 等）不是 lint finding，写进 `lint:` 块也不会降级——`preflight` 对「扫不过的文档」恒 exit 1（R261）。
- **`project.yaml` 可带 UTF-8 BOM**：首行 U+FEFF 在解析前被剥离，`lint:` / `dialects:` 等区块照常生效（PowerShell 5.1 默认就写 BOM；R261）。

脱敏示例——未闭合循环 + 全表扫描（`examples/demo_bad.vsql`）：

输出（`lint examples/demo_bad.vsql`，exit=1）：

```text
E:2 E_LOOP_UNCLOSED loop `i` opened at line 2 is not closed with --@endloop
W:1 W_FULL_TABLE_SCAN statement reads a table without a partition-like predicate (dt/ds/pt)
W:2 W_UNCOVERED_DEP table read but not covered by --@after chain: dwh.t1
W:1 W_VAR_LINE_DEPRECATED --@var line form is deprecated; use the block form `--@var { NAME <- 'value' --}`
```

干净模板（`lint` 一份自产自销的模板，exit=0）：

```text
ok
```

`lint examples/daily_etl.vsql`（exit=0，有 warning）：其 `--@include` 片段读 `ods.items_raw`，而文件本身没有 `--@after`，因此报 `W_UNCOVERED_DEP`；同时演示模板仍用已弃用的行式 `--@var`，报两条 `W_VAR_LINE_DEPRECATED`（R267 的段归属修复让前者可见）：

```text
W:6 W_UNCOVERED_DEP table read but not covered by --@after chain: ods.items_raw
W:1 W_VAR_LINE_DEPRECATED --@var line form is deprecated; use the block form `--@var { NAME <- 'value' --}`
W:2 W_VAR_LINE_DEPRECATED --@var line form is deprecated; use the block form `--@var { NAME <- 'value' --}`
```

---

## 6. `dialect` — 指定方言渲染

```sh
vsql dialect <template.vsql> --dialect postgres [-o out.sql]
```

- 与 `emit-sql` 共用同一方言选择函数（`spark` 默认 / `postgres` 或 `pg` / `mysql`）；未知方言返回 `E_DIALECT_UNSUPPORTED` 并非 0 退出。`emit-sql --dialect postgres` 与 `dialect ... --dialect postgres` 输出一致。
- 渲染口径也与 `emit-sql` 完全一致（R260）：同样读取 `--date` / `--render-mode`，共用 `render_with_flags`。`dialect --date 20260101` 会把 `${run_date}` 算成 `20260101`（此前静默忽略基准日，输出未渲染文本），`dialect --render-mode strict` 对未绑定变量同样退出 1。
- 方言差异锁定在标识符转义 / 占位符约定 / 类型映射 / 语句级改写（PG 侧 `INSERT OVERWRITE TABLE` → DELETE+INSERT；MySQL 侧语句透传），见 `dialect-diff`。

---

## 7. `dialect-diff` — 方言差异报告

```sh
vsql dialect-diff <template.vsql> [-o diff.md]
```

- 同一模板在 Spark / PostgreSQL 下的 emit 差异对照（markdown）：标识符转义、参数占位符、类型映射、双侧 emit 输出。
- 报告里嵌入的模板文本走同一套 `normalize_source`（R263）：BOM 只剥前缀、CRLF 归一为 LF，所以工作区 `project.yaml` / `report.md` 不会因编辑器前置物出现混行或首字节 EF BB BF。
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

脱敏示例（与 lint 相同输入 `examples/demo_bad.vsql`，exit=1）：

```text
E:2 E_LOOP_UNCLOSED loop `i` opened at line 2 is not closed with --@endloop
W:1 W_FULL_TABLE_SCAN statement reads a table without a partition-like predicate (dt/ds/pt)
W:2 W_UNCOVERED_DEP table read but not covered by --@after chain: dwh.t1
W:1 W_VAR_LINE_DEPRECATED --@var line form is deprecated; use the block form `--@var { NAME <- 'value' --}`
sink: 0 / transform: 0 / dialect:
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
- **"渲染引用"只算真正会被替换的形态**：`${X}` 与单花括号日期表达式 `{run_date±N}`。裸 `$X` 是字面量（见 §4 占位符裁定），因此 PG 位置参数 `$1` / 美元引用 `$tag$ … $tag$` 不会被 `--@render none` 误判（R261）；裸标识符 `{col}` 同理是字面量（渲染器 `write_brace_escaped` 只算日期表达式），`--@render none` 对 `SELECT '{col}'` 不再误杀（R265）。
- 与 lint 的 `W_VAR_UNBOUND`(事后提示)互补:render guard 是事前拒绝。

- 本仓只做**识别 + 结构化 + lint**:plan.json 段级含 `transforms` / `sinks` / `dialect`,执行由下游 runtime 负责。
- **作用域真的是一段**（R282）：`dialect` 包里的 `render_dialect`（段级方言渲染入口）过去把命中的方言一路带到文档结尾——`--@dialect pg` 后跟两条 `INSERT OVERWRITE TABLE` 会**两条都**改写成 `DELETE + INSERT`，而 plan 只给第一段记了 `dialect`。现在段修饰符随「那一段」渲染完即清空；`--@block` / `--@loop` 整块是一个节点（体内多行同属一段），区块结束才清空。
- 错误码:`E_TRANSFORM_EMPTY/PARAM/VALUE`、`E_SINK_EMPTY/UNKNOWN/MODE`、`E_DIALECT_SYNTAX/UNKNOWN/UNSUPPORTED`;lint 另有 `W_DIALECT_UNSUPPORTED` / `E_DANGLING_MODIFIER`(悬挂,error) / `W_MULTI_DIALECT`。
- **不支持 `--@etl`**(历史注解已废弃):历史文件按未知注解原样透传,不报错。

## 10. `run` — 内嵌 sqlite 执行(`@run` 家族真跑)

```sh
vsql run <template.vsql> --db data.db [--date YYYYMMDD] [--render-mode lenient|strict]
```

- `--db <sqlite 文件>`：启用内嵌 sqlite 执行。`@run`（缺省）与 `@run_sqlite` 的取值查询在该库上真执行（白名单 SQL、单列、limit 1000、NULL 跳过、`,` 拼接），结果内联渲染进输出 SQL。
- **单句白名单的 `;` 按数据区间判（R271）**：`run_query_allowed` 用语句切分器（`split_statements`）数语句块，字符串字面量、注释、美元引用、反引号标识符里的分号是数据——`SELECT ';' AS sep`、`SELECT 1 -- a; b`、`SELECT $tag$ a;b $tag$` 都是合法单句；只有**真正的第二条语句**才被拒（`SELECT 1; SELECT 2`）。只有注释的尾块不算第二句（`SELECT 1; -- done` 仍通过）。
- **白名单在真执行那一层生效（R274）**：`@run` / `@run_sqlite` 的取值必须是**单句只读** `SELECT`/`WITH`，否则执行前就报 `E_RUN_DENIED`（策略拒绝）——实测前 `PRAGMA journal_mode = WAL`、`DELETE … RETURNING` 这类非只读语句会被真的执行进 `--db` 库。判首词时**前导注释/空白不算代码**，所以 `/* nightly */ SELECT 1`、`-- daily` 换行后的 `SELECT 1` 都是合法取值；关键字要求**词边界**（`selectx` 不是 `SELECT`）。多语句（`SELECT 1; SELECT 2`）同样按 §2.2「必须单句」直接拒绝，不再「只执行首条」。
- **结果必须单列（R274）**：`SELECT a, b FROM t` 报 `E_RUN_CONFIG`（`multi-column result; @run must select exactly one column`），不再静默取第 0 列；取值失败时错误信息逐码给出原因（打不开库 / prepare 失败 / 无列 / 多列 / 缓冲不足）。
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

### `project.yaml` 的 `dialects:` 注册表与 `default`（R268）

```yaml
dialects:
  default: pg          # plain `@run` 解析到哪个方言（缺省 sqlite）
  pg:
    host: 127.0.0.1
    port: 5432
```

- `default:` 是**选择器不是方言**：`resolve_run_dialect("")`（即 plain `@run`）按它解析；缺省不写仍回落到内嵌 `sqlite`。`default:` 里的名字若不在注册表内、或值写成空，一律 `E_RUN_CONFIG` fail-closed。
- 缩进 2 空格 = 方言名（进注册表），更深 = 该方言的字段明细（`*_ref` 收进 `credential_refs`，须 `env:` / `file:` 前缀）。
- 已知缺口：本仓的 `run` 子命令目前只真跑内嵌 sqlite；`@run_pg` 一类按契约归属 runtime，`resolve_run_dialect` 的结果在 runtime 侧消费。

## MCP server（进程级接入）

`adapters/mcp_stdio` 暴露 JSON-RPC（stdio）MCP server，四工具：

| 工具 | 参数 | 返回 |
|---|---|---|
| `vsql_emit` | `{template, dialect?, fragments?}` | 目标方言 SQL |
| `vsql_plan` | `{template, fragments?}` | plan.json |
| `vsql_deps` | `{template, fragments?}` | 依赖报告 |
| `vsql_lint` | `{template, fragments?}` | lint 诊断 |

`template` 为自包含注解 SQL 文本；`fragments` 为可选 `{path: content}` 对象（替代文件加载）。供外部 Agent / mcp-watcher 的 `mcp_tool_call` 触发。

请求 `id` 按 JSON-RPC 2.0 的**规范全集**处理：`String` / `Number` / `null` 都算「有 id」，服务器**逐字原样**回显（`{"id":"abc-1"}` → `{"id":"abc-1",…}`、`{"id":null}` → `{"id":null,…}`、`{"id":1.50}` → `{"id":1.50,…}`、`{"id":4294967297}` 不会被收窄成 `2147483647`），只有**没有 id 成员**的消息才按通知处理、不返回帧。历史坑（均已修）：R277 前只认数字 id，字符串 id 的请求一个字节都不回；R279 前 `"id":null` 被当通知（同样零回帧），且数字 id 经 32 位 `to_int()` 饱和、词形被改写，回执携带的是客户端从未用过的 id（日志里看着「有响应」，却无法配对）。

`vsql_emit` 的 `dialect` 与 CLI 同一套别名归一（`pg`/`postgresql` → postgres、`sparksql` → spark、大小写无关）；支持 `spark` / `postgres` / `mysql`（R222 扩展实现），未知名或合法但无渲染器的名字（`sqlite`/`oracle`）返回显式错误，不再静默按 spark 渲染（R272）。

---

## 浏览器 playground（零构建）

`playground/` 单页：粘贴 `.vsql` → 左侧编辑，右侧 Spark / PostgreSQL / deps / graph / plan / lint 六标签实时切换。纯静态页 + `moon build --target js` 产出的 `playground.js`，无 npm / 无打包。构建与打开方式见 [playground/README.md](playground/README.md)。

> 浏览器无文件系统，`--@include` 片段无法解析——playground 输入需自包含（用 `--@var` / 内联 SQL）。
