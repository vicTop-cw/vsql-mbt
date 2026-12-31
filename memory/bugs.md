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
## BUG-57 [2026-12-21T12:35:27Z] [high] FIXED
- summary: run_week&K / run_month&K（无偏移）被误判非日期表达式，lenient 透传 / strict 报错
- detail: repo=vsql-mbt。core/datefmt.mbt::parse_date_expr 的单日期分支只把「带 [+-]N」视为定型，裸 week/month 之外的 `&K` 形态被 return bad。vsql_syntax §3 写的是 run_(week|month)(_begin|_end)?(_std)?([+-]N)?(&K)?（两组都可省），求值器 DWeek / DMonth 也早已按 spec.wd 解算。实测（js CLI，--date 20260331）：`SELECT '${run_week&1}'` 输出原样占位符（期望 20260330 周一），`'${run_month&15}'` 同样透传（期望 20260315）；strict 下（--render-mode strict）报 E_DATE_EXPR exit 1，而 `run_week+0&3` 正常。修复：判「定型」条件改为 has_off || be != 0 || wd != -1；裸 run_week / run_month 仍非法。
## BUG-58 [2026-12-21T12:35:45Z] [medium] FIXED
- summary: plan 的 saves[].path 未做 POSIX 归一，跨平台 plan 逐字节漂移
- detail: repo=vsql-mbt。emit/plan.mbt::build_plan 只把 template 走 posix_path（R253），saves 仍直接透传 doc.saves，于是 plan.json / plan.db 的 saves[].path 保留 Windows 反斜杠。实测（js CLI）：模板写 `--@save out\daily\a.sql` + 一条 INSERT，`emit-plan` 输出 "path": "out\\daily\\a.sql"；AGENTS §7.2 要求 plan 内路径一律 POSIX 相对，同模板在 Win/Linux 产出的 plan 不能逐字节相等。修复：build_plan 内对 doc.saves 逐条 posix_path 后入 Plan；CLI 写盘仍用 doc.saves 原路径（Windows 仍写 \ 路径，只有交换契约为 POSIX）。
## BUG-59 [2026-12-21T12:36:05Z] [medium] FIXED
- summary: CLI flag 假绿：dialect/emit-plan/deps/graph 丢 --date/--render-mode，未读取的 flag 静默放行
- detail: repo=vsql-mbt。两类「接受但从不读取」的 flag：① 渲染口径分叉——adapters/cli/cli.mbt 的 dialect / emit-plan / emit-plan-db / deps / graph 分支调用 render_or_die(doc, template_path) 只传位置参数，--date / --render-mode 被接受后丢弃。实测 `dialect temp.vsql --date 20260101`（模板 `--@var { run_date <- run_date --}` + `SELECT '${run_date}'`）输出 `SELECT 'run_date'`，同文件 `emit-sql --date 20260101` 输出 `SELECT '20260101'`，违反 USAGE §6「两者输出一致」；`dialect --render-mode strict` 对未绑定变量输出占位符且 exit 0，emit-sql 同参数 exit 1。② 完全不读取的组合：`emit-plan --expand-loops`、`emit-sql --db x.db`、`deps --json` 等都被 cli_flag_error 放行、输出与不加 flag 一样（R247 已把未知 flag 判 exit 2，这里同类假绿）。修复：新增 flag_honored 按子命令准入矩阵（不生效即 exit 2），并新增 render_with_flags 统一读取 --date / --render-mode 供五个渲染型子命令共用。
## BUG-60 [2026-12-21T12:36:20Z] [medium] FIXED
- summary: CRLF 模板的行尾 \r 混入 SQL/plan 文本，plan_hash 跨平台漂移
- detail: repo=vsql-mbt。core/scan.mbt::scan 直接 text.split("\n") 入段，CRLF 模板的行尾 \r 留在 Raw/SQL 段里。实测（js CLI，仓内 temp/r15/crlf.vsql 与 lf.vsql 同内容）：CRLF 版 emit-plan 的 statements[].text 为 "SELECT 1;\r"，emit-sql 输出 CRLF；两版 plan.json 除路径外不相等。AGENTS §7.3 要求 plan_hash 与逐字节比对以 LF 为准，跨 OS（编辑器/checkout 换行）会漂。修复：扫描边界逐行剥掉一个行尾 \r（其余字符不动）。


### FIXED(2026-12-21T12:42:19Z / BUG-57, BUG-58, BUG-59, BUG-60)
- evidence: 修复真源：core/datefmt.mbt（&K 定型条件）、emit/plan.mbt（saves posix_path）、adapters/cli/cli.mbt（flag_honored 矩阵 + render_with_flags 五处渲染分支接线）、core/scan.mbt（扫描边界剥行尾 \r）。回归锁：core/datefmt_test.mbt「datefmt: &K without an offset is a dated expression (R260)」、emit/plan_test.mbt「plan saves paths are POSIX-shaped (R260)」、adapters/cli/cli_wbtest.mbt「cli_flag_error: flags are gated per subcommand (R260)」+「render_with_flags: --date reaches the shared render helper (R260)」、core/scan_wbtest.mbt「R260: CRLF input normalizes to LF at the scan boundary」。变异对照（仓内 temp/r15/mut 备份后改回旧实现，跑完即删）：datefmt 退回 !has_off&&be==0 → 1 红；plan 退回 doc.saves → 1 红；scan 化条件为 false → 1 红；cli 从 flag_honored 删 "dialect" → 1 红。全量 moon test --target all = 471/471/471/481 绿，--release 同读数绿，fmt/check 门绿。
## BUG-61 [2026-12-21T14:48:51Z] [high] FIXED
- summary: project.yaml 带 UTF-8 BOM 时整份配置静默丢弃（lint severity / dialects / credential_refs 全失效，fail-open）
- detail: core/config.mbt::parse_config 直接 content.split("\n")；PowerShell 5.1 / 部分 Windows 编辑器写出的 project.yaml 首行是 "\u{FEFF}lint:"，而 trim() 不剥 U+FEFF，于是首个键变成 "\u{FEFF}lint" 被当成"未知顶层键忽略"，其下缩进条目全部丢弃且无任何诊断。实测：BOM 版 project.yaml（lint: W_MISSING_ANNOTATION: error）+ SELECT 1; 走 lint 仍 ok exit 0；同内容去掉 BOM 则 E:1 exit 1。修复：parse_config 开头剥离首行 UTF-8 BOM（U+FEFF，仅前缀一次）。
- reported_by: deveco
## BUG-62 [2026-12-21T14:49:06Z] [high] FIXED
- summary: preflight severity 覆盖可把扫描错误降级为 warning，结构非法文档通过门禁（fail-open）
- detail: analyze/preflight.mbt::preflight_with_severity 把 base.findings 全部交给 severity 级别表，而 preflight 在 scan Err 分支产出的唯一 finding 是扫描器的结构性错误。实测：文档 "--}\nSELECT 1;"（--} 无匹配块头）本来就扫不过，project.yaml 写 `lint:\n  E_BLOCK_UNMATCHED: warning` 后 preflight 输出 ok=true / errors=0 / exit 0，即语法上无法解析的文档通过了门禁。修复：scan_error 非空时直接返回 base（severity 覆盖只作用于 lint findings），扫描失败恒 fail gate。
- reported_by: deveco
## BUG-63 [2026-12-21T14:49:20Z] [medium] FIXED
- summary: render guard 把裸 $X（含 PG 位置参数 $1 / 美元引用 $tag$）当渲染引用，--@render none 误杀合法 SQL
- detail: core/render_guard.mbt::render_sites 把裸 `$X` 当作渲染引用计入（旧 doc 声称三形态 `${X}` / `$X` / `{X}`），但 core/render.mbt::substitute_vars 对裸 `$` 只写字面 `$`，GRAMMAR_NOTES §4 的 2026-12-02 裁定也明确「替换形态仅实现 `${X}`；`$X` 与 `{X}` 保持字面量不参与替换」。后果：合法 SQL 里的 PG 位置参数 `$1` / 美元引用 `$tag$ … $tag$` 与 `--@render none` 一起用时被报 E_RENDER_GUARD 硬错（守卫说会被替换，渲染器根本没替换）。实测 `--@render none` + `SELECT * FROM t WHERE id = $1;` → E_RENDER_GUARD「段内存在渲染引用：1」exit 1。修复：render_sites 不再把裸 `$X` 计入 refs（仍跳过其标识符段），`${X}` 与日期表达式 `{run_date±N}` 不变。
- reported_by: deveco


### FIXED(2026-12-21T14:49:35Z / BUG-61, BUG-62, BUG-63)
- evidence: 三处真源各自修根 + 回归锁 + 仓内 temp/r16/mut 变异对照（三次变异分别红 2/1/2 条，恢复后绿）+ JS 产物端到端复核。① core/config.mbt::parse_config 剥离首行 U+FEFF；锁 core/config_test.mbt 两条「config: leading UTF-8 BOM keeps lint/dialects blocks (R261)」「config: BOM strip is prefix-only (R261)」；变异（strip 条件置 false）红 2。② analyze/preflight.mbt::preflight_with_severity 在 scan_error 非空时直接返回 base；锁 tests/w3_golden_test.mbt 两条（扫描错误不可降级 + 对照：lint finding 仍可覆盖）；变异（去掉 early return）红 1。③ core/render_guard.mbt::render_sites 不再把裸 $X 计入 refs；锁 core/core_test.mbt「render guard: render_sites 边界语料」新增 $a/$1/$2/$tag$ 四例 + 「render guard: bare $X is a literal, not a render site (R261)」端到端；变异（恢复 push_ref）红 2。端到端：BOM 配置 lint 由 ok/exit 0 变 E:1/exit 1；E_BLOCK_UNMATCHED 降级不再放行（preflight E:1/exit 1）；--@render none + $1 由 E_RENDER_GUARD 变为原样透传 exit 0，${a} 仍 E_RENDER_GUARD。
## BUG-64 [2026-12-21T17:19:57Z] [high] FIXED
- summary: 模板首字节 UTF-8 BOM 污染产物：emit-sql 输出以 EF BB BF 开头、plan.json statements[].text 内嵌 U+FEFF，带/不带 BOM 的同一模板 plan 不逐字节相等
- detail: 复现：PowerShell 5.1 / 记事本默认写带 BOM 的 .vsql（AGENTS §7.1 已记该路径）。`emit-sql bom.vsql` 的 stdout 前 3 字节 = EF BB BF（部分数据库把 BOM 当语法错误）；`emit-plan bom.vsql` 的 `"text": "\uFEFFSELECT 1 AS c;"`（原始 U+FEFF，非转义）；同内容 LF+无 BOM 模板的 plan 与它除路径外不相等。根因：core/scan.mbt::scan 直接 split("\n") 且 trim() 不剥 U+FEFF，BOM 落在第一段 Raw 并被所有下游消费。R261 只修了 project.yaml，模板面漏。修复：scan 边界剥首个 U+FEFF（前缀一次）。
- reported_by: deveco
## BUG-65 [2026-12-21T17:20:04Z] [medium] FIXED
- summary: --dialect 对不读取它的子命令静默放行：emit-plan/emit-plan-db/deps/graph/lint/run 上 --dialect pg（甚至 bogus）exit 0 且输出不变（假绿）
- detail: 复现：`emit-plan --dialect pg t.vsql` rc=0、输出与不带该 flag 逐字节相同；`emit-plan --dialect bogus t.vsql` 也 rc=0（从未校验取值）；`deps --dialect pg`、`lint --dialect bogus` 同样静默通过。根因：adapters/cli/cli.mbt::flag_honored 的 `_ => true` 兜底把 --dialect 当 command-agnostic，而真正消费它的只有 emit-sql（改写）、dialect（改写）、dialect-diff（校验）、preflight（校验）。属 R260 已收口的「接受但从不读取」同族。修复：--dialect 单列分支限定这四个子命令，其余 exit 2 + `option --dialect is not supported by '<cmd>'`。文档：USAGE「通用参数」表与 flag 矩阵同步改口径。
- reported_by: deveco
## BUG-66 [2026-12-21T17:20:20Z] [medium] FIXED
- summary: CLI 诊断重复输出：每条 scan/render/read/fragment/doctor 错误打印两行 stderr，用法错误打印两遍 usage
- detail: 复现：`emit-sql nope.vsql` → stderr 两行（"error: cannot read template: …" + "cannot read template: …"，rc=3）；`emit-sql esc_bad.vsql`（scan 失败）→ 两行（"scan error at line 1: [E_VAR_ENTRY] …" + "scan error: [E_VAR_ENTRY] …"）；`--@include` 缺文件同样两行；`emit-sql`（缺模板）→ usage 打印两遍；未知子命令 → 3 行。根因：每个诊断点先 eprintln 详情再调 die_*（die_* 内部又 eprintln），用法错误 epx 先打 usage 再 die_usage(usage)。违反 R198/BUG-2 的「单行 stderr + 确定退出码」口径，CI 里一处故障看起来像两处。修复：新增 diag_at_line 组一行，调用点各只调一次 die_*；用法错误改为 die_usage(msg + "\n" + usage)。
- reported_by: deveco


### FIXED(2026-12-21T17:26:25Z / BUG-64, BUG-65, BUG-66)
- evidence: 三处真源各自修根 + 回归锁 + 仓内 temp/r17/mut 变异对照（两次变异分别红 2/1 条，恢复后绿）+ JS 产物端到端复核。① core/scan.mbt::scan 在扫描边界剥首个 U+FEFF（与 R260 的 CR 归一同处，前缀一次）；锁 core/scan_wbtest.mbt「R262: a leading UTF-8 BOM is stripped at the scan boundary」（含「中部 U+FEFF 是内容」与 BOM-free 零回归三条断言）+ emit/plan_test.mbt「R262: BOM-prefixed template yields BOM-free plan text」（带/不带 BOM 的 plan 逐字节相同）；变异（strip 条件 || false）红 2。② adapters/cli/cli.mbt::flag_honored 新增 "--dialect" 分支，只允许 emit-sql/dialect/dialect-diff/preflight；锁 adapters/cli/cli_wbtest.mbt「R262: --dialect is gated per subcommand」（10 条 flag_honored 断言 + cli_flag_error 正反两例）；变异（分支改回 true）红 1。③ 新增私有 diag_at_line 组单行诊断，scan_or_die/render_or_die/read_or_die/write_or_die/resolve_fragments/load_project_severity/doctor/方言校验各只调一次 die_*，用法错误改 die_usage(msg + "\n" + usage)；锁 cli_wbtest「R262: diagnostics are one composed line」。端到端（JS 产物，改后）：emit-sql 对 BOM 模板首字节 53 45 4C（不再 EF BB BF），emit-plan 无 U+FEFF 且与无 BOM 版逐字节相同；emit-plan/deps --dialect pg|bogus → exit 2 + "option --dialect is not supported by 'emit-plan'"；emit-sql/dialect --dialect pg 仍 rc=0 且两者输出逐字节一致；缺模板/scan 错/缺片段/未知子命令/缺 flag 值 stderr 各 1 行（用法错误为「原因 + 一次 usage」）。全量：moon fmt --check 绿、moon check --deny-warn 零告警、moon build --target js 成功、cli.js doctor all checks passed、moon test --target all = 480/480/480/490 全绿，--release 同读数全绿，moon info 无 .mbti 变更。
## BUG-67 [2026-12-21T19:51:23Z] [high] FIXED
- summary: --@var 块首行条目被静默丢弃（--@var { x <- 'a' ; 后接 --}）
- detail: 复现：模板首行 `--@var { x <- 'a' ;`，下一行 `--}`，正文引用 `${x}`。scan 的块分支只从 opener 的下一行开始读，opener 行 `{` 之后的条目从未解析：vars 为空，lenient 渲染把 `${x}` 原样透传且 exit 0，lint 还报 W_MISSING_ANNOTATION（看起来像「没写注解」）。同类假绿：写了定义却没生效，无任何诊断。修复：非行内终结分支先在 opener 行取 `{` 之后文本并 apply_var_entries（键为空则 no-op）；行内终结形态与空 opener 两种既有形态零回归。
## BUG-68 [2026-12-21T19:51:36Z] [medium] FIXED
- summary: --help / --version 在子命令位置被接受但忽略（渲染后 exit 0）
- detail: 复现：`node cli.js emit-sql --help t.vsql` → 渲染出 SQL、rc=0（应为打印 usage、rc=0）；`deps --version t.vsql` 同样渲染并按 deps 输出。根因：`main` 只在 `args.length()==1` 时处理 `--help`/`-h`/`help`/`--version`，而 `flag_honored` 的 command-agnostic 分支（`_ => true`）对任何子命令都接受它们——正是 R260/R262 收口的「接受但从不读取」假绿类。修复：新增 wants_help/wants_version 助手，在任意位置命中即打印 usage / 版本号并 exit 0；USAGE「通用参数」补一行。
## BUG-69 [2026-12-21T19:51:48Z] [medium] FIXED
- summary: 多个模板路径时只取第一个，其余静默忽略
- detail: 复现：`emit-sql a.vsql b.vsql` → rc=0，只渲染 a（locate_template 的 `Some(_) => i = i + 1` 分支静默跳过后续 .vsql 路径）。调用方以为渲染的是 b 时拿到 a 的产物且无诊断。修复：新增 extra_template_error，在 locate_template 之前统计未被 flag 消费的 .vsql 位置参数，>1 即 `more than one template path: a.vsql, b.vsql (pass exactly one)` + usage + exit 2；`-o out.vsql` 这类 flag 值不计入。
## BUG-70 [2026-12-21T19:52:00Z] [medium] FIXED
- summary: dialect-diff 报告原样嵌入模板，BOM/CRLF 污染报告
- detail: 复现：BOM 开头 + CRLF 的模板跑 `dialect-diff -o report.md` → 报告 ```vsql 代码块首字节是 EF BB BF，且全文混入 CRLF（emit 两段却已由 @core.scan 归一）。根因：render_diff_report 原样写入模板文本；CLI 把 read_or_die 的原文直接传给该子命令，绕过了 scan 边界的 BOM/CRLF 归一（R260/R262 的遗漏路径）。修复：core 新增 pub normalize_source（BOM 只剥前缀 + CRLF→LF，幂等），scan 改用它；CLI 在读取边界归一；render_diff_report 也归一（库调用方同样受益）。
## BUG-71 [2026-12-21T19:52:13Z] [medium] FIXED
- summary: @run 双引号 SQL 值原样进绑定值，产出非法 SQL
- detail: 复现：`--@var { m <- @run_pg "SELECT max(dt) FROM t" ;\n--}` 后 `run` / `emit-plan` → 绑定值为 `"SELECT max(dt) FROM t"`（含双引号），渲染出 `SELECT '"SELECT max(dt) FROM t"'`：非法 SQL，rc=0。根因：parse_var_entry 的 quoted 判定只认单引号 0x27，双引号 RHS 落到「非引号」分支并被当作原值；@run 后缀匹配后 raw=after 也跳过了引导校验。修复：run 家族 RHS 以双引号开头即 E_VAR_ENTRY fail-closed 并指引单引号形态（不自造第二种引号语法）。


### FIXED(2026-12-21T20:03:42Z / BUG-67, BUG-68, BUG-69, BUG-70, BUG-71)
- evidence: 真源：core/scan.mbt（opener 行条目解析、@run 双引号 fail-closed）、adapters/cli/cli.mbt（wants_help/wants_version/extra_template_error + 读取边界 normalize_source）、dialect/diff.mbt（报告归一）。回归锁：core/scan_wbtest.mbt（R263 三条：normalize_source 边界/幂等、opener 行条目三形态、@run 双引号拒绝）、dialect/dialect_test.mbt（R263 报告无 BOM/无 CR）、adapters/cli/cli_wbtest.mbt（R263 两条：help/version 正反例、多模板路径含 -o out.vsql 对照）。变异对照（temp/r18/mut 备份源文件后改，跑完恢复并删除）：normalize_source 置恒等 → 红 5 条；删 opener 行解析 → 红 2 条；关 @run 双引号判定 → 红 1 条；去 diff 归一 → 红 1 条；wants_help/wants_version/extra_template_error 置 false → 红 2 条。全量 moon test --target all 486/486/486/496（--release 同读数）0 failed。
## BUG-72 [2026-12-21T22:32:53Z] [high] FIXED
- summary: plan.json 的 vars[] 缺 kind/dialect/run_form（与 plan.db、SYNTAX §7 不一致）
- detail: emit/plan.mbt::plan_to_json 只写 {name,value,line}。SYNTAX §7 明确 vars[] = {name,value,line} + kind/dialect/run_form；emit/plan_db.mbt 的 CREATE TABLE vars 一直是六列。实测 `--@var { ids <- @run_pg 'select id from t' ; --}` 的 plan.json 里 ids 只有 name/value/line —— 消费方无法区分「run 家族（value=要执行的 SQL）」与字面量，会把整段 SQL 当值绑下去。修复：三键补齐。锁 emit/plan_test.mbt（run 变量 kind=run/dialect=pg/run_form=sql + plan.db 列对照 + schema 逐字断言）；变异删三行 push → 红 2 条。
## BUG-73 [2026-12-21T22:33:20Z] [high] FIXED
- summary: plan.json 的 loops[] 缺 parallel_work_id（串行钉定在唯一交换契约里不可见）
- detail: plan.mbt plan_to_json 的 loops 两类分支都没有 parallel_work_id（range 款 §7 明列该项；plan.db 的 loops 表一直是 9 列含该列）。parallel_work_id 是纯调度属性（不改图），执行器只能从 plan 读到它 —— 缺字段 = 串行钉定静默变并行。实测 `--@loop r1 in 1..2 [parallel_work_id="w2"]` 的 plan.json 只有 name/start/end/line/end_line/mode。修复：paren/range 两形态都输出并行该键（position: end_line 之后、mode 之前）；21 个 *.plan.json 金样按增量字段重生成并逐条复核。锁 emit/plan_test.mbt（range/paren/缺省空串三断言）；变异删 paren 分支那行 → 红 1 条。
## BUG-74 [2026-12-21T22:33:34Z] [high] FIXED
- summary: --@loop 规范形态 `(var) parallel_work_id="X"` 被 E_LOOP_PARAM 拒绝，只有非规范方括号形态通过
- detail: core/scan.mbt paren 分支要求 tail 字面带方括号（tail.has_prefix("[") && has_suffix("]")），否则 E_LOOP_PARAM。而 SYNTAX §4.2 的花括号是可省标记（与 [名] / [, '<sep>'] 同惯例），规范写法是 `--@loop lp1(i) parallel_work_id="w1" {`。实测：规范形态 `scan error ... [E_LOOP_PARAM] unknown loop parameter tail: parallel_work_id="w1"`；非规范的 `--@loop lp1(i) [parallel_work_id="w1"] {` 反而解析成功。§8 规定解析失败是最高优先级三方对齐项。修复：新增私有 parse_loop_tail_param 同时接受裸写与方括号，未知/畸形尾仍 fail-closed。锁 core/scan_wbtest.mbt（paren 两形态 + range 三形态 + 三条 fail-closed）；变异退回只认方括号 → 红 2 条。
## BUG-75 [2026-12-21T22:33:50Z] [medium] FIXED
- summary: TAB 当分隔符时参数被静默吞掉：range loop 头尾吞进 end、--@sink/--@transform 参数校验整体绕过
- detail: 两处同族：(1) scan.mbt range 分支只在 " [" 处切参数，`--@loop r1 in 1..2 parallel_work_id="w2" {` 整段落进 range → plan 里 end = `2 parallel_work_id="w2"`、mode 从 static 静默降 dynamic、pwid 丢失，rc=0；(2) core/sink_parse.mbt 与 core/transform_parse.mbt 参数表只切 " "，而 is_annotation 允许注解名后 <TAB> → `--@sink pg:t<TAB>mode=bogus` 把 mode=bogus 粘进 target（mode 未设）并 exit 0，E_SINK_MODE / E_TRANSFORM_PARAM 全跳过；同一输入的 `<空格>` 写法却被拒（实测：空格 mode=bogus → E:1 exit 1；TAB 同内容 → ok exit 0）。修复：core 新增 split_first_ws / split_ws_tokens，loop 头尾参数与两 spec 解析器统一按空白切分；range 多余文本 fail-closed。锁 core/scan_wbtest.mbt（含 <TAB> 分隔断言）+ analyze/lint_test.mbt（空格/TAB 各两例 + 合法形态 clean）；变异改回 split(" ") → 红 1 条。


### FIXED(2026-12-21T22:34:05Z / BUG-72, BUG-73, BUG-74, BUG-75)
- evidence: R264 真源：emit/plan.mbt（vars 补 kind/dialect/run_form、loops 两形态补 parallel_work_id）、core/scan.mbt（新增 parse_loop_tail_param / split_first_ws，paren+range 头部参数统一）、core/sink_parse.mbt + core/transform_parse.mbt（新增私有 split_ws_tokens，参数表按空白切分）。回归锁：emit/plan_test.mbt 两条（R264 vars 三键 + plan.db 列对照；R264 loops 三形态）、core/scan_wbtest.mbt 三条（R264 paren 两形态 / range 三形态 / 未知参数 fail-closed）、analyze/lint_test.mbt 一条（R264 TAB 与空格同裁决）。变异对照（全部仓内 temp/r19/mut 备份，跑完即删）：删 vars 三行 push → 红 2 条；删 paren 分支 parallel_work_id → 红 1 条；退回「只认方括号」→ 红 2 条；改回 split(" ") → 红 1 条；恢复后 moon test --target all = 492/492/492/502 全绿。金样：21 个 tests/golden/*.plan.json 按增量字段重生成并逐条复核（纯加字段，无值变化）。
## BUG-76 [2026-12-22T00:56:25Z] [high] FIXED
- summary: emit-plan-db 的 checks 表缺 spec/opts，结构化门禁在 sqlite 视图里退化成空行
- detail: emit/plan_db.mbt::plan_to_sql 的 checks 表只落 (rule,target,op,expected,line,mode)，而 plan.json 的 checks[] 还带 spec + opts。结构化门禁（--@depgate need=… / --@check assert expect=>0 / resgate / tb）把整条规则放在 spec/opts 里，target/op/expected 只承载 v0 legacy 三元组（结构化模式恒空串）。实测 tests/golden/331_check_depgate.vsql 的 emit-plan-db 输出 `INSERT INTO checks VALUES ('', '', '', '', 2, 'dep');` —— 一条没有任何内容的门禁；334 的 assert expect=>0 同样丢失。违反 AGENTS §1 / GRAMMAR_NOTES §Z「plan.json 与 plan.db 同内容」。
- reported_by: deveco
## BUG-77 [2026-12-22T00:56:39Z] [high] FIXED
- summary: 裸标识符 {X} 被算作渲染引用，--@render none 对合法 SQL 报 E_RENDER_GUARD 硬错
- detail: core/render_guard.mbt::render_sites 的单花括号分支按 `is_ident(t) || is_date_expr(t)` 计入 refs，但渲染层 substitute_vars → write_brace_escaped 对单花括号只求值日期表达式，裸 `{col}` 逐字原样输出。结果 `--@render none` + `SELECT '{col}' FROM t;` 报 `E_RENDER_GUARD --@render none 但段内存在渲染引用：col` 并 exit 1（实测 emit-sql），而同一文本不带 --@render 时输出逐字不变 —— 守卫声称"会被替换"，渲染器根本没替换。与 R261 修掉的裸 `$X`/`$1`/`$tag$` 同族，是 GRAMMAR_NOTES §C 2026-12-02 裁定的另一半。附带效应：`--@render vars=col` 对同一段也误判。
- reported_by: deveco
## BUG-78 [2026-12-22T00:56:53Z] [medium] FIXED
- summary: lint 对 PG 美元引用 $tag$…$tag$ 报两条重复 W_VAR_UNBOUND 假阳性
- detail: analyze/lint.mbt::each_subst_ref 对 pg 美元引用 `$tag$ … $tag$` 把开标记的 tag 当裸 `$X` 提取，闭标记处再提取一次，于是 `SELECT $tag$ hi $tag$;` 一次报两条一模一样的 `W:1 W_VAR_UNBOUND variable `tag` is not bound by --@var`（实测 vsql lint）——一个字符串字面量被判成两个未绑定变量。属于 R19 单遍扫描 + 区间消费修法的漏口（未识别 $ident$ 定界符）。
- reported_by: deveco


### FIXED(2026-12-22T00:57:12Z / BUG-76, BUG-77, BUG-78)
- evidence: R265 真源与回归锁：① BUG-76 plan.db checks 补 spec/opts —— 改 emit/plan_db.mbt::plan_to_sql（列序对齐 JSON：rule,target,op,expected,spec,line,mode,opts；opts 走新增私有 opts_json/json_escape，解析序、空 {}、引号反斜杠转义）；锁 emit/plan_db_test.mbt「R265: plan db checks carry spec and opts」(dep/assert/legacy 三形态 + 与 plan.json 同 spec/opts) + 「R265: plan db opts JSON escapes quotes and backslashes」；变异把 spec/opts 写空 → 红 2 条。② BUG-77 render_sites 去掉 is_ident —— 改 core/render_guard.mbt（只留 is_date_expr，注释重写口径）；锁 core/core_test.mbt「render guard: render_sites 边界语料」(§{a}/{col}/SELECT '{col}' 翻为不计入，${a} 与日期算术仍计入) + 「render guard: 裸 {X} 不是渲染引用, --@render none 不再误杀 (R265)」(端到端 render 通过 + vars=col 仍报 extra)；变异恢复 is_ident(t) || → 红 2 条。③ BUG-78 美元引用区间消费 —— 改 analyze/lint.mbt::each_subst_ref（$ident$ 开标记→配对闭标记整段吞掉，无配对只越过开标记）；锁 analyze/lint_test.mbt「lint: pg 美元引用 $tag$…$tag$ 不报 W_VAR_UNBOUND (R265)」(字面量 0 条 + 裸 $nope 仍 1 条对照)；变异把开标记判定置不可达 → 红 1 条。三处变异对照均在仓内 temp/_r20/mut 备份源文件后改、跑完还原并比对哈希一致、temp 目录已删。
## BUG-79 [2026-12-22T08:22:49Z] [high] FIXED
- summary: deps 关键字扫描不识别 PG 美元引用，字符串字面量内容被当 SQL 造幽灵读边
- detail: analyze/deps.mbt::find_all_words_in 只跳过单引号/双引号标识符/注释，未识别 PG 美元引用（`$tag$ … $tag$` / `$$ … $$`）。实测 `SELECT $tag$ from fake_tbl $tag$ AS c;` → deps 输出 `S1: read fake_tbl`（rc=0，幽灵读边），`$$ join fake_tbl $$` 同理；`partition` 词出现在美元引用体内也会被 extract_partition_specs 提取。与 R252/R255/R256「关键字只在代码里匹配」同族遗漏。修复新增 dollar_quote_end（PG 标签规则：首字符字母/下划线，`$1` 不开口）+ 跳过区间并按区间内换行数推进 line。
- reported_by: deveco
## BUG-80 [2026-12-22T08:22:59Z] [high] FIXED
- summary: closing_paren_at 只认单引号：CTE 体里引号/注释内的 `)` 截断语句头，INSERT 写边静默消失
- detail: analyze/deps.mbt::closing_paren_at 只跳过单引号字面量；双引号标识符、反引号标识符、块注释、行注释、美元引用里的 `)` 会被当成闭合括号。实测 `WITH c AS (SELECT ")") INSERT INTO t SELECT * FROM c;` → deps 输出为空（rc=0，t 的 write 边彻底丢失）；`/* ) */`、`$tag$) $tag$`、`` `a)b` `` 三种形态同样为空。根因链：cte_scan 用该函数定 CTE 体 end → lead_kw_pos 跳错位置 → 看不到 INSERT 头 → 漏写边。修复按五种区间统一跳过（单/双/反引号含 `''`/`""`/``` `` ``` 转义、块注释、行注释、美元引用）。
- reported_by: deveco
## BUG-81 [2026-12-22T08:23:05Z] [medium] FIXED
- summary: 分区值不反转义双单引号：PARTITION (label='a''b') 报成 a''b
- detail: analyze/deps.mbt::strip_quotes 只剥最外层一对单引号，不把 SQL 的 `''` 转义折叠成一个引号。实测 `INSERT OVERWRITE TABLE dwd.t PARTITION (label='a''b') SELECT 1 FROM s;` → plan.json partitions[0].value = `a''b`（真实字面量是 `a'b`），按分区值比对日期/标签的消费方永远匹配不上。修复：剥引号后按 `''`→`'` 反转义。
- reported_by: deveco
## BUG-82 [2026-12-22T08:23:11Z] [medium] FIXED
- summary: has_partition_predicate 不跳过美元引用：字面量里的 dt='x' 让全表扫描误报为已分区
- detail: analyze/deps.mbt::has_partition_predicate 跳过单引号/注释，但不识别 PG 美元引用。实测 `SELECT * FROM t WHERE note = $tag$ dt = 'x' $tag$;` → full_table_scan=false（rc=0），而该查询实际是全表扫描——与 R256「字符串/注释里不伪造分区谓词」同族遗漏，会让分区裁剪审计假绿。修复：循环内先跳过 dollar_quote_end 区间。
- reported_by: deveco


### FIXED(2026-12-22T08:29:24Z / BUG-79, BUG-80, BUG-81, BUG-82)
- evidence: 真源 analyze/deps.mbt（新增私有 dollar_quote_end/count_newlines；find_all_words_in、closing_paren_at、has_partition_predicate、strip_quotes 四处收口）。回归锁 analyze/deps_test.mbt R266 四条（美元引用零边+$1对照 / CTE 四形态保留 write 边 / 分区值 a'b / 美元谓词下 full_table_scan=true）；变异对照（仓内 temp/r21/mut/deps.mbt.bak，跑完已删）逐条打红：关键字扫描跳过置 false→红 1、closing_paren_at 退回单引号→红 1、strip_quotes 退回朴素切片→红 1、where 跳过置 false→红 1。实跑 moon fmt --check / moon check --deny-warn / moon build --target js / moon test --target all（500/500/500/510）与 --release 全绿。
## BUG-83 [2026-12-22T10:55:25Z] [high] FIXED
- summary: 语句切分/段内语句块不认美元引用 → 两条语句被并成一段，plan 与 deps 同时失真
- detail: 实测 `temp/r22/p1.vsql`（`SELECT $tag$ it's ; not a split $tag$ AS x;` + `SELECT 2 AS y;`）→ emit-plan 只有 1 条 statement，两条语句被并成一段；`p3.vsql` 的 deps 也只有 S1 且同时读 a_tbl/b_tbl。根因：analyze/sqltext 的 scan_line 只认单/双引号与注释，美元引用体内的撇号翻掉引号状态，之后所有 `;` 都不再是边界。修复：新建 core/sqlscan.mbt 作为唯一词法边界（dollar_quote_open / dollar_quote_end / scan_sql_line / count_stmt_blocks），split_stmt_blocks 改用 @core.scan_sql_line。锁：analyze/analyze_test.mbt「split_stmt_blocks: dollar-quoted body is data (R267)」+ core/core_test.mbt「sqlscan: dollar-quote and backtick boundaries are data (R267)」。
## BUG-84 [2026-12-22T10:55:32Z] [high] FIXED
- summary: 段语句计数与切分口径不一致（空行分隔/美元引用/反引号）→ lint 依赖归属漂移，W_UNCOVERED_DEP 静默漏报
- detail: 实测 `temp/r22/p2.vsql`（两条空行分隔、无分号的语句，分别读 a_tbl/b_tbl）→ lint 只报 W_FULL_TABLE_SCAN，两条 W_UNCOVERED_DEP 全部静默（旧 count_top_semis 数 `;`，空行分隔模板恒得 0，lint.seg_reads_writes 的游标因此不前进）。反方向：美元引用体内的 `;` 会被多算、反引号却已排除，同一段 SQL 在 plan(切分器)与 stmts(计数)里条数不同。修复：sql 段改用 @core.count_stmt_blocks（与切分器共用 @core.scan_sql_line 与空行规则）。锁：analyze/lint_test.mbt「w7: blank-line separated statements each report W_UNCOVERED_DEP (R267)」+「split_stmt_blocks and count_stmt_blocks agree (R267)」。
## BUG-85 [2026-12-22T10:55:48Z] [medium] FIXED
- summary: block 段的 stmts 记体内条数而 deps 按 1 条 → 块段吞掉下一段语句，lint 行号与归属错位
- detail: 实测 `temp/r22/p6.vsql`（2 语句块 + 后续 `SELECT * FROM x3;`）→ lint 把 x3 的 W_UNCOVERED_DEP 报到第 1 行（块起始行）：块段 stmts=体内语句数（2），而 deps 把整个 `--@block … --}` 区域当 1 条语句，游标多吞了下一段的语句。空块（stmts=0）则反向少吞。修复：analyze/lint.mbt 新增 deps_stmts_of，block 段按 1 计（体内为空按 0），其余段继续用 stmts。锁：analyze/lint_test.mbt「w7: block segment does not swallow the next segment's statement (R267)」（断言 x3 行号=5）。
## BUG-86 [2026-12-22T10:55:53Z] [medium] FIXED
- summary: split_statements 不认反引号与美元引用 → 方言改写把标识符/函数体切成两条语句
- detail: core/split_statements（dialect/postgres.mbt 改写用）只认单/双引号与注释：`SELECT `a;b`;` 被切成 2 条（实测为代码事实，字符级扫描在反引号内的 `;` 仍 push），MySQL/Spark 反引号标识符含分号时改写会拿到半截语句；美元引用（函数体、`$$ … $$`）同样会被切开。修复：split_statements 增加反引号状态 + 美元引用整段跳过（复用 core/sqlscan.mbt 的 dollar_quote_end）。锁：core/core_test.mbt「split_statements: dollar-quoted and backtick regions never split (R267)」。


### FIXED(2026-12-22T11:08:01Z / BUG-83, BUG-84, BUG-85, BUG-86)
- evidence: 真源：新建 core/sqlscan.mbt（dollar_quote_open / dollar_quote_end / scan_sql_line / count_stmt_blocks = 唯一词法边界）；core/split.mbt 加反引号+美元引用；analyze/sqltext.mbt 改用 @core.scan_sql_line；analyze/deps.mbt 改用 @core.dollar_quote_end；core/scan.mbt sql 段 stmts 改用 count_stmt_blocks；analyze/lint.mbt 新增 deps_stmts_of（block 段按 1 计）。回归锁：core/core_test.mbt「sqlscan: dollar-quote and backtick boundaries are data (R267)」「split_statements: dollar-quoted and backtick regions never split (R267)」；analyze/analyze_test.mbt「split_stmt_blocks: dollar-quoted body is data (R267)」「split_stmt_blocks and count_stmt_blocks agree (R267)」；analyze/lint_test.mbt「w7: blank-line separated statements each report W_UNCOVERED_DEP (R267)」「w7: block segment does not swallow the next segment's statement (R267)」。仓内 temp/r22/mut 四份变异对照（dollar 置 None→6 红含 R266 三条；deps_stmts_of 回退→1 红 1!=5；sql 段计数回退→1 红 0!=2；反引号分支关掉→1 红 2!=1）跑完即删；全量 moon test --target all 506/506/506/516 全绿。
## BUG-87 [2026-12-22T14:02:31Z] [high] FIXED
- summary: [R268] analyze/deps.mbt::find_all_words_in 不认反引号数据区：幽灵读边 / 丢失读边（plan.deps 失真，rc=0 无诊断）
- detail: R267 把「美元引用/反引号是数据」收进 core/sqlscan.mbt（语句切分/段计数/方言切分共用），但 deps 的关键词扫描仍只跳过单引号、双引号、--、/* */、$tag$。三种实测症状（native CLI）：
1) SELECT `x from phantom_tbl` AS c; → 幽灵 read 边 phantom_tbl + full_table_scan=true（应为空）；
2) SELECT `it's` AS c FROM real_tbl; → 撇号把引号状态翻成开启，真正的 FROM 被吞掉，deps 输出为空（plan.json deps=[]）；
3) SELECT `a--b` AS c FROM real_tbl; → `--` 被当行注释，吞掉行尾真实的 FROM real_tbl。
同一段 SQL 因此在 plan 里一种结构、在 deps/lint 归属里另一种。修：find_all_words_in 增加反引号数据区状态（`` 转义 = 一个反引号，与 strip_ident_quotes 同规则）。
- reported_by: deveco
## BUG-88 [2026-12-22T14:02:56Z] [medium] FIXED
- summary: [R268] has_partition_predicate 不认引号分区列：WHERE `dt` = 'x' 误报 full_table_scan（W_FULL_TABLE_SCAN 假阳性）
- detail: has_partition_predicate 用 is_ident_char 扫词，反向引号/双引号标识符被拆散后列名连壳一起比对：is_partition_like("`dt`") 恒假，于是 WHERE `dt` = '2026-01-01' 与 WHERE "dt" = '…' 都被判「没有分区谓词」→ s.full_table_scan=true → lint 报 W_FULL_TABLE_SCAN（同一语句去掉引号则不报）。修：新增 read_quoted_ident（剥壳 + ``/"" 转义）与 predicate_op_follows（= < > <= >= <> != / IN / BETWEEN 统一判定），引号列名参与分区判定。
- reported_by: deveco

### FIXED(2026-12-22T14:04:59Z / BUG-87, BUG-88)
- evidence: analyze/deps.mbt：find_all_words_in 新增反引号数据区状态（`` 转义）；has_partition_predicate 新增引号标识符分支 + read_quoted_ident / predicate_op_follows 两个新函数。回归锁 analyze/deps_test.mbt「backtick identifiers are data for the keyword scan (R268)」「quoted partition column is still a partition predicate (R268)」；变异对照（仓内 temp/deps.mbt.bak 备份后）分别把反引号开启分支置 false、把引号分支改 false，各红 1 条，还原后全绿。实机 native CLI 复验：bt8 幽灵边消失、bt12 读边恢复、bt13/bt14 输出一致。
## BUG-89 [2026-12-22T14:03:20Z] [high] FIXED
- summary: [R268] --@sql 段名漏给下一个段：前置 --@block/--@loop 时不消费，--@after f#名 静默指错节点
- detail: core/scan.mbt::group_segments 只在 flush 普通 SQL 段时清 pending_name；BlockStart / LoopStart 分支清 pending_afters/transform/sink/dialect/render 却漏了 pending_name。于是
  --@sql frag
  --@block b { SET a=1; --}
  SELECT 1;
产生段 [block(name=b), sql(name=frag)]：`--@sql frag` 静默绑到块之后的普通段（实测 doc_segs[1].name = "frag"）。后果：`--@after f#frag` 解析到 seg#2 而非作者所指的块（seg#1），DAG 连错边且无任何诊断。修：块/循环分支消费 pending_name。
- reported_by: deveco

### FIXED(2026-12-22T14:05:24Z / BUG-89)
- evidence: core/scan.mbt::group_segments 的 BlockStart / LoopStart 两个分支各补 pending_name = \"\"（消费待定段名，与既有的 pending_afters/transform/sink/dialect/render 清空并列）。回归锁 tests/seg_name_test.mbt 三条测试（块段消费、循环段消费、普通段仍正常绑定）；变异前实测 doc_segs[1].name == \"frag\"（失败 `\"frag\" != \"\"`），修复后 tests 包 145/145 绿。
## BUG-90 [2026-12-22T14:03:41Z] [medium] FIXED
- summary: [R268] --@loop paren 头部右括号不引号感知：分隔符含 ')' 无法表达（E_LOOP_SYNTAX）；<sep> 内 '' 未折一
- detail: paren 形态 `--@loop [名](<var>[, '<sep>'])` 用 after.find(")") 定位头部右括号：分隔符本身含 `)`（--@loop l(x, ')')）时头部在引号内提前收尾，随后 sep_part 不是成对引号 → 整行 E_LOOP_SYNTAX（实测）。语法允许的 <sep> 无法表达。顺带：<sep> 内的 `` 转义从不折一，'a''b' 得到 a''b（应为 a'b），发出的 SQL 胶水多一个引号。修：新增 find_close_paren（引号感知 + '' 转义）与 unquote_single。
- reported_by: deveco

### FIXED(2026-12-22T14:05:42Z / BUG-90)
- evidence: core/scan.mbt：新增 find_close_paren（引号感知 + '' 转义）替换 paren 头部的 after.find(\")\")，新增 unquote_single 处理 <sep> 内的 ''。回归锁 core/core_test.mbt「scan R268: paren sep may contain a closing paren」（含 ')' 分隔符、'' 折一、分隔符后再接 parallel_work_id 三断言）；变异把 find_close_paren 的引号开启分支置 false → 红 1 条（E_LOOP_SYNTAX），还原后 core 188/188 绿。
## BUG-91 [2026-12-22T14:04:03Z] [low] FIXED
- summary: [R268] split_sql_lines 尾空行判据偏一：以 \n 结尾的渲染文本多一行幽灵空行，尾语句 end_line 错位
- detail: analyze/sqltext.mbt::split_sql_lines 想跳过「尾换行产生的空片段」，判据写成 `ends_nl && s.is_empty() && i + 1 == count_lines(text)`。对 "a\nb\n"：parts=["a","b",""]、count_lines=2，i=2 时 3 != 2，判据永不成立 → 多推一行幽灵空行（实测 "a\nb\n" 得 3 行，"SELECT 1\n" 得 2 行），与 count_lines 文档（尾换行不加行）自相矛盾。后果：split_stmt_blocks 尾块 end_line 落到真实末行之后（无 `;` 的尾语句终端）。修：以 count_lines 为唯一行数口径截断。
- reported_by: deveco
## BUG-92 [2026-12-22T14:04:22Z] [high] FIXED
- summary: [R268] project.yaml 的 dialects.default 不生效且被注册成幽灵方言：plain @run 恒 sqlite，@run_default 反而通过
- detail: AGENTS §4 / PLAN_DAG_MODES §13 写「@run（走配置 dialects.default，缺省 sqlite）」，但 core/config.mbt::parse_config 把 dialects 块里的 `default: <名>` 当普通方言名推入注册表：
1) 文档写的开关从未生效——resolve_run_dialect(cfg, "") 恒返回 sqlite（实测 default: pg 时仍 sqlite）；
2) 多出一个幽灵方言名 default（has_dialect(cfg,"default")=true，@run_default 会通过）；
3) VsqlConfig 没有承载 default 的字段。
修：新增 VsqlConfig.default_dialect；parse_config 把 default 条目解析成选择器（不注册、不改 cur_dialect、空值 E_RUN_CONFIG）；resolve_run_dialect 对空后缀按它解析（指向未注册方言仍 E_RUN_CONFIG）。已知缺口：CLI run 子命令的 @run 求值链尚未接该解析结果（W8 runtime 面）。
- reported_by: deveco


### FIXED(2026-12-22T14:06:03Z / BUG-91, BUG-92)
- evidence: BUG-91：analyze/sqltext.mbt::split_sql_lines 改以 count_lines 为唯一行数口径（空文本直接返回空，循环 i < total 截断）；回归锁 analyze/analyze_test.mbt「split_sql_lines: trailing newline adds no phantom line (R268)」，变异前实测 \"a\\nb\\n\" 得 3 行（失败 `2 != 1`）。BUG-92：core/config.mbt 新增 VsqlConfig.default_dialect，parse_config 把 default 条目解析成选择器（空值 E_RUN_CONFIG），resolve_run_dialect 对空后缀按它解析；回归锁 core/config_test.mbt「config R268: dialects.default drives plain @run, is not a dialect name」（default→pg、无幽灵 default 方言、显式后缀优先、缺省 sqlite、未注册 E_RUN_CONFIG、空值 E_RUN_CONFIG、行尾注释）；变异把 name == \"default\" 置 false → 红 1 条。全量 moon test --target js 514/514 绿。
## BUG-93 [2026-12-22T16:12:53Z] [high] FIXED
- summary: datefmt 日/周偏移在 Int32 里裸加且算出的日期无域校验 → 静默输出非法日期（-58775850622 / 103590501）
- detail: 实测（emit-sql --date 20260101，rc=0）：`${run_date+2147483647}` → `-58775850622`；`${run_date-1000000}` → `-7120204`；`${run_date_std+3000000}` → `10239-09-22`（5 位年）。根因：eval_date_expr 的 DDate/DDay/DWeek/DWeekBegin/DWeekEnd 分支用 `z0 + spec.off`（Int32）直接相加，回绕后交给 civil_from_days，再用 fmt_date 无条件格式化；而 parse_base 只接受 4 位年份（1..9999），文档化的输出形态只有 yyyyMMdd / yyyy-MM-dd。于是一个渲染器自己 is_valid_base_date 会拒绝的日期被它自己产出，且 strict 模式也不报 E_DATE_EXPR。修法：新增 min/max_day_number + fmt_z 单一漏斗（Int64 计算、域内校验，越界 InvalidExpr）。
- reported_by: deveco
## BUG-94 [2026-12-22T16:12:58Z] [high] FIXED
- summary: datefmt add_months 无域校验 → 月系偏移产出 00000001（月=0）与 5 位年份
- detail: 实测（emit-sql --date 20260101，rc=0）：`${run_month-24313}` → `00000001`（年 0 月 0 日 1，total = 24312-24313 = -1，`%` 向零截断得 0）；`${run_month+100000}` → `103590501`。add_months 返回 `(total/12, total%12+1)` 后 fmt_date 无条件格式化，月/年都不在域内也不报错。修法：Int64 计算 + 年 1..9999、月 0..11 双域校验，越界 InvalidExpr。run_month/run_month_begin/run_month_end/月份列表共用该助手，一并收口。
- reported_by: deveco
## BUG-95 [2026-12-22T16:13:15Z] [high] FIXED
- summary: 日期列表先物化再判域 → run_days>2147483647 挂死而不是报 InvalidExpr
- detail: 实测 `moon test` 之外的 CLI 探针：`emit-sql --date 20260101` 对 `${run_days>2147483647}`（文件名 temp/r24/d4.vsql）10 秒内不返回（Start-Job 超时判 HANG）——列表分支先按 count 物化数组再排序，2^31 次迭代 = 长时间占用 + 内存爆炸，而该列表的每一个元素都必然落在域外（合法域只有 9999 年 ≈ 3.65M 天）。修法：定步长列表（days/weeks）先算远端 `anchor + dir*count*step` 是否在域内、月列表先 `add_months(dir*count)` 试算一次，越界立即 InvalidExpr（现在是瞬时返回、rc=0 透传）。
- reported_by: deveco
## BUG-96 [2026-12-22T16:13:21Z] [high] FIXED
- summary: postgres 重写的表名扫描只认空格 → 换行/TAB 被吞进表名，产出无条件 DELETE（数据丢失）
- detail: 实测（dialect --dialect postgres，rc=0）：`INSERT OVERWRITE TABLE dwd.t\nSELECT * FROM ods.s;` →
`DELETE FROM dwd.t\nSELECT;\nINSERT INTO dwd.t\nSELECT * FROM ods.s;`（表名吞了下一行 → 无条件 DELETE 整表 + 语法错，数据丢失级）。`INSERT OVERWRITE TABLE dwd.t<TAB>PARTITION (dt='x')` →
`DELETE FROM dwd.t\tPARTITION;`（分区谓词整段丢失）。根因：表名扫描 `while core[i].to_int() != 32` 只认 ASCII 空格，TAB/LF/CR 都算表名字符。修法：改用 is_space_code 四类空白。（MCP/playground 的 transform_document 走同一函数，自动收口。）
- reported_by: deveco
## BUG-97 [2026-12-22T16:13:37Z] [medium] FIXED
- summary: deps strip_ident_quotes 剥掉「另一种引号」→ 引号标识符被吞成别的表名（血缘撞车）
- detail: 实测（deps，rc=0）：`SELECT * FROM `tbl"x`;` → `read tblx`；`SELECT * FROM "a`b";` → `read ab`。即另一种引号风格出现在标识符里时被当成外壳剥掉，表名静默变成 `tblx` / `ab`——可能与真实存在的同名表撞车（血缘/plan deps 全错）。同名缺陷同时影响 CTE 别名（`WITH "c`x" AS ...` 会与 `FROM "c`x"` 不匹配 → 幽灵 read 边）。根因：strip_ident_quotes 对 token 里出现的**每一个**反引号/双引号都剥，而不是只剥真正开启/闭合它的那个定界符。修法：按「当前开启的定界符」状态机逐 run 处理，成对定界符仍还原成一个字面引号（`"a""b"` → `a"b`），另一种引号原样保留；run 仍整段复制（非 BMP 安全）。
- reported_by: deveco


## BUG-98 [2026-12-23T00:00:00Z] [high] FIXED
- summary: [R270] repeat/pad/pad_right 按 Int32 参数无界物化 → emit-sql 挂死（2^31 次逐字符写）
- detail: 绑定期字符串函数的次数/宽度只做了 Int32 域校验（R239），没做输出规模判据。实测（native CLI，Start-Job 8s 超时）：`--@var { out <- repeat('ab', '2147483647') --}` 与 `pad('x','2147483647')` 的 emit-sql 均判 HANG（不返回、退出码不来；pad_right 同一循环）。绑定期变量只承载日期/标识/分隔符等元数据，超 1,000,000 字符必是笔误。修：新增 MAX_STRFUNC_OUTPUT=1000000，repeat 用 Int64 先算 字符数×次数、pad/pad_right 先判宽度，超限 BadArg（lenient 上层回退原样透传）。
- reported_by: deveco
## BUG-99 [2026-12-23T00:00:02Z] [medium] FIXED
- summary: [R270] 单行 --@loop 体起始 `{` 定位不引号感知：分隔符含 `{` 的合法写法被判 E_LOOP_SYNTAX
- detail: 实测 `--@loop l(x, '{') { SELECT '${x}'; --}` → `scan error: [E_LOOP_SYNTAX]`。inline 分支用 `trimmed.find("{")` 找体起始大括号，命中 <sep> 引号内的 `{`，头部被截成 `--@loop l(x, '`（丢失 `)`），后续按 paren 头部解析失败。非 inline 的同一分隔符写法正常（对照）。与 R268 的 `find(")")` 同族：定界符定位必须引号感知。修：新增 find_unquoted_char（引号感知 + '' 转义）替换该 find。
- reported_by: deveco
## BUG-100 [2026-12-23T00:00:04Z] [medium] FIXED
- summary: [R270] lint 不认 `$${X}` 转义：对渲染层原样输出的字面量报 W_VAR_UNBOUND / W_DATE_WITHOUT_BIND
- detail: 渲染层 escape-wins：`$${X}` 输出字面量 `${X}`（render.mbt 吞掉紧跟 `$$` 的整个 `{…}`，不做替换）。实测 `SELECT '$${nope}' AS x;` 经 emit-sql 输出 `SELECT '${nope}' AS x;`（未替换），但 lint 报 `W:1 W_VAR_UNBOUND variable \`nope\``；同口径的 `$${run_date+1}`（无 run_date 绑定时）会报 W_DATE_WITHOUT_BIND。根因 each_subst_ref 只吞 `$$` 两字符，随后把 `{X}` 当单花括号形态提取。修：吞 `$$` 后再吞一个 `{…}` 组（与渲染器同一消费口径）。
- reported_by: deveco

### FIXED(2026-12-23T00:00:10Z / BUG-98, BUG-99, BUG-100)
- evidence: 真源：core/strfunc.mbt（MAX_STRFUNC_OUTPUT + repeat Int64 乘积闸 + pad/pad_right 宽度闸）、core/scan.mbt（新增 find_unquoted_char；inline loop 体起始 `{` 改引号感知定位）、analyze/lint.mbt（each_subst_ref 吞 `$$` 后连吞 `{…}`）。回归锁：core/strfunc_test.mbt「eval_str_func: oversized repeat/pad output is rejected, not materialized (R270)」、core/core_test.mbt「scan R270: inline loop sep may contain a brace」、analyze/lint_test.mbt「lint: $$ escape suppresses placeholder refs (R270)」（三者各含一条「正常形态不受影响」对照）。变异对照（仓内 temp/r25 备份→改→看红→还原→删）：上限改 5 → 红 2 条；find_unquoted_char 引号分支置 false → 红 1 条（E_LOOP_SYNTAX）；lint 吞 `{…}` 分支置 false → 红 1 条。挂死路径用 CLI Start-Job 8s 超时实测：修复前 HANG / 修复后瞬时返回（lenient 透传）。全量门：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = 521/521/521/531 全绿。

### FIXED(2026-12-22T16:13:55Z / BUG-93, BUG-94, BUG-95, BUG-96, BUG-97)
- evidence: 真源：core/datefmt.mbt（新增 MIN_YEAR/MAX_YEAR、min/max_day_number、fmt_z 单一格式化漏斗；DDate/DDay/DWeek* 全改 Int64 计算；add_months 改 Result + 年月双域校验；日期列表先算远端再物化）、dialect/postgres.mbt（表名扫描改用 is_space_code）、analyze/deps.mbt（strip_ident_quotes 改「当前定界符」状态机，仅剥开启它的引号）。回归锁：core/datefmt_test.mbt「out-of-domain arithmetic is rejected, not formatted (R269)」+「month offsets across years stay correct (R269)」、dialect/dialect_test.mbt「newline/TAB after table name (R269)」、analyze/deps_test.mbt「quote chars inside the other identifier style are data (R269)」（含非 BMP 与 CTE 别名对照）。变异对照（全部在仓内 temp/r24 备份→改→看红→还原→跑绿）：fmt_z 域闸拆掉→2 例红；add_months 域闸拆掉→2 例红；postgres 回退 `!= 32`→1 例红；strip_ident_quotes 回退「任意引号即闭合」→1 例红。全量门：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = 518/518/518/528 全绿（--release 同读数）。
## BUG-101 [2026-12-22T23:24:59Z] [high] FIXED
- summary: deps 把函数实参里的 FROM 当表引用 → EXTRACT/SUBSTRING 各造一条幽灵读边
- detail: repo=vsql-mbt。analyze/deps.mbt::find_all_words_in 只认数据区间（引号/注释/美元引用/反引号），没有括号模型，于是任何 from 词都当读边：`SELECT EXTRACT(YEAR FROM dt) AS y, SUBSTRING(name FROM 2 FOR 3) AS s FROM ods.real_tbl WHERE dt = '2026-12-01';` 实测 deps 输出 `S1: read dt` + `S1: read 2` + `S1: read ods.real_tbl`（rc=0）。deps 是 plan/lineage/lint 的共同输入，幽灵边会污染 DAG 节点与 W_UNCOVERED_DEP。
## BUG-102 [2026-12-22T23:25:14Z] [high] FIXED
- summary: PG 重写的前缀 trivia 按行判定 → 同行块注释吞掉整条 INSERT OVERWRITE，Spark 语法漏进 PG 产物
- detail: repo=vsql-mbt。dialect/postgres.mbt::split_leading_trivia 按「整行」判定注释与空白：`/* note */ INSERT OVERWRITE TABLE dwd.t SELECT * FROM ods.s;`（注释与语句同一行）被整行当 trivia 吞掉，core 为空 → 前缀检查失败 → 语句原样返回。实测 `emit-sql --dialect postgres` 输出仍是 Spark 语法（rc=0、无诊断）；多行块注释的收尾行带代码同理。
## BUG-103 [2026-12-22T23:25:26Z] [medium] FIXED
- summary: run_query_allowed 用裸 contains(";") 判单句 → 字面量/注释里的分号把合法 @run 单句拒掉
- detail: repo=vsql-mbt。core/render.mbt::run_query_allowed（@run 取值单句白名单）用裸 `t.contains(";")` 判多语句，字符串/注释/美元引用/反引号里的分号也被算作语句边界，于是合法单句被拒：`SELECT ';' AS sep`、`SELECT 1 -- a; b`、`SELECT $tag$ a;b $tag$` 全返回 false（合法 @run 取不到值）。


### FIXED(2026-12-22T23:25:47Z / BUG-101, BUG-102, BUG-103)
- evidence: 真源与锁（R271，三处均带变异对照 + JS 产物端到端复核）：① analyze/deps.mbt::find_all_words_in 新增括号组分流（group_starts_query / in_expression_group）：组内首个词 SELECT/WITH = 查询组（子查询/派生表/EXISTS/IN 里的 FROM 仍算真读边），其余 = 表达式组（函数实参里的关键字不算结构）；锁 analyze/deps_test.mbt「expression FROM inside a function call is not a read edge (R271)」（含子查询 EXISTS/IN 仍读 2 表、分区谓词仍生效的对照），变异关掉该分支 → 红 `3 != 1`，还原全绿；CLI 实测 p7 只输出 `S1: read ods.real_tbl`。② dialect/postgres.mbt::split_leading_trivia 改为逐字符消费 trivia（空白 / `--` 至行尾 / `/* … */` 整段，注释前缀逐字保留），锁 dialect/dialect_test.mbt「rewrite_insert_overwrite: same-line block comment does not disable it (R271)」（同行注释 + 多行注释收尾行带代码 + transform_document 文档级），变异恢复「跳到行尾」→ 红 1 条，还原全绿；CLI 实测 `emit-sql --dialect postgres` 输出 `/* note */ DELETE FROM dwd.t;` + `INSERT INTO dwd.t SELECT * FROM ods.s;`。③ core/render.mbt::run_query_allowed 改用 split_statements（唯一词法真源）+ 忽略只有注释的尾块，锁 core/core_test.mbt「run_query_allowed: semicolons inside data are not statement boundaries (R271)」，变异加回 contains(";") → 红 2 条，还原全绿。全量门禁：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = 524/524/524/534 全绿（较基线 521/521/521/531 新增 3 条），moon build --target js rc=0 且 cli.js doctor all checks passed。
## BUG-104 [2026-12-23T02:32:54Z] [high] FIXED
- summary: deps group_starts_query 只跳过空白、不跳过注释：子查询首个词是注释时整组被当成表达式组，真实读边全丢
- detail: analyze/deps.mbt::group_starts_query 决定括号组是查询组(组内首词 SELECT/WITH)还是表达式组。旧实现只跳空白与换行：`SELECT * FROM (/* note */ SELECT id FROM ods.inner_tbl) x;` 与 `FROM (\n-- note\nSELECT ...)` 首词是注释 → 判表达式组 → 组内 FROM/JOIN 一律不计结构 → deps 输出为空（plan / lineage / lint 全部看不到表，rc=0）。实测 CLI deps 对普通子查询输出 `S1: read ods.inner_tbl`，加一行注释后输出空。
- reported_by: deveco
## BUG-105 [2026-12-23T02:32:55Z] [medium] FIXED
- summary: MCP vsql_emit 的 dialect 参数把除精确 "postgres" 外的一切值静默当 spark（pg/postgresql/大小写/拼错都假绿）
- detail: adapters/mcp/mcp.mbt::run_tool 的 vsql_emit 分支：`Some(d) if d == "postgres" => postgres, _ => spark`。于是 dialect="pg"（CLI 自己的别名）、"PostgreSQL"、"sprak"（拼错）全部静默渲染 Spark 并返回成功：调用方要 PG，却拿到未改写的 `INSERT OVERWRITE TABLE`（本应是 DELETE+INSERT），没有任何诊断。这正是仓库反复收口的「接受即生效 / 未知必须报错」假绿类。修法：与 CLI 共用 @core.parse_dialect_spec 归一，再经 @dialect.select_dialect 要求有渲染器；未知/无渲染器 → 显式工具错误。
- reported_by: deveco


### FIXED(2026-12-23T02:34:08Z / BUG-104, BUG-105)
- evidence: BUG-104 真源 analyze/deps.mbt::group_starts_query 改为跳过 `--` 行注释与 `/* */` 块注释再判首词，回归锁 analyze/deps_test.mbt「comment before SELECT does not hide a subquery read edge (R272)」（含 `/* */` 与 `\n-- …` 两种注释形态，并对照函数实参 FROM 仍不算读）；仓内 temp/r27 变异（禁掉注释分支）→ 该锁红 `0 != 1`，还原全绿。BUG-105 真源 adapters/mcp/mcp.mbt::resolve_emit_dialect（@core.parse_dialect_spec 归一 + @dialect.select_dialect 要求渲染器，未知报错）替换旧 `d=="postgres" else spark` 分支，回归锁 adapters/mcp/mcp_test.mbt「mcp vsql_emit dialect alias / unknown (R272)」（pg/PostgreSQL 走 PG 改写、sprak 报 E_DIALECT_UNKNOWN 且不产出 DELETE）；仓内 temp/r27 变异（恒 spark）→ 该锁红，还原全绿。
## BUG-106 [2026-12-23T04:42:31Z] [high] FIXED
- summary: [R273] deps 的 cte_scan 只跳空白不跳注释 → 带前导注释/--@指令的 WITH 语句把 CTE 别名当成读边（幻灵 DAG 节点 + 假 W_UNCOVERED_DEP）
- detail: 实测（CLI deps，rc=0）：语句块带任何前导注释或指令行时，CTE 别名被当成真实表——`-- just a note` + `WITH c AS (SELECT * FROM ods.t1) SELECT * FROM c;` → 输出 `S1: read ods.t1` + `S1: read c` + 两条边；`--@sql s1` 前置同理。去掉注释的同一语句只输出 `read ods.t1`。后果：deps 是 plan/lineage/lint 共同输入，幻灵边污染 DAG 节点与血缘，lint 还多报一条假 `W_UNCOVERED_DEP ... c`。根因：analyze/deps.mbt::cte_scan 用 `skip_ws(tl)` 后判 `with` 前缀，只跳空白不跳注释；而语句块会保留前导注释/`--@` 指令行。同函数族的 lead_kw_pos 早已走 skip_ws_comments，只有 cte_scan 是 trivia 盲区（与 R272 同族）。修复：cte_scan 起始改 skip_ws_comments(tl, 0) 再取视图（返回的 end 偏移仍是视图内绝对偏移，lead_kw_pos 的 p+end 口径不变）。
- reported_by: deveco
## BUG-107 [2026-12-23T04:42:50Z] [medium] FIXED
- summary: [R273] lint 的 W_DANGEROUS / has_sql 逐行裸文本扫描无跨行状态 → 多行块注释或多行字面量里的 `drop table` 报假 W_DANGEROUS
- detail: 实测（CLI lint）：多行块注释里的危险词被当代码——`--@sql s1` + `SELECT 1 /* note` / `DROP TABLE x` / `still note */ AS a FROM t WHERE dt=...;` → 报 `W:3 W_DANGEROUS dangerous statement: DROP at line 3`（注释正文），同内容的无注释对照只报 W_UNCOVERED_DEP。多行字符串字面量（`SELECT 'a` / `DROP TABLE x` / `b'`）同样假阳。根因：analyze/lint.mbt::dangerous_findings 逐行对 `l.text` 做词扫描，行级扫描没有跨行状态（块注释/字面量跨行时后续行被当代码）。同一文件的 missing_annotation_findings 的 has_sql 探测也是逐行裸文本（纯注释文档里提到 SELECT 就判「像 SQL」）。修复：两处都改用 @core.scan_sql_line（唯一词法真源）取该行 code；并新增 @core.SqlScanState::in_data_region()（引号/反引号/美元引用/块注释任一非空，忽略 paren 深度），对「本行起始已在数据区间内」的行整行跳过——否则字面量正文（code 保留数据）仍会命中。
- reported_by: deveco
## BUG-108 [2026-12-23T04:43:06Z] [high] FIXED
- summary: [R273] PG 改写的 insert-overwrite 前缀检查只认语句头 → `WITH … INSERT OVERWRITE TABLE` 整条原样漏进 PostgreSQL 产物（rc=0 无诊断）
- detail: 实测（CLI emit-sql --dialect postgres，rc=0）：带 CTE 前缀的 Spark 覆写语句原样漏进 PG 产物——`WITH src AS (SELECT * FROM ods.s WHERE dt='2026-12-01')` + `INSERT OVERWRITE TABLE dwd.t` + `SELECT * FROM src;` → 输出与输入逐字相同，没有任何 DELETE+INSERT 改写、没有诊断。根因：dialect/postgres.mbt::rewrite_insert_overwrite 只在「trivia 之后的首个位置」检查 `insert overwrite table ` 前缀，CTE 前缀把写入推到了语句中部，前缀检查看不到（BUG-102 的同族，只是又深一层：从「同行注释」变成「CTE 子句」）。修复：新增 starts_with_ci_word / find_top_level_insert_overwrite（paren+引号+注释感知，大小写不敏感），当语句头是 `with` 时定位顶层 `insert overwrite table`；找到则拆出 cte_part，输出 `DELETE FROM t[WHERE ...];\n<CTE 子句>\nINSERT INTO t <select_body>`（PG 里 CTE 属于 INSERT，故 DELETE 在它之前独立成句）。非 with 头（如 EXPLAIN）与字面量/注释里的同形文本一律不匹配，保持旧透传行为。
- reported_by: deveco


### FIXED(2026-12-23T04:43:25Z / BUG-106, BUG-107, BUG-108)
- evidence: 真源三处：① analyze/deps.mbt::cte_scan 起始改 skip_ws_comments(tl,0)（前导注释/--@ 指令是 trivia，CTE 别名不再漏出幻灵读边）；② analyze/lint.mbt::dangerous_findings + missing_annotation_findings 改用 @core.scan_sql_line 取行 code，并对「行起始已在数据区间」整行跳过；core/sqlscan.mbt 新增 pub fn SqlScanState::in_data_region()（引号/反引号/美元引用/块注释任一非空，不看 paren 深度）；③ dialect/postgres.mbt 新增 starts_with_ci_word / find_top_level_insert_overwrite（paren+引号+注释感知），rewrite_insert_overwrite 在 with 头时定位顶层 insert overwrite table 并输出 `DELETE …;` + CTE 子句 + `INSERT INTO …`。回归锁：analyze/deps_test.mbt「comment before WITH does not turn a CTE alias into a read edge (R273)」（-- 注释 / /* */ / --@sql 三种前置 + JOIN 位过滤）；analyze/lint_test.mbt「lint: multi-line comment body is not a dangerous statement (R273)」（多行块注释、多行字面量各 0 条 + 真 DROP 仍 1 条正对照）；dialect/dialect_test.mbt「rewrite_insert_overwrite: CTE-prefixed statement is rewritten (R273)」（CTE、CTE+PARTITION、EXPLAIN 与字面量不误改、transform_document 文档级）。仓内 temp/r28 变异对照（deps.mbt.bak / lint.mbt.bak / postgres.mbt.bak 备份→改→看红→还原）：cte_scan 回退 skip_ws → 锁红 `2 != 1`；lint 回退 l.text 且去掉 in_data 跳过 → 锁红 `1 != 0`；with 分支置 false → 锁红（输出仍是 INSERT OVERWRITE）。全量门：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = 529/529/529/539 全绿（基线 526/526/526/536，+3 条）。CLI 端到端：deps 带注释 CTE 只剩 read ods.t1；emit-sql --dialect postgres 输出 DELETE + WITH + INSERT INTO；lint 多行注释不再报 W_DANGEROUS。
## BUG-109 [2026-12-23T07:24:10Z] [high] FIXED
- summary: [R274] @run 只读白名单从未接线（run_query_allowed 是死代码）→ 非只读语句真被执行进用户库
- detail: 实测（native CLI，rc=0）：`--@var { v <- @run_sqlite 'PRAGMA journal_mode = WAL' --}` + `run --db x.db` 成功返回 `wal`，且第二次读 `PRAGMA journal_mode` 仍为 wal（已落库）——`PRAGMA` 不是 SELECT/WITH，按 §2.2 的「首词 select/with」只读白名单必须拒绝。根因：`@core.run_query_allowed`（W6 起就有、core_test 也有用例）在仓内**零调用**；`adapters/cli/sqlite_ffi.native.mbt::sqlite_eval` 直接把 SQL 送进 C 桥，C 注释写「already whitelisted」而没有任何地方做白名单。当前唯一的兜底是 C 桥的 `sqlite3_column_count(st) < 1 → -4` 巧合挡掉 0 列写（CREATE/INSERT/DROP 报 -4），但 `DELETE/UPDATE/INSERT … RETURNING`（≥1 列）与 `PRAGMA <x>=<y>`（PRAGMA journal_mode 返回 1 行）都能真执行——R1 唯一允许的执行面（内嵌 sqlite）被打开成可写。修法：在真正执行的那一层（sqlite_eval）先用 @core.run_query_allowed 判，拒绝返回新码 E_RUN_DENIED。
- reported_by: deveco
## BUG-110 [2026-12-23T07:24:33Z] [medium] FIXED
- summary: [R274] run_query_allowed 首词判在原始文本上：前导注释的合法 SELECT 被拒，`selectx` 反而放行
- detail: `@core.run_query_allowed` 用原始文本前缀判首词（`starts_with_ci(t,"select")||starts_with_ci(t,"with")`），与仓内反复收口的「注释不是代码」裁定（R271 分号数据区间、BUG-104 group_starts_query、R273 cte_scan）不一致：① 合法只读单句若以注释开头会被拒——`/* nightly */ SELECT 1`、`-- daily\nSELECT 1` 都是合法 @run 取值，旧判据判 false（一旦白名单接线，这类模板立刻 E_RUN_* 取不到值）；② 前缀不是词边界，`selectx 1`、`withhold 1` 反而通过白名单，只能在 sqlite prepare 阶段才失败（白名单形同虚设）。修法：跳过前导空白与 `--` / `/* */` 注释后再判首词，且要求词边界（后一个字符非标识符字符）。
- reported_by: deveco
## BUG-111 [2026-12-23T07:24:52Z] [medium] FIXED
- summary: [R274] 多列 @run 结果静默取第 0 列（文档要求「必须单列」）
- detail: 实测（native CLI，rc=0）：`--@var { v <- @run_sqlite 'SELECT 1 AS a, 2 AS b' --}` → 绑定值 `1`，第二列被静默丢弃，无任何诊断。文档（AGENTS §4 / GRAMMAR_NOTES §41 / USAGE）明确「必须单列」。根因：C 桥 `vsql_sqlite_eval` 只检查 `sqlite3_column_count(st) < 1`（-4 无列），对 ≥2 列直接读第 0 列。`sqlite3_prepare_v2` 不执行语句，故在 prepare 之后按列数拒绝没有副作用。修法：C 桥加 `column_count > 1 → -6`，MoonBit 侧映射为 E_RUN_CONFIG + 明确 message（@run 必须只选一列）。
- reported_by: deveco


### FIXED(2026-12-23T07:30:13Z / BUG-109, BUG-110, BUG-111)
- evidence: 真源三处 + 变异对照 + 端到端实测（R274，全部在仓内 temp/p29 做探针，跑完已删）：① adapters/cli/sqlite_ffi.native.mbt::sqlite_eval 在进 C 桥前加 `if !@core.run_query_allowed(sql) { Err(VsqlError("E_RUN_DENIED", ...)) }`（白名单落在唯一真执行的那层），并把 FFI 失败码改成逐码 message（-1/-2/-3/-4/-5/-6）；② core/render.mbt::run_query_allowed 新增 starts_with_word_after_comments（跳前导空白 + `--` 行注释 + `/* */` 块注释后判首词，并要求词边界：`selectx` 不是 select），语句数判定仍复用 split_statements + scan_sql_line（R271 数据区间口径不变）；③ adapters/cli/sqlite_bridge.c 在 prepare 之后（未 step，零副作用）加 `sqlite3_column_count(st) > 1 → -6`。回归锁：core/core_test.mbt「run_query_allowed: leading comments skipped, keyword must be a word (R274)」（前导块注释/行注释/多注释串/`SELECT/*c*/1` 正例；注释后的 DROP/INSERT、`selectx`/`withhold`、纯注释/未闭合块注释反例）；adapters/cli/sqlite_ffi_test.native.mbt 四条——「R274: 多语句 @run 值被拒(E_RUN_DENIED), 不再「只执行首条」」（替换原「只执行首条」用例：契约按 §2.2 收紧为拒绝）、「R274: 非只读语句被拒(实测过的 PRAGMA 写落库)」（PRAGMA journal_mode=WAL / delete…returning / insert…returning 三条都 E_RUN_DENIED）、「R274: 多列结果被拒(§2.2 单列要求)」（select 1,2 报 E_RUN_CONFIG 且 message 含 one column，单列对照仍取值）、「R274: 前导注释后的 SELECT 正常取值」（`/* nightly */ select 41+1` → 42、`-- daily\nselect 7` → 7）。仓内 temp/p29/mut 变异对照（先备份 sqlite_ffi.native.mbt / render.mbt，改完看红再整文件还原并删备份）：门禁置 `if false &&` → native 锁红（sqlite_ffi_test.native.mbt:71 R274 多语句用例 FAILED）；run_query_allowed 回退原始前缀版 → js 锁红（core_test.mbt:1027 `false` is not true）；两处还原后全绿。CLI 端到端（moon build --target native 后）：`PRAGMA journal_mode = WAL` → `[E_RUN_DENIED] only a single read-only SELECT/WITH statement is allowed in @run` rc=1；`SELECT 1 AS a, 2 AS b` → `[E_RUN_CONFIG] sqlite eval failed: multi-column result; @run must select exactly one column` rc=1；`/* nightly */ SELECT 42` → `SELECT '42' AS v;` rc=0（修复前三者依次是 rc=0 写库成功 / rc=0 返回 1 / rc=0）。全量门：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = 530/530/530/543 全绿（基线 529/529/529/539，+1 全目标 + 4 native）、moon build --target native/js rc=0。
## BUG-112 [2026-12-23T09:57:12Z] [high] FIXED
- summary: E_PARALLEL_VAR 只认整串 ${X}：parallel_work_id 拼接形态里的未定义引用静默通过
- detail: analyze/lint.mbt::loop_save_findings 的 E_PARALLEL_VAR 判据是「parallel_work_id 整串恰好以 ${ 开头、以 } 结尾」，于是常见写法 parallel_work_id="job-${nope}"（固定前缀 + 变量）整段不匹配 ⇒ 不报 error（lint rc=0，只有 advisory 的 W_VAR_UNBOUND），而同一个名字写成 "${nope}" 才报 E_PARALLEL_VAR。SYNTAX 错误码表承诺 E_PARALLEL_VAR | error | parallel_work_id 引用未定义变量 —— 拼接形态下这条 error 门禁对用户输入失效（fail-open）。CLI 实测：`--@loop lp1(i) parallel_work_id="job-${nope}" { ... --}` → 修复前 rc=0 无 E_*，修复后 E_PARALLEL_VAR + rc=1。同族隐患：该处是自写扫描器，与 each_subst_ref / 渲染守卫的 escape-wins 口径不同源。
## BUG-113 [2026-12-23T09:57:19Z] [high] FIXED
- summary: deps 动态表名只认首字符：dwd.t_${sfx} 产出幽灵读边 dwd.t_（假 DAG 节点 + 假 W_UNCOVERED_DEP）
- detail: analyze/deps.mbt::extract_block_deps 的占位判据 is_dynamic_table_placeholder 只看 FROM/JOIN 后 token 的**首字符**是 { 或 ${。占位埋在名字里的写法（FROM dwd.t_${sfx}、FROM "${db}".orders）首字符是普通表名/引号 ⇒ 走 table_token，而 is_tbl_char 不含 $/{ ⇒ 在占位符处截断，产出幽灵读边 `dwd.t_`：不存在的表进 deps/plan statements/lineage/DAG 节点，lint 还给它配假 W_UNCOVERED_DEP，且不报 W_DYNAMIC_TABLE。G1（f64e05a）要消灭的正是这一类边。CLI 实测（修复前）：`SELECT * FROM dwd.t_${sfx} WHERE dt='..'` → `S1: read dwd.t_`；修复后 → `S1: dynamic_table dwd.t_${sfx}`，无读边、无假 W_UNCOVERED_DEP。
## BUG-114 [2026-12-23T09:57:39Z] [medium] FIXED
- summary: CLI --json 转义漏 C0 控制字符：诊断消息带控制字符时输出非法 JSON
- detail: adapters/cli/cli.mbt::json_escape 只转义 \ " \n \r \t，其余 C0 控制字符（0x00–0x1F）原样写入 JSON 字符串 ⇒ `lint --json` / `preflight --json` 在诊断消息携带控制字符时（消息回显用户输入：E_SINK_UNKNOWN 回显整条 --@sink spec）产出**非法 JSON**，runner 的 JSON.parse 直接抛 Bad control character in string literal，结构化诊断通道整体失效。adapters/mcp/mcp.mbt::json_escape 在 R248 已补 c < 0x20 → \u00XX，CLI 侧是第二份实现、漏了同一半（同一条判据多处实现不一致）。实测（修复前）：`--@sink <BEL>` 的模板 `lint --json` → JSON.parse 报 Bad control character（位置 173）；修复后 JSON OK 且 message 为 "…: \u0007"。


### FIXED(2026-12-23T09:58:06Z / BUG-112, BUG-113, BUG-114)
- evidence: 回归锁：analyze/lint_test.mbt「R275: parallel_work_id checks embedded refs and honors $$ escape」(内嵌引用报错/已绑定不误报/$${X} 转义不报)、analyze/deps_test.mbt「R275: placeholder inside a dotted table name is dynamic, not a phantom read」(幽灵边归零 + JOIN/引号/注释/字面量四类边界对照)、adapters/cli/cli_wbtest.mbt「R275: json_escape escapes every C0 control character」。真源改动：analyze/lint.mbt（E_PARALLEL_VAR 改用 @core.render_sites 单一词法真源）、analyze/deps.mbt（dynamic_placeholder_of 按整段表表达式判 {）、adapters/cli/cli.mbt（json_escape 补 c<0x20 → \u00XX）。仓内 temp/p30/mut 变异对照三处（回退各自修复 → 三条锁分别红，还原后全绿），跑完即删。CLI 端到端：E_PARALLEL_VAR rc=1 / dwd.t_${sfx} 只出 dynamic_table / --json JSON OK。
## BUG-115 [2026-12-23T14:38:24Z] [high] FIXED
- summary: 段修饰挂 --@block 时 fail-open：--@sink/--@transform/--@dialect 静默进多语句段（Python 抛错）
- detail: Python 真源 vsql.py:549/551 对「--@sink/--@transform/--@dialect + --@block（多语句段）」抛错（单条语句才允许挂这些段修饰）。vsql-mbt 旧实现实测 `--@sink hive:dwd.orders` + `--@block b1 { SELECT 1; INSERT ...; --}` → preflight rc=0、emit-plan 正常产出带 sinks 的多语句段，无任何诊断（fail-open，R275 BUG-112 同族：契约承诺拒而实现静默过）。消费侧无法判断端点/变换元数据作用于块内哪条语句。
- reported_by: deveco-inspector
## BUG-116 [2026-12-23T14:38:38Z] [medium] FIXED
- summary: lint 把注释当代码：注释里的 ${X} 误报 W_VAR_UNBOUND（假阳性噪音）
- detail: lint 的 var_findings 逐行拿裸文本提取 `${X}`，不区分数据区间：整行注释、行尾注释、多行块注释里提到的占位符都被判成未绑定变量。实测一份说明性注释含 `${OTHER_BIZ_DATE}` 的模板 `vsql lint` 报 `W:10 W_VAR_UNBOUND variable OTHER_BIZ_DATE`，而该名字从未出现在任何 SQL 代码里（纯注释）。与 R273 已修的 W_DANGEROUS 同族（注释被当代码），也与 R265 的 $$ / 美元引用假阳性同族。
- reported_by: deveco-inspector
## BUG-117 [2026-12-23T14:38:43Z] [low] FIXED
- summary: 只注解无 SQL 段的文档静默产空 plan（Python 判 E_NO_NODE，MBt 无任何诊断）
- detail: 只有注解、没有任何 SQL 段（也没有 block/loop）的文档，Python 真源 vsql.py:1134 判 ParseError E_NO_NODE（「文件没有任何段」）。vsql-mbt 旧实现 emit-plan 直通空 plan、rc=0，无任何诊断。编译期产空 plan 对 header-only 模板是合法的（比 Python 宽合理），但「文档没有节点」这件事必须可见，否则用户拿到空 plan 无从判断是模板写错还是确实无内容。
- reported_by: deveco-inspector


### FIXED(2026-12-23T14:39:01Z / BUG-115, BUG-116, BUG-117)
- evidence: 改真源：core/scan.mbt 新增 block_modifier_error（segments 平面流按 group_segments 的 pending 吸附规则重放，BlockStart 时若仍有待吸附 sink/transform/dialect → fail-closed E_SINK_BLOCK/E_TRANSFORM_BLOCK/E_DIALECT_BLOCK，消息带修饰符行号）；analyze/lint.mbt 新增 code_lines_of（Raw 段走 @core.scan_sql_line，注释与美元引用体剥掉、引号字面量内容保留，词法状态跨行推进；--@… 注解段保原样）并让 var_findings 改用它；analyze/lint.mbt 新增 no_segment_findings（doc.doc_segs 为空 → W_NO_SEGMENT warning）。回归锁：core/block_modifier_test.mbt 五条（三正例各点名错误码 + 两负例不误伤）、analyze/lint_test.mbt「R276: comment text is not a variable reference」（三种注释形态 0 报 + 引号内真引用仍报 1）、「M4: annotation-only document warns W_NO_SEGMENT (no error)」；金样 421/422/423_preflight_*_block、424_preflight_no_segment、project/366_m3_realworld_synth（lint）、project/367_m3_cross_file（dag）。变异对照：block_modifier_error 拒判置不可达 → 红 6；code_lines_of 退回裸文本 → 红 2；no_segment_findings 摘线 → 红 2，均在仓内 temp/mut 备份还原并哈希核对一致后删除。全量门：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all 568/568/568/581 全绿、js/native build rc=0。
## BUG-118 [2026-12-23T22:05:36Z] [high] FIXED
- summary: MCP 适配器丢弃 String id 请求：JSON-RPC 允许字符串 id，旧实现按通知处理 → 一个字节都不回
- detail: adapters/mcp/mcp.mbt::handle_line 用 `{ "id": Number(n, ..), .. } => Some(n.to_int())` 抽 id，其它形态一律 None；而 None 就是「通知，无响应」分支。JSON-RPC 2.0 / MCP 明确允许 String id（`{"jsonrpc":"2.0","id":"abc-1","method":"tools/list"}`），于是这类请求**完全不回帧**：客户端 initialize/tools/list/tools/call 全部悬挂等超时。native stdio 实测：`{"id":"abc-1","method":"tools/list"}` → 输出 0 字节；同一请求换成 `"id":1` 正常返回。R276 的反面（判据只认一种书写形态）。修复：新增 request_id_text（Number→整数文本、String→转义后的引号文本）+ *_response_raw 系列，id 按线上原样回显；Int32 版本保留为薄包装。回归锁：adapters/mcp/mcp_test.mbt「mcp handle_line answers String-id requests (R277)」。
- reported_by: deveco
## BUG-119 [2026-12-23T22:05:53Z] [high] FIXED
- summary: PG 改写把动态分区列拼进 WHERE：PARTITION (dt) → DELETE FROM t WHERE dt（非法 SQL、rc=0）
- detail: dialect/postgres.mbt::rewrite_insert_overwrite 把 PARTITION(...) 的每条 spec 原样拼进 `WHERE … AND …`。Spark 的**动态分区**写作裸列名（`PARTITION (dt)` / `PARTITION (dt='x', hr)`，表示「按查询结果写分区」），拼出来是 `DELETE FROM t WHERE dt;` / `DELETE FROM t WHERE dt='x' AND hr;` —— 缺 boolean 表达式，非法 PostgreSQL，而 CLI/MCP 都 rc=0 返回这份坏 SQL（假绿：接受即生效）。补 `IS NOT NULL` 之类会删错行（数据丢失），静态 DELETE 也无法表达动态分区语义。修复：新增 rewrite_insert_overwrite_checked / transform_document_checked，只接受带顶层 `=` 的静态谓词（is_static_partition_predicate，引号/括号感知，`dt='a=b'` 不算动态），动态分区 fail-closed 报 E_DIALECT_PARTITION；CLI emit-sql --dialect postgres 与 MCP vsql_emit 走 checked（rc=1 / isError），playground 标签页报 dialect error；旧 String 接口对不可改写者保持原样透传（不产半改写文档）。回归锁：dialect/dialect_test.mbt「rewrite_insert_overwrite: dynamic partition key is rejected, not pasted into WHERE (R277)」。
- reported_by: deveco


### FIXED(2026-12-23T22:06:10Z / BUG-118, BUG-119)
- evidence: 改真源：adapters/mcp/mcp.mbt（新增 request_id_text + initialize/tools_list/tools_call/error 的 *_response_raw，handle_line 按线上原样回显 id；删除继任的 Int32 帧构造器 rpc_response/content_response/error_response 以免留两份实现）、dialect/postgres.mbt（新增 rewrite_insert_overwrite_checked / transform_document_checked / is_static_partition_predicate，动态分区 fail-closed E_DIALECT_PARTITION）、adapters/cli/cli.mbt（emit-sql --dialect postgres 走 checked，Err→die_diag rc=1）、adapters/mcp/mcp.mbt::run_emit（Err→isError）、adapters/playground/playground.mbt（Err→dialect error 文案）。回归锁：adapters/mcp/mcp_test.mbt「mcp handle_line answers String-id requests (R277)」（initialize/tools-list/tools-call/未知方法/需转义 id 五形态 + 真通知仍 0 帧）、dialect/dialect_test.mbt「rewrite_insert_overwrite: dynamic partition key is rejected, not pasted into WHERE (R277)」（纯动态/静态+动态混合/旧 String 形态原样透传/文档级 checked 报错/静态 `dt='a=b'` 正对照）。变异对照（仓内 temp/r32/mut，备份→改→看红→还原→哈希一致后删）：String 分支改回 None → mcp 锁红（`"" != "{…id:"abc-1"…}"`）；动态分区拒判 `&& false` → dialect 锁红（`DELETE FROM dwd.t WHERE dt`）。
## BUG-120 [2026-12-24T00:46:40Z] [high] FIXED
- summary: plan.db 的 saves 表缺 mode 列：plan.json 有 {path,line,mode}，sqlite 视图仅 (path,line)（两视图分叉，写模式丢失）
- detail: repo=vsql-mbt。G3（PLAN_CLIP_FEATURE_GAP_20261223）把 SaveMode 4 态加进 plan.json 的 saves[] 时只改了 JSON 一侧：`emit/plan_db.mbt` 仍写 `CREATE TABLE saves (path TEXT, line INTEGER);`，INSERT 只带 path/line。AGENTS §1 要求 plan.json 与 plan.db 同内容（§AA 已为 vars/checks 立过同一条律：任一侧缺列即缺陷）。实测：`emit-plan` 出来的 plan.json saves[0] = {"path":"out/a.sql","line":1,"mode":"append"}，而 plan.db 里同一行是 ('out/a.sql', 1)——读 sqlite 的执行器拿到的写模式是空串，「覆盖还是追加」无从判断，写表语义退回未声明。修法：saves 表补齐 mode（并同轮补 kind），与 JSON 逐列对齐；锁 emit/plan_db_test.mbt「R278: plan db saves carry mode and kind (two views agree)」。变异对照：表回退 (path,line) → 2 红。
- reported_by: deveco
## BUG-121 [2026-12-24T00:47:04Z] [high] FIXED
- summary: --@save dir:'目录' 是 canonical 形态但完全不可用：scan 原样存 dir:'…'、CLI rc=3 零产出、lint 误判 E_SAVE_LOOP_FIXED、自动命名未实现
- detail: repo=vsql-mbt。SYNTAX §4.7 把 `--@save dir:'目录'` 列为 canonical 形态并承诺「每段出一个文件」，实际链路四处只做了前半截：① core/scan.mbt 校验引号后把 `dir:'out'` 原样存进 SaveSpec.path（comment 说「剥引号后存储」但 dir: 分支没剥），plan.json 因此携带 `"path": "dir:'out'"` —— 一个不是路径的字符串；② adapters/cli/cli.mbt emit-sql 对它 `write_or_die("dir:'out'")` → `cannot write dir:'out'` rc=3，一个文件都产不出；③ analyze/lint.mbt 用 file 形态规则（路径必须含循环变量）把 `--@save dir:'out'` 判成 E_SAVE_LOOP_FIXED；④ 文件名自动命名（`<段名>_<循环名=值>.sql`）从未实现。实测修复前：tpl `--@save dir:'temp/r33/out'` + `--@sql seg1` + SELECT 1 → rc=3 无产出；plan.json saves path = dir:'temp/r33/out'。修法：SaveSpec 显式带 kind ∈ file|dir；dir: 在 scan 层剥前缀与引号只留目录；新增 core/render.mbt::render_segments_named 按段命名（无名段 seg<idx>.sql、静态展开循环 <循环名>=<值>.sql）；CLI 逐段落盘；mode=dynamic 循环无编译期迭代值 → fail-closed E_SAVE_DIR_LOOP（不猜名字，否则被后一次迭代覆盖），lint 同判。锁：core/core_test.mbt 三条 + analyze/lint_test.mbt 一条。变异对照：dir 路径回退原样存储 → 3 红。
- reported_by: deveco
## BUG-122 [2026-12-24T00:47:23Z] [medium] FIXED
- summary: 合法路径 out/mode=1.sql 被 --@save 的 mode= 子串匹配误判为写模式（E_SAVE_MODE rc=1，假拒）
- detail: repo=vsql-mbt。core/scan.mbt 的 `--@save` 写模式解析用 `path.find("mode=")` 在任意位置匹配：命中即把 `path[0:pos]` 当路径、`path[pos+5:]` 当 mode。于是合法路径 `--@save out/mode=1.sql` → mv = "1.sql" → 非白名单 → E_SAVE_MODE rc=1；同理 `--@save 'dir/mode=append/x.sql'` 一类路径全被拒。实测修复前：`node cli.js emit-sql temp/r33/a.vsql`（内容 `--@save out/mode=1.sql` + SELECT 1）→ `scan error at line 1: [E_SAVE_MODE] --@save mode must be overwrite/append/ignore/error (got: 1.sql)` rc=1。修法：新增 split_trailing_mode_token —— 只有「最后一个非引号空白之后的 token 以 mode= 开头」才算写模式（引号内空白不是分隔），否则整段都是路径。锁：core/core_test.mbt「R278: save path containing mode= is not a save mode」（含 `dir:'a b' mode=append` 正对照）。
- reported_by: deveco


### FIXED(2026-12-24T00:47:43Z / BUG-120, BUG-121, BUG-122)
- evidence: 真源：emit/plan_db.mbt（saves 表补 mode/kind，INSERT 同列）、core/core.mbt（SaveSpec + kind）、core/scan.mbt（dir: 剥前缀与引号 → kind=dir；新增 split_trailing_mode_token 只认空白分隔尾 token）、core/render.mbt（新增 render_segments_named + seg_line_of）、adapters/cli/cli.mbt（新增 write_save 逐段落盘）、analyze/lint.mbt（dir 形态在 loop 内改判 E_SAVE_DIR_LOOP，die=static 放行）、emit/plan.mbt（saves JSON 带 kind）。回归锁：emit/plan_db_test.mbt「R278: plan db saves carry mode and kind (two views agree)」；core/core_test.mbt「R278: save path containing mode= is not a save mode」「R278: render_segments_named names one file per segment」「R278: render_segments_named expands static loops, rejects dynamic」「scan A3: save dir form validated」；analyze/lint_test.mbt「lint dir save inside loop checks expandability, not the path variable (R278)」；金样 106/121 plan.json 补 kind 字段。变异对照（仓内 temp/r33/mut，备份→改→看红→整文件还原→SHA256 一致 C743…/0C24…→删）：saves 表回退 (path,line) → 2 红；dir 路径回退原样存储 → 3 红。端到端：dir: 两段模板 → seg1.sql；静态 range 循环 → months=1..3.sql；dynamic 循环 rc=1 E_SAVE_DIR_LOOP；--@save out/mode=1.sql rc=0 且真写入。
## BUG-123 [2026-12-24T16:01:32Z] [high] FIXED
- summary: deps 把 FROM 子句当单表：逗号表列表里第二张起的表全部丢失（静默血缘缺失）
- detail: analyze/deps.mbt::extract_block_deps 在 `from` / `join` 关键字后只取一个 table_token，FROM 子句的表列表语义从未实现。实测（js CLI deps，rc=0）：`SELECT * FROM ods.a, ods.b WHERE 1=1;` → 只输出 `read ods.a`；`SELECT * FROM ods.a, ods.b GROUP BY k, k2 ORDER BY 1, 2;` 同；`INSERT INTO dwd.t SELECT * FROM ods.s1, ods.s2` → 只有 s1。别名/AS 形态一律同样。deps 是 plan statements / lineage / DAG 节点 / lint（W_UNCOVERED_DEP）的共同输入，缺边 = 下游全部看不见 ods.b，且没有任何诊断。修复：新增 walk_from_clause（逗号列表 + JOIN 链 + 括号表引用 + 表函数/派生表排除 + 子句关键字终止），由 from/join/DELETE USING 三处共用。
- reported_by: deveco
## BUG-124 [2026-12-24T16:01:52Z] [high] FIXED
- summary: deps 括号表引用 `(t)` / `JOIN (t1 JOIN t2)` 整体零读边（合法 PG/Spark 文法）
- detail: analyze/deps.mbt：`table_token` 对以 `(` 开头的表表达式返回 ""，且 find_all_words_in 把该括号组判成 expression group（组内关键字一律不算结构），于是括号表引用整体零读边。实测（js CLI deps，rc=0）：`SELECT * FROM (ods.a);` → 完全无输出（连 full_table_scan 都没有，因为它只在 reads 非空时才判）；`SELECT * FROM ((ods.a));` 同；`SELECT * FROM ods.a JOIN (ods.b JOIN ods.c ON b.id=c.id) ON a.id=b.id;` → 只有 `read ods.a`，b/c 全丢。`FROM ( table_ref )` 是 PostgreSQL 与 Spark 的合法文法（表引用可加括号），不是表达式。修复：walk_from_clause 在表位遇 `(` 时按 group_starts_query 分流——查询组（select/with/values，含 `(VALUES …)`）跳过（其自身 FROM 由全局扫描收边），其余（括号表引用）递归枚举；表函数 UNNEST/EXPLODE/TABLE(…) 与 LATERAL 包装不算表。
- reported_by: deveco
## BUG-125 [2026-12-24T16:02:13Z] [medium] FIXED
- summary: deps 漏记 `DELETE ... USING <表>` 的读边
- detail: PostgreSQL 的 `DELETE FROM t USING s` 里 s 是读源，旧实现只报写目标 dwd.t（merge_source 只接 MERGE）。实测（js CLI deps，rc=0）：`DELETE FROM dwd.t USING ods.s WHERE dwd.t.id = ods.s.id;` → 仅 `write dwd.t`，无 `read ods.s`；`... USING ods.s1, ods.s2` 同样两张源表都不可见。后果：借事实表过滤的删除在血缘/DAG/lint 里看起来什么都没读。修复：仅当语句头是 DELETE 时，取首个词边界内的 `using`（find_word_in 是引号/注释/括号组感知的），若其后第一个非空白字符不是 `(`（那是 JOIN 的列清单）则用 walk_from_clause 枚举表列表。
- reported_by: deveco
## BUG-126 [2026-12-24T16:02:34Z] [high] FIXED
- summary: MCP 把 `"id": null` 当通知：合法请求零回帧，客户端悬挂
- detail: JSON-RPC 2.0 §4：请求「包含 id」时 id 必须是 String / Number / **NULL**，服务端必须回同一个值；只有「不含 id 成员」才是通知。adapters/mcp/mcp.mbt::request_id_text 旧匹配只有 Number/String 两支，`"id": null` 落到 `_ => None` = 通知分支。实测（native mcp_stdio.exe，管道喂一行）：`{"jsonrpc":"2.0","id":null,"method":"tools/list"}` → **0 字节输出**，客户端悬挂到超时；同一请求换 `"id":1` 正常回帧（R277 修的是 String id 的同族症状，null 被漏掉）。修复：id 成员存在即回帧——Null 原样回 `"id":null`，其它非法形状（object/array/bool）回 `"id":null` 也不吞请求。
- reported_by: deveco
## BUG-127 [2026-12-24T16:02:53Z] [medium] FIXED
- summary: MCP 数字 id 经 Int32 饱和且丢词形：回执 id 与请求不符，无法配对
- detail: R277 的注释声称「顺带修好超 Int32 数字 id 的回显失真」，实际实现是 `n.to_int().to_string()`——Int 是 32 位，转换饱和。实测（native mcp_stdio.exe）：`{"id":4294967297,…}` → 回执 `"id":2147483647`；`{"id":1.5,…}` → `"id":1`；`{"id":1.50,…}` → `"id":1.5`；`{"id":1e3,…}` → `"id":1000`。帧确实发了，但携带的是客户端从未用过的 id，请求/响应无法配对（比不回帧更难查：日志里看着「有响应」）。修复：handle_line 用 @json.parse(s, preserve_number_repr=true) 保留数字原始词形，request_id_text 优先回原词形（1.50 / 1e3 / 4294967297 逐字原样），无 repr 时退回 n.to_string()。
- reported_by: deveco


### FIXED(2026-12-24T16:03:11Z / BUG-123, BUG-124, BUG-125, BUG-126, BUG-127)
- evidence: analyze/deps.mbt 新增 walk_from_clause / parse_table_item / table_token_span / word_span / is_join_modifier / is_from_clause_stop / next_non_ws_char，from 与 join 两处改为枚举整条表引用列表，group_starts_query 增认 `values`；adapters/mcp/mcp.mbt handle_line 改 @json.parse(..., preserve_number_repr=true)，request_id_text 按 repr 原样回显并把 Null/非法形状当「有 id」回帧。回归锁：analyze/deps_test.mbt「R279: comma-separated FROM list reads every table」「R279: parenthesized table reference and its inner joins are reads」「R279: DELETE ... USING reads its source tables, JOIN USING does not」+ adapters/mcp/mcp_test.mbt「mcp handle_line echoes every legal id shape verbatim (R279)」。变异对照（仓内 temp/r34/mut，备份→改→看红→整文件还原→SHA256 一致）：关掉逗号续接 → 逗号锁红 1!=3；关掉括号递归 → 括号锁红 0!=1；关掉 DELETE USING 判据 → USING 锁红；request_id_text 退回 n.to_int()+无 Null 分支 → id 锁红；去掉 preserve_number_repr → id 锁红（1.50/1e3 词形）。全量 moon test --target all = 579/579/579/592 绿。
## BUG-128 [2026-12-24T18:10:34Z] [high] FIXED
- summary: deps 的 JOIN 扫描绕过表项读取器：JOIN 表函数/LATERAL 造幽灵读边（read UNNEST/EXPLODE/TABLE/LATERAL）
- detail: analyze/deps.mbt 的 `for ... find_all_words_in(tl,"join")` 循环用裸 `table_token` 读 JOIN 后一个 token，而 R279 已把 FROM 路径换成 walk_from_clause/parse_table_item（排除表函数、LATERAL、括号组）。结果：`FROM a CROSS JOIN UNNEST(arr)` → `read UNNEST`；`JOIN EXPLODE(arr)` → `read EXPLODE`；`JOIN TABLE(flatten(...))` → `read TABLE`；`JOIN LATERAL (SELECT ...)` → `read LATERAL`。实测 graph 出 6 个节点含 UNNEST/LATERAL/EXPLODE/TABLE，lint 对它们各报一条 W_UNCOVERED_DEP（rc=0）。deps 是 plan statements/lineage/DAG/lint 的共同输入。
## BUG-129 [2026-12-24T18:11:07Z] [high] FIXED
- summary: deps edges 去重键缺 stmt：跨语句吞边（第二条读/写同表的语句无 edge）
- detail: analyze/deps.mbt::add_edge 去重键是 (table, kind)，**不含语句标签 stmt**；flatten_graph 用它汇总全局 edges，于是第一条读某表的语句独占该读边、后续语句静默无边：`SELECT * FROM ods.a;` + `SELECT * FROM ods.a;` 只出 1 条边，而 statements 里两条 `read ods.a` 都在（报告自相矛盾）；两条 `INSERT INTO dwd.t` 只出 1 条 `write dwd.t` 边（实测 S2 -> dwd.t [write] 缺失）。消费 render_deps_text 的 `S<line> -> table [kind]` 契约者会少算。
## BUG-130 [2026-12-24T18:11:28Z] [high] FIXED
- summary: deps FROM 列表 64 轮上限静默截断：23 张表以上只收前 22 条读边
- detail: analyze/deps.mbt::walk_from_clause 循环上限 `rounds < 64`，每张表引用约耗 3 轮（表项 + 逗号 + 别名），于是 23 张表以上的 FROM 列表被静默截断：实测 `SELECT * FROM ods.t1 a1, …, ods.t40 a40 WHERE 1=1;` 只报 22 条 read（t23..t40 全丢），rc=0 且无任何诊断；graph 节点、lineage、W_UNCOVERED_DEP 判断随之失明。循环各分支均单调推进 pos 或 break，本身可终止，上限只该是病态输入护栏。
## BUG-131 [2026-12-24T18:11:52Z] [medium] FIXED
- summary: deps CTE 别名扫描 64 上限：第 65 个起别名不收集 → CTE 别名变幽灵读边
- detail: analyze/deps.mbt::cte_scan 循环上限 `round < 64`：WITH 子句里第 65 个以后的 CTE 别名不再收集，`FROM c70` 便被当作真实表收边——实测 70 个 CTE 的文档里出现 `read c70`（幽灵读边 + 幽灵 DAG 节点 + 假 W_UNCOVERED_DEP）。每轮至少消耗别名，循环自终止，上限只该是护栏。


### FIXED(2026-12-24T18:28:39Z / BUG-128, BUG-129, BUG-130, BUG-131)
- evidence: 真源 analyze/deps.mbt：①JOIN 循环改调 parse_table_item（并按每项 via_join 定 read/join），不再用裸 table_token；②add_edge 去重键补 stmt → (stmt,table,kind)；③walk_from_clause rounds 上限 64→100000；④cte_scan round 上限 64→4096。回归锁 4 条（analyze/deps_test.mbt）：「R280: JOIN of a table function or LATERAL is not a read edge」(UNNEST/EXPLODE/TABLE(…)/LATERAL 子查询/ON 后 JOIN 链/括号组不重复/JOIN 路径动态表名)、「R280: edges are per statement, not per table」(两读一表 2 边、两写一表 4 边、语句内仍 1 边、nodes 仍按表去重)、「R280: a wide FROM list is not truncated at the round cap」(40 别名表 + 60 裸表)、「R280: a CTE list longer than 64 aliases is fully collected」(70 别名无幽灵边)。变异对照（仓内 temp/r35/mut，deps.mbt.bak → 四处回退 → 4 新锁 + R275 连带 5 红 → 整文件还原 → SHA256 38BD8557… 一致 → 目录已删）。端到端：probe2 四条 JOIN 表函数语句无幽灵边、graph 只剩真表、lint 不再点名 UNNEST/LATERAL/EXPLODE/TABLE；40 表收 40 条、70 CTE 收 71 条且无 c70、两次 INSERT 两条写边；examples/daily_etl.vsql 仍与 USAGE §3 逐字一致。全量门：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all 583/583/583/596 全绿（基线 579/579/579/592，+4 全目标）、moon build --target js|native rc=0、cli doctor all checks passed。
## BUG-132 [2026-12-24T20:02:58Z] [high] FIXED
- summary: INSERT 修饰符吞掉真实写目标：`INSERT IGNORE INTO t` 写成幽灵表 IGNORE、`INSERT OR REPLACE INTO t` 写成幽灵表 OR，真表写边全丢
- detail: repo=vsql-mbt。analyze/deps.mbt::insert_target 只跳过 `OVERWRITE/INTO/TABLE` 三个关键字，紧接着的 token 一律当表名。MySQL 的 `INSERT IGNORE [INTO] t` 与 SQLite 的 `INSERT OR REPLACE|IGNORE|ABORT|FAIL|ROLLBACK [INTO] t` 的修饰符因此被当成表。实测（deps，rc=0）：`INSERT IGNORE INTO dwd.i1 SELECT * FROM ods.s1;` → `write IGNORE`（dwd.i1 无写边）；`INSERT OR REPLACE INTO dwd.r2 SELECT ...` → `write OR`（dwd.r2 无写边）。后果与 R256「UPDATE 无写边」同族但更糟：DAG 多出一个不存在的节点 IGNORE/OR（graph 画幽灵表、lineage 指向它、lint 对它报假 W_UNCOVERED_DEP），同时真写的表在血缘里彻底不可见，且 rc=0 无任何诊断。SQLite 是本仓内嵌默认方言（@run 缺省），MySQL 是 dialect/mysql.mbt 已实现的方言，两者都在承诺范围内。
- reported_by: deveco
## BUG-133 [2026-12-24T20:03:13Z] [high] FIXED
- summary: MySQL `REPLACE INTO t` 完全没有写边：plan/lineage/DAG 里这条写入彻底消失
- detail: repo=vsql-mbt。MySQL 的替换式写入语句 `REPLACE [INTO] <t> [VALUES|SELECT ...]` 是 dialect/mysql.mbt 已声明支持的方言语法（mysql.mbt:54 注释明确写着「future MySQL rewrites (e.g. REPLACE INTO) have a single home」），但 analyze/deps.mbt::extract_block_deps 只认 INSERT/CREATE/UPDATE/DELETE/MERGE 五类写语句，REPLACE 没有任何写边。实测（deps，rc=0）：`REPLACE INTO dwd.r SELECT * FROM ods.s2;` → 只报 `read ods.s2`，**无 write**（同文件的 `INSERT ... SELECT` 正常报 write）。后果：MySQL 侧最常用的 upsert 写法在 plan / lineage / DAG 里整条写边消失，下游消费 dwd.r 的任务在图上没有依赖，lint 也会对下游报假 W_UNCOVERED_DEP，rc=0 无诊断。
- reported_by: deveco
## BUG-134 [2026-12-24T20:03:30Z] [medium] FIXED
- summary: mermaid/DOT 节点 id 冲突消解不闭合：真表名恰好等于他表的「后缀 id」时两表塌成一个节点
- detail: repo=vsql-mbt。emit/mermaid.mbt::resolve_node_ids（emit/dot.mbt 共用）是「清洗 → 统计 base 冲突 → 仅冲突者追加 hash 后缀」两遍式。R258 修掉了「按清洗后 id 去重把两张表塌成一个节点」，但**冲突检测只比对 base id**：某张表的 base id 恰好等于另一张表追加后缀后的 id 时，两遍式仍会给出同一个 node id。实测（graph，rc=0）：`SELECT * FROM ods.users; SELECT * FROM ods_users__50yd; INSERT INTO dwd.t SELECT * FROM ods_users;` → 输出两行相同 id 的节点：`ods_users__50yd["ods.users"]` 与 `ods_users__50yd["ods_users__50yd"]` —— mermaid/DOT 会把它们渲染成同一个节点，`ods.users` 与 `ods_users__50yd` 两张真表塌成一张（正是 USAGE 承诺「两张表都保留」所不允许的）。构造条件是 `a.b`/`a_b` 这类 base 撞车（usql 里 `ods.users` 与 `ods_users` 这种最常见的 schema 限定 vs 下划线命名就够）+ 第三张表名正好等于 `<base>__<4位hash>`。
- reported_by: deveco


### FIXED(2026-12-24T20:25:49Z / BUG-132, BUG-133, BUG-134)
- evidence: 三处真源修复 + 回归锁 + 仓内变异对照。① BUG-132（INSERT 修饰符当表名）：analyze/deps.mbt 新增 is_insert_modifier / leading_ident_lower / skip_insert_modifiers，insert_target 改为先跳修饰符再跳 OVERWRITE|INTO|TABLE；判据是「修饰符后面还跟着子句关键字或另一个修饰符」才跳过，故 `INSERT INTO ignore` 里的真表 remain。锁 analyze/deps_test.mbt「R281: insert modifiers are not write targets」(INSERT IGNORE / OR REPLACE / OR IGNORE / OR ABORT 四形性) + 「R281: a table named ignore survives the modifier skip」。② BUG-133（REPLACE 无写边）：新增 replace_target 并在 extract_block_deps 里按 @core.DepKind::insert() 记写边。锁「R281: REPLACE INTO writes its target」(含省略 INTO 的形态)。③ BUG-134（mermaid/DOT id 冲突消解不闭合）：emit/mermaid.mbt 的 resolve_node_ids 追加收敛环(has_duplicate_id/id_count + 加盐重算到不动点)，emit_dot 共用同一实现。锁 tests/w3_golden_test.mbt「emit dot/mermaid: suffixed id cannot collide with a real table name (R281)」。变异对照(仓内 temp/mut，改后整文件还原并 SHA256 核对一致，随后删目录)：skip_insert_modifiers 关成 while false → 2 条锁红("IGNORE" != "dwd.i1" / "IGNORE" != "ignore")；replace_target 语句头改成 replacex → 锁红 0 != 1；resolve_node_ids 收敛环关成 while false → w3 锁红。端到端：deps/graph 的 js 与 native 输出逐字节相同，write 目标全对，lint 不再点名 IGNORE/OR，examples/daily_etl.vsql 六行读写与 USAGE §3 一致，cli doctor all checks passed。全量门：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = 587/587/587/600 全绿(基线 583/583/583/596)、moon build --target js|native rc=0。文档四处同源：CHANGELOG [Unreleased] R281 段、USAGE deps/graph 两节、SYNTAX statements[] 契约、docs/GRAMMAR_NOTES.md 新增 §AP。
## BUG-135 [2026-12-24T23:01:55Z] [high] FIXED
- summary: is_directive_only 收尾写反（!seen）→ 无 SQL 的块成为 plan 幽灵语句（注解组/纯注释块）
- detail: analyze/sqltext.mbt::is_directive_only 的循环已对每个非空行判定（不满足 return false），收尾却写 `!seen`——只对空文本为真，而两个调用点已先排除空文本 ⇒ 守卫从未生效。实测（emit-plan，rc=0）：`--@check rowcount >= 1` + `--@depgate need=ods.dim` 与后面 SELECT 隔一空行时，plan.statements[] 多出 `{"text":"--@check …\n--@depgate …","deps":[]}`（plan.db/deps 同多一条，按语句派发的执行器得到只含注释的 no-op 节点）；悬空 `--}`/`--@endloop` 独立成段同中招。纯注释块（`-- 说明` + 空行 + SQL）同形状——旧判据只认 `--@` 行。修：新增 is_sql_free（注解行仍走 is_directive_line，带 SQL 的 `--@block b { SET x=1; --}` / `SELECT 1 --}` 照旧算 SQL；普通行经 @core.scan_sql_line 剥注释后无代码才算无 SQL）。锁：analyze/analyze_test.mbt 三条 + emit/plan_test.mbt 一条；变异把守卫改回恒假 → 四锁全红（2 != 1）。
- reported_by: deveco
## BUG-136 [2026-12-24T23:02:12Z] [high] FIXED
- summary: --@dialect 段修饰符作用域粘到文档结尾（render_dialect 不清空）→ 后续段被同一方言改写
- detail: dialect/render.mbt::render_dialect 命中 `--@dialect` 段后把 has_renderer/renderer_name 一路带到文档结尾 ⇒ 第 2 段起全部按同一方言渲染。实测：`--@dialect pg` 后跟两条 `INSERT OVERWRITE TABLE`，两条都被改写成 `DELETE + INSERT`，而 plan.json 的 segments[].dialect 只给第一段记了 pg。SYNTAX §4 前言 / USAGE §9 明写「段修饰符只作用于紧随其后的那一段 SQL（吸附后清空）」，实现是「吸附后粘住」——声明面与执行面分叉，多应用的改写没有诊断。修：作用域按一个逻辑段计，段渲染完即清空；`--@block` / `--@loop` 整块是一个节点（AGENTS §4），区块深度归零才清空。锁：dialect/dialect_test.mbt 两条（段边界 + loop 整块）；变异关掉清空块 → 两锁红。
- reported_by: deveco


### FIXED(2026-12-24T23:02:26Z / BUG-135, BUG-136)
- evidence: 真源两处：analyze/sqltext.mbt（is_directive_only `!seen` → is_sql_free，含「注解行不是注释」的口径）、dialect/render.mbt（render_dialect 段作用域随段清空 + block/loop 区块深度）。回归锁：analyze/analyze_test.mbt「R282: directive-only block is not a statement」/「R282: comment-only block is not a statement」/「R282: lone terminator dropped, inline SQL kept」、emit/plan_test.mbt「R282: no ghost statement for a directive-only block」、dialect/dialect_test.mbt「R282: modifier scope ends with the segment it binds」/「R282: modifier covers a whole loop then ends」。变异对照（仓内 temp/mut，备份→改→看红→还原→SHA256 一致→删）：守卫改回 `&& true` ⇒ 四锁红（2 != 1）；清空块改 `if false` ⇒ 两锁红。全量门：fmt rc=0、check --deny-warn rc=0、moon test --target all = 593/593/593/606 全绿（基线 587/587/587/600）。
## BUG-137 [2026-12-29T01:56:37Z] [high] FIXED
- summary: PG 改写关键字之间只认单个空格：INSERT\nOVERWRITE TABLE 等合法排版整条漏改（R284）
- detail: dialect/postgres.mbt::rewrite_insert_overwrite_checked 用固定前缀 "insert overwrite table " 做 has_prefix，换行/双空格/TAB 分隔的语句头绕过改写，Spark 语法原样漏进 PG 产物（rc=0 无诊断）。修：insert_overwrite_head_end 按词边界+任意空白匹配关键字序列，TABLE 与表名之间要求至少一个空白。锁：dialect/dialect_test.mbt「rewrite_insert_overwrite: whitespace-flexible keyword head (R284)」。
- reported_by: deveco
## BUG-138 [2026-12-29T01:56:39Z] [high] FIXED
- summary: 有 Result 错误通道的方言入口仍走非 checked 改写：动态分区 fail-open 原样透传（R284）
- detail: dialect/render.mbt::render_dialect 与 emit/emit.mbt::emit_sql 返回 Result 却调非 checked 的 transform_document，--@dialect pg 段内 INSERT OVERWRITE TABLE dwd.t PARTITION (dt) 原样透传 Spark 语法、不报 E_DIALECT_PARTITION。修：两处改走 transform_document_checked，失败返回 E_DIALECT_PARTITION。锁：dialect/dialect_test.mbt「render_dialect: dynamic partition fails closed (R284)」+ emit/emit_test.mbt「emit_sql dynamic partition fails closed (R284)」。
- reported_by: deveco
## BUG-139 [2026-12-29T02:25:46Z] [medium] FIXED
- summary: dialect-diff 仍走吞错版改写：动态分区原样打印在「Emit under postgres」栏（R284）
- detail: dialect/diff.mbt::render_under 调 transform_document（无错误通道、失败原样返回），dialect-diff 对动态分区模板在 postgres 栏原样输出 Spark 语法、rc=0。修：改走 transform_document_checked，失败按既有 scan error/render error 约定输出 "dialect error: [E_DIALECT_PARTITION] …"。锁：dialect/dialect_test.mbt「render_diff_report: dynamic partition fails closed (R284)」。


### FIXED(2026-12-29T02:30:00Z / BUG-137, BUG-138, BUG-139)
- evidence: 真源三处：dialect/postgres.mbt（insert_overwrite_head_end 词边界+任意空白关键字头）、dialect/render.mbt + emit/emit.mbt（改走 transform_document_checked，fail-closed 返回 E_DIALECT_PARTITION）、dialect/diff.mbt（render_under 改走 checked，输出 dialect error 诊断）。回归锁：dialect/dialect_test.mbt 三条（whitespace-flexible keyword head / render_dialect dynamic partition fails closed / render_diff_report dynamic partition fails closed）+ emit/emit_test.mbt 一条（emit_sql dynamic partition fails closed）。端到端：emit-sql --dialect postgres 换行/双空格夹具均输出 DELETE+INSERT；dialect-diff 动态分区输出 dialect error: [E_DIALECT_PARTITION]；全量门 fmt rc=0、check --deny-warn rc=0、moon test --target all = 598/598/598/611 全绿（基线 594，js +4）、moon build js|native rc=0、moon info 无 .mbti diff。

## BUG-140 [2026-12-29T03:55:00Z] [high] FIXED
- summary: 合并提交 00e7945 留下并集冲突残留：.gitignore 含冲突标记、CI workflow 重复步骤/双口径
- detail: `git grep` 在 HEAD 的 `.gitignore` 命中两处 `<<<<<<< HEAD / ======= / >>>>>>> decl/initial-review-20261211`（worktrees/temp 段与 scenario4/309_errors 段）。`.github/workflows/stable_check.yml` 合并后同时存在 cn-mirror 安装 + setup-moonbit 安装、阻断 `moon fmt --check` + advisory `moon fmt --check`、两次 build（js/native 与单独 js）；`.github/workflows/musl-static.yml` 重复 `name:` 与 `runs-on:` 键。修：`.gitignore` 合并两侧规则去标记；稳定 CI 收口为「version check → cn-mirror 安装 → check --deny-warn → advisory fmt → build js/native → test js/native → JS doctor」，musl 恢复手动 workflow_dispatch 单份配置。
- reported_by: openseek

## BUG-141 [2026-12-29T03:55:00Z] [medium] FIXED
- summary: 验收材料与实现漂移：MySQL 已实现仍写两方言，根目录旧申报书/立项卡与权威件矛盾，多处数字/版本/CI 口径过期
- detail: `dialect/mysql.mbt` 与 `doctor`（dialects: spark, postgres, mysql）证明 MySQL 第三实现存在，但 README/USAGE/docs/competition 仍写 Spark/PostgreSQL 两个方言，USAGE `--dialect` 准入缺 mysql；根目录 `项目申报书.md`（2529B，v0.1.1/五方言/301 条/js sql.js 等旧口径）与 `立项卡.md` 和 `docs/competition/` 权威件矛盾；docs/competition/项目申报书.md 含 `js sql.js`、337/347、v0.1.1、`--release` CI 矩阵等过期陈述；docs/ARCHITECTURE.md 写死 golden 112。修：按 2026-12-29 实测统一对齐 README/USAGE/ARCHITECTURE/competition 文档（MySQL 标 R222 扩展实现、不纳入必验；测试 598/598/598/611；版本 v0.1.5；CI 以实际 workflow 为准）；根目录两份改为 `docs/competition/` 权威件指针。
- reported_by: openseek

### FIXED(2026-12-29T04:00:00Z / BUG-140, BUG-141)
- evidence: 真源：`.gitignore`（去冲突标记、两侧规则合并）、`.github/workflows/stable_check.yml` + `musl-static.yml`（去重、单一裁决）、README/USAGE/docs/ARCHITECTURE/docs/competition/* 与根目录指针文件。实测：moon fmt --check rc=0；moon check --deny-warn rc=0；moon test --target all = wasm 598/598、wasm-gc 598/598、js 598/598、native 611/611；moon build --target js|native rc=0；JS/native doctor all checks passed；emit-sql --dialect mysql rc=0、--dialect oracle exit 1 E_DIALECT_UNSUPPORTED。全量记录见 docs/acceptance/20261229.md 与 reports/2026-12-29-acceptance-readiness-report.md。

## BUG-142 [2026-12-29T04:40:00Z] [medium] FIXED
- summary: 官方验收门槛前 10 项遗留：playground 产物过期、历史文档误导、工具链/Node/性能口径、演示模板缺失、runtime/jvm 与 Clip 残留边界、warning/本地残留
- detail: ① `playground/playground.js` 211,173B 停留在 R276，当前源码构建 676,180B 且缺 R277–R284 修复；② `docs/acceptance/20261214.md`/`review-gap-report`/`初审缺口诊断报告` 仍写旧版本/旧数字/未完成；③ `vsql_contest_conservative_acceptance_plan.md` §五 全未勾选；④ README moonc ≥ rc3 与本地 rc2、AGENTS Node ≥24 与 README Node18+ 口径冲突；⑤ `tests/perf_test.mbt` 50ms 阈值对 debug/release 总打 ALARM（release pipeline≈57.6ms）；⑥ demo-script 要求 `demo_cte.vsql`/`demo_bad.vsql` 未入库；⑦ `docs/acceptance/20261229.md` 缺 5722c19 run；⑧ runtime/jvm README 未标验收边界（JDBC 真跑/musl 内嵌 jar/SparkExec TODO）；⑨ py_mbt 矩阵遗留 needs-owner 双上限、needs-fixture `_default_run_date`、`--@include` 血缘 partial；⑩ native 测试 3 条 warning 0025、5 处 `to_char().unwrap()` 扫描候选、`temp/` 与 scenario2/3/4/out 13 项 ignored 残留。
- 修：重建并提交 playground bundle（676,180B 与构建逐字节一致，playground/README 注明同步要求）；新增 `examples/demo_cte.vsql`/`demo_bad.vsql` 并对齐 demo-script 命令与实跑输出；历史文档加 banner、acceptance plan §五 回写；README 对齐官方 `moonc ≥ 1.0.0-rc3`（CI 实测 `moon 0.1.20261218`/`moonc v1.0.0-rc3+59b6157b9` run 52444969080）、统一 Node 口径并增补已知限制；perf_test 改描述性非阻塞标签、ARCHITECTURE 记录 release 实测；runtime/jvm README 顶部标注实验骨架 + AGENTS §9 注记；矩阵记录 2026-12-29 裁决（双上限不补、`_default_run_date` runtime-only、include 血缘已知限制）；`sqlite_ffi_test.native.mbt` 8 处改 `@cli.sqlite_eval`；5 处 unwrap 改 `unwrap_or`/字符迭代；清理 temp 与 realworld/out 13 项 ignored 产物；版本 0.1.6。
- reported_by: openseek

### FIXED(2026-12-29T04:50:00Z / BUG-142)
- evidence: 代码/文档真源见 R286 CHANGELOG 段与 `docs/acceptance/20261229.md` §2/§3/§6；本地实测 `moon fmt --check` rc=0、`moon check --deny-warn` rc=0、`moon test --target all` = wasm 598/wasm-gc 598/js 598/native 611（failed 0）、`moon test --target js --release` 598/598、`moon build --target js|native` rc=0、JS/native doctor all checks passed（version 0.1.6）、demo_cte/demo_bad 输出与文档一致、playground 产物 equal=true；issue_scan 自研包 0 high；`moon publish --dry-run` 通过。

## BUG-143 [2026-12-29T09:20:00Z] [medium] FIXED
- summary: 脚本/提交钩子缺可执行位（100644）；pack.py 打包 README 方言/子命令过期；pre-commit 未用 --deny-warn
- detail: `git ls-files -s` 显示 `.githooks/pre-commit`、`playground/build.sh`、`scripts/run_dag_check.sh`、`scripts/build-musl-static.sh` 均为 100644，README 的 `cd playground && ./build.sh` 在 Linux/macOS 会 Permission denied；`scripts/pack.py` README_JS 仍写只提供 Spark/PostgreSQL、缺 `--dialect mysql`/`emit-plan-db`、fallback 版本 0.1.1；`.githooks/pre-commit` 只跑 `moon check` 未用 `--deny-warn`。修：四文件 `git add --chmod=+x` → 100755；pack.py README/fallback 对齐 v0.1.6；钩子改 `moon check --deny-warn`。
- reported_by: openseek

### FIXED(2026-12-29T09:20:00Z / BUG-143)
- evidence: git ls-files -s 四文件 100755；pack.py 含 mysql 示例与 emit-plan-db；钩子 --deny-warn。全量门 fmt/check/test all(598/598/598/611)/build js+native/doctor 全绿。报告 reports/2026-12-29-combo-round1-report.md。

## BUG-144 [2026-12-29T09:35:00Z] [medium] FIXED
- summary: main 包 blackbox 测试布局告警（未来停生成黑盒测试）；strip_quotes Char 迭代缺 Unicode 回归锁
- detail: `adapters/cli/sqlite_ffi_test.native.mbt` 作为 blackbox 测试放在 executable main 包，`moon test` 持续告警 `Main packages will stop generating blackbox tests in a future release`；R286 把 `analyze/deps.mbt::strip_quotes` 改为 Char 迭代但仅 ASCII `a''b` 测试。修：git mv 为 `sqlite_ffi_wbtest.native.mbt`（whitebox），13 处 `@cli.sqlite_eval`/`@cli.run_eval` 改包内直呼；`analyze/deps_test.mbt` 新增 unicode 分区值回归锁（`label='中''文-é🙂'` → `中'文-é🙂`）。
- reported_by: openseek

### FIXED(2026-12-29T09:35:00Z / BUG-144)
- evidence: `moon test --target all` = wasm 599/wasm-gc 599/js 599/native 612 全绿且输出无 blackbox 布局告警；`moon fmt --check`/`moon check --deny-warn`/build js+native/doctor 全绿。报告 reports/2026-12-29-combo-round2-report.md。

## BUG-145 [2026-12-29T09:50:00Z] [medium] FIXED
- summary: USAGE lint/preflight 示例路径 `/tmp/lint_demo.vsql` 不存在且输出过期；v0.1.6 后 main/mooncakes 漂移；ignored 本地缓存残留
- detail: `USAGE.md` §5/§8 引用不存在的 `/tmp/lint_demo.vsql`，输出缺 `W_UNCOVERED_DEP` / `W_VAR_LINE_DEPRECATED` 与 preflight `sink: ...` 尾行；R287/R288 入库后未发布 0.1.7；`examples/realworld/scenario5-file-runtime/{_build,.mooncakes}` 与 `runtime/jvm/acceptance/{lib,build}` 残留。修：USAGE 改 `examples/demo_bad.vsql` 并补实跑输出；版本 0.1.7 全口径同步并发布（tag/mooncakes/消费验证/CI）；清理 ignored 缓存。
- reported_by: openseek

### FIXED(2026-12-29T09:50:00Z / BUG-145)
- evidence: USAGE 输出与 `moon run ... lint/preflight examples/demo_bad.vsql` 实测逐行一致；`moon test --target all` = wasm 599/wasm-gc 599/js 599/native 612 全绿、js release 599/599、doctor 0.1.7 all checks passed；发布与消费验证见 docs/acceptance/20261229.md §6。报告 reports/2026-12-29-combo-round3-report.md。

## BUG-146 [2026-12-29T10:15:00Z] [high] FIXED
- summary: run_dag_check.sh 注释称 js 权威却裸跑 moon test，preferred_target=wasm 导致只测 wasm（假绿）；验收计划清单停留 v0.1.6
- detail: `scripts/run_dag_check.sh` 第 6 行 `moon test` 无 `--target`；`moon.mod` `preferred_target = "wasm"` ⇒ 默认跑 wasm，注释承诺的 js 轴未执行。`docs/competition/vsql_contest_conservative_acceptance_plan.md` §五仍引用旧 run 52457042669 / 0.1.6 / 8d41b7d。修：脚本改 `moon test --target js`；计划清单更新 v0.1.7 证据（run 52495259870 / 52495682579、tag d88f31b、consumer 0.1.7、CHANGELOG 0.1.7）。
- reported_by: openseek

### FIXED(2026-12-29T10:15:00Z / BUG-146)
- evidence: 脚本第 6 行 `moon test --target js`；等价判据 `moon check --deny-warn` + `moon test --target js` 599/599 通过；全量 test --target all = 599/599/599/612 全绿。报告 reports/2026-12-29-combo-round4-report.md。

## BUG-147 [2026-12-29T10:25:00Z] [medium] FIXED
- summary: USAGE lint examples/daily_etl.vsql 示例输出过期，漏列两条 W_VAR_LINE_DEPRECATED
- detail: `USAGE.md` §5 只展示 `W:6 W_UNCOVERED_DEP`，实跑 `lint examples/daily_etl.vsql` 还输出 `W:1` / `W:2 W_VAR_LINE_DEPRECATED`（daily_etl 仍用行式 --@var）。修：按实跑补齐 3 行并说明来源。
- reported_by: openseek

### FIXED(2026-12-29T10:25:00Z / BUG-147)
- evidence: CLI 实跑输出与 USAGE 3 行逐行一致；fmt/check/test --target js 599/599 全绿。报告 reports/2026-12-29-combo-round5-report.md。

## BUG-148 [2026-12-29T10:45:00Z] [medium] FIXED
- summary: pack.py 分发 zip 缺 Apache-2.0 LICENSE；JS zip 无 manifest/SHA256；main 与 mooncakes 0.1.7 漂移
- detail: `scripts/pack.py::write_js_zip` 只写 cli.js/package.json/README-DEPLOY.md/examples/demo.vsql，Linux zip 同样缺 LICENSE；JS zip 无 manifest/SHA256（Linux zip 已有）。R290/R291 后 main 领先发布版。修：两个 zip 纳 LICENSE；JS zip 加 manifest.json（version/target/commit/sha256 覆盖 cli.js/package.json/README-DEPLOY.md/examples/demo.vsql/LICENSE）；README_JS 补许可证节；版本 0.1.8 全口径同步并打标 v0.1.8（mooncakes 0.1.8 后于 2026-12-31 发布，见 docs/acceptance/20261229.md §6）。本机无 python，pack.py 未本地执行。
- reported_by: openseek

### FIXED(2026-12-29T10:45:00Z / BUG-148)
- evidence: pack.py 改动静态核对（LICENSE/manifest/entry 哈希）；fmt/check/test --target all 599/599/599/612 全绿、js release 599/599、doctor 0.1.8；提交 c82589e + tag v0.1.8 已推送，CI run 52509874373 success；本地 workspace 消费验证 CONSUMER_API_OK SELECT 42; exit 0；mooncakes 0.1.8 于 2026-12-31 在 tag v0.1.8 工作树发布（Server 200 OK；moonc v1.0.0-rc3 复核全绿；moon add @0.1.8 消费验证通过）。见 docs/acceptance/20261229.md §6。报告 reports/2026-12-29-combo-round6-report.md。

## BUG-149 [2026-12-31T13:10:00Z] [critical] FIXED
- summary: runtime/jvm 验收源编译失败（JsonMiniTest 缺右括号 + JsonMini 包私有 + 嵌套用例数据错）
- detail: `runtime/jvm/acceptance/JsonMiniTest.java` 6 处 `check(...)` 缺右括号（31/35/41/51/52/61），且 `JsonMini` 为包私有导致默认包测试 10 处编译错误 → `run_all.ps1` 对 `acceptance/*.java` 全量 javac 必然失败，验收整体跑不起来；修复括号后首跑又因嵌套用例把对象当数组（`{"a":{"b":[...]}}` 强转 `List`）抛 ClassCastException。修：补括号、`JsonMini` 改 `public` + `parseObject` public、用例改 `{"a":[1,2,{"c":true}]}`。说明：此前文档“3 用例通过”记录系旧状态，当前仓库 HEAD 的验收源确实编不过。
- reported_by: openseek

### FIXED(2026-12-31T13:10:00Z / BUG-149)
- evidence: WSL Ubuntu 22.04 javac 17 全量编译 rc=0；`JsonMiniTest: pass=15 fail=0`、`PlanJsonTest: pass=26 fail=0`；`docs/acceptance/20261231-runtime-wsl.md`。

## BUG-150 [2026-12-31T13:10:00Z] [medium] FIXED
- summary: SparkExec 丢弃非数字字符串取值；evalViaCli 读 stdout 后再读 stderr 存在管道写满死锁风险
- detail: `SparkExec.parseSparkOutput` 只接受数字/负号开头行；实测 WSL Spark 3.5.1 `spark-sql -f` stdout 为每行一个裸值（`42`/`asia`/`NULL`/`hello world`，日志走 stderr ~1.1KB），`SELECT note` 的 `acceptance` 会被当噪音丢弃，违反与 JdbcExec 同契约（单列/NULL 跳过/limit 1000/逗号拼接）。修：非空且非 `NULL` 行即数据行（去行尾 CR），并补 `SparkAcceptance` 字符串列断言；`evalViaCli` 将 stderr 重定向到临时文件后再 waitFor/读取，消除死锁风险。
- reported_by: openseek

### FIXED(2026-12-31T13:10:00Z / BUG-150)
- evidence: WSL Spark 3.5.1 连续两跑 `eval-value=42 string=acceptance` / `SPARK_ACCEPTANCE_OK`；`docs/acceptance/20261231-runtime-wsl.md`。

## BUG-151 [2026-12-31T13:10:00Z] [medium] FIXED
- summary: Pg/MySQL 验收非幂等；SqlServer 验收忽略密码参数且脚本阻断 Windows 认证；VsqlRuntime 提示过期
- detail: `PgAcceptance`/`MysqlAcceptance` 用 `CREATE TABLE IF NOT EXISTS` + 无条件 INSERT，二次运行 `SELECT ... ORDER BY id` 会返回 `42,42`（README 却写“先 DROP 旧表”）；`SqlServerAcceptance` 头注释写 `[sa密码]` 但代码未读参数恒走 integratedSecurity，`run_all.ps1` 密码为空直接 continue 使 Windows 认证分支不可达；`VsqlRuntime.PENDING` 仍列已实现项。修：Pg/MySQL 改 DROP+CREATE 并支持 `VSQL_PG_URL`/`VSQL_MYSQL_URL`；SqlServer 传密码走 sa SQL 认证、不传走 Windows 认证并支持 `VSQL_SQLSERVER_URL`，脚本两分支均可走；Oracle 支持 `VSQL_ORACLE_URL`；`VsqlRuntime.PENDING` 改剩余 W8 项并更新类注释。
- reported_by: openseek

### FIXED(2026-12-31T13:10:00Z / BUG-151)
- evidence: WSL PG 14.25 连续两跑 `PG_ACCEPTANCE_OK`（幂等）；主机 PG 18.1 `PG_ACCEPTANCE_OK`；主机 Oracle @1521 `ORACLE_ACCEPTANCE_OK`；端到端 `VsqlRuntime --cli --file --exec-url` → `exec[1]> 42` exit 0。SQL Server 仅端口可达（sa 登录失败）未验证、MySQL 本机无服务未复跑，记录见 `docs/acceptance/20261231-runtime-wsl.md`。
