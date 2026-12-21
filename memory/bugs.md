## BUG-1 [2026-12-01T09:57:14Z] [high] FIXED
- summary: vsql CLI 在 Windows 反斜杠路径下 fragment 解析失败并 panic（dirname_of 只认 /）
- detail: 复现：cli.exe emit-sql E:\\IDEProjects\\AI\\vsql-mbt\\examples\\daily_etl.vsql → "error: fragment not found: fragments/order_items.sql" + PanicError（exit -1073740791）；同文件换正斜杠路径正常 exit 0。定位：adapters/cli/cli.mbt 的 dirname_of/join_path 只扫描 0x2F，不识别 0x5C。影响：语言无关分发（Windows 单文件可执行）第一道门就被挡；属验收红线「不采信未实测结论」的反例面。修复项：目录切分/拼接统一识别两种分隔符，plan 内路径仍归一为 POSIX 相对。
- reported_by: loom-commander
- task_id: T0
## BUG-2 [2026-12-01T10:49:48Z] [medium] FIXED
- summary: vsql CLI 缺模板文件时打 PanicError 且退出码为 -1（应为干净 stderr + exit 1）
- detail: 实测：cli.exe emit-sql E:\...\examples\nope.vsql → stderr 打出 "error: cannot read template: ..." 之后仍抛 PanicError，exit=-1（Windows 0xFFFFFFFF）。影响：脚本/CI 只能靠「非零即错」粗判，且日志噪音掩盖真实原因；语言无关分发面应给确定性退出码（1）与单行错误。定位：adapters/cli/cli.mbt 的 abort() 用法（多处 error 路径）。修复方向：统一 walk-away 出口 exit(1)，只留一行 stderr。
- reported_by: loom-commander
## BUG-3 [2026-12-01T11:06:49Z] [high] FIXED
- summary: 检查站 legacy 兼容断点：parse_check_spec 的 mode 默认写死 dep，v0 `--@check <target> <op> <expected>` 三元组恒空
- detail: 现象：moon test --target js = 157/152/5，5 例红全部落在 check 面——core_test:87（depgate/resgate 段 raw 顺序）+ plan_test:54（rows_loaded>0 三元组）+ w2_golden 104/120/121（expected 空 vs 0/2026-01-01）。根因：core/check_parse.mbt 头部 mode 初值 "dep"，head token 非已知模式时没有落到 legacy 分支（PLAN_ALIGN_CLIP §1/§4-S3 要求：head 未知且能扫到比较操作符 ⇒ mode=legacy 并沿用 v0 三元组）。修复：补 legacy 回退（不含 = / 非 skip / 非 wait 时返回 mode=legacy）；同时修 core_test:87 用例自身缺陷（seg1/seg2 收同一批 raw）；104/120/121 按 §S9 刷新（逐行 diff 仅追加 mode/opts）。读数：修复后 164/164 全绿。
- reported_by: loom-commander
## BUG-4 [2026-12-17T12:25:20Z] [high] FIXED
- summary: @var 字符串函数嵌套解析把引号内右括号计入括号深度，concat('abc)', 'x') 被判括号不配对
- detail: 复现：--@var { X <- concat('abc)', 'x') ; --} 渲染。eval_str_func_expr 旧实现从右往左纯数括号、不识别单引号，引号内 ')' 使深度永不到 0 → Err(BadArg unbalanced)→lenient 透传原文，${X} 输出未求值表达式。定位 core/strfunc.mbt eval_str_func_expr 配对扫描。修复：改为从左往右、引号外深度 0 的首个 '(' 作为开括号。锁：core/strfunc_wbtest.mbt「quoted literal ending with ) stays literal」。
- reported_by: deveco
## BUG-5 [2026-12-17T12:25:25Z] [high] FIXED
- summary: substr 负长度/起点越界导致切片端点倒置：负长度不报错、越界起点静默返回错值（native 有 panic 风险）
- detail: 复现：eval_str_func("substr",["abc","5"]) 旧实现 len=sl-start=-2，切片端点倒置；JS 侧静默返回 "abc"（错值），native 切片可能 panic。substr("abc","0","-1") 旧实现不报 BadArg。定位 core/strfunc.mbt substr 分支。修复：缺省长度以「有效起点」为基准；len<0 返回 BadArg；起点越界（含负向）返回空串，统一不 panic。锁：core/strfunc_test.mbt 两条 substr 边界用例。
- reported_by: deveco
## BUG-6 [2026-12-17T12:25:30Z] [high] FIXED
- summary: @var 自引用（A <- upper(A)）因递归深度参数恒传 0 导致无限递归/栈溢出
- detail: 复现：--@var { A <- upper(A) ; --} 渲染，eval_str_func_nested 调 resolve_var_value(def,vars,0)，resolve_var_value 内又调 eval_str_func_expr 不传深度，循环调用深度永不递增 → 深度闸门(>5)失效 → 无限递归。定位 core/strfunc.mbt eval_str_func_expr/eval_str_func_nested/resolve_var_value。修复：depth 作为可选参数贯穿三函数，递归处 depth+1。锁：core/strfunc_wbtest.mbt「self-referential var terminates (depth guard)」。
- reported_by: deveco


### FIXED(2026-12-17T12:25:48Z / BUG-1, BUG-2, BUG-3, BUG-4, BUG-5, BUG-6)
- evidence: 本批 6 条全部实证并留锁。① BUG-1（Windows 反斜杠 dirname_of）：cli.mbt:737 已同时识别 0x2F/0x5C，回归锁 adapters/cli/cli_wbtest.mbt「dirname_of: windows separator / mixed separators」；② BUG-2（缺模板 panic/-1）：cli.mbt:29-43 统一 die_diag/usage/io → @env.exit(1/2/3)，cli.mbt:599-600 走 die_io，无 abort；进程退出码无法在进程内白盒断言，已由 R198 单一出口 + cli_wbtest「is_known_command」「doctor」覆盖路径选择，故不加额外锁；③ BUG-3（legacy 三元组）：core/check_parse.mbt:80-83 回退 mode=legacy，新增回归锁 core/check_parse_test.mbt 两条；④ BUG-4（引号内右括号）：core/strfunc.mbt eval_str_func_expr 改引号外首个 '(' 配对，锁 core/strfunc_wbtest.mbt 引号右括号用例；⑤ BUG-5（substr 负长度/越界）：core/strfunc.mbt substr 分支重写，锁 core/strfunc_test.mbt 两条 substr 边界用例；⑥ BUG-6（自引用死循环）：depth 贯穿 eval_str_func_expr/nested/resolve_var_value 并 depth+1，锁 core/strfunc_wbtest.mbt 自引用用例。全量 moon test --target all 待跑绿。
## BUG-7 [2026-12-17T23:43:37Z] [high] FIXED
- summary: 区块终结行被当成独立语句、plan 语句文本越界重复并入下一条
- detail: 复现：moon test --target all 中 w2 golden 105b/109 两组 plan 金样失败。105b：`--@endloop` 成为独立 statement 节点（plan.json 出现幽灵节点），同时块节点文本已含终结行；109：statement[0].text 把下一行 `SELECT '${x' AS raw;` 重复并入（旧 stmt_text 从起始行扫到下一个空行，无视语句块 end_line）。定位 analyze/sqltext.mbt split_stmt_blocks + emit/plan.mbt stmt_text。修复：区块内不按 `;`/空行切分、终结行仅作边界不入节点、stmt_text 按 [start,end] 行界取文本。
- ref_call: T0r6
- reported_by: deveco
## BUG-8 [2026-12-17T23:43:42Z] [high] FIXED
- summary: 单行区块/内联 `--}` 行被误判为纯注解，整块 SQL 被丢弃
- detail: 复现：split_stmt_blocks 对 `--@loop i in 1..2 {\nSELECT 1 --}` 返回 0 个块；对 `--@block b { SET x=1; --}` 同样丢块。根因 is_directive_only 用 `has_suffix("--}")`/`has_prefix("--@")` 判整行是否注解，把「带 SQL 的内联终结行」「单行区块」误判为纯指令。修复：先剥行尾 `--}` 再分类；`--@var` 始终按注解（正文是 `<-` 表达式），`--@block/--@loop` 看 `{` 之后是否还有非空 SQL；region_opens 改为按是否含 `{` 识别单行开块。
- ref_call: T0r6
- reported_by: deveco
## BUG-9 [2026-12-17T23:43:46Z] [high] FIXED
- summary: str_parse_int 无越界判定：repeat('ab','4294967297') 回绕成 1 静默产出 "ab"
- detail: 复现：@core.eval_str_func("repeat", ["ab","4294967297"]) 旧实现 val=val*10+d 在 Int32 回绕为 1，返回 Ok("ab")（错值且无告警）；同理 2147483648 回绕为负数，repeat 直接返回空串。影响 length/pad/substr/indexof 等所有整型参数。修复：str_parse_int 先比后乘（val > (limit-d)/10 ⇒ None），越界统一走 BadArg；负向边界同样按幅值拒绝。
- ref_call: T0r6
- reported_by: deveco


### FIXED(2026-12-17T23:43:56Z / BUG-7, BUG-8, BUG-9)
- evidence: 回归锁：analyze/analyze_test.mbt 新增 4 条（「inline terminator keeps the SQL」「single-line block stays one node」「loop terminator is not a statement」「block body with blank line stays one node」）锁 BUG-7/8；core/strfunc_test.mbt「int args reject overflow instead of wrapping」锁 BUG-9。修复点：analyze/sqltext.mbt region_opens 按 `{` 识别单行开块、is_directive_line 先剥 `--}` 再分类、终结行不入节点；emit/plan.mbt stmt_text 按 [start,end] 行界；core/strfunc.mbt str_parse_int 先比后乘。金样 105b/109 按单节点口径同步。
## BUG-10 [2026-12-18T04:23:54Z] [high] FIXED
- summary: E_LOOP_LIMIT 上限可被负下界/超 Int32 字面量绕过（lint 假绿 + plan mode 误判 static）
- detail: repo=vsql-mbt。analyze/lint.mbt 的 int_of 只收数字（'-' 即 None），`--@loop i in -1..1000000` 因此整段跳过 5000 实例上限判定；core/scan.mbt 的 loop_mode 用 Int32 做 `e - s + 1`，`--@loop i in 0..4294967296` 回绕成 1 实例并被标 static（--expand-loops 会试图展开 42 亿次）。实跑：lint 两个文件均输出 `ok`；emit-plan 后者 mode=static。
- reported_by: deveco
## BUG-11 [2026-12-18T04:24:07Z] [high] FIXED
- summary: --@var 引号值中的 `;` 被当条目分隔符，且非 BMP 字符（emoji）被静默丢弃
- detail: repo=vsql-mbt。core/scan.mbt split_semis 逐字符重建（s[i:i+1]）且不识别引号：① `--@var { A <- 'x;y' --}` 在分号处切开，报 E_VAR_ENTRY（块式与单行内联式都中）；② 代理对被拆成孤立码元，`--@var { N <- 'a😀b' --}` 渲染出 'ab'，非 BMP 字符静默丢失。实跑 JS/native 一致。
- reported_by: deveco
## BUG-12 [2026-12-18T04:24:22Z] [medium] FIXED
- summary: legacy check 的 plan target 丢失非 BMP 字符（spec 完整、target 截断）
- detail: repo=vsql-mbt。emit/plan.mbt split_words 逐字符重建，legacy check 的 target 丢非 BMP 字符：`--@check 表😀 > 0` 的 plan.json 中 spec 是完整的「表😀 > 0」，target 却只有「表」，两字段互相矛盾。同一模式在 core/check_parse.mbt 也存在（影响面小，未一并改）。
- reported_by: deveco


### FIXED(2026-12-18T04:24:42Z / BUG-10, BUG-11, BUG-12)
- evidence: 回归锁：core/scan_wbtest.mbt 新增 3 条（「R242: loop mode counts in Int64」「R242: negative literal loop bound」「R242: quoted --@var values keep semicolons and non-BMP chars」）锁 BUG-10/11；analyze/lint_test.mbt「R242: literal loop cap also covers negative and overflowing bounds」锁 BUG-10 的 lint 面；emit/plan_test.mbt「R242: legacy check target keeps non-BMP characters」锁 BUG-12。修复点：core/scan.mbt 新增 loop_instance_count/is_loop_bound_literal/parse_loop_bound（Int64 计数、可带 '-'、>18 位按非字面量），loop_mode 要求两端可落 Int32 才 static；split_semis 改为引号感知 + 整段子串切分；analyze/lint.mbt 改用整数形状 + Int64 实例数判定并删除 int_of；emit/plan.mbt split_words 改整段切分。实跑：lint 两例均报 E_LOOP_LIMIT；plan mode=dynamic；`--@var` 值与 plan target 保留 emoji；moon test --target all 370/370/370/380 全绿、moon fmt --check 绿、moon check --deny-warn 零告警。
## BUG-13 [2026-12-19T06:45:26Z] [high] FIXED
- summary: join(list, sep) 参数用反：分隔符被吞，任何 sep 都还原成逗号
- detail: repo=vsql-mbt。core/strfunc.mbt 的 join 分支把两个参数用反：按 args[1]（目标分隔符）切分 args[0]，再用逗号拼回。实测 `--@var { X <- join('a,b', ';') --}` 输出 `a,b`（期望 `a;b`）；`join` 与 `split` 的逗号列表语义无法互逆。根因：split_by(args[0], args[1]) + join_with(parts, ",")。修复：按逗号切分 args[0]，再用 args[1] 拼接。锁：core/strfunc_test.mbt「join uses the supplied separator (R243)」。
- reported_by: deveco
## BUG-14 [2026-12-19T06:45:40Z] [high] FIXED
- summary: substr 超大长度触发 Int32 回绕，越界终点判定失效返回空串
- detail: repo=vsql-mbt。core/strfunc.mbt substr 分支：`let en = st + n` 中 n 可取自 Int32 最大值（str_parse_int 上限 2147483647），与 st 相加回绕成负数，随后 `en > sl` 判定失效。实测 `--@var { X <- substr('abc','1','2147483647') --}` 输出空串（期望 `bc`），`substr('abc','0', ...)` 同样输出空串（期望 `abc`）。修复：先把 n 钳到 remaining=sl-st 再相加。锁：core/strfunc_test.mbt「substr clamps an extreme length (R243)」。
- reported_by: deveco
## BUG-15 [2026-12-19T06:45:53Z] [medium] FIXED
- summary: format/sprintf 逐字符复制模板，非 BMP 字符（emoji）静默丢失
- detail: repo=vsql-mbt。core/strfunc.mbt format/sprintf 分支逐字符 `sb.write_stringview(tmpl[i:i+1])` 复制模板文本，非 BMP 字符被拆成孤立码元后静默丢失（与 R242 的 split_semis/split_words 同族）。实测 `--@var { X <- format('😀{0}', 'x') --}` 输出 `x`（期望 `😀x`）；无占位符 `a😀b` 也丢 emoji。修复：模板文本按整段子串复制（记录 seg 起点，遇 `{` 或结尾一次性写出），未闭合 `{` 时剩余整段原样保留。锁：core/strfunc_test.mbt「format keeps non-BMP template text (R243)」。
- reported_by: deveco


### FIXED(2026-12-19T06:50:35Z / BUG-13, BUG-14, BUG-15)
- evidence: 修复点 core/strfunc.mbt：join 改为按逗号列表切分、用 args[1] 拼接；substr 先把 len 钳到 remaining=sl-st 再相加；format/sprintf 模板改为整段子串复制（未闭合 { 原样保留剩余）。回归锁 core/strfunc_test.mbt 三条：「join uses the supplied separator (R243)」「substr clamps an extreme length (R243)」「format keeps non-BMP template text (R243)」。实跑：moon test --target all = 373/373/373/383 全绿；moon check --deny-warn、moon fmt --check 均 EXIT=0；CLI 复核 join('a,b',';')→a;b、substr('abc','1','2147483647')→bc、format('😀{0}','x')→😀x。
## BUG-16 [2026-12-19T15:10:29Z] [high] FIXED
- summary: CLI --date/--db/--render-mode 作为首个参数被忽略
- detail: rest 是子命令之后的 argv，首位即可放 flag；但 date_flag/db_flag/render_mode_flag 从 index 1 起扫（dialect_flag 从 0），导致 `emit-sql --date 20260101 t.vsql` 静默忽略基准日、日期表达式原样透传；`run --db x.db t.vsql` 同理丢库。修复：三个 helper 统一从 0 起扫。
- reported_by: deveco
## BUG-17 [2026-12-19T15:10:42Z] [high] FIXED
- summary: loop 字面量界溢出 Int32 回绕，--expand-loops 展开错值
- detail: parse_int_lit 累乘未做溢出判定，`4294967297` 回绕成 1；loop_mode 据此判 static，expand_loops 用回绕值迭代 —— `--@loop i in 4294967297..4294967297 --expand-loops` 静默产出 SELECT 1。修复：加 (limit-d)/10 前置比较，超界返回 None → dynamic 透传；lint 的 Int64 计数不受影响。
- reported_by: deveco
## BUG-18 [2026-12-19T15:10:53Z] [medium] FIXED
- summary: check 选项值含非 BMP 字符被截断
- detail: check_parse.split_words 用 s[i:i+1] 逐字符重建 token，拆散代理对：`--@check need=表😀` 在 plan.json 的 opts.need 退化成「表」（非 BMP 字符丢失）。修复：改为按整段子串切分。回归锁 core/check_parse_test.mbt。
- reported_by: deveco
## BUG-19 [2026-12-19T15:11:05Z] [high] FIXED
- summary: 日期偏移字面量溢出回绕，静默算出错误日期
- detail: datefmt parse_int 未做溢出判定，`run_date+4294967297` 被当成 +1，静默输出错误日期（与 +1 同日）。修复：take_signed/take_int 改用 parse_int_checked（超界不消费 → InvalidExpr；lenient 透传、strict 报错）。回归锁 core/datefmt_test.mbt「overflowing offset/count is rejected」。
- reported_by: deveco


### FIXED(2026-12-19T15:11:17Z / BUG-16, BUG-17, BUG-18, BUG-19)
- evidence: adapters/cli/cli.mbt 三个 flag helper 从 index 0 起扫；回归锁 adapters/cli/cli_wbtest.mbt「R244: leading value flags are honored at index 0」。core/scan.mbt parse_int_lit 加溢出守卫；锁 core/scan_wbtest.mbt「R244: Int32-overflowing loop bound is dynamic」+ core/core_test.mbt「expand_loops: Int32-overflowing bound stays verbatim (R244)」。core/check_parse.mbt split_words 改整段切分；锁 core/check_parse_test.mbt「non-BMP option value survives tokenization (R244)」。core/datefmt.mbt 新增 parse_int_checked 供 take_signed/take_int；锁 core/datefmt_test.mbt「overflowing offset/count is rejected (R244)」。全量 moon test --target all 378/378/378/388 全绿。
## BUG-20 [2026-12-19T18:39:51Z] [high] FIXED
- summary: deps 表名截断：反引号标识符里的非 ASCII 字符被丢弃（`t😀x` → `t`），血缘静默失真
- detail: 复现：`SELECT * FROM `+"`t😀x`"+`;` → emit-plan 的 deps[0].table = "t"（emoji 处断掉）；`SELECT * FROM `+"`表😀`"+`;` → 0 条 deps（CJK 首字符即断，整表缺失）。根因：analyze/deps.mbt::table_token 只接受 is_tbl_char（ASCII [A-Za-z0-9_.`]）单元，反引号内第一个非 ASCII 码元即 break；strip_backticks 又用 s[i:i+1] 逐码元重建，非 BMP 代理对会被拆散。影响：`t😀x` 与真实表 `t` 同名 ⇒ @depgate / E_ORDER_CONFLICT / W_UNCOVERED_DEP 与 mermaid 血缘全部按错误表名判定。修复：反引号 run 整体消费（到配对反引号，任意字符），strip_backticks 改整段子串复制；点分名 `库`.`表😀` 仍按段拼接。
- ref_call: T0r6
- reported_by: deveco
## BUG-21 [2026-12-19T18:39:59Z] [high] FIXED
- summary: 语句切分三连错：字符串内 `;` 被当终结符、行尾 `-- 注释` 吞掉 `;`、注释里的单引号污染引号状态
- detail: 复现（emit-plan 的 statements 数可见）：① `SELECT 'a;\nb' AS x;\nSELECT 2;` → 切成 2 条（`SELECT 'a;` + `b' AS x;` + SELECT 2 实为 3 条），多行字面量被劈开，plan/段/执行序全错；② `SELECT 1; -- don't merge\nSELECT 2;` → 合并成 1 条（行不以 `;` 结尾，注释被算进语句）；③ `SELECT 1 -- don't\n;\nSELECT 2;` 中注释里的撇号把 in_squote 置真，后续行的 `;` 无法终结。根因：analyze/sqltext.mbt::split_stmt_blocks 用原始整行做边界判定（has_suffix(";")）且不检查扫描后的 in_squote，scan_line_state 也不识别 `--` 注释。修复：新增 strip_line_comment（引号内不算注释）把行降为 code 再扫描；边界要求 depth==0 && !in_squote；空行分隔同样要求 !in_squote。
- ref_call: T0r6
- reported_by: deveco
## BUG-22 [2026-12-19T18:40:14Z] [high] FIXED
- summary: CLI 静默吞掉未知 flag 与非法取值：`--dtae` / `--render-mode strcit` / `--date 20261301` 全部 rc=0 出未渲染结果
- detail: 复现（实跑 exit 码）：`emit-sql --dtae 20260101 t.vsql` → rc=0 且输出未渲染模板（拼错的 flag 被静默丢弃）；`--nope` 同样 rc=0；`--render-mode strcit` → 静默降级 lenient；`--date 20261301`（不可能日期）→ rc=0 + `${run_date}` 原样透传。根因：CLI 只做"机会式读取"（dialect_flag/date_flag/rest.contains），没有 flag 白名单与取值校验；与 R198 已修的"拼错子命令 → exit 2"属同类假绿。修复：新增 cli_flag_error(rest)——已知 flag 白名单（-o/--date/--db/--dialect/--render-mode 取值；--expand-loops/--json/--ignore-warn/-h/--help/--version 无值），未知 flag、缺值、非法 `--date`（走 core.is_valid_base_date）、非法 `--render-mode` 一律 stderr + usage + exit 2。
- ref_call: T0r6
- reported_by: deveco
## BUG-23 [2026-12-19T18:40:20Z] [medium] FIXED
- summary: parse_base 不校验分隔符与数字：`2026/12/03` 等 10 字符串被当作合法基准日
- detail: 复现：`emit-sql --date 2026/12/03 t.vsql` 被接受（按 2026-12-03 渲染）；10 位分支只取 s[5:7]/s[8:10] 数字、不校验位置 4/7 必须是 `-`，也不校验各段是纯数字（parse_int 对非数字不设防）。影响：任何 10 字符、切片恰好成数的串都能当基准日 ⇒ 非法 `--date` 静默算出日期，配合 lenient 渲染更难察觉。修复：新增 all_digits(StringView)，8 位要求全数字，10 位要求 s[4]=='-' && s[7]=='-' 且三段全数字，否则 InvalidExpr；新增 core pub fn is_valid_base_date 供 CLI 前置校验。
- ref_call: T0r6
- reported_by: deveco


### FIXED(2026-12-19T18:46:05Z / BUG-20, BUG-21, BUG-22, BUG-23)
- evidence: R245–R247 四条全部实修并留锁（变异对照在仓内 temp/ 做，跑完即删）。① BUG-20（反引号表名截断）：analyze/deps.mbt table_token 改为「反引号 run 整体消费到配对反引号」、strip_backticks 改整段子串复制；锁 analyze/deps_test.mbt「backtick-quoted non-BMP table name is not truncated (R245)」+「quoted CJK and dotted quoted identifiers keep full names (R245)」，变异（把 0x60 分支改成 0xFFFF）后两条均红（`"t" != "t😀x"`）。② BUG-21（语句切分）：analyze/sqltext.mbt 新增 strip_line_comment 并改用 code 判定边界、要求 depth==0 且 !in_squote；锁 analyze/analyze_test.mbt 三条 R246 用例（多行字面量 `;` / 终结符后注释 / 注释内撇号），两次变异（还原旧边界=2 红；去注释剥离=2 红）均判红。③ BUG-22（CLI 静默吞 flag）：adapters/cli/cli.mbt 新增 cli_flag_error 白名单 + 取值校验，main 入口 usage 门；锁 adapters/cli/cli_wbtest.mbt「cli_flag_error: unknown flags and bad values are rejected (R247)」；实跑 `--dtae`/`--nope`/`--render-mode strcit`/`--date 20261301` 均 rc=2。④ BUG-23（parse_base 不校验分隔符）：core/datefmt.mbt 新增 all_digits，8 位全数字、10 位 `-` 分隔三段全数字，新增 pub fn is_valid_base_date；锁 core/datefmt_test.mbt「is_valid_base_date accepts documented forms only (R247)」；变异（去分隔符校验）后该锁红（`2026/12/03` 被误判合法）。全量 `moon test --target all` = 385/385/385/395 全绿，moon check --deny-warn 与 moon fmt --check 均 rc=0。
## BUG-24 [2026-12-19T21:19:06Z] [high] FIXED
- summary: 日期换算：civil_from_days 闰年修正项写成 yoe/36524（应为 yoe/100），2000-03 之前的基准日全部提前最多 3 天
- detail: repo=vsql-mbt。core/datefmt.mbt::civil_from_days 的 doy = doe - (365*yoe + yoe/4 - yoe/36524)，第二个除数抄错。凡 year-of-era ≥ 100（约 2000-03-01 之前的所有日期）修正被吞成 0，输出最多早 3 天。实测 --date 19991231 → 19991228；19600101 → 19591229；20000101 → 19991229；20000301 起才正常。现有 2026 夹具 yoe=26，两个除数均为 0，故长期漏检。修复：36524 → 100。锁：core/datefmt_test.mbt「datefmt: historical bases decode to the right day (R248)」。
- reported_by: deveco
## BUG-25 [2026-12-19T21:19:23Z] [high] FIXED
- summary: 1970 年前 ISO 周计算错误：负日序取模为负，run_week 失效、run_week_begin/end 锚点错位
- detail: repo=vsql-mbt。core/datefmt.mbt::iso_week 用 (z + 3) % 7 + 1；1970 年前 z 为负，% 向零截断得负余数：z=-5（1969-12-27 周六）→ (z+3)%7=-2 → 周几为 0。后果：run_week 直接 InvalidExpr（lenient 原样透传）；run_week_begin / run_week_end 以非周一为锚点，实测 1969-12-27 的“周一”输出 19691226、“周日”输出 19700101（正确应为 19691222 / 19691228）。修复：先把余数 if r<0 { r+7 } 归一到 0..6 再 +1。锁：core/datefmt_test.mbt「datefmt: ISO week arithmetic is correct before 1970 (R248)」。
- reported_by: deveco
## BUG-26 [2026-12-19T21:19:36Z] [medium] FIXED
- summary: --@after 目标里的非 BMP 字符被丢弃（表😀.vsql → 表.vsql），跨文件依赖指向不存在的文件
- detail: repo=vsql-mbt。core/scan.mbt::split_comma 逐码元 write_stringview(s[i:i+1]) 重建每个子串，非 BMP 字符被拆成孤立代理对后丢失：--@after 表😀.vsql#1 解析出的 file 是 表.vsql（指向不存在的文件，跨文件依赖静默失效）；--@after 库😀/a.vsql 同样被截。与 R245/R246/R243 同族。修复：按 seg 起点整段子串复制，[ ] 段列表与逗号切分语义不变。锁：core/core_test.mbt「--@after keeps non-BMP characters in targets and segment lists (R248)」。
- reported_by: deveco
## BUG-27 [2026-12-19T21:19:49Z] [medium] FIXED
- summary: MCP json_escape 逐码元复制丢非 BMP 字符（表😀x → 表x），工具回执静默失真
- detail: repo=vsql-mbt。adapters/mcp/mcp.mbt::json_escape 在 else 分支 write_stringview(s[i:i+1]) 逐 UTF-16 码元复制，非 BMP 字符被拆散丢失：json_escape("表😀x") 实测返回 "表x"（native/js 一致），任何带 emoji 标识符的工具回执（deps/lint 文本等）经 MCP 输出时都会被静默截断。修复：改为按码点迭代（for ch in s → write_char），控制字符转义与引号/反斜杠规则不变。锁：adapters/mcp/mcp_test.mbt「mcp json escape keeps non-BMP characters (R248)」。
- reported_by: deveco


### FIXED(2026-12-19T21:20:01Z / BUG-24, BUG-25, BUG-26, BUG-27)
- evidence: 真源：core/datefmt.mbt（yoe/36524→yoe/100；iso_week 余数归一）、core/scan.mbt（split_comma 整段复制）、adapters/mcp/mcp.mbt（json_escape 按码点）。回归锁：core/datefmt_test.mbt 两条 R248（历史基准 19991231/20000101/19600101 + 1970 前 ISO 周）、core/core_test.mbt「--@after keeps non-BMP characters…」、adapters/mcp/mcp_test.mbt「mcp json escape keeps non-BMP…」。变异对照（仓内 temp/ 备份后还原旧实现）分别红：civil 2 条、iso_week 1 条、split_comma 1 条、json_escape 1 条。全量 moon test --target all 389/389/389/399 绿。
## BUG-28 [2026-12-20T02:31:10Z] [high] FIXED
- summary: 字符串函数按 UTF-16 码元切片，非 BMP 输入被静默截断（length/substr/indexof/pad）
- detail: core/strfunc.mbt 的 length/substr/indexof/pad* 按 UTF-16 码元计：length('😀')=2（文档裁定为字符长度）；substr('😀abc','0','1') 切出孤立高代理项，输出时被静默丢弃 → 空串；substr('😀abc','1') 返回空；indexof('😀a','a')=2；pad('😀','3')='0😀'。CLI emit-sql 实测复现。修复：char_length()/to_array() 码点坐标，锁 core/strfunc_test.mbt「non-BMP uses code points (R249)」，变异回 length() 得 1 红。
- reported_by: deveco
## BUG-29 [2026-12-20T02:31:14Z] [medium] FIXED
- summary: 行式 --@var 的 value 含 { 被误判为区块头，整份文件语句切分失效
- detail: analyze/sqltext.mbt::region_opens 用 t.contains("{") 判定 --@var 区块头，行式 --@var NAME value 的 value 含 { （如 JSON 字面量、或拼错的 --@var: …）即被当区块开启，后续所有 ; 不再切分。实测 emit-plan：两行 select 合并成 1 条 statement。修复：只认 --@var 后紧跟 { 的块式头部，锁 analyze/analyze_test.mbt，变异回 contains 得 1 红。
- reported_by: deveco


### FIXED(2026-12-20T02:31:26Z / BUG-28, BUG-29)
- evidence: core/strfunc.mbt 改用 char_length()/to_array() 码点坐标；analyze/sqltext.mbt::region_opens 只认 `--@var {`。回归锁：core/strfunc_test.mbt「eval_str_func: non-BMP uses code points (R249)」、analyze/analyze_test.mbt「line-form --@var with a brace does not open a region (R249)」+「block-form --@var still stays one node (R249)」；变异对照（改回 length() / contains("{")）各得 1 红；端到端 emit-sql/emit-plan 复核通过。
## BUG-30 [2026-12-20T08:09:19Z] [high] FIXED
- summary: PG 方言 INSERT OVERWRITE 改写的 PARTITION 子句取自小写化文本，字面量/列名大小写被破坏（删错分区）
- detail: repo=vsql-mbt。dialect/postgres.mbt::rewrite_insert_overwrite 先 `low = stmt.to_lower()`，随后 `part = low_after_table[o+1:c]` 从**小写化**副本切 PARTITION 子句。实测（js CLI）`INSERT OVERWRITE TABLE dwd.orders_daily PARTITION (region='EU-West') SELECT ...` → `DELETE FROM dwd.orders_daily WHERE region='eu-west'`：DELETE 锁定错误分区（或删 0 行），且列名 `Region` 也被小写。修复：从原始 `stmt` 切片，保留大小写。
## BUG-31 [2026-12-20T08:09:36Z] [high] FIXED
- summary: PG 改写被 PARTITION 字面量内的 ')' 截断，产出损坏 SQL（DELETE 字面量未闭合）
- detail: repo=vsql-mbt。dialect/postgres.mbt::rewrite_insert_overwrite 用 `low_after_table.find(")")` 取首个右括号作 PARTITION 闭合，不识别引号。实测 `INSERT OVERWRITE TABLE t PARTITION (label='a)b') SELECT 1;` → `DELETE FROM t WHERE label='a;` + 后半截 `INSERT INTO t b') SELECT 1;`：整条重写损坏、DELETE 字符串字面量未闭合（PG 执行报语法错/删错范围）。修复：新增引号感知 + 括号配对的 closing_paren，`''` 转义不误判。
## BUG-32 [2026-12-20T08:09:52Z] [high] FIXED
- summary: 多语句模板仅首条 INSERT OVERWRITE 被改写为 PG DELETE+INSERT，其余透传成非法语法
- detail: repo=vsql-mbt。adapters/cli/cli.mbt::emit_sql_with_dialect 把**整份渲染文本**一次性交给 statement-level 的 transform_statement；rewrite_insert_overwrite 只看前缀 `insert overwrite table `，因此多语句模板里只有首条 INSERT OVERWRITE 被改写成 DELETE+INSERT，其余原样透传成非法 PG 语法。实测两条 INSERT OVERWRITE → 第二条仍是 `INSERT OVERWRITE TABLE b ...`（PG 无法执行）。修复：pg 分支按 @core.split_statements 逐语句改写再拼回（单语句保持原字节路径）。


### FIXED(2026-12-20T08:10:07Z / BUG-30, BUG-31, BUG-32)
- evidence: 真源：dialect/postgres.mbt::rewrite_insert_overwrite 从原始 stmt 切片 PARTITION 子句（保留大小写）+ 新增引号感知/括号配对的 closing_paren；adapters/cli/cli.mbt::emit_sql_with_dialect 的 pg 分支按 @core.split_statements 逐语句改写再拼回。回归锁：dialect/dialect_test.mbt「rewrite_insert_overwrite: PARTITION literal keeps case (R250)」「...: quoted ) inside PARTITION value (R250)」，adapters/cli/cli_wbtest.mbt「emit-sql pipeline: postgres rewrites EVERY insert overwrite (R250)」。变异对照（仓内 temp/ 备份后改回旧实现）：三处分别红 1 条，恢复后全绿。端到端：js CLI `--dialect postgres` 对 region='EU-West'/label='a)b'/两条 INSERT OVERWRITE 输出均正确。全量 moon test --target all = 395/395/395/405 绿。
## BUG-33 [2026-12-20T15:07:32Z] [high] FIXED
- summary: MCP/playground/按段 --@dialect 仍把整份文档交给语句级改写：多语句模板只有首条 INSERT OVERWRITE 被改写
- detail: repo=vsql-mbt。R250 只修了 CLI 的 --dialect 主路径；adapters/mcp/mcp.mbt::run_emit 与 adapters/playground/playground.mbt::vsql_emit 仍调用 dialect.transform_statement(rendered)（整份渲染文本），dialect/render.mbt::render_dialect 也按「段」把整段文本交下去。rewrite_insert_overwrite 只看前缀 `insert overwrite table `，故多语句时只有首条被改写成 DELETE+INSERT，第二条原样透传成非法 PG 语法（且首条的 SELECT body 会吞进后续语句前的文本）。实测（playground.js）：`INSERT OVERWRITE TABLE t1 SELECT a FROM s1;\nINSERT OVERWRITE TABLE t2 SELECT c FROM s2;` → DELETE FROM t1; INSERT INTO t1 ...; INSERT OVERWRITE TABLE t2 ...（第二条未改）。修复：dialect 新增 transform_document（按 core.split_statements 逐条改写，无改动时逐字节原样返回），MCP/playground/render_dialect 统一改用。
- reported_by: deveco
## BUG-34 [2026-12-20T15:07:44Z] [high] FIXED
- summary: deps 分区值含逗号或右括号时被切碎：PARTITION (label='a,b') 报成 label=''a
- detail: repo=vsql-mbt。analyze/deps.mbt::extract_partition_specs 用 until_close（纯数括号、不识别引号）取分区子句，再用 inner.split(",") 切 kv。实测 `INSERT OVERWRITE TABLE dwd.t PARTITION (label='a,b') SELECT 1 FROM s;` → deps 报 `write dwd.t (label=''a)`；`PARTITION (label='a)b')` 同样被截成 `label='a`。分区信息进入 plan.json 的 partitions[] 与 deps 文本，属静默数据损坏（与 R250/BUG-31 同族，但落在分析层）。修复：until_close 加引号感知（'' 转义）+ 括号配对；新增 split_partition_pairs 按顶层逗号切分。锁：analyze/deps_test.mbt「partition value with comma and paren is not corrupted (R252)」。
- reported_by: deveco
## BUG-35 [2026-12-20T15:07:49Z] [medium] FIXED
- summary: deps 把 CREATE 修饰词当表名：CREATE EXTERNAL TABLE ext_t 报 write EXTERNAL
- detail: repo=vsql-mbt。analyze/deps.mbt::create_target 的可选关键字表只有 TABLE/OR/REPLACE/IF/NOT/EXISTS。实测 `CREATE EXTERNAL TABLE ext_t (a INT);` → deps 报 `write EXTERNAL`（真实目标 ext_t 丢失，血缘指向不存在的表）；`CREATE VIEW v1 AS SELECT 1;` → `write VIEW`。修复：跳过表扩充为 EXTERNAL/TEMPORARY/TEMP/TRANSIENT/GLOBAL/LOCAL/UNLOGGED/MATERIALIZED/VIEW。锁：analyze/deps_test.mbt「create modifiers are skipped, real target reported (R252)」。
- reported_by: deveco
## BUG-36 [2026-12-20T15:08:00Z] [medium] FIXED
- summary: deps 关键字扫描不跳过字符串字面量与注释：SELECT 'from fake_tbl' 产生幽灵读表
- detail: repo=vsql-mbt。analyze/deps.mbt::find_all_words_in 直接在整段文本上匹配 from/join/insert/create 关键字，不区分字符串字面量与 `--` 行注释。实测 `SELECT 'from fake_tbl' AS x;` → deps 报 `read fake_tbl` + full_table_scan（幽灵读边，进入 plan.json 的 deps[]、mermaid 血缘与 @depgate 判定）；注释 `-- join nope` 同理。修复：扫描时跳过单引号字符串（'' 转义）与 `--` 注释段。锁：analyze/deps_test.mbt「keywords in literals and comments create no deps (R252)」。
- reported_by: deveco
## BUG-37 [2026-12-20T15:08:05Z] [medium] FIXED
- summary: emit-plan 把 Windows 反斜杠原样写进 plan.template，违反 POSIX 路径契约、跨平台 plan 不逐字节一致
- detail: repo=vsql-mbt。AGENTS §7.2 规定「plan 内路径一律 POSIX 相对」，但 adapters/cli/cli.mbt 把原始 argv 直接传给 @emit.build_plan，Windows 下 `cli.js emit-plan temp\p.vsql` 产出 `"template": "temp\\p.vsql"`（segments[].key 同源）。同一模板在 Win/Linux 上 plan.json 逐字节不等，破坏 plan_hash / 再渲染等性验收（W8）与跨平台金样。修复：emit/plan.mbt::build_plan 内 posix_path 归一（反斜杠→正斜杠），template 与 segments[].key 同步。锁：emit/plan_test.mbt「plan paths are POSIX-shaped (R253)」。
- reported_by: deveco


### FIXED(2026-12-20T15:08:19Z / BUG-33, BUG-34, BUG-35, BUG-36, BUG-37)
- evidence: R251/R252/R253：① dialect/postgres.mbt 新增 transform_document（按 core.split_statements 逐条改写、无改动原样返回），MCP/playground/render_dialect 改用；锁 dialect/dialect_test.mbt「transform_document: every INSERT OVERWRITE in a multi-stmt document (R251)」「unchanged document is byte-identical (R251)」。② analyze/deps.mbt until_close 引号感知 + split_partition_pairs 顶层逗号切分；锁 analyze/deps_test.mbt「partition value with comma and paren is not corrupted (R252)」。③ create_target 关键字表扩充（EXTERNAL/TEMPORARY/VIEW 等）；锁「create modifiers are skipped, real target reported (R252)」。④ find_all_words_in 跳过字符串/--注释；锁「keywords in literals and comments create no deps (R252)」。⑤ emit/plan.mbt 新增 posix_path 归一 template 与 segments[].key；锁 emit/plan_test.mbt「plan paths are POSIX-shaped (R253)」。回归：moon check --deny-warn 零告警；moon test --target all 407/407/407/417 全绿（基线 401/401/401/411 + 6 条新锁）；JS 产物端到端实测：playground 多语句 PG 两条均改写、deps 分区值与 CREATE 目标正确、幽灵读边消失、emit-plan 输出 temp/p4.vsql。
## BUG-38 [2026-12-20T15:32:11Z] [high] FIXED
- summary: 单行 --@block 块体切分错位 8 字符，plan 出幽灵语句并把源码行渲染三次
- detail: repo=vsql-mbt。core/scan.mbt 单行内联分支 `let body = trimmed[brace + 1:...]`：brace 是 rest(=trimmed[8:]) 内的下标，却切 trimmed，块体变成 `lock b1 { SET x = 1;`。实测 `--@block b1 { SET x = 1; --}` + SELECT 1 → emit-sql 输出 4 行（含垃圾行与重复整行），emit-plan 对 1 行源码产出 3 条幽灵语句（line 1/2/3）。修复：从 rest 切块体，内联区块归一为 头部/块体/--} 三段。锁 core/core_test.mbt「block: inline form renders the body once (R254)」。
- reported_by: deveco
## BUG-39 [2026-12-20T15:32:16Z] [high] FIXED
- summary: 单行 --@loop { body --} 的块体被拼进 end，mode 误判 dynamic、无 loop 段
- detail: repo=vsql-mbt。core/scan.mbt loop 分支只剥行尾 `{`；`--@loop i in 1..2 { SELECT $i; --}` 的 end 变成 `2 { SELECT $i; --}`，字面量范围被误判非字面量（mode=dynamic）、end_line=-1、doc_segs 无 loop 段（plan.loops 有项但图上无节点）。修复：与内联 --@block 同口径归一为 头部/块体/--}，1..2 恢复 mode=static 且 --expand-loops 可展开。锁 core/core_test.mbt「block loop: inline body keeps a literal range and one loop node (R254)」。
- reported_by: deveco
## BUG-40 [2026-12-20T15:32:20Z] [high] FIXED
- summary: 终结符行尾 SQL（SELECT 2; --}）被渲染两次，下游执行两遍
- detail: repo=vsql-mbt。core/scan.mbt 统一 --} 分支把终结符前的 SQL 作为独立 Raw 抽出后，BlockEnd/LoopEnd 仍以整行原文为 raw，render 先输出 body 再输出整行 → `SELECT 2;` 出现两次（emit-sql 实测）。修复：SQL 非空时终结段 raw 只承载 `--}`。锁 core/core_test.mbt「block: SQL before --} is rendered once (R254)」。
- reported_by: deveco
## BUG-41 [2026-12-20T15:32:24Z] [medium] FIXED
- summary: 语句切分状态机不认双引号标识符与 /* */ 块注释，后续语句被静默合并
- detail: repo=vsql-mbt。analyze/sqltext.mbt 的 strip_line_comment + scan_line_state 只跟踪单引号：`SELECT "a--b" AS x;` 的 -- 被当注释截断、`/* don't */ SELECT 1;` 的撇号翻转引号状态，两种输入都漏掉下一条语句的 `;`，emit-plan 把两条语句并成一条（plan 节点与 deps 同时污染，无诊断）。修复：新增 scan_line 同时跟踪单引号/双引号标识符/可跨行块注释，边界要求三者皆关闭。锁 analyze/analyze_test.mbt（R254，3 条）。
- reported_by: deveco


### FIXED(2026-12-20T15:32:42Z / BUG-38, BUG-39, BUG-40, BUG-41)
- evidence: R254，四处修复都在 core/scan.mbt 与 analyze/sqltext.mbt 真源，回归锁逐条点名并做过变异对照（改回旧式各红 1 条）：① 单行 --@block 块体改从 rest 切、内联归一三段落 —— 锁 core/core_test.mbt「block: inline form renders the body once (R254)」（变异：rest→trimmed → 红）；② 单行 --@loop { body --} 同口径归一、end 只取头部 —— 锁 core/core_test.mbt「block loop: inline body keeps a literal range and one loop node (R254)」（变异：inline_loop=false → 红 end_line -1!=1）；③ 终结段 raw 只承载 --} —— 锁 core/core_test.mbt「block: SQL before --} is rendered once (R254)」（变异：term_raw=line → 红，输出两次 SELECT 2;）；④ 新增 scan_line 跟踪单引号/双引号/跨行块注释 —— 锁 analyze/analyze_test.mbt 三条 R254（变异：双引号分支失效→1 红；块注释分支失效→2 红）。端到端实测：emit-sql/emit-plan 对四类探针均正确（块体一次、loop static、SQL 一次、两条语句分开）。moon check --deny-warn 零告警；moon test --target all 413/413/413/423 全绿；moon fmt --check 通过。
## BUG-42 [2026-12-20T16:32:03Z] [high] FIXED
- summary: core.split_statements 不认双引号标识符与块注释，含 `;` 的语句被静默切碎（PG 改写产物损坏）
- detail: repo=vsql-mbt。core/split.mbt::split_statements 只跟踪单引号与 `--` 行注释，双引号标识符（PG/Spark 可合法含 `;`，如 `"a;b"`）与 `/* ... */` 块注释内的 `;` 都被当作顶层切分点。实测（js CLI）：`emit-sql --dialect postgres` 输入 `INSERT OVERWRITE TABLE t1 PARTITION (dt='2026-01') SELECT "a;b" AS c FROM s1;` + `/* keep ; inside */ SELECT 2;` → 输出把标识符断成两行（`"a;` / `b"`）并把块注释拆开，SQL 静默损坏且 exit 0。根因：切分状态机缺 dquote/block 两个状态（analyze/sqltext.mbt 的 scan_line 在 R254 已有同样状态，core 侧未同步）。修复：split_statements 增加双引号（`""` 转义）与跨行块注释状态。回归锁：core/core_test.mbt「split_statements: double-quoted identifiers and block comments (R255)」、dialect/dialect_test.mbt「transform_document: quoted ident / block comment semicolons do not split (R255)」。
- reported_by: deveco
## BUG-43 [2026-12-20T16:32:13Z] [high] FIXED
- summary: analyze.deps 不认双引号表名（`FROM "ods"."t"` 产出零依赖边），且把 CTE 别名当表读
- detail: repo=vsql-mbt。analyze/deps.mbt 两个同族缺陷：① table_token 只支持反引号，遇 `"` 立即 break，`SELECT * FROM "ods"."tbl"` 实测 deps 输出为空（无 read 边、无节点）——静默血缘丢失；同时 find_all_words_in 不跳过双引号标识符内的关键字（`SELECT "from" FROM t` 可造幽灵边）。② `WITH c AS (...) SELECT * FROM c` 把 CTE 别名 c 报成 read 边（幽灵依赖节点），golden 117_plan_cte 甚至锁住了 `"table": "base"` 这条错值。修复：table_token 支持双引号（`""` 转义、点号分段），新增 strip_ident_quotes（成对引号折叠为一个）；find_all_words_in 增加 dquote 状态；extract_block_deps 解析前导 WITH 的 CTE 别名清单并过滤 from/join 边。回归锁：analyze/deps_test.mbt「double-quoted identifiers yield dependency edges (R255)」「CTE aliases create no phantom read edges (R255)」；金样 117_plan_cte.plan.json 删去 base 幽灵边（人工审计 diff 仅此一条）。
- reported_by: deveco
## BUG-44 [2026-12-20T16:32:44Z] [medium] FIXED
- summary: emit-sql --dialect postgres 对无需改写的文档仍重排空行（identity 不 identity）
- detail: repo=vsql-mbt。adapters/cli/cli.mbt::emit_sql_with_dialect 的 pg 分支自行 split+re-join，即使文档里没有任何 INSERT OVERWRITE 也把语句分隔符归一为单个 `\n`：`emit-sql --dialect postgres` 输入 `SELECT 1;\n\nSELECT 2;\n` 实测输出丢掉空行（变成 `SELECT 1;\nSELECT 2;\n`），与 `transform_document` 的「identity 必须保持 identity」契约（GRAMMAR_NOTES §P）冲突；spark 路径是精确透传，pg 路径却改字节。修复：pg 分支改调 @dialect.transform_document（单一真源），删除本地 join_lines 与 split_statements 依赖。回归锁：adapters/cli/cli_wbtest.mbt「emit-sql pipeline: postgres keeps identity for unchanged documents (R255)」（同时锁双引号 `;` 不切分）。变异对照（临时禁用 transform_document 的 unchanged 早退）：该锁红 1 条（`"SELECT 1;\nSELECT 2;\n" != "SELECT 1;\n\nSELECT 2;\n"`）。
- reported_by: deveco


### FIXED(2026-12-20T16:38:01Z / BUG-42, BUG-43, BUG-44)
- evidence: R255 三处真源修复 + 回归锁 + 仓内 temp/ 变异对照：① core/split.mbt 增 dquote（`""` 转义）与跨行块注释状态，锁 core/core_test.mbt「split_statements: double-quoted identifiers and block comments (R255)」与 dialect/dialect_test.mbt「transform_document: quoted ident / block comment semicolons do not split (R255)」；变异（dquote 分支禁用 / 块注释分支禁用）各红 1 条。② adapters/cli/cli.mbt pg 分支改调 @dialect.transform_document 并删本地 join_lines，锁 adapters/cli/cli_wbtest.mbt「emit-sql pipeline: postgres keeps identity for unchanged documents (R255)」；变异（禁用 transform_document unchanged 早退）红 1 条。③ analyze/deps.mbt 支持双引号表名/双引号内关键字跳过 + CTE 别名过滤，锁 analyze/deps_test.mbt「double-quoted identifiers yield dependency edges (R255)」「CTE aliases create no phantom read edges (R255)」；变异（table_token dquote 分支禁用 / is_cte_name 恒 false）各红 1 条；金样 tests/golden/117_plan_cte.plan.json 删除 base 幽灵边（人工审计 diff 仅此一条）。全量 moon test --target all = 421/421/421/431 绿，moon fmt --check 绿，moon check --deny-warn 零告警。
## BUG-45 [2026-12-21T02:40:34Z] [high] FIXED
- summary: PG 改写多列 PARTITION 产出 `WHERE a, b`（逗号当 AND），生成非法 SQL 且 exit 0
- detail: repo=vsql-mbt。dialect/postgres.mbt::rewrite_insert_overwrite 把 PARTITION 括号内的原始 kv 串直接拼进 `WHERE `。Spark 多列分区 `PARTITION (dt='2026-11-28', region='EU')` 是合法语法，实测（js CLI `emit-sql --dialect postgres`）输出 `DELETE FROM dwd.orders WHERE dt='2026-11-28', region='EU';` —— PG 语法错（应为 AND），DELETE 根本跑不起来或删错范围，却 exit 0 无任何诊断。修复：按顶层逗号（引号/括号感知，'' 转义）切分 kv 并用 ` AND ` 拼接；顺带修 `TABLE t  PARTITION`（表名后两空格）漏判分区子句。回归锁 dialect/dialect_test.mbt「rewrite_insert_overwrite: multi-column PARTITION joins with AND (R257)」。
- reported_by: deveco
## BUG-46 [2026-12-21T02:40:41Z] [high] FIXED
- summary: INSERT OVERWRITE 上方有注释时 PG 改写整体失效（Spark 语法静默漏进 PG 产物）
- detail: repo=vsql-mbt。dialect/postgres.mbt::rewrite_insert_overwrite 用 `stmt.to_lower().has_prefix("insert overwrite table ")` 判定，而语句块文本包含其上方注释（split_statements 以 `;` 切块，注释属同块）。给一条作业加说明注释是最常见写法，实测：`-- refresh daily\nINSERT OVERWRITE TABLE dwd.orders2 PARTITION (dt='1') SELECT ...` → emit-sql --dialect postgres 输出原样保留 `INSERT OVERWRITE TABLE ...`（Spark 语法进 PG，无法执行），DELETE 完全不生成，exit 0。修复：新增 split_leading_trivia 剥离前导空行/`--` 行注释/`/* */` 块注释后再判前缀，改写结果前置保留这段 trivia（注释不丢）。回归锁 dialect/dialect_test.mbt「rewrite_insert_overwrite: leading comment does not disable rewrite (R257)」。
- reported_by: deveco

### FIXED(2026-12-21T03:03:41Z / BUG-45, BUG-46)
- evidence: 真源 dialect/postgres.mbt::rewrite_insert_overwrite：① PARTITION 体改由 split_top_level_commas 按顶层逗号（引号/括号感知、'' 转义）切分后用 ` AND ` 拼接（旧实现直接 `WHERE <原串>`）；② 前缀判定前先 split_leading_trivia 剥离前导空行/`--` 行注释/`/* */` 块注释，改写结果前置保留该 trivia；表名后空白先跳过再判 `partition`。回归锁 dialect/dialect_test.mbt：新增「rewrite_insert_overwrite: multi-column PARTITION joins with AND (R257)」（含引号内逗号、表名后两空格）与「rewrite_insert_overwrite: leading comment does not disable rewrite (R257)」（含块注释头与纯注释 identity）。变异对照（仓内 temp/r12b 备份源文件后改）：`AND`→`,` 该锁红 1 条；`split_leading_trivia(stmt)`→`("", stmt)` 另一锁红 1 条；还原后绿。端到端（js CLI `emit-sql --dialect postgres temp/r12b/pg1.vsql`）：多列分区输出 `DELETE FROM dwd.orders WHERE dt='2026-11-28' AND region='EU';`，注释头的第二条 INSERT OVERWRITE 亦被改写且注释保留。
## BUG-47 [2026-12-21T02:40:59Z] [medium] FIXED
- summary: dialect-diff 与 @emit.emit_sql 仍是语句级整文档改写：多语句只改首条，报告展示非法 PG
- detail: repo=vsql-mbt。R251 修 BUG-33 时引入 `@dialect.transform_document`（按 core.split_statements 逐条改写），R255 又把 CLI pg 分支也统一过去；但两处「文档级」调用点漏改：① dialect/diff.mbt::render_under 仍 `dialect.transform_statement(text)`（CLI `dialect-diff` 用户的报告正文）；② emit/emit.mbt::emit_sql 仍 `dialect.transform_statement(text)`（公开库 API）。实测 `dialect-diff` 对含两条 INSERT OVERWRITE 的模板：报告里 "Emit under `postgres`" 段落只把第一条改写成 DELETE+INSERT，第二条仍是 `INSERT OVERWRITE TABLE dwd.t2 ...` —— 一份自称展示 PG 产物的报告给出非法 PG。修复：两处改用 @dialect.transform_document（单一真源）。回归锁 dialect/dialect_test.mbt「dialect diff report rewrites EVERY insert overwrite (R257)」（按出现次数机械判定）与 emit/emit_test.mbt「emit_sql rewrites every insert overwrite (R257)」。
- reported_by: deveco

### FIXED(2026-12-21T03:04:00Z / BUG-47)
- evidence: 真源两处调用点改用文档级 transform_document：dialect/diff.mbt::render_under（`dialect-diff` 报告正文）与 emit/emit.mbt::emit_sql（公开库 API），并同步 emit.mbt 头注释（流水线说明由 transform_statement 改述为 transform_document）与 diff.mbt 报告正文第 4 节措辞（"applied per statement via transform_document"）。回归锁：dialect/dialect_test.mbt「dialect diff report rewrites EVERY insert overwrite (R257)」（按 `INSERT OVERWRITE TABLE t2` 出现次数=2 机械判定为 3 个 split 段，不靠肉眼）与 emit/emit_test.mbt「emit_sql rewrites every insert overwrite (R257)」（断言输出不含 INSERT OVERWRITE 且含两条 DELETE）。变异对照（temp/r12b 备份后改回 transform_statement）：diff 锁红 1 条（`false` is not true）、emit 锁红 1 条（`true` is not false）；还原后绿。金样 tests/golden/415_diff_report.diff.md 同步该措辞（逐行审计：仅该句变化，postgres 段落单语句输出不变）。端到端：`cli.js dialect-diff temp/r12b/diff.vsql` 的 "Emit under postgres" 段落现已连续给出 t1/t2 两条 DELETE+INSERT。
## BUG-48 [2026-12-21T02:41:07Z] [medium] FIXED
- summary: config 区块头用整行精确匹配：`dialects:  # 注释` 或 `dialects :` 静默丢掉全部方言注册
- detail: repo=vsql-mbt。core/config.mbt::parse_config 用 `t == "dialects:"` / `t == "lint:"` 整行精确匹配识别区块头，其余落进「未知顶层键忽略」。于是 YAML 里完全正常的写法全部静默丢注册：`dialects:   # runtime registry`（行尾注释）、`dialects :`（冒号前空格，YAML 合法）——其下所有缩进条目都不入注册表，随后 resolve_run_dialect 报「dialect 'pg' is not registered in project.yaml」，与文件实际内容相反（误导性 fail-closed）。实测（新增测试）：两种写法 has_dialect(cfg,"pg") 均为 false。修复：区块头按「键名 + 空值」判定（值经 cfg_strip_comment 处理后为空即为区块头），且 `dialects: pg` / `lint: X: error` 这类带非空值的区块头改为 E_RUN_CONFIG fail-closed（静默忽略 = 看起来注册了其实没注册的假绿）。回归锁 core/config_test.mbt 4 条（R257）。
- reported_by: deveco

### FIXED(2026-12-21T03:04:21Z / BUG-48)
- evidence: 真源 core/config.mbt::parse_config：区块头由整行精确比较改为「键名 + 空值」判定（值先过 cfg_strip_comment，为空即区块头），`dialects:   # 注释`、`dialects :`（冒号前空格）均正确进入区块；带非空值的区块头（`dialects: pg` / `lint: X: error`）改为 E_RUN_CONFIG fail-closed，不再静默忽略成假绿。回归锁 core/config_test.mbt 四条（R257）：inline 注释头 → has_dialect(parse_config)+resolve_run_dialect(pg) 均 Ok；冒号前空格头 → has_dialect；lint 头 + 注释 → lint_severity 1 条；两种内联值 → E_RUN_CONFIG。变异对照：修复前同一批断言实跑红 2 条（本会话已记录：`has_dialect` 返回 false，`moon test -p core` 152/154），修复后 154/154 绿，最终全量 437/437/437/447 绿。
## BUG-49 [2026-12-21T02:41:25Z] [medium] FIXED
- summary: @check 的解析码（E_CHECK_PARAM/INT/CONFLICT）无人消费：拼错的闸门在 lint/preflight 全部静默通过
- detail: repo=vsql-mbt。core/check_parse.mbt 文档明写「errors are recorded as `codes` on the CheckSpec and surfaced by @analyze.lint / @analyze.preflight」，但全仓只有 core/check_parse_test.mbt 读过 `.codes` —— lint/preflight/plan 都没消费。后果：`--@check bogus=1`（未知选项）、`--@check min=abc`（非整数）、`--@check assert skip`（不兼容组合）全部静默通过 lint 与 preflight，闸门拼错了也没人报。实测：修复前 `cli.js lint` 对上述文件只报 E_TRANSFORM_PARAM/W_*，无任何 E_CHECK_*；preflight 同样 ok，exit 0。修复：analyze/lint.mbt 新增 check_spec_findings，把 doc.checks 上的 codes 以 error 级 finding 暴露（scan 本身仍不因 check 内容失败，契约不变），preflight 走 lint 自动继承。回归锁 analyze/lint_test.mbt 两条（R257：三个码各一条 + 合法 spec 零误报）。
- reported_by: deveco


### FIXED(2026-12-21T03:04:28Z / BUG-49)
- evidence: 真源 analyze/lint.mbt 新增 check_spec_findings(doc)（私有，.mbti 未变），把 core.CheckSpec.codes 的 E_CHECK_PARAM / E_CHECK_INT / E_CHECK_CONFLICT 转成 error 级 LintFinding（行号取 c.line、消息按码分流并回显 spec），接入 lint() 的 findings 列表；preflight 走 lint 自动继承。scan 契约不变（仍不因 check 内容失败）。回归锁 analyze/lint_test.mbt 两条（R257）：「lint surfaces @check spec parse codes」断言 param/int/conflict 各 1 条且 level=error、行号 1/2 正确、report.ok()=false；「lint leaves a valid @check spec alone」断言合法 `dep wait(interval=5, timeout=60) need=ods.a` 零 E_CHECK_* 误报。变异对照：修复前 `cli.js lint` 对该文件无任何 E_CHECK_*（本会话已记录 exit 0），修复后实测输出 `E:1 E_CHECK_PARAM --@check option is not recognized …: bogus=1` 且 lint/preflight 均 exit 1。
## BUG-50 [2026-12-21T04:55:56Z] [high] FIXED
- summary: 静态展开的 loop 迭代体丢失渲染 mode/base：--date 被丢弃、--render-mode strict 不再拦截未绑定变量
- detail: repo=vsql-mbt。core/render.mbt::expand_loops 的 static 分支调 render_seg_into 时只传了前六个位置参数，mode~/base~ 用默认值(Lenient / None)，于是每次迭代体都按 lenient+无基准日渲染，与循环外口径分叉。实测(js CLI)：`emit-sql --expand-loops --date 20261231` 对 `--@loop i in 1..2 { SELECT ${i}, '{run_date}'; --}` 输出 `{run_date}` 原样(应为 20261231)；`emit-sql --expand-loops --render-mode strict` 对循环体里的 `${unbound}` 静默透传 exit 0(循环外同一表达式报 E_VAR_UNDEFINED/E_DATE_UNBOUND exit 1)。修复：静态展开时把 mode~、base~ 透传进 render_seg_into。回归锁：core/core_test.mbt「expand_loops: static body inherits --date base (R258)」「expand_loops: strict mode rejects unbound var in loop body (R258)」。
- reported_by: deveco
## BUG-51 [2026-12-21T04:56:12Z] [medium] FIXED
- summary: lint 漏报单花括号日期算术 {run_date-1}：渲染 layer 会求值、执行层会拒，lint 却沉默
- detail: repo=vsql-mbt。analyze/lint.mbt::each_subst_ref 对 `{X}` 形态只在 is_ident(name) 时收集引用；日期算术 `{run_date-1}` 不是标识符，于是被丢掉，W_DATE_WITHOUT_BIND 永不触发。实测(cli.js lint)：`SELECT '{run_date-1}';` 只报 W_MISSING_ANNOTATION，无 W_DATE_WITHOUT_BIND；而 `${run_date-1}` 正常报。渲染层会真求值单花括号日期表达式，严格层对同一文件报 E_DATE_UNBOUND exit 1——lint 恰好对「渲染会动、执行会拒」的形态保持沉默。修复：`{X}` 在 is_ident(name) || is_date_expr(name) 时收集。回归锁：analyze/lint_test.mbt「lint: single-brace date arithmetic is warned too (R258)」（含 `{0}` 格式位不误报断言）。
- reported_by: deveco
## BUG-52 [2026-12-21T04:56:18Z] [medium] FIXED
- summary: graph（mermaid）节点标签不转义：表名含双引号时输出非法 mermaid，整图不可解析
- detail: repo=vsql-mbt。emit/mermaid.mbt::emit_mermaid 把表名直接拼进 `["label"]`，未做转义。PG/Spark 标识符 `"a""b"` 经 analyze/deps 折叠成 `a"b`，于是 `graph` 输出 `a_b["a"b"]`——不是合法 mermaid，整张图静默不可解析(exit 0 无诊断)。实测(cli.js graph)：`INSERT INTO dst SELECT * FROM "a""b";` → `a_b["a"b"]`。修复：新增 mermaid_label_escape，把标签里的 `"` 换成 mermaid 实体 `#quot;`；同时删掉按清洗 id 去重的死函数 add_node(它正是 dot 塌节点的同类写法)。回归锁：tests/w3_golden_test.mbt「emit dot/mermaid: quote in table name is escaped (R258)」。
- reported_by: deveco

### FIXED(2026-12-21T04:56:59Z / BUG-50, BUG-51, BUG-52)
- evidence: 真源：core/render.mbt::expand_loops（static 分支 render_seg_into 补 mode~/base~）、analyze/lint.mbt::each_subst_ref（`{X}` 收集条件加 is_date_expr）、emit/mermaid.mbt（新增 mermaid_label_escape，`"`→`#quot;`；删除按清洗 id 去重的死函数 add_node）。回归锁：core/core_test.mbt「expand_loops: static body inherits --date base (R258)」「expand_loops: strict mode rejects unbound var in loop body (R258)」；analyze/lint_test.mbt「lint: single-brace date arithmetic is warned too (R258)」；tests/w3_golden_test.mbt「emit dot/mermaid: quote in table name is escaped (R258)」。仓内 temp/mut 变异对照：删 mode~/base~ → 2 条红（`'{run_date}'` != `'20261231'`；expected E_VAR_UNDEFINED got 透传）；lint 条件退回 is_ident → 1 条红；mermaid_label_escape 早退 → 1 条红；全部还原后绿。端到端（js CLI）：`emit-sql --expand-loops --date 20261231` 循环体输出 20261231；`--render-mode strict` 循环体报 E_DATE_UNBOUND exit 1；`lint '{run_date-1}'` 报 W_DATE_WITHOUT_BIND；`graph` 输出 `a_b["a#quot;b"]`。
## BUG-53 [2026-12-21T04:56:37Z] [medium] FIXED
- summary: emit_dot 按清洗 id 去重导致不同表塌成一个节点并留自环，且标签不转义——与 mermaid 的「结构一致」契约相悖
- detail: repo=vsql-mbt。emit/dot.mbt 文件头声称与 emit_mermaid「结构一致」，实现却自成一套：节点按 mermaid_node_id 清洗后的 id 去重/连边。① `a.b` 与 `a_b` 两张真实表清洗后同为 `a_b`，add_node 判重把第二张丢掉，边变成 `"a_b" -> "a_b"` 自环——一张表消失且图说谎(mermaid 走两遍式：碰撞者加哈希后缀，两种格式从此不一致)。② 标签同样不转义，`label="a"b"` 非法 DOT。修复：dot 复用 mermaid 的两遍式 resolve_node_ids/id_of，新增 dot_label_escape(反斜杠与双引号转义)，删除按清洗 id 去重的 add_node。回归锁：tests/w3_golden_test.mbt「emit dot: colliding sanitized ids keep both nodes (R258)」与「emit dot/mermaid: quote in table name is escaped (R258)」。
- reported_by: deveco
## BUG-54 [2026-12-21T04:56:43Z] [low] FIXED
- summary: plan.db 同源用例自相矛盾（template 传 t.vsql 却断言 golden 路径），从未被编译执行，重编即红
- detail: repo=vsql-mbt。tests/w2_golden_test.mbt「w8 plan-sql: plan_to_sql derived from same plan as emit_plan」以 `@emit.build_plan(doc, rendered, "t.vsql")` 构造 plan，却断言 `sql.contains("tests/golden/100_plan_basic.vsql")`——template 入参与断言互相矛盾，任何正确实现都不可能通过。该用例来自前几轮未提交改动且从未被编进测试二进制，长期处于「未执行」状态；本轮因新增用例触发重编才暴露(首次运行即 461/462 红)。修复：把 template 参数改为被测黄金模板路径 "tests/golden/100_plan_basic.vsql"，使断言与其意图(plan.db 脚本含 plan.json 的 template)一致。验证：重编后 js 462/462 全绿。
- reported_by: deveco


### FIXED(2026-12-21T04:57:14Z / BUG-53, BUG-54)
- evidence: 真源：emit/dot.mbt 重写为与 emit_mermaid 同源的两遍式 id 解析（复用 resolve_node_ids/id_of）+ 新增 dot_label_escape（`\\`→`\\\\`、`"`→`\"`），删除按清洗 id 去重的 add_node；tests/w2_golden_test.mbt 把 build_plan 的 template 参数改为 "tests/golden/100_plan_basic.vsql" 以匹配其自身断言。回归锁：tests/w3_golden_test.mbt「emit dot: colliding sanitized ids keep both nodes (R258)」（断言 a.b 与 a_b 两个 label 都在、无 `"a_b" -> "a_b"` 自环）与「emit dot/mermaid: quote in table name is escaped (R258)」（DOT `label="a\"b"`、mermaid `a#quot;b`）；w2 plan-sql 用例本身即为锁（重编后由 461/462 红转绿）。仓内 temp/mut 变异对照：dot 的 id_of 全部退回 mermaid_node_id_base → 1 条红（自环断言失败）；还原后绿。全量：moon test --target all = 462/462/462/472 绿，--release 同读数绿。
## BUG-55 [2026-12-21T10:03:00Z] [medium] FIXED
- summary: @render 守卫漏收单花括号日期算术：--@render none 段里 {run_date-1} 被渲染层真替换却静默放行
- detail: repo=vsql-mbt。core/render_guard.mbt::render_sites 对 `{X}` 形态只在 is_ident(X) 时收集引用，`{run_date-1}` 不是标识符 → 不计入 refs。而渲染层（core/render.mbt::substitute_vars 单花括号分支）对 is_date_expr(X) 真求值。实测（js CLI，无 BOM 文件）：`--@render none` + `SELECT '{run_date-1}' AS d;` 在 `--date 20260101` 下输出 `SELECT '20251231'` 且 exit 0——声明「本段不渲染」的守卫被绕过；同一段换成 `${run_date-1}` 则正确报 E_RENDER_GUARD exit 1（对照）。与 BUG-51（lint 侧同形态漏报）同族，属另一调用点。修复：收集条件改为 is_ident(t) || is_date_expr(t)。
- reported_by: deveco
## BUG-56 [2026-12-21T10:03:16Z] [high] FIXED
- summary: project.yaml 的 lint severity 覆盖遇非法 level 静默丢弃：W_DANGEROUS: Error 看起来升级了 severity，实际门禁仍是 warning（假绿）
- detail: repo=vsql-mbt。core/config.mbt::parse_config 的 lint 分支只在 level 恰好等于 "error"/"warning" 时 push，其余整条静默丢弃（且不剥行尾注释）。后果：project.yaml 写 `lint:` + `W_DANGEROUS: Error`（大小写错）时 severity 覆盖被丢掉，门禁仍是 warning——实测（js CLI）：同一 DELETE 语句在 `W_DANGEROUS: error` 下 `lint` 报 `E:1` exit 1，在 `W_DANGEROUS: Error` 下只报 `W:1` exit 0（危险语句假绿通过）；`W_X:`（空值）与缺冒号行同样静默。与 BUG-48（config 静默丢方言注册）同族：配置看起来生效、实际没生效。修复：level 先 cfg_strip_comment 再判定，非 error/warning、空 key、缺冒号一律 E_RUN_CONFIG fail-closed。
- reported_by: deveco


### FIXED(2026-12-21T10:03:37Z / BUG-55, BUG-56)
- evidence: 真源两处：① core/render_guard.mbt::render_sites 单花括号收集条件 `is_ident(t) || is_date_expr(t)`（与渲染层 is_date_expr 分支、lint 的 each_subst_ref 同源），守卫只加断言不改替换行为的契约不变；② core/config.mbt::parse_config 的 lint 分支：level 先 cfg_strip_comment 再判定，非 error/warning / 空 key / 缺冒号一律 E_RUN_CONFIG fail-closed（旧实现静默丢弃整条覆盖）。回归锁：core/core_test.mbt「render guard: 单花括号日期算术也受 --@render none 约束(R259)」（断言 E_RENDER_GUARD + message 含 run_date-1，并用同段 auto 渲染出 '20251231' 作对照，防空断言）与「render guard: render_sites 边界语料」新增 3 条日期形态；core/config_test.mbt「config lint: invalid level is E_RUN_CONFIG (fail-closed, R259)」（critical / 大小写 Error / 空值 / 缺冒号四条）与「config lint: inline comment after level is stripped (R259)」；原「invalid level is silently ignored」按契约变更改判并注明。仓内 temp/r14 变异对照（备份源文件后改、跑完即删）：render_guard 退回 is_ident → 2 条红（边界语料 + R259 用例）；config 的 fail-closed 判定改 false → 1 条红；两次还原后绿。端到端（js CLI，无 BOM）：`--@render none` + `'{run_date-1}'` 由 exit 0 变为 E_RENDER_GUARD exit 1；`W_DANGEROUS: Error` 由 `W:1 exit 0` 变为 `E_RUN_CONFIG: lint override for W_DANGEROUS must be error or warning, got: Error` exit 1，`W_DANGEROUS: error` 仍 `E:1 exit 1`。全量：moon check --deny-warn 零告警、moon fmt --check 绿、moon test --target all = 466/466/466/476 绿，--release 同读数绿。
