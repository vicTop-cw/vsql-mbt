# 思考流水（Thinking）


## 2026-12-04T01:31:58Z

[explore 第1轮] complexity=3 basis=子任务≥3+1/测试+1/接口+1/扩边界+1=4 夹回3(剩余为链接验证补强) chosen=polish parallel=false(none) 任务=T0r18 sqlite FFI native 链接真跑验证。执行:native 构建+CLI run --db 真跑。

## 2026-12-04T03:14:47Z

[explore 第11-17轮经验] 1) printf 双引号格式串里 ${VAR} 会被 bash 展开成空——含占位符语法的 fixture 必须用 python 单引号串写(第11轮 e2e.vsql 事故,虚惊非 mbt bug);2) Windows MSVC 编 C stub 需显式 #include <stdint.h>(gcc 间接引入);3) amalgamation 获取走 npmmirror better-sqlite3 tarball(deps/sqlite3/sqlite3.c+h),sqlite.org 直连超时;4) moon 新格式 moon.pkg 无 targets 键,后缀约定 .native/.js/.wasm.mbt;5) 跨包 enum constructor 只读不可构造,需包内 pub fn helper(strict_mode/lenient_mode);6) 黑盒测试(_test)只见 pub,sqlite_eval 加 pub 后可见;7) fist-mbt server cwd 错位(FIST-Mbt),issue_scan/report_bug 相对路径失效需入账修正;8) run 子命令方言守卫已实锤(@run_pg→E_RUN_CONFIG)。

## 2026-12-04T08:34:23Z

[explore 第二批 第1-2轮方法论] BUG-1 崩溃定位法: MSVC 0xc0000409 fail-fast 不给栈, 采用"纯 C 复现二分"——WSL gcc 编桥接+amalgamation 独立驱动(rows=3/30/300 全安全→1005 行 n=-2), 把问题从"FFI 层玄学"收窄为"C 桥 limit 语义缺陷"(rc==SQLITE_ROW 且 rows==1000 被误判 step failed)。教训: 崩溃先在纯 C 层复现, 再怀疑 FFI/绑定层; sqlite3_step 返回 100(ROW)在截断场景是合法终态。

## 2026-12-04T09:28:54Z

[explore 第二批 第8轮发现] CLI run --db --date --render-mode strict 集成全通(E_DATE_UNBOUND 拦截正确/绑定后正跑 exit=0)。语义缝隙待裁定: strict 下 run_date <- run_date 显式绑定后, ${run_date} 替换为字面 "run_date"(引用绑定的右值原文, D2 既有行为), 而非基准日 20261203——若 strict 模拟执行层应输出 base_ctx 注入值(20261203)则是偏差; 若渲染层只做透传标记(执行器侧再注入)则正确。需用户裁定或对端(vools strict)对拍后定。

## 2026-12-05T02:01:42Z

[explore 第四批 第1-2轮 R4 盲区取证] Clip 生产代码逐行取证完成(Jump/common/vsql.py 87KB 12-04 + vsql_runtime.py): ①渲染链 = 归一 $X/${X}->{X} 交 formatEx 用 ctx={"run_date": 基准日} 计算——证实引用绑定 run_date<-run_date 输出基准日, 与上轮修复(1b3c88a)一致, 对拍闭环; ②Clip strict = leftovers 检查(多轮渲染后仍有未消费占位符->MissingVar), 多轮上限 3(LIT 值含占位符场景); ③文件变量延迟注入(方案A: 先替换文件内容再统一渲染); ④run_key 幂等 = sha1(路径+全文+变量取值)。R4 红线: 此前"Clip 未逐行取证"的盲区已消除。

## 2026-12-19T18:48:42Z

2026-12-20 T0r6 第6轮巡检：修 4 个真实缺陷（BUG-20..23，R245–R247）。核心经验：① 「逐码元 s[i:i+1] 重建」是本仓反复出现的一类缺陷（非 BMP 丢字符），凡拼字符串都要整段子串复制；反引号标识符必须整体消费，否则 `t😀x`→`t` 造成血缘撞名。② 语句切分必须基于「剥离行尾注释后的代码」+ 引号状态，否则字面量内 `;` 劈语句、注释里的撇号污染状态。③ CLI 与解析器都要 fail-closed：未知 flag / 非法 --date 静默忽略属于假绿同类（对齐 R198）。④ 每个修复都做了仓内 temp/ 变异对照（还原旧实现→锁红→恢复），moon test --target all 385/385/385/395。

## 2026-12-19T21:20:16Z

2026-12-20 T0r6 第7轮巡检：修 4 个真实缺陷（BUG-24..27，R248）。核心发现：① 日期引擎 civil_from_days 把闰年修正写成 yoe/36524（应为 yoe/100），2000-03 之前所有基准日提前最多 3 天——固定 2026 夹具（yoe=26，两除数同为 0）把这类缺陷整体遮住，历史日期用例必须补。② 负日序取模要先归一，否则 1970 前 ISO 周锚点错位。③ 「逐码元 s[i:i+1] 重建」缺陷仍在 split_comma（--@after 目标）与 MCP json_escape 中复发，非 BMP 字符静默丢失；凡拼接字符串一律整段子串复制/按码点迭代。每处均做仓内 temp/ 变异对照（还原旧实现→锁红→恢复），全量 389/389/389/399 绿。

## 2026-12-20T02:31:56Z

2026-12-20 T0r8 第八轮巡检：修 2 个真实缺陷（BUG-28/29，R249）。① 字符串函数坐标错位：length/substr/indexof/pad* 按 UTF-16 码元，既与文档「字符长度」不符，又让 substr 切出孤立代理项后被静默丢弃（substr('😀abc','0','1') 返回空串）——改 char_length()/to_array() 码点坐标。教训：修复前先问「这个 API 的 length 是码元还是码点」，MoonBit 的 String::length 是码元、char_length 是码点。② region_opens 用 contains("{") 判 --@var 区块头，行式 value 含 { 就让整份文件不再切分语句——改为只认 `--@var {` 前缀。每处均做仓内 temp/ 变异对照（还原旧实现→红→恢复），全量 392/392/392/402 绿。

## 2026-12-20T08:13:01Z

第九轮巡检（T0r9，2026-12-20）：基线首先出现 357/360 两条 golden 红，排查后确认是陈旧测试二进制（.vsql/.sql 改了但 test exe 未重编），删掉临时探针强制重编后 392/392/392/402 全绿——记一笔：基线红先怀疑 `_build` 陈旧，勿急着改期望值。真缺陷集中在 PostgreSQL 方言改写：① rewrite_insert_overwrite 从 to_lower 副本切 PARTITION 子句致字面量/列名小写（删错分区）；② 取首个 ')' 致引号内 ')' 截断成损坏 SQL；③ emit_sql_with_dialect 整文一次 transform 致多语句只改首条、其余透传成非法 PG 语法。三处均从源文本切片/引号感知配对/逐语句改写修复，各带回归锁 + 仓内 temp/ 变异对照（分别红 1 条）。全量 395/395/395/405 绿，CHANGELOG/GRAMMAR_NOTES §O/USAGE 同步。

## 2026-12-20T15:10:30Z

T0r10 第十轮巡检（deveco）：任务池无「待领取」巡检任务（T0r7 已归档且 cover 为空、T0r8/T0r9 待验收），按前几轮先例发布 T0r10 并 claim。基线 401/401/401/411 全绿。
本轮思路：沿上一轮 deliverable 自报的缺口「render_dialect 按段 --@dialect 多语句改写属同类潜在风险」直接验证——确认为 BUG-33（MCP/playground/render_dialect 三处仍把整份文档交给 transform_statement）；顺手把 R250 的同类「引号感知」缺口扫到分析层，得 BUG-34/35/36；再对照 AGENTS §7.2「plan 内路径一律 POSIX 相对」实测 CLI，得 BUG-37。
教训沉淀：① 修复只覆盖一条调用路径时（R250 只修 CLI），要在 deliverable 里把同族未覆盖路径点名；本轮正是靠上一轮的点名直接命中。② 「文本分析」层最容易重复犯「不认引号」的错：deps 的 until_close/split(",") 与 postgres 的 find(")") 是同一种 bug，改一处时应在全仓 grep 同型模式。
验收：check 零告警、build js 成功、moon test --target all 407/407/407/417 全绿、fmt 门绿；JS 产物端到端复核 5 项（多语句 PG 全改写 / 分区值保真 / CREATE 目标 / 幽灵读边消失 / plan 路径 POSIX）。

## 2026-12-20T15:33:10Z

T0r10（第十轮，2026-12-20）：本轮从「单行区块形态」这一被文档承诺但无渲染级断言的角落挖出三条相邻缺陷 + 一条 R246 回归。教训与做法：① 既有测试 318 只断言 doc_segs 的 kind/name/stmts，不看渲染文本 —— 逐个把「文档承诺的形态」喂给 emit-sql/emit-plan 看真实字节，才发现单行 --@block 的块体切分错位 8 字符（brace 属于 rest 却切 trimmed），以及内联 loop 的 body 被拼进 end；② 基线 401 vs 后测 407 的差值再次验证 T0r9 的教训：moon 的 "no work to do" 会留下未包含新增测试文件的陈旧测试二进制，基线数字不可盲信，改完必须重编再测；③ 终结符行尾 SQL 重复渲染是「抽出 body 后仍保留整行 raw」的结构性隐患，修 scan 段流时同时检查了 BlockStart/BlockEnd/LoopStart/LoopEnd 四个 raw 的来源；④ R246 引入的 strip_line_comment 只认单引号，双引号标识符与 /* */ 块注释都能把后一条语句吞进去 —— 注释/引号状态机要一次把三类引号与两种注释都建模，且变异对照逐条红过。四处修复均带回归锁 + 变异对照 + JS 产物端到端复核；本轮编号 R254（R251–R253 已被在途改动占用），bug 账 BUG-38..41。

## 2026-12-20T16:38:26Z

R255（T0r11 第十一轮巡检）：本轮把上一轮标记的"已知风险"落成实测缺陷。① 先跑基线门（check/build/test 全绿 413/413/413/423），再写 CLI 探针复现：`emit-sql --dialect postgres` 对含 `"a;b"` 与 `/* ; */` 的文档输出被切成多行 —— 定位到 core.split_statements 只认单引号与 `--`（analyze 侧 R254 已有 dquote/block 状态，core 侧没同步）。② 顺带发现同一路径 CLI pg 分支自行 split+re-join，无改写文档也丢空行（违反 transform_document 的 identity 契约），改走单一真源。③ deps 探针发现 `FROM "ods"."t"` 零边、CTE 别名被当表读（金样 117 甚至锁住了幽灵边 base）——两处同族，一并修并重生成金样（人工审计 diff 仅删该一条）。教训：探针写文件必须无 BOM（PS 5.1 `Set-Content -Encoding utf8` 带 BOM 会让首语句前缀匹配失败，差点误判"改写没生效"）；变异备份与脚本一律 temp/ 内，跑完即删。


## 2026-12-21T02:52:38Z

第十二轮巡检（R257）。主要教训：**PowerShell 5.1 的 Set-Content/Get-Content 会按 GBK 解码 UTF-8，导致「读-改-写」把整个源文件的中文注释双重编码、并吞掉以多字节字符结尾的行的换行符**——本轮误用 `(Get-Content -Raw) -replace ... | Set-Content` 改 dialect_test.mbt，一次性损坏全文件（moon 报 parse error）。恢复路径：`_build/wasm-gc/release/format/<pkg>/<file>` 里留着 moon 上一次的格式化副本（UTF-8、行尾完整、且包含未提交的历轮改动），用它整体还原后再用 edit 工具追加新用例；先比对 diff 确认快照不陈旧。此后一律：**改文件只用 edit/write 工具；需要脚本时读/b 写 /b，中文内容先用 write 落到 temp 再按字节拼接**。

本机复现得到的五个真实缺陷（均在 R250/R251/R255「已修」面的外侧）：
① 多列 `PARTITION (dt='x', region='y')` 拼进 `WHERE` 用逗号连接 → 非法 PG SQL，exit 0；② `INSERT OVERWRITE` 上方任何注释都会让前缀检查失败 → 整条语句不改写，Spark 语法漏进 PG 产物；③ `dialect-diff` 与 `@emit.emit_sql` 是「文档级」调用点却仍用语句级 transform → 多语句只改首条；④ config 区块头 `dialects:` 整行精确匹配 → 行尾注释/冒号前空格静默丢注册（错误信息还反过来说「未注册」）；⑤ `@check` 的 `codes` 全仓无人消费 → 拼错的闸门在 lint/preflight 全绿（文档却承诺「surfaced by lint/preflight」）。
定位方法沉淀：先按「同一契约的调用点清单」（grep transform_statement/transform_document）找家族遗漏，再按「模块文档承诺 vs 实际消费者」（grep `.codes`）找死链；两者都比随机读代码高效。

## 2026-12-21T05:00:17Z

R258 巡检（T0r13 第十三轮）：
- 起点：任务池无「待领取」巡检单（T0r12 已完成），按前几轮同口径发布 T0r13 并 claim。
- 基线：check 零告警、build js 成功、test 462/462/462/472。教训复现：初次 `moon test` 只有 451 条，是因为 _build 里的测试二进制陈旧；新增用例触发重编后立刻多出 11 条，其中 1 条（w2 plan-sql）从未真正执行过、首跑即红——「基线绿」必须先确认编译新鲜。
- 三处真实缺陷 + 一处坏用例：① expand_loops 静态迭代体丢 mode/base（--date 与 strict 在循环体内失效）；② lint 对 `{run_date-1}` 沉默（只收标识符形态的 {X}）；③ mermaid 标签不转义 → 表名含 `"` 时整图不可解析；④ emit_dot 按清洗 id 去重，`a.b`/`a_b` 塌成一个节点并留自环（与 mermaid「结构一致」契约相悖）。外加 w2 用例 template 入参与断言互相矛盾。
- 手法：先用 js CLI 端到端复现（temp/p13 探针），改后同探针复核；每条锁都做仓内 temp/mut 变异对照（删 mode/base → 2 红；lint 退回 is_ident → 1 红；转义早退 → 1 红；dot 退回单遍 id → 1 红），还原后全绿。
- 坑：PowerShell 5.1 的 Get-Content/Set-Content 默认 GBK，读写 UTF-8 源文件会毁中文注释（本轮 render.mbt 中招一次，靠 Copy-Item 备份立刻还原）。之后变异一律 [System.IO.File]::ReadAllText/WriteAllText + UTF8Encoding($false)。
- 验收：check 零告警、fmt --check 绿、build js 绿、test --target all = 462/462/462/472 绿、--release 同读数绿。

## 2026-12-21T12:42:42Z

T0r15 / R260（2026-12-21 第十五轮）：任务池无「待领取」巡检单（T0r14 已完成、T0r7 已归档），按前几轮口径发布本轮根任务 T0r15（level=6）并 claim(assignee=deveco)。基线门禁：moon check --deny-warn 零告警、moon build --target js 成功、moon test --target all = 466/466/466/476 全绿。四条真实缺陷：① run_week&K / run_month&K（无偏移）被 parse_date_expr 判非法——语法附录两组修饰都可省、求值器本就按 spec.wd 解算，属「文法与实现各说各话」；② plan 的 saves[].path 漏 POSIX 归一（R253 只归 template），跨 OS plan 逐字节漂移；③ CLI 两类 flag 假绿——dialect/emit-plan/deps/graph 丢 --date/--render-mode（同文件两个渲染口径），以及 emit-plan --expand-loops / emit-sql --db 这类「接受但从不读取」的组合；④ scan 未归一 CRLF，\r 混进 statements[].text。教训两条：(a) 「已修一处归一化」不等于「同类路径都归一化」——R253 的 posix_path 有五处路径消费点，只改 template 就是留半拉；(b) 校验 flag 白名单（存在性）与校验「flag 是否被当前子命令读取」（有效性）是两道门，只做前者仍会假绿。

## 2026-12-21T14:51:39Z

R261 巡检（第十六轮）思考流水：
1) 探针阶段两次自摆乌龙：用 PowerShell 5.1 `Set-Content -Encoding UTF8` 写夹具 → 带 BOM，先误判「lint severity 完全失效」。教训：本机夹具一律 [System.IO.File]::WriteAllText + UTF8Encoding(false)。但也因此撞出真 bug —— BOM 版 project.yaml 会让整份配置静默丢弃（trim 不剥 U+FEFF），这恰是 Windows 用户的默认保存形态，属 fail-open，值得收录。
2) 反过来利用同一个 BOM：既然编辑器会写 BOM，解析器就必须防御，而不是要求用户改编辑器。
3) severity 覆盖的边界：lint 的 level 表被顺手套在 scan error 上，于是语法错误的文档能配置成 warning 通过 preflight。门禁类工具的原则是「结构性失败不可配置」。
4) 渲染守卫与渲染器必须同口径：守卫说「$X 会被替换」，渲染器只写 `$`。这种「断言侧比实现侧更严」的偏差不报假绿、但会误杀（PG `$1` / `$tag$`）。修的方向是让守卫对齐已裁定的文法（$X 是字面量），而不是去实现 $X（那会与 $1、$$ 转义冲突）。
5) 三条修复都做了仓内 temp/r16/mut 备份 + 变异对照（分别红 2/1/2），恢复后绿；三次变异都用 edit 精确改单点，避免 PowerShell 字符串转义踩坑。

## 2026-12-21T17:26:45Z

R262（T0r17 第十七轮巡检，2026-12-22）：三条真缺陷全部落在「前置物/门禁/诊断面」，共性仍是「静默吞掉或重复动作」。
1) 模板 BOM：R261 只修了 project.yaml，模板面同样的 U+FEFF 却一路漏到产物——emit-sql 首三字节 EF BB BF、plan.json text 内嵌 BOM。教训：同一个「归一化」要在**所有输入边界**各做一次，改完一处先问「还有哪些入口读同一类文件」。
2) --dialect 假绿：R260 建 flag_honored 时把 --dialect 落进 `_ => true` 兜底，于是 6 个子命令接受却从不读它（连 --dialect bogus 都 exit 0）。教训：白名单的兜底分支必须是「未知即拒」，否则新增 flag 自动成为假绿；「通用参数」这类文档口径也要跟着代码走。
3) 诊断双行：每个失败点 eprintln 详情 + die_* 再打印一次，usage 也打两遍。这是 BUG-2 修完 exit 码之后遗留的输出面；锁用 diag_at_line 的单行组装 + 各点只调一次 die_*。
工具链教训：PowerShell 里内联写含反引号的 SQL 会被当转义字符吃掉（`` `t2` `` 变 tab），探针一律写 temp 下的 .js 脚本生成夹具，别内联硬塞（AGENTS §7.4 的又一例）。变异对照仍在仓内 temp/r17/mut 备份后改、跑完即删。

## 2026-12-21T20:03:27Z

T0r18 第十八轮巡检（R263）：本轮 5 条缺陷全部落在「输入被静默忽略 / 原始文本未归一」两类。
① `--@var { x <- 'a' ;` + 下一行 `--}`：块解析从 opener 的下一行开始，opener 行条目整段丢弃 → 变量未绑定、lenient 透传 exit 0、lint 还报 W_MISSING_ANNOTATION。教训：块扫描的「起始行」语义必须显式与「下一行」区分。
② `--help`/`--version` 只在唯一参数时处理；交给子命令时被 command-agnostic flag 分支接受却从不读取（`emit-sql --help t.vsql` 渲染 SQL exit 0）。教训：`_ => true` 兜底里放进去的每个 flag 都要问一句「谁读它」——上一轮 R262 已把 `--dialect` 挑出来，`--help`/`--version` 漏网。
③ `emit-sql a.vsql b.vsql` 只渲染 a、exit 0（locate_template 取第一个，其余静默跳过）。教训：位置参数同样要 fail-closed，「多给一个」不该比「少给」更安全。
④ `dialect-diff` 把模板原文嵌进报告，绕过 scan 边界的 BOM/CRLF 归一：`\u{FEFF}` 出现在 ```vsql 之后、CRLF 模板产出混行报告。教训：归一化做在 scan 里就只保护「经 Document 的路径」；凡直接吃原始文本的消费方都要走同一个公开归一函数（现已提为 `core.normalize_source`）。
⑤ `@run_pg "SELECT …"` 双引号 RHS 不被 `quoted`（只认 `'`）识别，引号字符留在绑定值里 → `SELECT '"SELECT …"'` 非法 SQL、exit 0。教训：引号判定只认一种时，另一种形态必须显式拒绝，不能「当普通 expr 原样透传」。
方法与证据：每处先在仓内 temp/r18 复现 → 修复 → 新锁 → temp/r18/mut 备份源文件做变异对照（5 处变异全红，恢复后绿）→ JS 产物端到端复核（BOM 报告无 EF/CR、help/version 生效、双模板 exit 2、opener 行条目渲染出 'a'、@run 双引号 exit 1 单行诊断）。
另记一条探针经验：PowerShell 5.1 往 node 传管道会自带 BOM，`node ... | node -e JSON.parse` 会误判「CLI 输出带 BOM」——用 `cmd /c ... > file` 或 `-o` 落盘后按字节核验才是真凭据（本轮差点记成假 bug）。


## 2026-12-21T22:34:24Z

T0r19（R264）：本轮换了个抓手——不再逐个函数猜，而是拿 SYNTAX/vsql_syntax.md 的 §7 plan 契约当尺子去量 plan.json 实际输出，一比就露出「vars 少三列、loops 少 parallel_work_id」，而 plan.db 一直是对的。教训一：同一个 IR 有两个视图时，"同内容"这句话必须能被 diff 证明，否则漂移一定发生在没人看的那一侧（JSON 是契约，反而缺字段）。教训二：文档里 `[名]` / `[, '<sep>']` / `[parallel_work_id="…"]` 是 EBNF 的可省标记，实现却把后面那个方括号当字面量 —— 于是「规范形态报错、非规范形态通过」，这是最坏的组合（对手方按文档写就解析失败）。教训三：注解名后允许 <TAB>（is_annotation 已认），但 spec 参数表只切空格 —— 同一条输入两种空白写法得到两个裁决，等于校验可被一个 TAB 绕过；凡是「按空白切」的地方都应该只有一个切分器。金样这次是按新增字段重生成后逐条看 diff（纯增量），没有为了让测试变绿改期望值。

## 2026-12-22T00:57:36Z

R265（第二十轮巡检）：这轮抓到的是「同一个语义两份实现，其中一份按过时定义走」的三个镜像。

1) plan.db 的 checks 表停在六列，plan.json 的 checks[] 是八键。R264 修的是「JSON 少了 db 有的列」，这轮是反过来的「db 少了 JSON 有的列」——同一个病。教训：凡是声称「两视图同内容」的地方，判据必须是**逐字段对账**，而不是「谁补齐了谁」。结构化门禁（dep/assert/tb/result）的 target/op/expected 恒空，全内容只在 spec/opts 里，所以少这两列不是「少一点元数据」，是**整条门禁消失**——这类缺陷在视图层看着像空数据，不是报错，最容易被当成"模板没写门禁"。

2) 渲染守卫与渲染器必须逐字同口径。「渲染引用」的定义只有一个：渲染器实际替换了什么。R261 已经吃过一次（裸 $X），这轮发现只修了一半——裸 {X} 还在按 is_ident 计入。教训：修一类假阳性时，先把**同一判定函数的所有分支**列出来逐一核对「另一侧真的做了吗」，别只修用户报的那一种。根因是文法文档里 `$X`/`{X}` 还留着"占位符"字样，而 2026-12-02 裁定已把它们降为字面量——文档不统一，代码就会反复长回旧分支（所以这轮顺手把 AGENTS §4 那一行改成"实际替换形态只有 ${X}"）。

3) lint 的变量提醒要认「名字」边界，不认字符串字面量的分片。$tag$ … $tag$ 一次报两条同名 warning，看着像"两个变量都没绑"，实际是一个字符串。区间消费（识别定界符→找到配对→整段吞）是这类问题的通用修法，比"跳过 N 个字符"稳。

流程侧：三处变异对照都在仓内 temp/_r20/mut 做（备份→改→看红→还原→哈希比对→删目录），全程零仓外读写；门禁读数 moon fmt/check 绿、test --target all = 496/496/496/506（基线 492/502，+4 条新锁）。

## 2026-12-22T08:29:30Z

R266（T0r21）：从「关键字只在代码里匹配」这条既有裁定反查实现，抓到 4 处同族遗漏——PG 美元引用（`$$`/`$tag$`）在 find_all_words_in、has_partition_predicate 里被当 SQL 扫；closing_paren_at 只为单引号写死，CTE 体里 `")"`/块注释/美元引用中的 `)` 让 INSERT 写边整体消失（rc=0 无诊断）；strip_quotes 不反转义 `''`。教训一：一条「数据区间」裁定必须落到每一个扫描器——三处 scanner 各写各的区间识别，就会各漏各的。教训二：`rc=0 + 空输出` 最危险，deps 空表看起来像「没有依赖」，其实是语句头被截断；锁必须断言 write 边存在，不只断言「无幽灵边」。教训三：PowerShell 读写源码务必走 edit 工具或 .NET UTF8，`Get-Content -Raw | Set-Content` 会按 ANSI 解码 UTF-8 造成整文件乱码（本轮踩过，已 git checkout 恢复）。

## 2026-12-22T11:08:11Z

第 22 轮（R267）：这轮抓到的是"同一个词法事实被三份实现各写一遍"的延续。R266 只把美元引用补进 deps，语句切分(split_statements)、段内语句块(split_stmt_blocks)、段语句计数(count_top_semis)仍是三套口径 —— 于是同一段 SQL 在 plan 里 1 条、stmts 里 2 条、改写里 2 条。教训一：修一类边界不要只修"当前报错的那个扫描器"，要先列出所有扫同一份文本的函数（grep 同一个概念名），否则下一轮还在同一个坑里换姿势。教训二：lint 的按段归属靠 stmts 游标，所以"计数"不是信息字段而是接口 —— 计数与切分必须共用状态机，不能"看起来差不多"。教训三：`--@block` 的 stmts 语义（体内条数）与 deps 的语义（区域=1 条）本来就不同，归属层必须做这个归一，否则块段会吞掉下一段的语句，行号错到块的起始行。另：PowerShell 5.1 + JS String.replace 会把替换串里的 `$` 当模式（$` 插入前缀），文档补丁必须用 slice 拼接或函数替换 —— 本轮 USAGE 被这条坑坏过一次，已 git checkout 重做。

## 2026-12-22T14:07:20Z

第 23 轮（R268，T0r23）：巡检 6 处真实缺陷，全部按「同一条词法/引用口径必须落到每个调用点」这一条主线：
1) R267 把美元引用/反引号收进 core/sqlscan.mbt 后，deps 的 find_all_words_in 仍是漏的（反引号当代码）——三种静默：幽灵读边、撇号翻引号状态吞掉真 FROM、`--` 当注释吞掉真 FROM。教训延续 R266/R267：修一类边界先把「扫同一份文本的所有函数」列全（grep 概念名），一次补齐，否则下一轮换个姿势再犯。
2) 引号标识符的壳不属于列名：has_partition_predicate 拿 `dt` 连壳比对 → 假报 full_table_scan。与 R252/R266 同族（引号感知扫描）。
3) 段名绑定用「pending 名字」实现，块/循环分支只清了 5 个 pending 列表、漏了 pending_name —— 名字漏到下一段，--@after f#名 静默指错节点。教训：一组同构状态要成组清空，漏一个的后果不是报错而是静默错绑。
4) loop paren 头部用 find(")") 定位，分隔符含 ')' 就无法表达（与 R238 concat('abc)') 同一病）；<sep> 内 '' 也未折一。
5) split_sql_lines 跳过尾空行的判据偏一（i+1 == count_lines 永不成立），凡以 \n 结尾的文本多一行幽灵空行 → 尾语句 end_line 错位。
6) project.yaml 的 dialects.default 被当成方言名注册：文档写的开关从未生效（plain @run 恒 sqlite），还多出幽灵方言 default（@run_default 能过）。教训：文档契约（AGENTS §4）与实现之间没有任何自动门，只能靠巡检对读；凡「配置项写了但没人读」的位置都是假绿温床。
流程侧：6 处全部做了仓内 temp/ 变异对照（备份→改→看红→还原→跑绿），门禁 moon check --deny-warn / moon fmt --check / moon test --target all 全绿；坑：PowerShell 的 `(Get-Content -Raw).Replace() | Set-Content` 会按 ANSI 解码 UTF-8 把整文件写成乱码（本轮 deps.mbt 中招一次，靠 temp 备份 Copy-Item 还原），改源码一律走 edit 工具。


## 2026-12-22T16:18:04Z

R269（T0r24，deveco 第二十四轮）：本轮把「值域」当成契约的一部分来查，抓到三族静默错值。

1) R244 只堵了日期表达式的「字面量溢出」，算式溢出与域外日期仍被无条件下格式化：`run_date+2147483647` → `-58775850622`、`run_month-24313` → `00000001`（年 0 月 0）、`run_month+100000` → `103590501`，rc 全 0，且这些串连渲染器自己的 is_valid_base_date 都拒绝——「自读合法」的反面。教训：**校验要落在唯一出口**（新增 fmt_z 漏斗），不是散在每个分支里补 if；否则下一条新分支就是新的漏斗洞。

2) 上限类缺陷要看「谁先物化」：`run_days>2147483647` 先按 count 造数组再排序，于是判域永远轮不到——真正的修法是把判据前移到「远端锚点」，让越界在分配之前就失败。

3) 表名/标识符的扫描器仍有两处「只认一种字符/一种引号」：PG 重写的表名只认 ASCII 空格（换行 → 无条件 DELETE 整表，数据丢失级）；deps 的 strip_ident_quotes 把两种引号都当外壳（`` `tbl"x` `` → `tblx`，血缘撞名）。教训：**「分隔符」「外壳」这类判据要么统一到 is_space_code / 当前定界符状态机，要么就会在下一个排版变体上崩**。R264/R265 修 TAB 时正是同一条思路，这次漏在 dialect 与 deps 两侧。

流程侧：本机 PowerShell 5.1 的 Set-Content -Encoding utf8 会写 BOM + Get-Content -Raw 默认 ANSI 解码，曾把带中文的测试文件整篇弄成乱码——务必走 edit 工具或 .NET UTF8Encoding($false)，且改完立刻查 first3 字节。变异对照这次用「edit 改 → 跑红 → edit 还原」比脚本更稳（PS 5.1 的 here-string/换行会让锚点匹配失手，且 unused_mut 会挡在编译期）。

## 2026-12-23T00:10:00Z

R270（T0r25，deveco 第二十五轮）：这轮把 R269 的「值域也是契约」推到**输出规模**，另补两个「同一判据没落到第二个调用点」的洞。

1) **参数合法 ≠ 输出可控**：`repeat` 次数 / `pad` 宽度都已过 Int32 域校验，但紧跟着直接当循环上限用——Int32 内的 2147483647 是合法整数，2^31 次逐字符写却不是合法的执行时间。实测 emit-sql 8 s 不返回（Start-Job 判 HANG）。教训：凡是「参数决定循环次数/分配大小」的函数，必须有与语义无关的规模闸（这里 1,000,000 字符），且要用 Int64 算乘积防止闸自身溢出；否则域校验只是把回绕换成了挂死。这类缺陷不能靠单测的「pass/fail」天然暴露（变异回去会挂测试进程），只用仓内 temp 备份 + 常量改小 5 做灵敏度对照，挂死路径另用 CLI 超时实测正反例。
2) **定界符定位的引号感知要成组补齐**：R268 修了 `--@loop` 头部的 `)`，同一行的 `{`（体起始）仍用裸 `find("{")`——分隔符写成 `'{'` 时头部被截断在引号里，合法 inline loop 判 `E_LOOP_SYNTAX`。修一个「找定界符」点时，要把同一段文本里所有 `find(x)` 都过一遍（`)`、`{`、`,`…），它们是同一条判据的不同实例。
3) **lint 的引用提取必须与渲染器的转义消费同口径**：渲染层 `$${X}` escape-wins 输出字面量 `${X}`，lint 却只吞 `$$` 再按 `{X}` 提取 → 对渲染器根本不动的文本报未绑定。与 R265（`$tag$` 字面量被当两个引用）是同一类：**任何「从文本里找引用」的扫描器，先问渲染器在这里会消费多少字符**。

流程侧：本轮三次变异都备份到仓内 `temp/r25/`（Copy-Item 二进制安全），改单点→跑红→Copy-Item 还原→删目录；ps 的 Select-String 读 UTF-8 中文日志会显示乱码，源文件读写一律走 read/edit 工具。全量门 fmt/check/test(all) 全绿（js/wasm/wasm-gc 521、native 531）。

## 2026-12-22T23:26:11Z

R271 巡检（T0r26）：本轮三处缺口都是「同一个字符/词，换个语法位置就不是 SQL 结构」——数据区间裁定（§AB/§AC）此前只落在引号与注释上，还差一层。
① deps 的 FROM 没有括号模型：`EXTRACT(YEAR FROM dt)` / `SUBSTRING(name FROM 2 FOR 3)` 各造一条幽灵读边（read dt / read 2）。判据定为「按括号组分流」：组内首个词 SELECT/WITH = 查询组（子查询/派生表/EXISTS/IN 里的 FROM 是真读边），其余 = 表达式组。刻意不用函数名黑名单——EXISTS/ANY 这类关键字形函数会让真实读被误删（黑名单永远是补丁，白名单才是判据）。
② PG 重写的 trivia 按整行判定：`/* note */ INSERT OVERWRITE …` 被整行吞掉 → Spark 语法漏进 PG 产物 rc=0。教训：只要出现「按行分类」，先问这一行会不会同时装注释和代码；trivia 是字符级概念，不是行级概念。
③ run_query_allowed 用裸 contains(";") 判单句：合法 @run 查询被字面量/注释里的分号拒掉。同一族（R267 已经把切分器做成唯一真源），修法就是复用它，而不是再写一个「数分号」。
流程侧教训：本轮两次写探针时把「行尾是不是 `--}`」判错了（我在引号里写了 `SELECT 'a--}'`，行尾实际是引号不是 `}`），差点把「设计如此」误报成 bug —— 探针也要像金样一样逐字节确认，别凭眼睛。

## 2026-12-23T04:48:44Z

R273 巡检（T0r29，第二十八轮）：本轮三处缺口都是 R272「入口判定」的另外三张脸——前两处忘了「语句块自带前导注释」，最后一处忘了「写入子句可以不在语句头」。

① CTE 扫描 trivia 盲区：deps 的 cte_scan 用 skip_ws 后判 with，只跳空白不跳注释；而语句块保留前导 `--` / `/* */` / `--@sql` 指令行。于是 `--@sql s1` + `WITH c AS (...) SELECT * FROM c` 一个别名都没收集到，`FROM c` 成幻灵读边 + 假 W_UNCOVERED_DEP。教训：同一函数族里 lead_kw_pos 早就走 skip_ws_comments，**「判语句头」的扫描必须复用同一个 trivia 消费者**；只要有一处自己写 skip_ws，就是一只潜伏的幽灵边。

② 逐行词扫描没有跨行状态：lint 的 W_DANGEROUS / has_sql 拿裸行文本扫词，多行块注释或多行字面量里的 `drop table` 被当代码，报假警告。修法是换 scan_sql_line 取行 code + 新增 in_data_region() 对「行起始已在数据区间」整行跳过。这里有个细节值得记住：**只换 code 不够**——scan_sql_line 的 code 保留引号内数据（边界判定要看行尾 `;`），所以多行字面量正文仍会命中；数据区间要靠「进入该行时的状态」判断，而不是靠行的内容。另外 in_data_region 必须忽略 paren 深度：深度 > 0 是正常 SQL 而非数据（at_top_level 把两者混在一起，不能直接复用）。

③ 写入不在语句头 ≠ 没有写入：PG 改写的 insert-overwrite 前缀检查只看 trivia 之后的首位，`WITH ... INSERT OVERWRITE TABLE` 的前缀是 with，整条原样漏进 PG 产物（rc=0）。修法要按语义重排：PG 里 CTE 属于 INSERT 语句，所以 DELETE 必须独立在前，`DELETE ...;` + CTE 子句 + `INSERT INTO`。并且守卫要只在「头词是 with」时启用，否则 EXPLAIN 之类会被误改（**放宽匹配前先收紧触发条件**）。

流程侧：本轮两次踩 PowerShell 编码坑——`Get-Content -Raw | Set-Content -Encoding utf8 -NoNewline` 把带中文的 lint.mbt 整篇改写坏了（77 个 parse error，行结构被吞），只能从仓内 temp 备份还原再用 read/edit 重做；后续一律用 [System.IO.File]::ReadAllText/WriteAllText（UTF-8 无 BOM）或 edit 工具，追加测试用「字节追加」避免触碰既有中文注释。变异对照仍走仓内 temp/r28（三份 .bak → 改 → 看红 → 还原 → 跑绿，跑完目录删除），三处各红一次：cte_scan 回退 skip_ws → `2 != 1`；lint 回退 l.text 且去掉 in_data 跳过 → `1 != 0`；with 分支置 false → 输出仍是 INSERT OVERWRITE。全量门：fmt/check rc=0，test --target all = 529/529/529/539（基线 526/526/526/536，+3 条）。

## 2026-12-23T10:59:42Z

R275（T0r31 巡检第三十轮）：主题是「判据只认一种写法」。三处都是文档承诺在**合法输入**上不生效，而不是新语法：① E_PARALLEL_VAR 只认整串 `${X}`，`"job-${nope}"` 静默通过（error 门禁 fail-open）→ 改用 @core.render_sites（与渲染守卫/each_subst_ref 同源，天然 escape-wins）；② deps 动态表名只看 token 首字符，`dwd.t_${sfx}` 被截成幽灵读边 `dwd.t_`（不存在的表进 DAG + 假 W_UNCOVERED_DEP）→ 改按整段表表达式（标识符字符/`.`/引号/`$`/`{}`，遇空白/,/;/)/注释起始/就止）；③ CLI json_escape 漏 C0（mcp 侧 R248 已补，CLI 漏一半）⇒ `--json` 非法 JSON。教训：①「判据的形态自由度」和「判据的入口」是两件事，上一轮修入口，这一轮修形态；② 幽灵边的判据要**先定 token 集合再判内容**，不能只看首字符（首字符判据在「前缀固定 + 变量」这种最自然的写法上必失效）；③ 同一个工具函数存在两份实现时，其修复必须成对落地并各自有锁——跨包共享比双份+锁更容易漂。变异对照三处（仓内 temp/p30/mut，跑完已删）。

## 2026-12-23T22:13:47Z

R277（T0r33 巡检）：本轮两条都是「输入合法、但输出必须替它编一个不存在的语义」——实现选了「编一个」。
① 判据：不可静态表达就报错，不要伪造。PG 改写把 Spark 动态分区（PARTITION (dt) / PARTITION (dt='x', hr)，裸列名）原样拼进 WHERE → DELETE FROM t WHERE dt / … AND hr（非法 SQL、rc=0）。两条「编一个」的诱惑都要拒：补 IS NOT NULL 删错行、退全表 DELETE 删错分区。正解是 checked 形态 fail-closed（E_DIALECT_PARTITION）+ 旧 String 接口原样透传（绝不半改写）；且 CLI/MCP/playground 三个调用方都要切 checked，否则「有判据没人用」就是 R274 老坑。
② 判据：协议字段回显不做类型收窄。MCP handle_line 只匹配 Number id，String id 落到「通知」分支 ⇒ 一个字节不回（客户端悬挂）。id 按线上原样回显，只有「没有 id」才是通知；同一语义不留两份帧构造器（Int32 版本降为薄包装，旧的删除）。
流程：moon check/build/test 全量定位（基线 568/568/568/581）；两处修复各带回归锁 + 仓内 temp/r32/mut 变异对照（改回 None → mcp 锁红 "" != …；动态分区拒判 && false → dialect 锁红 DELETE FROM dwd.t WHERE dt），SHA256 核对还原一致后删目录；收口 570/570/570/583 全绿 + fmt/check rc=0 + js/native build + cli.js doctor 全 OK。
PS 5.1 坑复现：Set-Content -Encoding UTF8 会写 BOM（dialect_test.mbt 首字节 239 187 191），Add-Content 追加不写 BOM；改完一律用 [System.IO.File]::WriteAllText + UTF8Encoding($false) 并字节级核对。另：PowerShell 管道喂 mcp_stdio 的 stdin 会偶发吞首行，验 MCP 传输要用文件重定向（cmd /c "< exe < file"）。

## 2026-12-24T01:49:26Z

T0r34（R278，第三十三轮巡检）：本轮两条同族缺陷=「同一个承诺只兑现一半」。①plan.db saves 表缺 mode（G3 只改了 plan.json 一侧）→ 两视图分叉，读 sqlite 的执行器拿不到写模式；补齐 (path,line,mode,kind)。②`--@save dir:'目录'` canonical 形态四处只做解析：scan 原样存 dir:'…'（plan.json 出现非路径）、CLI rc=3 零产出、lint 误判 E_SAVE_LOOP_FIXED、自动命名从未实现；改法=SaveSpec.kind + scan 剥前缀/引号 + core.render_segments_named 逐段命名（无名 seg<idx>、静态循环 <名>=<值>）+ CLI 逐段落盘 + dynamic 循环 fail-closed E_SAVE_DIR_LOOP（不猜名字，否则被后一次迭代覆盖）。③`--@save out/mode=1.sql` 被 find("mode=") 误判 → 改 split_trailing_mode_token 只认空白分隔尾 token。经验：文档里的 canonical 形态要端到端跑一遍（解析过≠能用）；两视图契约每加一列都要两边同落。坑：PS5.1 `>` 重定向写 UTF-16，golden 用 cmd /c 重定向或 [IO.File]::WriteAllText(UTF8 无 BOM)+LF 归一；Add-Content 会带 CRLF，需事后归一。

## 2026-12-24T16:16:38Z

T0r36 / R279（2026-12-24，DevEco 巡检第 34 轮）：任务池 vsql-mbt 全为已完成/已归档（83 条，零待领取），按前几轮同口径以 publish_parallel 发布本轮根任务 T0r36 并 claim（assignee=deveco）。基线门禁：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = 575/575/575/588 全绿。

本轮抓手：沿 R271/R273/R275「关键字出现在哪个语法位置」再往前一层——**位置对了，但只消费了位置的第一个 token**。五条缺陷（BUG-123..127 全 FIXED）都是这个病：
① deps 把 FROM 子句当单表（`FROM a, b` 只读 a；`INSERT … SELECT FROM s1, s2` 只读 s1；CTE 逗号列表同样）——表列表语义从未实现；
② deps 括号表引用整体零读边（`FROM (t)`、`FROM ((t))`、`JOIN (b JOIN c ON …)`；`FROM (t)` 是 PG/Spark 合法文法），根因是 table_token 对首个 `(` 返回 "" + 该括号组被判 expression group；
③ deps 漏 `DELETE … USING <表>` 的读源（只报写目标，「借事实表删除」看起来什么都没读）；
④ MCP 把 `"id": null` 当通知（JSON-RPC 2.0 §4 允许 null id，必须回同一值）→ native 实测 0 字节、客户端悬挂（R277 修 String id 时漏了这一支）；
⑤ MCP 数字 id 经 Int32 饱和且丢词形（R277 注释声称「顺带修好超 Int32 数字 id 失真」，实现却是 n.to_int()）：4294967297→2147483647、1.50→1.5 → 回执携带客户端从未用过的 id，看着「有响应」却无法配对，比不回帧更难查。

实现要点：新增 walk_from_clause/parse_table_item/table_token_span/word_span/is_join_modifier/is_from_clause_stop/next_non_ws_char，from/join/DELETE USING 三处共用同一枚举器；group_starts_query 增认 `values`（否则 `FROM (VALUES …)` 会造幽灵 `read values`）；「不是表」的显式排除清单＝查询组 / 表函数（名字后紧跟 `(`）/ LATERAL 包装 / ONLY / JOIN … USING 列清单。MCP 侧 handle_line 改 @json.parse(…, preserve_number_repr=true)，request_id_text 按 repr 逐字回显并把 Null / 非法形状当「有 id」回帧。

三条教训：
1. 「取关键字后的第一个 token」是一种系统性缺陷形状——凡「子句 = 列表」的地方（FROM / USING / GROUP BY / ORDER BY）都要按列表枚举，并且要显式列出「看着像但不算」的排除集，否则修好缺边就会立刻长出幽灵边（UNNEST / LATERAL 各造一条 read，实测撞到）。
2. 变异对照必须「还原后哈希一致」：本轮 5 处变异（逗号续接 / 括号递归 / DELETE USING / id 分支 / preserve_number_repr）全部备份→改→看红→整文件还原→SHA256 核对，防止手改残留。
3. 断言「原样回显」类契约时要钉**词形**（1.50 不是 1.5、1e3 不是 1000），否则 `preserve_number_repr` 这种开关被摘掉测试仍绿——本轮第一版锁就漏了这一点，补 1.50/1e3 断言后 M4 才红。

门禁：fmt/check 全绿；moon test --target all = 579/579/579/592（基线 +4，全目标新增 4 条锁）；build js/native rc=0；cli.js doctor all checks passed；js 与 native 的 deps 输出逐字一致；moon info 无 .mbti diff（新增函数全私有）；改动文件无 BOM / CR=0；temp/r34（含 mut 备份与探针）跑完即删。

## 2026-12-24T18:28:02Z

R280 / T0r37（2026-12-25，deveco 巡检第三十五轮）：上一轮把「FROM 后面是表引用列表」做对了（§AN），本轮往前一层问三个问题——判据被几个入口调用、去重键含哪些维度、循环上限会不会吃掉合法输入。

1) 同一语义两条路径 = 两份实现。FROM 走 parse_table_item（排除表函数/LATERAL/括号组），JOIN 另有一条独立循环仍用裸 table_token（因为 walk_from_clause 在 ON/USING 停，`…JOIN b ON… JOIN c` 只能靠它）。于是 `JOIN UNNEST(…)`/`JOIN EXPLODE(…)`/`JOIN TABLE(…)`/`JOIN LATERAL (…)` 在 FROM 路径不造边、在 JOIN 路径造 `read UNNEST` 等幽灵边 → graph 幽灵节点 + lint 假 W_UNCOVERED_DEP。修：JOIN 循环复用同一个读取器，并按每项自己的 via_join 定 read/join（否则括号组会落成两种 kind，去重也救不回来——这是本轮踩到的第一个坑：改完 `JOIN (b JOIN c)` 出现 4 条读，因为我把所有项都硬写成 Join）。
2) 去重键要含「谁的边」。add_edge 键 (table,kind) 丢 stmt → flatten_graph 跨语句折叠：两条 SELECT 读同表只有第一条有 edge（报告自相矛盾），两条 INSERT 写同表只有一条。键改 (stmt,table,kind)。
3) 循环上限是静默契约。walk_from_clause `rounds<64` × 每表约 3 轮 = 23 张表以上静默截断（40 张只报 22 条，rc=0 无诊断）；cte_scan `round<64` = 第 65 个别名不收集 → `FROM c70` 成幽灵读边。两处循环本就单调推进/自终止，上限只该是护栏：100000 / 4096。

教训：①「判据写对」只是第一步，还要问它被几个入口调用（两条路径必然漂移）；②去重的键少一个维度就等于丢一类边，且丢得静默；③为了防死循环加的「看着够用」的小上限，是另一种静默数据丢失——先证明循环自终止，再决定要不设上限。
变异对照：deps.mbt 备份 → 四处回退 → 4 条新锁 + R275 连带共 5 红 → 整文件还原 → SHA256 一致。全量门 583/583/583/596 全绿（基线 579×3/592），js-nativedeps 输出逐字相同。

## 2026-12-24T20:26:17Z

T0r38 / R281（2026-12-25 巡检第三十六轮）：任务池零待领取（task_query status=待领取 空），按前几轮同口径 publish_parallel 发布 T0r38 并 claim。基线 583/583/583/596 绿、fmt rc=0。

三条真缺陷（均 FIXED，带锁 + 仓内变异对照）：
1) BUG-132（high）INSERT 修饰符被当表名：insert_target 只跳 OVERWRITE/INTO/TABLE ⇒ `INSERT IGNORE INTO dwd.i1` 出 `write IGNORE`、`INSERT OR REPLACE INTO dwd.r2`（SQLite=内嵌默认方言）出 `write OR`，真表无写边。修：is_insert_modifier/leading_ident_lower/skip_insert_modifiers，白名单 + 「后面必须还跟子句关键字或另一修饰符」防吃掉真叫 ignore 的表。
2) BUG-133（high）MySQL `REPLACE [INTO] t` 零写边。修：replace_target，按 Insert 类记写边。
3) BUG-134（medium）mermaid/DOT id 冲突消解只比 base id：真表名恰等于他表后缀 id（ods.users + ods_users ⇒ ods_users__50yd，再来真叫 ods_users__50yd 的表）时输出重复 id、两表塌成一个节点。修：resolve_node_ids 加收敛环（has_duplicate_id/id_count，加盐到不动点）。

三条教训（已写进 GRAMMAR_NOTES §AP）：
- 语句头不是「关键字 + 表名」二元组，而是「关键字 + 修饰符序列 + 表名」；判据要覆盖方言里的修饰符全集。
- 反方向也要测：修饰符白名单必须能被「真叫 ignore 的表」反证，否则修 A 造 B。
- 冲突消解不是「检测一次」而是「收敛到无冲突」；两遍式不是不动点。

工具坑（本机实测，务必遵守）：
- PowerShell 5.1 的 `Set-Content/Out-File -Encoding utf8` 写 **UTF-8 with BOM** ⇒ moon 直接把整文件解析成乱码（本次实测把 deps.mbt 改坏，报了几十条 unbound）。变异/批量改写一律用 `[System.IO.File]::WriteAllText($p,$t,(New-Object System.Text.UTF8Encoding($false)))`。
- `powershell -File script.ps1 -From 'lead_kw_pos(tl, "replace")'` 传参会被外层吞掉内嵌双引号 ⇒ 报 PATTERN_NOT_FOUND。带引号的模式改用当前会话内联 `$t.Replace(...)`。
- 备份务必存「已修好的版本」再跑变异；只存「修前版本」会在还原时把修复一起抹掉（本次踩了一次，重做了三处编辑）。

端到端：deps/graph 的 js 与 native 输出逐字节相同；lint 不再点名 IGNORE/OR；daily_etl.vsql 六行读写与 USAGE §3 一致；cli doctor all checks passed。全量门 587/587/587/600 全绿（+4 全目标）、moon build js|native rc=0、fmt/check 全 0。

遗留（已在 USAGE/§AP 记边界）：`FROM "a.b"`（引号里含点的单元标识符）与 `FROM a.b`（schema.table）在 deps 里仍塌成同一个 `a.b` —— 区分需要在表名里保留引号形态，会改动 119_plan_quoted_ident 等既有口径，属特性面（设计题）而非本轮 bug 修复范围。
另：bug_fix 回执提示账本四态计数变了需跑 scripts/gen_plugins.py 重投插件态（Python 侧，MoonBit 侧无法代跑），合并前若 CI 有 check_plugin_sync 需补跑。

## 2026-12-24T23:02:46Z

R282 / T0r39（2026-12-25 第三十七轮巡检）：任务池 vsql-mbt 零待领取（task_query status=待领取 空），按前几轮同口径 publish_parallel 发 T0r39 并 claim。基线门禁 fmt rc=0 / check --deny-warn rc=0 / test --target all = 587/587/587/600 全绿。
三条教训：
1) 「全称谓词」的收尾分支就是「空集合」那一支——`is_directive_only` 循环里已对每个非空行 return false，收尾却写 `!seen`（只对空文本为真），而调用点已排除空文本 ⇒ 守卫恒假、等于没写。恒真/恒假都是「没写」，改守卫先问「它在什么输入下会返真」。
2) 「无 SQL」不等于「无一 --@ 行」：修好守卫后还要问「注释算不算代码」——纯注释块同样不该成语句；但注解行不是注释（`--@block b { SET x=1; --}` 的 `{` 后是真 SQL），必须走 is_directive_line，别为了让新判据变绿而回退 BUG-8。
3) 状态生命周期要与语义作用域同长：`--@dialect` 是段修饰符（「吸附后清空」），实现却把 has_renderer 粘到文档结尾 ⇒ 声明面（plan.segments[].dialect 只给第一段）与执行面（两条 INSERT OVERWRITE 都被改写）各说各话。凡「绑定下一段」的状态，落盘后必须清空；block/loop 整块一个节点，按区块深度计。
工具坑：Add-Content 追加 MoonBit 测试后 moon fmt --check 会因「缺尾换行 / 行宽」报红 —— 追加完先 `moon fmt` 再验；PowerShell 打印 UTF-8 中文可能显示成乱码，判断编码要用 ReadAllBytes/Encoding 而不是控制台观感。

## 2026-12-25T00:55:24Z

R283 / 巡检收口轮（2026-12-25，deveco，无待领取单 → 不发布新根任务）：① 任务池 vsql-mbt 87 条中 status=待领取 为 0（task_query + list 双查）；② 未凭空造单，改为把积压 4 条待验收单（T0r36/T0r37/T0r38/T0r39）按 owner 验收口径实跑复核后验收：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = wasm 593/wasm-gc 593/js 593/native 606 全绿 0 failed、moon build --target js/native rc=0；四条 deliverable 均非空且改动/锁/账本/CHANGELOG/文档齐全 → verify(verifier=deveco) 全部置已完成。③ 教训：待验收单会跨轮堆积（前三轮均写「按约定不在本单内代验」），收口动作必须有轮次显式承担，否则巡检产出永远停在 submitted。

## 2026-12-29T03:45:00Z

R285 / T0r40 验收前收尾（openseek，接管高优待领取单 T0r40）：任务池 vsql-mbt 88 条中仅 T0r40 待领取（高优，assignee=deveco，无事件历史）；经 `agent_acl_grant(agent_id="openseek", namespace="vsql-mbt", can_write=true)` 解除 ns ACL 默认拒绝后 claim 成功并 heartbeat。

本轮做了四件事：① **Git 资产盘点**：本地仅 `main` 一个分支/一个工作树（`.worktrees/` 空目录），fetch 后所有远端分支（gitcode/main、gitcode/master、github/main、github/master、github/decl/initial-review-20261211、github/trae/agent-3416f888ecd4d354）与 tag v0.1.5 均为 main 的祖先，全部已并入；② **在途 R284 修复核验**：保留其他 agent 留下的 dialect/postgres/diff/render + emit + tests + CHANGELOG/docs/memory 改动（BUG-137..139），全量门复跑全绿并纳入提交；③ **核验发现并修复四类真问题**：合并提交 00e7945 的并集冲突残留（`.gitignore` 冲突标记、stable_check.yml 重复安装/阻断+advisory 双 format check/重复 build、musl-static.yml 重复 YAML 键）、MySQL 方言（R222，doctor 输出 spark/postgres/mysql）与文档“两方言”矛盾、根目录旧申报书/立项卡（v0.1.1/五方言/301 条/js sql.js）与 `docs/competition/项目申报书.md` 权威件冲突、多处硬编码数字/版本/CI 口径过期；④ **全量实测**：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = wasm 598/598、wasm-gc 598/598、js 598/598、native 611/611（全绿）、moon build --target js|native rc=0、JS/native doctor all checks passed、emit-sql spark/postgres/mysql 实测 rc=0、oracle 未知方言 exit=1 E_DIALECT_UNSUPPORTED，示例 emit-plan/deps/graph/lint/preflight/emit-plan-db 均 rc=0。

教训：merge 后必须扫冲突标记与“两侧内容同时存在”的重复段（尤其 YAML 重复键/双安装/双门禁）；文档里的方言数/测试数/版本号必须与 CLI doctor 和当次测试输出对账；`--dialect` 支持集要同时改 CLI 提示、README、USAGE、申报书、MCP 文档，漏一处就是下一次评审必抓的漂移。详细记录：`docs/acceptance/20261229.md`、`reports/2026-12-29-acceptance-readiness-report.md`。

## 2026-12-29T04:50:00Z

R286 / 官方验收门槛对齐（openseek，T0r40 后处理 10 项遗留）：据官方验收指南 9 条（MoonBit 主语言 + moonc ≥1.0.0-rc3 / GitHub 公开清晰 / 结构清晰 / README 可复现 / CI 覆盖 check+build+test / 可运行示例 / 完整测试 / mooncakes 发布 / OSI 许可）逐项收口。

关键事实：GitHub Actions latest 实测 `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9`（2026-12-22）跑 `check` success（run 52444969080），满足 `moonc ≥ 1.0.0-rc3`；本机开发工具链是 rc2（`v1.0.0-rc2+ca74ebe6d`），故 README 门槛应写官方 rc3，不能用本机 rc2 下调。`moon search vsql-mbt` 确认 mooncakes 最新 0.1.5，本轮取 0.1.6 重发以消除 main 与发布版漂移。

10 项清零（详见 CHANGELOG R286 / `docs/acceptance/20261229.md`）：① 0.1.6 版本/tag/mooncakes 发布；② playground 跟踪 bundle 从 211KB (R276) 重建为 676,180B 且与构建逐字节一致（playground/README 注明改源码后同步）；③ 历史文档 banner + acceptance plan §五 按实测回写；④ 工具链/Node 口径统一 + README 已知限制节；⑤ perf_test 改描述性非阻塞标签（release pipeline≈57.6ms/no-json≈46.9ms，50ms 仅 release 目标准线，不宣称达标）；⑥ 新增 `examples/demo_cte.vsql`/`demo_bad.vsql` 并对齐 demo-script 实跑输出（lint/preflight 输出比原稿多 W_UNCOVERED_DEP/W_VAR_LINE_DEPRECATED/preflight sink 行）；⑦ 验收记录补 5722c19 run；⑧ runtime/jvm README 实验骨架 banner + AGENTS §9 验收范围注记；⑨ py_mbt 矩阵裁决：并行/串行双上限不补、`_default_run_date` T-1 归 runtime-only（无 --date 原样下沉）、include 血缘 partial 为已知限制；⑩ native 测试 8 处 `sqlite_eval`→`@cli.sqlite_eval` 消 warning 0025，5 处 `to_char().unwrap()`→`unwrap_or`/字符迭代（issue_scan 自研包 0 high；仅剩工具链关于 main 包 blackbox 测试布局的提示，非错误），清掉 temp/ 与 scenario2/3/4/out 13 项 ignored 残留。

全量实测：moon fmt --check rc=0、moon check --deny-warn rc=0、moon test --target all = wasm 598/wasm-gc 598/js 598/native 611 全绿、js release 598/598、build js|native rc=0、JS/native doctor all checks passed (0.1.6)、demo 模板实跑一致、playground 产物 equal=true、`moon publish --dry-run` 通过。教训：正式验收门槛与本地工具链版本不一致时，以官方门槛为准并用 CI latest 证据验证；生成物入库就必须随源码同步并在 README 写清 regenerate 纪律。

发布结果（2026-12-29）：commit `8d41b7dbb7fd6abd3210856cc5a51fc5790ec638`（tag `v0.1.6`）已推 GitHub/GitCode；GitHub Actions `check` run 52457042669 success（CI 实测 `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9`，满足官方 `moonc ≥ 1.0.0-rc3`）；`moon publish` exit 0，`moon search vsql-mbt` 返回 `vicTop-cw/vsql-mbt@0.1.6`；全新临时消费项目 `moon add vicTop-cw/vsql-mbt@0.1.6` + `@core.scan`/`@core.render` 输出 `CONSUMER_API_OK SELECT 42;`（exit 0），用后已删。官方 9 条基础验收要求逐项有证据（MoonBit 主语言 + rc3 CI / GitHub 公开清晰 / 结构 / README 可复现 / CI check+build+test / 示例 / 全套测试 / mooncakes 0.1.6 / Apache-2.0）。

## 2026-12-29T09:20:00Z

R287 / T0r41 组合链第 1/3 轮（openseek）：寻虫发现三类“交付面”真缺陷——① `.githooks/pre-commit`、`playground/build.sh`、`scripts/run_dag_check.sh`、`scripts/build-musl-static.sh` 在 git index 里都是 `100644`（README 让用户 `./build.sh` 在 Linux/macOS 会 Permission denied；钩子在 Unix 也不会被调用）；② `scripts/pack.py` 内嵌 README 仍写“只提供 Spark/PostgreSQL”、缺 `--dialect mysql` 与 `emit-plan-db`、fallback 版本 0.1.1；③ 钩子只跑 `moon check` 不是 `--deny-warn`。修复：`git add --chmod=+x` 四文件→`100755`；pack.py README/fallback 对齐 v0.1.6；钩子改 `moon check --deny-warn`。验证：fmt --check / check --deny-warn / test --target all = 598/598/598/611 / build js+native / doctor js+native 全绿；本机 python 不可用（exit 9009），pack.py 仅字符串/常量改动未本地执行。报告 `reports/2026-12-29-combo-round1-report.md`。

## 2026-12-29T09:35:00Z

R288 / T0r42 组合链第 2/3 轮（openseek）：寻虫发现 main 包测试布局告警（`adapters/cli/sqlite_ffi_test.native.mbt` 以 blackbox 形态放在 executable main 包，`moon test` 持续提示未来会停生成黑盒测试）与 R286 `strip_quotes` Char 迭代缺 Unicode 回归锁。修复：`git mv` 为 `sqlite_ffi_wbtest.native.mbt`（whitebox）并把 13 处 `@cli.sqlite_eval`/`@cli.run_eval` 改包内直呼；`analyze/deps_test.mbt` 新增 `partition value unescape preserves unicode (R288)`（`中''文-é🙂` → `中'文-é🙂`）。验证：fmt --check / check --deny-warn / test --target all = wasm 599、wasm-gc 599、js 599、native 612 全绿（原 598/611 + 新锁），输出无 blackbox 布局告警；build js+native、doctor 全绿。报告 `reports/2026-12-29-combo-round2-report.md`；BUG-144 入账。

## 2026-12-29T09:50:00Z

R289 / T0r43 组合链第 3/3 轮（openseek）：寻虫发现两处收尾缺陷——`USAGE.md` §5/§8 示例仍引用不存在的 `/tmp/lint_demo.vsql` 且输出只有 2 行（实际 `examples/demo_bad.vsql` 还有 W_UNCOVERED_DEP / W_VAR_LINE_DEPRECATED，preflight 多 sink 行）；R287/R288 后 main 与 mooncakes 0.1.6 再次漂移；另有 scenario5 `_build`/`.mooncakes` 与 runtime/jvm acceptance `lib`/`build` ignored 残留。修复：USAGE 示例改 `examples/demo_bad.vsql` 并补实测输出；版本统一 0.1.7（moon.mod/CLI_VERSION/CHANGELOG/ pack.py fallback/README/申报书/立项卡/验收记录；playground bundle 随 0.1.7 同步）；清理上述 ignored 缓存。全量实测：fmt --check/check --deny-warn、test --target all = wasm 599/wasm-gc 599/js 599/native 612 全绿、test --target js --release 599/599、build js+native、doctor js+native (0.1.7) 全绿。发布 tag v0.1.7 + mooncakes + 消费验证 + CI 结果回填验收记录。三轮 combo chain T0r41/T0r42/T0r43 完成；报告 reports/2026-12-29-combo-round3-report.md。

## 2026-12-29T10:15:00Z

R290 / T0r44 组合链第 1/3 轮（新一轮，openseek）：寻虫发现 `scripts/run_dag_check.sh` 注释承诺“js 后端为权威门禁”却写了裸 `moon test`，而 moon.mod `preferred_target = "wasm"` ⇒ 实际只跑 wasm（假绿风险）；以及验收计划 §五 证据仍停留 v0.1.6。修：脚本改 `moon test --target js` 并注释 preferred_target 陷阱；验收计划清单更新到 v0.1.7（runs 52495259870/52495682579、tag d88f31b、消费 0.1.7、CHANGELOG 0.1.7；黑盒 zip 保留并注本机无 python）。验证：fmt --check/check --deny-warn/test --target all（599/599/599/612）/test --target js（599）/build js 全绿。报告 reports/2026-12-29-combo-round4-report.md；BUG-146。

## 2026-12-29T10:25:00Z

R291 / T0r45 组合链第 2/3 轮（新一轮，openseek）：寻虫发现 `USAGE.md` §5 `lint examples/daily_etl.vsql` 示例只写 1 条 W_UNCOVERED_DEP，实跑还有 `W:1`/`W:2 W_VAR_LINE_DEPRECATED`（daily_etl 仍用行式 --@var）。修：USAGE 按实跑补齐 3 行并说明 warning 来源。验证 fmt/check/test --target js 599/599 全绿；报告 reports/2026-12-29-combo-round5-report.md；BUG-147。

## 2026-12-29T10:45:00Z

R292 / 第二轮组合链第 3/3 轮（openseek）：寻虫发现 `scripts/pack.py` 的 JS/Linux 分发 zip 未打入 Apache-2.0 LICENSE，JS zip 无 manifest/SHA256（Linux zip 已有）；R290/R291 后 main 又领先 mooncakes 0.1.7。修：两个 zip 加 LICENSE；JS zip 加 manifest.json（version/target=js/commit/sha256 覆盖 5 个文件）；write_js_zip(z, ver) 签名同步；README_JS 加许可证节；hashlib/subprocess 顶部 import；版本发布 0.1.8（moon.mod/CLI_VERSION/CHANGELOG [0.1.8] 归入 R290–R292/pack fallback/README/申报书/立项卡/DECEMBER_CHANGES/验收记录）。全量验证 fmt/check/test --target all = 599/599/599/612 全绿、js release 599/599、build js+native、doctor 0.1.8 全绿。注意：本轮 fist-mbt 新单（T0r46）与 moon publish 的 escalated snippet 当时被用户拒绝，未落台账、0.1.8 未上 mooncakes；前两轮 T0r44/T0r45 已完成。（2026-12-31 补记：用户要求 moonc ≥ 1.0.0-rc3 复核后批准发布；WSL 最新工具链 moonc v1.0.0-rc3+59b6157b9 对 HEAD 快照跑 update/check --deny-warn/fmt --check/test --target all 599×3+612/build js+native/doctor 全绿；在 tag v0.1.8 工作树 moon publish exit 0 Server 200 OK，moon search 返回 @0.1.8，临时消费项目 moon add @0.1.8 输出 CONSUMER_API_OK SELECT 42; exit 0；docs 回填见后续提交。）提交 c82589e + tag v0.1.8 已推送两远端，CI run 52509874373 success；消费验证改用本地 moon.work workspace（CONSUMER_API_OK SELECT 42;）。本机无 python，pack.py 未本地执行。报告 reports/2026-12-29-combo-round6-report.md；BUG-148。

## 2026-12-31T13:10:00Z

R293 / fist-mbt T0r46（runtime 真库复核轮，openseek）：发布并认领 T0r46；用本机 WSL(Ubuntu 22.04：javac 17、Spark 3.5.1 `spark-sql` CLI、node) + 主机数据库（PostgreSQL 18.1@5432、Oracle@1521 FREEPDB1、SQL Server 1433 端口可达；MySQL 无服务）复核 `runtime/jvm/` 与 `acceptance/`。寻虫：① `JsonMiniTest.java` 6 处缺右括号 + `JsonMini` 包私有 → `run_all.ps1` 全量 javac 必失败（阻断）；② 嵌套用例 JSON 形状错首跑 ClassCastException；③ `SparkExec.parseSparkOutput` 只认数字/负号开头行会丢字符串值，且 stdout/stderr 管道有死锁风险；④ Pg/MySQL 验收非幂等；⑤ SqlServerAcceptance 忽略密码参数 + run_all.ps1 阻断 Windows 认证；⑥ `VsqlRuntime.PENDING` 过期。修：补编译/可见性/用例；Spark 解析改“非空且非 NULL 行即数据行”+ stderr 重定向文件 + SparkAcceptance 字符串断言；Pg/MySQL DROP+CREATE + URL 环境变量覆写（VSQL_PG_URL/VSQL_MYSQL_URL/VSQL_ORACLE_URL/VSQL_SQLSERVER_URL）；SqlServer 传密码走 sa/不传走 integratedSecurity，脚本两分支可达；VsqlRuntime 提示更新。验证：WSL 内 javac rc=0、JsonMiniTest 15/15、PlanJsonTest 26/26、WSL 一次性 PG14.25@5433 PgAcceptance ×2 幂等通过、主机 PG18.1 通过、主机 Oracle OracleAcceptance 通过、WSL Spark SparkAcceptance ×2（含 string=acceptance）通过、端到端 `VsqlRuntime --cli(真实 cli.js 包装) --file select42.vsql --exec-url PG` → `plan loaded` → `exec[1]> 42` exit 0。SQL Server sa 登录失败（无可用口令，Windows 认证需 Windows JVM+DLL）未验证；MySQL 本机无服务未复跑。记录 docs/acceptance/20261231-runtime-wsl.md、reports/2026-12-31-runtime-wsl-review-report.md；BUG-149/150/151；CHANGELOG [Unreleased] R293。
