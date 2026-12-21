# Changelog

本项目遵循语义化版本。mooncakes.io 的发布版本与仓库 tag 一一对应：`vX.Y.Z` tag 指向该版本实际发布时的提交。

## [0.1.4] - 2026-12-21

`v0.1.3` 之后到本轮发布前的全部仓库变更（R242–R259 巡检修复 + W6/W7/W8 功能面）。

### W7/W8 功能面（2026-12-21）

- **`emit-plan-db` 子命令**：plan 同内容 sqlite 视图（`__plan_meta`/`vars`/`loops`/`checks`/`statements`/`saves`/`segments` 七表脚本，§2 输出契约——apply 即得 plan.db）。
- **lint/preflight severity 接线**：模板同目录 `project.yaml` 的 `lint:` 块升降级（`W_UNCOVERED_DEP: error` 后 `lint`/`preflight` 退出 1）；非法 level（`Error`/`err`/空值/缺冒号）一律 `E_RUN_CONFIG` fail-closed。
- **`credential_refs` 凭据引用解析**：dialect 内 `*_ref` 收集（键名 `<dialect>.<key>` 保序）+ `env:`/`file:` 前缀校验（明文/空值 `E_RUN_CONFIG`）——§13 凭据只引用约束首次进 parse_config。
- **CLI 加固**：`emit-plan-db` 入 `is_known_command` 白名单 + doctor 自检项（meta+vars+segments 三锚点）；R247 flag 白名单延续。

### 巡检修复（2026-12-21，R259）

- **渲染守卫补收单花括号日期算术**：`core/render_guard.mbt::render_sites` 对 `{X}` 只收标识符，`{run_date-1}` 因此逃过 `--@render none` / `vars=` 断言——而渲染层对同一形态真求值（`--date 20260101` 输出 `20251231`），「声明不渲染」的段静默被替换（与 R258 的 lint 缺口同族、另一调用点）。收集条件改为 `is_ident(X) || is_date_expr(X)`。锁 `core/core_test.mbt`（R259，2 条：`--@render none` 报 `E_RENDER_GUARD` + 同段 `auto` 渲染出 `20251231` 的对照断言；变异退回 `is_ident` 红 2 条）。
- **`lint:` 块 severity 覆盖 fail-closed**：`core/config.mbt::parse_config` 旧实现对非法 level 静默丢弃整条覆盖——`W_DANGEROUS: Error`（大小写错）/ `W_DANGEROUS:`（空值）/ 缺冒号行都「看起来升级了 severity，实际仍是 warning」，门禁假绿（与 BUG-48 的「配置静默丢注册」同族）。现改为 `E_RUN_CONFIG` 显式拒绝，level 先剥行尾注释再判定（`error  # note` 仍合法）。
- **`pad_left`/`pad` 的 3 参形态**：`core/strfunc.mbt` 只接受 `(s, w)`，文档（USAGE「补齐」一行）未声明填充字符，本轮不改行为；已在 USAGE 标注实参形态，避免按 3 参调用时被静默透传。

### 巡检修复（2026-12-21，R258）

- **静态展开循环体继承渲染参数**：`expand_loops` 的 static 分支原先只传位置参数，迭代体按 `Lenient` + 无基准日渲染——`--expand-loops --date` 在循环体内被丢弃（`{run_date}` 原样透传），`--render-mode strict` 也不再拦截未绑定变量。锁 `core/core_test.mbt`（R258，2 条；变异删 `mode~/base~` 两条红）。
- **lint 补报单花括号日期算术**：`{run_date-1}` 不是标识符，旧扫描只收标识符形态的 `{X}`，于是渲染层会求值、执行层会 `E_DATE_UNBOUND` 的形态恰是 lint 沉默的形态。锁 `analyze/lint_test.mbt`（R258，含 `{0}` 不误报断言；变异退回 `is_ident` 红 1 条）。
- **`graph`（mermaid）标签转义**：表名含双引号（PG/Spark `"a""b"` ≙ `a"b`）时不再输出非法 `["a"b"]`，改写 mermaid 实体 `#quot;`。锁 `tests/w3_golden_test.mbt`（R258；变异令转义早退红 1 条）。
- **`emit_dot` 与 `emit_mermaid` 同源**：不再按清洗后 id 去重（`a.b` 与 `a_b` 曾塌成一个节点并留 `a_b -> a_b` 自环），改用两遍式冲突消解 + 标签转义（`\`、`"`）。锁 `tests/w3_golden_test.mbt`（R258，2 条；变异退回单遍 id 红 1 条）。
- **plan.db 同源用例自相矛盾**：`tests/w2_golden_test.mbt` 传 `t.vsql` 却断言脚本含 golden 路径（不可能通过，且从未被编进测试二进制）；改为传被测模板路径，重编后转绿。

### 巡检修复（2026-12-21，R257）

- **PG 改写多列分区**：`PARTITION (dt='x', region='y')` 由 `WHERE dt='x', region='y'`（非法 SQL）修正为 `AND` 连接；表名后多空格同样识别分区子句。锁 `dialect/dialect_test.mbt`（R257，变异 `AND`→`,` 红 1 条）。
- **PG 改写前导注释**：`INSERT OVERWRITE` 上方有 `--` / `/* */` 注释时不再整体跳过改写（原先 Spark 语法静默漏进 PG 产物、exit 0）。锁 `dialect/dialect_test.mbt`（R257，变异去掉 trivia 剥离红 1 条）。
- **`dialect-diff` 与 `@emit.emit_sql` 改用 `transform_document`**：多语句模板的 postgres 段落不再只改首条（报告不再展示非法 PG）。锁 `dialect/dialect_test.mbt` / `emit/emit_test.mbt`（R257）。
- **config 区块头识别**：`dialects:  # 注释` / `dialects :` 不再丢方言注册；`dialects: pg` 这类带非空值的区块头改为 fail-closed。锁 `core/config_test.mbt`（R257，4 条）。
- **`--@check` 解析码接入 lint/preflight**：未知选项 / 非整数取值 / 不兼容组合不再静默通过闸门。锁 `analyze/lint_test.mbt`（R257，2 条）。

### `--@var` 字符串函数（R232–R238）

- `--@var` 块内 `NAME <- func(args)` 支持 bind 期字符串函数求值，参数可为单引号字面量、已绑定变量或嵌套调用（引号内逗号/括号不参与切参）。覆盖 `upper/lower/trim/ltrim/rtrim/length/replace/split/concat/format/sprintf/join/pad/pad_left/pad_right/repeat/substr/contains/startswith/endswith/indexof/count`；语义与函数清单见 `USAGE.md` / `docs/GRAMMAR_NOTES.md §G`，金样 `tests/golden/project/365_strfunc.{vsql,sql}`。
- 未识别函数名 / 参数不匹配 / 括号不配对按 lenient 语义原样透传（保留 runtime 函数如 `get_months(...)` 的下沉能力），不阻断编译。
- 巡检修复（2026-12-17）三处真实缺陷并加回归锁：① 引号内右括号（`concat('abc)', 'x')`）被误计入括号深度致配对失败；② `substr` 负长度/起点越界致切片端点倒置（曾静默返回错值，native 有 panic 风险）；③ 自引用变量（`A <- upper(A)`）因递归深度未递增而无限递归。锁在 `core/strfunc_wbtest.mbt`、`core/strfunc_test.mbt`。
- 巡检修复（2026-12-18，R239）：整型参数越界不再回绕——`str_parse_int` 先比后乘，`repeat('ab','4294967297')` 由静默产出 `ab` 改为显式 `BadArg`；锁 `core/strfunc_test.mbt`。

### 区块单节点 / plan 文本边界（R240–R241）

- `analyze/sqltext.mbt`：`--@block … { … --}` 与 `--@loop … --@endloop` / `--@loop … { … --}` 整块作为**单节点**切分，体内顶层 `;`、空行不再切段；`--}` / `--@endloop` 终结行不再成为独立语句（旧行为会在 plan 里留下幽灵 `--@endloop` 节点）。
- `emit/plan.mbt`：`stmt_text` 按语句块自身的 `[start,end]` 行界取文本，不再「扫到下一个空行」——旧实现会把下一条语句的文本重复并入上一条（金样 `109_plan_dollar_passthrough` 曾出现双份文本）。
- 单行区块形态（`--@block b { SET x=1; --}` / `SELECT 1 --}`）不再被误判为「纯注解」整块丢弃：先剥行尾 `--}` 再分类，`--@var` 块体仍按注解处理（其正文是 `<-` 表达式，不是 SQL）。
- 金样 `105b_plan_loops_paren` / `109_plan_dollar_passthrough` 同步为单节点口径；回归锁在 `analyze/analyze_test.mbt`（4 条：内联终结、单行 block、终结行非语句、块内空行）。

### 巡检修复（2026-12-18，R242）

- `--@loop` 上限判定改为 Int64 计数 + 整数形状识别：旧实现用只收数字的 Int32 解析器，负下界（`-1..1000000`，100 万实例）整段跳过 `E_LOOP_LIMIT`，溢出字面量（`0..4294967296`）回绕成 1 实例并被标为 `static`——`--expand-loops` 会试图展开 42 亿次。现在两种都正确报 `E_LOOP_LIMIT` / 降级 `dynamic`；锁在 `core/scan_wbtest.mbt`、`analyze/lint_test.mbt`。
- `--@var` 引号字面量中的 `;` 不再切分条目（`A <- 'x;y'` 是一个条目；此前块式与内联式都报 `E_VAR_ENTRY`），且条目按整段子串切分：旧的逐字符重建会拆散代理对，含 emoji / 生僻字的变量值被静默丢弃。锁在 `core/scan_wbtest.mbt`。
- plan 的 legacy check `target` 保留非 BMP 字符：`emit/plan.mbt` 的 `split_words` 同样改为整段切分，`--@check 表😀 > 0` 不再把 target 截成 `表`（`spec` 原本完整，两字段互相矛盾）。锁 `emit/plan_test.mbt`。

### 巡检修复（2026-12-19，R243）

- `join(list, sep)` 参数不再用反：`list` 按 `split` 的逗号列表语义切分，再用 `sep` 拼接；`join('a,b', ';')` 由错误的 `a,b` 修正为 `a;b`。锁 `core/strfunc_test.mbt`。
- `substr` 超大长度不再 Int32 回绕：先把 `len` 钳到「起点到串尾」的余量再相加，`substr('abc','1','2147483647')` 由空串修正为 `bc`（`start=0` 时为整串）。锁 `core/strfunc_test.mbt`。
- `format`/`sprintf` 模板文本改为整段复制：逐字符重建会丢弃非 BMP 字符，`format('😀{0}', 'x')` 由 `x` 修正为 `😀x`；未闭合 `{` 的剩余文本同样原样保留。锁 `core/strfunc_test.mbt`。

### 巡检修复（2026-12-19，R244）

- CLI 首个参数位的 `--date` / `--db` / `--render-mode` 不再被忽略：三个 flag helper 与 `dialect_flag` 对齐，统一从 index 0 起扫（`rest` 本就是子命令后的 argv）。`emit-sql --date 20260101 t.vsql` 现在会按基准日求值，`run --db x.db t.vsql` 不再丢库。锁 `adapters/cli/cli_wbtest.mbt`。
- `--@loop` 字面量界溢出 Int32 不再回绕成 `static`：`parse_int_lit` 先比后乘，超界返回 `None` → `dynamic` 透传；`--@loop i in 4294967297..4294967297 --expand-loops` 由静默展开 `1` 修正为原样保留。锁 `core/scan_wbtest.mbt` / `core/core_test.mbt`。
- check 选项值保留非 BMP 字符：`core/check_parse.mbt` 的 `split_words` 改整段切分，`--@check need=表😀` 不再被截成 `表`（plan `opts.need` 与 `spec` 一致）。锁 `core/check_parse_test.mbt`。
- 日期表达式偏移/计数溢出 Int32 不再静默回绕：`take_signed` / `take_int` 走 `parse_int_checked`，`run_date+4294967297` 由「等同 +1」改为 `InvalidExpr`（lenient 透传、strict 报错）。锁 `core/datefmt_test.mbt`。

### 巡检修复（2026-12-20，R245–R247）

- 反引号表名不再被截断：`analyze/deps.mbt::table_token` 把反引号区间整体消费（任意字符），`strip_backticks` 改整段子串复制；`FROM `t😀x`` 的血缘表名由 `t`（会与真实表 `t` 撞名）修正为 `t😀x`，`FROM `表😀`` 由「无 deps」修正为正常命中。点分名 `库`.`表😀` 仍按段拼接。锁 `analyze/deps_test.mbt`（R245）。
- 语句切分不再被字面量/注释误导：`analyze/sqltext.mbt` 新增 `strip_line_comment`（引号内的 `--` 不算注释）并按 code 判定边界，要求 `depth==0` 且 `in_squote` 为假——① 多行字面量里的 `;`（`SELECT 'a;` 换行 `b' AS x;`）不再劈成两条；② `SELECT 1; -- 注释` 的终止符不再被注释挡住（此前与下一条合并）；③ 注释里的撇号（`-- don't`）不再污染引号状态。锁 `analyze/analyze_test.mbt`（R246，3 条）。
- CLI 不再静默吞 flag：新增 `cli_flag_error` 白名单校验，`--dtae` / `--nope` / `--render-mode strcit` / `--date 20261301` 一律 stderr + usage + exit 2（此前全部 rc=0 且输出未渲染模板），与 R198 未知子命令门同口径。锁 `adapters/cli/cli_wbtest.mbt`（R247）。
- 基准日解析严格化：`core/datefmt.mbt::parse_base` 校验 8 位全数字、10 位 `-` 分隔且三段全数字，`--date 2026/12/03` 不再被接受；新增 `core.is_valid_base_date` 供 CLI 前置校验。锁 `core/datefmt_test.mbt`（R247）。
### 巡检修复（2026-12-20，R249）

- **字符串函数改用字符（码点）坐标**：`core/strfunc.mbt` 的 `length` / `substr` / `indexof` / `pad` / `pad_left` / `pad_right` 从 UTF-16 码元口径改为 Unicode 码点口径——`length('😀')` 由 `2` 修正为 `1`，`substr('😀abc','0','1')` 由空串（切出孤立代理项后被静默丢弃）修正为 `😀`，`substr('😀abc','1')` 由 `""` 修正为 `abc`，`indexof('😀a','a')` 由 `2` 修正为 `1`，`pad('😀','3')` 由 `0😀` 修正为 `00😀`。锁 `core/strfunc_test.mbt`（R249，8 断言）。
- **行式 `--@var` 的 value 含 `{` 不再吞掉语句切分**：`analyze/sqltext.mbt::region_opens` 只把 `--@var {` 认作区块头，`--@var payload {"a":1}` / 拼错的 `--@var: …` 不再被当作区块开启，后续 `;` 恢复切分（此前整份文件并成一个 plan 节点、`emit-plan` 只出 1 条 statement）。锁 `analyze/analyze_test.mbt`（R249，2 条）。

### 巡检修复（2026-12-20，R255）

- **`split_statements` 认双引号标识符与块注释**：`core/split.mbt` 只跟踪单引号与 `--` 行注释，双引号标识符（PG/Spark 可合法含 `;`，如 `"a;b"`）与 `/* keep ; inside */` 内的 `;` 都被当顶层切分点——`emit-sql --dialect postgres` 实测把标识符断成两行并拆开块注释，SQL 静默损坏且 exit 0。现增加 dquote（`""` 转义）与跨行块注释状态。锁 `core/core_test.mbt`「split_statements: double-quoted identifiers and block comments (R255)」、`dialect/dialect_test.mbt`（R255）。
- **`emit-sql --dialect postgres` 保持 identity**：CLI pg 分支旧实现自行 split+re-join，无需改写的文档也会丢空行（`SELECT 1;\n\nSELECT 2;\n` → 单 `\n`），与 `transform_document` 的「identity 必须保持 identity」契约冲突。改调 `@dialect.transform_document`（单一真源），删除本地 `join_lines`。锁 `adapters/cli/cli_wbtest.mbt`（R255）。
- **deps 认双引号表名 + CTE 别名不算表**：`table_token` 遇 `"` 立即止步，`FROM "ods"."t"` 产出零依赖边（静默血缘丢失）；`WITH c AS (...) ... FROM c` 把别名报成 read 边（幽灵节点，金样 117 曾锁住）。现支持双引号（`""` 转义、成对引号折叠为一个）、双引号内关键字跳过，并解析前导 WITH 的 CTE 别名过滤 from/join 边。锁 `analyze/deps_test.mbt`（R255）；金样 `117_plan_cte.plan.json` 删除 `base` 幽灵边（人工审计：diff 仅此一条）。

### 巡检修复（2026-12-20，R254）

- **单行 `--@block` 块体切分错位 8 字符**：`core/scan.mbt` 的单行内联分支里 `brace` 是 `rest`（`trimmed[8:]`）内的下标，却被拿去切 `trimmed`，块体因此变成 `lock b1 { SET x = 1;`——`emit-sql` 把垃圾文本当 SQL 渲染、`emit-plan` 对 1 行源码产出 3 条幽灵语句并把同一行输出三次。改为从 `rest` 切块体，并把内联区块归一成「头部 / 块体 / `--}`」三段，每段只输出一次。锁 `core/core_test.mbt`「block: inline form renders the body once (R254)」。
- **单行 `--@loop … { body --}` 被整体吞进 `end`**：loop 分支只剥行尾 `{`，内联块体被拼进范围文本（`end = "2 { SELECT … --}"`），字面量范围被误判为非字面量（`mode=dynamic`）、`end_line` 停在 -1、`doc_segs` 里没有 loop 段。改为与内联 `--@block` 同口径归一（头部 / 块体 / `--}`），`1..2` 恢复 `mode=static` 且可 `--expand-loops`。锁 `core/core_test.mbt`「block loop: inline body keeps a literal range and one loop node (R254)」。
- **终结符行尾的 SQL 被渲染两次**：`SELECT 2; --}` 的块体作为独立 `Raw` 抽出后，终结段仍以整行原文为 raw，`emit-sql` 输出两遍该语句（下游执行两次）。SQL 非空时终结段 raw 只承载 `--}`。锁 `core/core_test.mbt`「block: SQL before --} is rendered once (R254)」。
- **语句切分状态机补双引号与块注释**：`analyze/sqltext.mbt::scan_line`（替代 `strip_line_comment` + `scan_line_state`）同时跟踪单引号、双引号标识符与可跨行的 `/* … */`；`"a--b"` 的破折号与 `/* don't */` 的撇号不再改动状态（此前这两种输入会漏掉下一条语句的 `;`，plan 节点与 deps 静默合并）。锁 `analyze/analyze_test.mbt`（R254，3 条）。

### 巡检修复（2026-12-20，R251–R253）

- **MCP / playground / 按段 `--@dialect` 逐语句改写（R251）**：`adapters/mcp/mcp.mbt::run_emit`、`adapters/playground/playground.mbt::vsql_emit`、`dialect/render.mbt::render_dialect` 旧实现把整份文档交给 statement-level 的 `transform_statement`，多语句时只有首条 `INSERT OVERWRITE` 被改写成 DELETE+INSERT（与 R250 的 CLI 缺口同类、未覆盖路径）。新增 `dialect.transform_document`（按 `@core.split_statements` 逐条改写，无改动时逐字节原样返回），三处统一改用。锁 `dialect/dialect_test.mbt`（R251，2 条）。
- **deps 分区值不再被逗号/右括号切碎（R252）**：`analyze/deps.mbt::extract_partition_specs` 旧实现用纯数括号的 `until_close` + `inner.split(",")`，`PARTITION (label='a,b')` 报成 `label=''a`、`PARTITION (label='a)b')` 同样被截断（plan.json 的 `partitions[]` 与 deps 文本同时失真）。`until_close` 改引号感知（`''` 转义）+ 括号配对，新增 `split_partition_pairs` 按顶层逗号切分。锁 `analyze/deps_test.mbt`（R252）。
- **`CREATE` 修饰词不再被当表名（R252）**：`create_target` 的可选关键字表扩充为 `EXTERNAL / TEMPORARY / TEMP / TRANSIENT / GLOBAL / LOCAL / UNLOGGED / MATERIALIZED / VIEW`，`CREATE EXTERNAL TABLE ext_t` 由 `write EXTERNAL` 修正为 `write ext_t`，`CREATE VIEW v1` 由 `write VIEW` 修正为 `write v1`。锁 `analyze/deps_test.mbt`（R252）。
- **deps 关键字扫描跳过字面量与注释（R252）**：`find_all_words_in` 不再在单引号字符串与 `--` 行注释里匹配 `from` / `join` / `insert` / `create`；`SELECT 'from fake_tbl' AS x;` 由「幽灵读表 fake_tbl + full_table_scan」修正为无依赖。锁 `analyze/deps_test.mbt`（R252）。
- **plan 路径统一 POSIX 形态（R253）**：`emit/plan.mbt::build_plan` 新增 `posix_path`，Windows 下 `emit-plan temp\p.vsql` 不再写出 `"template": "temp\\p.vsql"`（`segments[].key` 同源），同一模板在 Win/Linux 上 plan.json 逐字节一致（AGENTS §7.2 / 再渲染等性）。锁 `emit/plan_test.mbt`（R253）。

### 巡检修复（2026-12-20，R250）

- **PostgreSQL `INSERT OVERWRITE` 改写的 PARTITION 子句保留大小写**：`dialect/postgres.mbt::rewrite_insert_overwrite` 旧实现从 `stmt.to_lower()` 副本切 PARTITION 子句，`PARTITION (region='EU-West')` 被改写成 `DELETE ... WHERE region='eu-west'`（删错分区、列名也被小写）。改为从原始 `stmt` 切片。锁 `dialect/dialect_test.mbt`（R250，大小写用例）。
- **PARTITION 闭合括号改引号感知**：旧实现取首个 `)`，`PARTITION (label='a)b')` 被截断成 `WHERE label='a` 并把后半截 `INSERT` 拼坏（产出非法 SQL）。新增 `closing_paren`（括号配对 + 跳过 `''` 转义的单引号字面量）。锁 `dialect/dialect_test.mbt`（R250，引号内 `)` + `''` 转义）。
- **多语句模板逐条改写**：`adapters/cli/cli.mbt::emit_sql_with_dialect` 旧实现把整份渲染文本一次交给 statement-level 的 `transform_statement`，多语句里只有首条 `INSERT OVERWRITE` 被改写、其余原样透传成非法 PG 语法。改为 pg 分支按 `@core.split_statements` 逐语句改写再拼回（单语句保持原字节路径）。锁 `adapters/cli/cli_wbtest.mbt`（R250）。

### 巡检修复（2026-12-20，R248）

- **历史日期解码修正**：`core/datefmt.mbt::civil_from_days` 把闰年修正项写成 `yoe / 36524`（应为 `yoe / 100`），凡 year-of-era ≥ 100 的日期都提前最多 3 天——`--date 19991231` 输出 `19991228`、`19600101` 输出 `19591229`。现有 2026 夹具因 `yoe = 26` 两个除数同为 0 而漏检。锁 `core/datefmt_test.mbt`（R248，历史基准 + 跨年 +1）。
- **1970 年前 ISO 周修正**：`iso_week` 的 `(z + 3) % 7` 在负日序上取模为负，`run_week` 被判 `InvalidExpr`，`run_week_begin` / `run_week_end` 按错误锚点计算（1969-12-27 周六的"周一"算成 12-28）。改为先把余数归一到 0..6。锁 `core/datefmt_test.mbt`。
- **`--@after` 目标保留非 BMP 字符**：`core/scan.mbt::split_comma` 不再逐码元重建，`--@after 表😀.vsql#1` 由 `表.vsql`（指向不存在的文件）修正为完整文件名；`[...]` 段列表与多目标逗号切分不变。锁 `core/core_test.mbt`。
- **MCP JSON 输出保留非 BMP 字符**：`adapters/mcp/mcp.mbt::json_escape` 改为按码点转义，`表😀x` 不再被丢成 `表x`。锁 `adapters/mcp/mcp_test.mbt`。

### 巡检修复（2026-12-16）

- `--@loop ... {` 块式头部的 `{` 不再混入范围文本：`end` 保持 `2`、`mode` 正确判为 `static`，`--expand-loops` 恢复编译期静态展开（此前静默失效）；`core_test.mbt` 增回归锁。
- CLI usage 门（R198）：首参既非已知子命令、也非 `.vsql` 路径或 `-` 选项时退出 2。此前拼错的子命令（如 `lnt`）会被静默当成 `emit-sql` 并 rc=0 输出 SQL，CI 假绿；`cli_wbtest.mbt` 锁住白名单。
- `adapters/cli/sqlite_ffi.wasm-gc.mbt` 已实际落仓：wasm-gc 目标此前缺 sqlite FFI 桩，`moon test --target all` 编译失败（`run_eval` unbound）；四后端现已全绿。
- 文档即事实：README `--@sql` 行改为段命名并补 `--@include`，子命令数 8→10；USAGE 退出码细化为 1/2/3、Node 说明统一为随包 cli.js 18 LTS+；`core/scan.mbt` 头注释同步；清理重复测试夹具子目录与 Spark/metastore 等过期临时残留。

### 子项目孵化 R1–R13（面向 fist-mbt 的集成方向）

- R1–R5：PG 连接缺陷修正；原子领取与并发安全（唯一领取、卡死恢复、体积上限）；codec v2（版本化 blob + CRC/SHA256 + 元数据 v1 兼容）；目标路由（js / native 分派，取代硬编码 js）；批量上限与资源守卫
- R6–R8：task_type 元数据与执行器分发骨架；依赖元数据 codec v2 与临时工程 `moon.mod` import 回归；结构化结果回写（error_code / exit_code / duration_ms / retry_count）
- R9–R11：vsql 任务落地（经 CLI `emit-sql` 编译并带方言元数据）；资源治理与批量总时间预算、磁盘配额守卫；并发安全（进程组隔离、孤儿进程回收、工作目录强制清理、陈旧清扫）
- R12–R13：子项目孵化评估与场景4 执行器（903 LOC / 25 断言，fist-mbt 依赖就绪）；python 包化（`pyproject.toml` + `vsql_task_executor` 包）

### 工程与文档收口

- **CI**：补 `adapters/cli/sqlite_ffi.wasm-gc.mbt`——此前 wasm-gc 缺 sqlite FFI 桩，`moon test --target all` 直接编译失败（`run_eval` 未绑定）；格式门禁从 CI 移到提交钩子 `.githooks/pre-commit`（CI 侧工具链只能走 latest/nightly 通道，精确版本归档不可得，格式化器版本会漂移）；CI 增加显式 `moon build` 步骤；musl 静态链接 job 暂改为非阻断（glibc 专有符号别名已补，未在真实 musl 环境验证）；Windows runner 的 `core.autocrlf=true` 把 LF 金样检出成 CRLF、致 68 条金样逐字节比对全红——加 `.gitattributes` 锁定 LF 行尾，并把金样读取侧统一 LF 归一（不依赖检出行为，评审/用户本地 git 配置不可控）
- **验收脚本** `runtime/jvm/acceptance/run_all.ps1`：补 `-SqlServerPassword`（此前 sqlserver 分支读取未声明变量，永远跑不起来）与 `-SparkCli`；补 spark 分支（此前落入 unknown dialect）；Oracle 驱动改从 Maven Central 获取（此前硬编码本机 `E:\Oracle\sqlcl\lib\ojdbc11.jar`）；仅在真的要跑 oracle 时才要求 Oracle 密码
- **文档**：README / 验收指南 / AGENTS 的方言口径统一为"编译器方言 2 个 + 执行目标 4 类 JDBC + Spark CLI"；写死的金样数字（112）改为实测可复算口径（134 个 `.vsql` 输入、124 条 golden 用例）；README 状态段更新到 2026-12-11
- **申报材料入库** `docs/competition/`：项目申报书（对外提交件）、项目立项卡、初审缺口诊断报告


## [0.1.3] - 2026-12-16

### CLI 加固（R160/R161/R187）

- `preflight` 与 `dialect-diff` 补齐 `--dialect` 校验：未知方言显式返回 `E_DIALECT_UNSUPPORTED` 并非 0 退出（与 `emit-sql` 对齐，不再静默忽略）。
- `doctor` 新增 `@sql`/`@save` 注解扫描样例检查（`annotations scan`）。
- 文档：README 增补子项目自治契约与 cli.js Node 兼容承诺。

### 子项目

- `examples/realworld/scenario5-file-runtime`：xlsx/csv 数据文件 → 装载 SQL + plan.json 消费执行（独立 moon.mod，拷走即编译，不随本包发布）。

## [0.1.2] - 2026-12-15

### 验收修正 R147

- 修复 `emit-sql --dialect postgres` 仍固定走 Spark 的问题；`emit-sql` 与 `dialect` 共用严格选择逻辑，未知方言返回 `E_DIALECT_UNSUPPORTED` 并非 0 退出。
- `--dialect` 支持模板路径前后的任意位置；`postgres` 与 `pg` 均可用。
- `doctor` 改为纯内存精确自检：Spark 原样输出、PG DELETE+INSERT、plan JSON version=1、lint `E_LOOP_UNCLOSED`；不再覆盖或删除当前目录的固定样例文件。
- CI 必需检查固定为 Ubuntu + MoonBit 0.1.20261126 的 check、格式、JS 构建、JS/native 测试和 CLI doctor；musl-static 改为手动实验任务。
- 文档统一为两个编译器方言的离线编译/静态检查范围；p3、Linux 静态包、多数据库执行和完整 JVM runtime 不进入本期验收承诺。

## [0.1.1] - 2026-12-10

- mooncakes.io 发布 v0.1.1（tag `v0.1.1`）
- W7–W8：`run` 子命令内嵌 sqlite 真执行（native FFI + vendored amalgamation 3.45.1）；jvm-runtime 消费方（`runtime/jvm/`）；JDBC 执行目标验收程序（pg / mysql / oracle / sqlserver 各 3 用例 + Spark CLI 3 用例）；musl 静态构建 CI
- 方言能力：dot 依赖图输出（依赖图第二格式）；语句级方言改写（`INSERT OVERWRITE TABLE` → PG 的 DELETE+INSERT 等价式）
- 四个实战场景入库：PG 任务库预编排、Spark 跑批（WSL Spark 3.5.1 真跑，产出行数与金额核对）、抽象分层（lenient 透传未绑定占位符）、任务表触发器动态编译执行（base64+gzip → 临时 MoonBit 工程 → `moon build --target js` → node 执行 → 结果回写）
- 实战暴露的 9 个缺陷全部固化为回归用例（提交 `2e615d3` / `ad7cebe` / `2348d3e`），改动不带回归不进主干

## [0.1.0] - 2026-11-28

- mooncakes.io 首次发布 v0.1.0（发布点未精确记录，未打 tag）
- W1：注解扫描器 + Spark emit-sql + CLI
- W2：plan IR + 依赖反演 + lint v0 + mermaid 血缘图
- W3：PostgresDialect + 方言差异报告 + MCP server + fist-mbt preflight spike
- W4：README / USAGE / 架构说明 / 演示脚本 + 浏览器 playground
