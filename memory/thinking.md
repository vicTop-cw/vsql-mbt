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
