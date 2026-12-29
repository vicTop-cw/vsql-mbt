# docs/py_mbt_feature_matrix_20261223.md — M1 Python vsql → MoonBit 特性矩阵

> 状态：**M1 特性矩阵初版**（T0r32 PY_MBT_VSQL_SYNC_20261223 第 1 批）——
> 只读对账文档，不改代码。M4 按本矩阵分批补缺口。
> 基线：Python 真源 `D:/work/Clip/Jump/common/vsql.py`（102420B，08217278f7d7，12-21）
> vs vsql-mbt（MoonBit 编译期前端，HEAD 570d2c3 后，js 555/555）。
> 分类口径（T0r32 定义）：**already** 已对齐 / **partial** 部分对齐 /
> **missing-compile-time** 编译期缺口（M4 建单）/ **runtime-only-out-of-scope**
> 运行期特性越界不做 / **needs-fixture** 需 M3 fixture 才能判定。

## 0. 两侧总览

| 维度 | Python vsql.py | vsql-mbt |
|---|---|---|
| 体量 | 102420B，43 顶层类/函数 | 7425+ 行（core 344/contract→core 判定/analyze/emit/dialect/adapters） |
| 注解 | `--@var/--@check/--@sql/--@save/--@sink/--@transform/--@loop/--@after/--@block/--@dialect/--@depgate/--@resgate/--@render/--@include/--@endloop` | 同 15 个（scan.mbt is_annotation 白名单逐一对上） |
| 错误码 | ~24+（E_AFTER_*/E_BLOCK_*/E_CYCLE/E_DANGLING_MODIFIER/E_DATE_*/E_DIALECT_BLOCK/E_DIALECT_RUNTIME/E_DIALECT_SYNTAX/E_HDR/E_LOOP_*/E_NO_NODE…） | **66**（更细分：E_VAR_* 9 码/E_CHECK_* 4 码/E_BLOCK_* 6 码…） |
| CLI | run_vsql + main（--check/--date/--dry-run/--only） | 11 子命令（emit-sql/emit-plan/emit-plan-db/deps/graph/lint/dialect/dialect-diff/doctor/preflight/run） |
| 方言 | spark/pg(/postgres)/mysql/oracle（_dialect_conn 真连接） | spark/postgres/pg/mysql/oracle/sqlite（纯改写，sqlite 只读） |
| 定位 | 编译+运行混合（compile_text→Job→run_vsql 真执行） | 纯编译期（no executor/no DB 连接，T0r32 边界一致） |

## 1. 注解文法（维度 1/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| 15 注解白名单 | **already** | scan.mbt is_annotation 分支 1:1（@after/@block/@check/@depgate/@dialect/@endloop/@include/@loop/@render/@resgate/@save/@sink/@sql/@transform/@var） |
| 未知注解透传 | **already** | Python Raw 透传 ↔ vsql-mbt Raw 逐字保留（core_test 746「--@etl 已删除:按未知注解 Raw 透传」） |
| 注解行内位置无关 | **already** | R244 BUG-16 修复：三 helper 统一从 index 0 起扫（cli_wbtest「R244: leading value flags are honored」） |

## 2. 变量与日期（维度 2/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| 块式 var `{ name <- 'v'; }` | **already** | T0r3 金样迁移 76 文件/84 vars 块式化（W_VAR_LINE_DEPRECATED 行式判 warning） |
| `{run_date}`/`{run_date_std}` 双形态 | **already** | G4 对账（f3afde2）：run_date_std→2026-11-28 / run_date→20261128；fmt_date std 分支 |
| `{run_date±N}` 偏移 | **already** | R244 BUG-19：parse_int_checked 溢出拒（datefmt_test「overflowing offset/count is rejected」） |
| run_* 家族（week/month/day/begin/end/plural） | **already** | datefmt DateKind 10 变体（DDate/DDay/DWeek/DMonth/DWeekBegin/DWeekEnd…）+ looks_like stems 12 |
| 未知变量原样保留 | **already** | G4 对账 + core_test「substitute undefined var passes through (双 ctx)」 |
| Python `_default_run_date`（T-1） | **needs-fixture** | Python 有 T-1 缺省日；vsql-mbt base 由 --date 注入（CLI 层）——缺省日语义对账需 fixture |

## 3. render guard（维度 3/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| `$X`/`$1`/`$tag$` 不计渲染引用 | **already** | R261（render_guard render_sites）；W_DATE_WITHOUT_BIND 保留 |
| 裸标识符 `{X}` 不计入 | **already** | R265（BUG-55 同族另一半）：单花括号分支只留日期算术 |
| `$$` escape-wins | **already** | R275 BUG-112：render_sites 词法真源天然 escape-wins（lint_test「honors $$ escape」） |
| `--@render auto|none|vars=a,b` | **already** | scan.mbt E_RENDER_SYNTAX 三形态白名单（E_RENDER_SYNTAX 拒 strict） |

## 4. 残留占位符（维度 4/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| `{X}`/`${X}` 动态表名标记 | **already** | G1（f64e05a + R275 1db78ea）：dynamic_placeholder_of 统一口径（前缀+内嵌 dwd.t_${X}）+ dynamic_reads + W_DYNAMIC_TABLE |
| deps 幽灵读边防护 | **already** | G1 + R275 BUG-113：占位符内嵌提取不进 reads |
| Python `_var_refs`（引用集合） | **already** | vsql-mbt render_sites 同语义（R275 改用同一词法真源） |

## 5. loop/parallel 上限（维度 5/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| 循环实例上限 5000 | **already** | R242 BUG-10：E_LOOP_LIMIT + loop_instance_count Int64 计数（scan.mbt） |
| 负下界/溢出回绕拒 | **already** | R242/R244 BUG-17：parse_int_lit 先比后乘超界 None→dynamic；-1..1000000 拒 |
| `parallel_work_id` 内嵌引用判据 | **already** | R275 BUG-112：render_sites 词法真源（固定前缀+变量 job-${nope} 报错） |
| loop 嵌套拒（E_LOOP_NESTED） | **already** | scan.mbt E_LOOP_NESTED（Python 同码） |
| Python `_loop_literal_parts` | **already** | vsql-mbt loop_mode static/dynamic 判定同语义（Int64 两端可落才 static） |

## 6. after/DAG（维度 6/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| --@after 链 + 悬空拒 | **already** | E_AFTER_OUTSIDE/E_AFTER_SEG/E_AFTER_UNKNOWN/E_AFTER_SYNTAX（Python 前三码同） |
| build_dag 环检测 | **already** | E_CYCLE（dag_core_wbtest/engine_acc_reject 环闸回归锁） |
| `_minimize`/`_only_subset`（DAG 最小化） | **already** | W5-W8 lift_dag/only 子集（T0r2.3.1/2 边界四问测试：空输入/跨文件互指/深链极值） |
| `--only` 子集过滤 | **already** | CLI graph/deps 的 only 语义（T0r2.3 lift_dag 上溯） |
| Python `_after_targets`（files_nodes 解析） | **needs-fixture** | Python 按 file_nodes 跨文件解析 after 目标；vsql-mbt 跨文件 after 需 fixture 验证（--@include 链） |

## 7. depgate/check/resgate（维度 7/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| depgate/check/resgate 三模式头 | **already** | check_parse.mbt（Clip-aligned 2026-11-28 depgate/resgate）+ head 归一 |
| k=v 选项白名单 19 键 | **already** | is_known_key（need/wait/expect/min/max/result/skip/meta/rule/tb/table/part/fixed/metric/col/op/thr/predict + **growth**） |
| **growth= PartitionGrowth** | **already** | G2（0f902f3）：@depgate growth=<col> + emit 全链 + 空值拒 E_CHECK_PARAM |
| E_CHECK_PARAM/INT/CONFLICT | **already** | check_parse 三稳定码（Python _parse_check 同族） |
| v0 legacy 三元组回退 | **already** | check_parse_test「v0 legacy triplet falls back to legacy mode (BUG-3)」 |
| wait(...) 前缀 + interval/timeout | **already** | E_CHECK_INT 非负整数校验（check_parse_test 边界） |
| Python `_resolve_secret`（真凭据解析） | **runtime-only-out-of-scope** | vsql-mbt credential_refs 只引用不解析（env:/file: 前缀校验，G5 收集非首停）——真解析越编译期界 |

## 8. sink/transform（维度 8/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| --@sink 端点校验 | **already** | scan.mbt E_SINK_EMPTY + SinkSpec（Python _parse_sink 同构） |
| --@transform spec 校验 | **already** | E_TRANSFORM_EMPTY/E_TRANSFORM_PARAM/E_TRANSFORM_VALUE（Python _parse_transform/_transform_desc 同族） |
| sink/transform 进 plan segments | **already** | emit/plan.mbt segments transforms/sinks + **金样 122**（570d2c3 补齐零覆盖） |
| Python 真 sink 执行（hive:/pg: 真写） | **runtime-only-out-of-scope** | vsql-mbt 不真写表（T0r32 边界一致）——G3 SaveMode mode= 是 plan 期声明 |
| SaveMode 4 态（G3） | **already** | a729602：@save mode=overwrite|append|ignore|error + E_SAVE_MODE fail-closed + 金样 106/121 |
| **E_SINK_BLOCK（Python:549）** | **missing-compile-time（行为确证）** | Python「--@sink/--@transform 不支持 @block（多语句段，只支持单条 select）」抛错；vsql-mbt 实测 `--@sink hive:dw.t1 + --@block blk1 { 多语句 }` **ok RC=0 静默放行**——fail-open 分叉（R275 BUG-112 同族：文档承诺拒但实现静默过） |

## 9. plan 字段（维度 9/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| plan.json 全字段（vars/checks/loops/statements/saves/segments） | **already** | 29 个 plan 金样（100-122 系）字节级锁 |
| plan.db sqlite 视图（meta/vars/checks 带 opts JSON） | **already** | R265 BUG-76：checks 表补 spec/opts（emit-plan-db 两视图同内容） |
| saves 带 mode（G3） | **already** | a729602：plan.json saves 携带 mode + 金样 106/121/122 |
| segments 带 transforms/sinks/dialect | **already** | 金样 122（570d2c3）：segments transforms/sinks/dialect 实例 |
| Windows 路径 posix 归一 | **already** | emit/plan.mbt posix_path（R260 系：`"path": "out\\daily.sql"` 归一） |
| Python Job/plan 运行态字段（真执行状态） | **runtime-only-out-of-scope** | vsql-mbt plan 是编译期产物无运行态（T0r32 边界一致） |

## 10. 血缘（维度 10/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| 语句级 reads/writes 边 | **already** | extract_deps + DepStmt（R255 CTE 别名/R256 DELETE FROM/R266 注释 trivia/R272 括号组分类） |
| 分区谓词识别 + full_table_scan | **already** | extract_partition_specs + has_full_table_scan（R266 美元引用跳过/R275 同族） |
| DAG 节点/边扁平化 | **already** | flatten_graph + stmt_label（S7 系标签） |
| Python `_seg_lineage`（段血缘） | **already** | vsql-mbt lineage 收敛在 deps（R266/R272 注释「lineage/phantom 边」同语义防护） |
| Python `_file_nodes`（跨文件血缘） | **needs-fixture** | 跨文件血缘（--@include 链）需 M3 fixture 验证 |

## 11. 方言（维度 11/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| spark/pg(postgres)/mysql/oracle 改写 | **already** | dialect/ 四方言 + transform_document 文档级（R257） |
| PG INSERT OVERWRITE 改写（DELETE+INSERT） | **already** | dialect/postgres.mbt（diff.mbt 金样锁） |
| dialect-diff 报告 | **already** | CLI dialect-diff + 415_diff_report 金样 |
| sqlite 只读方言 | **already** | config.mbt sqlite 恒可用（emit-plan-db 消费） |
| Python `_dialect_conn`/`_oracle_dsn`（真连接串） | **runtime-only-out-of-scope** | vsql-mbt 不真连（T0r32 边界一致）——E_DIALECT_RUNTIME 在 vsql-mbt 侧无对应（越界码不做） |
| **E_DIALECT_BLOCK（Python:551）** | **missing-compile-time（行为确证）** | Python「--@dialect 不支持 @block（多语句段）」抛错；vsql-mbt 实测 `--@dialect pg + --@block blk1 { 多语句 }` **ok RC=0 静默放行**（emit-plan segment dialect:pg 正常产出）——fail-open 分叉。设计决策待定：Python 拒（作者判方言×多语句段语义不明）vs vsql-mbt 容（transform_document R257 文档级处理全段语句）——**M4 建单需先定语义裁决** |

## 12. 诊断码（维度 12/12）

| 特性 | 分类 | 证据 |
|---|---|---|
| 错误码总量 | **already（超集）** | vsql-mbt **66 码** vs Python ~24+——MBt 更细分（E_VAR_* 9/E_CHECK_* 4/E_BLOCK_* 6/E_TRANSFORM_* 3） |
| Python 独有：E_HDR/E_NO_NODE | **E_HDR 误匹配修正 + E_NO_NODE 行为确证** | **E_HDR 不是错误码**——grep 命中的是 `_CREATE_HDR`（vsql.py:64 import 名，CREATE TABLE 头解析器），矩阵初版误读已修正；**E_NO_NODE（Python:1134）行为确证**：Python「文件没有任何段（只有 @var 不成节点）」抛 ParseError，vsql-mbt 实测 var-only 文档 **emit-plan 直通空 plan RC=0**——分叉（编译期前端产空 plan 可能是有意的，但 Python 作者判「只有 @var 不成节点」是错误；M4 定裁决：拒 or 警告） |
| Python 独有：E_DIALECT_RUNTIME | **runtime-only-out-of-scope** | 真连接运行期码，vsql-mbt 越界不做 |
| W_* 警告族 | **already** | W_DYNAMIC_TABLE（G1）/W_FULL_TABLE_SCAN/W_UNCOVERED_DEP/W_VAR_UNBOUND/W_DATE_WITHOUT_BIND/W_MISSING_ANNOTATION/W_VAR_LINE_DEPRECATED… |
| 码表文档承诺一致性 | **already** | SYNTAX/vsql_syntax.md 错误码表（R275 BUG-112 修复的正是「码表承诺 error 但实现 fail-open」） |

## 13. runtime-only-out-of-scope 汇总（不移植，T0r32 边界）

| Python 特性 | 越界理由 |
|---|---|
| `run_vsql`/`_build_rt`/`main`（真执行 CLI） | vsql-mbt no executor——只产编译期产物 |
| `_dialect_conn`/`_oracle_dsn`/`_resolve_secret`（真连接/真凭据） | no DB 连接；credential_refs 只引用不解析 |
| `Job`（运行态任务对象）/心跳/重试/数据回传 | 运行期编排，T0r32 边界明拒 |
| E_DIALECT_RUNTIME | 真连接运行期码 |

## 14. needs-fixture 汇总（M3 输入）

| 项 | 所需 fixture | M3 状态 |
|---|---|---|
| `_default_run_date` T-1 缺省日 | 无 --date 注入时的缺省日语义（Python T-1 vs MBt CLI 层） | **已裁决（2026-12-29，runtime-only）**：编译期不内建时钟；无 `--date` 时日期表达式原样下沉（USAGE §1），由执行层/调用方注入基准日 |
| `_after_targets` 跨文件 after | --@include 链 + 跨文件 after 目标解析 | **已锁**：367（`file#<名>` + `file#N` 两种寻址 → 真实 DAG 边） |
| `_file_nodes` 跨文件血缘 | 多文件 include 链的 lineage 完整性 | 部分：367 锁跨文件节点/边；`--@include` 片段内联血缘仍需 render 期解析夹具（见 §16，**2026-12-29 明确为已知限制，不纳入本期验收承诺**） |
| vic_cust_month_profit_wide.vsql / vic_fact_acct_loan_ds.vsql | T0r32 M3 指定的两个真源 fixture（月份串/${DSS}/未知变量/动态表分区/INSERT 列顺序/sink/transform/depgate/parallel_work_id）——**脱敏后抽最小集** | **已落地（合成）**：366 逐项覆盖七个特性点。⚠ 两个真源在仓外，本轮执行受「只在本仓工作区内操作」硬约束不得读取，故按特性清单**合成**同构最小样本（表名/字段全虚构），非真源抽取 |

## 15. 结论：missing-compile-time 候选（M4 建单依据）

**本矩阵 12 维度审计结果（含行为实测确证）：3 个 missing-compile-time 候选**——
全部是「Python 抛错而 vsql-mbt 静默放行」的 fail-open 分叉（R275 BUG-112 同族模式：
文档/契约承诺拒而实现静默过）：

| # | 缺口 | Python 抛出点 | vsql-mbt 实测行为（审计期） | M4 落地结果 |
|---|---|---|---|---|
| 1 | **E_DIALECT_BLOCK** | vsql.py:551「--@dialect 不支持 @block（多语句段）」 | `--@dialect pg + --@block { 多语句 }` **ok RC=0 静默放行** | **已修**：裁决=**拒**（与 Python 一致；三修饰符同族一次收口）。`core/scan.mbt::block_modifier_error` + 金样 423 |
| 2 | **E_SINK_BLOCK / E_TRANSFORM_BLOCK** | vsql.py:549「--@sink/--@transform 不支持 @block」 | `--@sink hive:dw.t1 + --@block { 多语句 }` **ok RC=0 静默放行** | **已修**：裁决=**拒**。同函数 + 金样 421/422 |
| 3 | **E_NO_NODE** | vsql.py:1134「文件没有任何段（只有 @var 不成节点）」 | var-only 文档 **emit-plan 直通空 plan RC=0** | **已修（警告级）**：`W_NO_SEGMENT`（编译期可见化，不硬拒——产空 plan 对 header-only 模板合法）。`analyze/lint.mbt::no_segment_findings` + 金样 424 |

**E_HDR 修正**：不是错误码——grep 命中的 `_CREATE_HDR`（vsql.py:64 import 名）是矩阵初版误读。

**其余维度全 already 或 runtime-only-out-of-scope 或 needs-fixture**（§1-§14）——
G1-G5 收官 + R260-R276 巡检批后，vsql-mbt 对 Python 真源的编译期对齐度已高。

## 16. M4 落地与遗留

**M4 已收口（本轮）**：

- 三缺口全部 fail-closed/可见化，见 §15「M4 落地结果」列。
- 顺带修复（同族）：**lint 把注释当代码**——整行注释 / 行尾注释 / 多行块注释里的
  `${X}` 误报 `W_VAR_UNBOUND`。改 `analyze/lint.mbt::code_lines_of`（Raw 段走
  `@core.scan_sql_line`，与 R273 `W_DANGEROUS` 同一数据区间口径；`--@…` 注解段保原样）。
  回归锁：`analyze/lint_test.mbt`「R276: comment text is not a variable reference」+
  金样 366（其注释行原本就暴露该假阳性）。
- 变异对照三组：`block_modifier_error` 拒判置不可达 → 红 6；`code_lines_of` 退回原文 → 红 2；
  `no_segment_findings` 摘线 → 红 2。均在仓内 `temp/mut/` 备份还原、哈希核对一致后删除。

**遗留（未做，明账）**：

| 项 | 为何未做 |
|---|---|
| `_default_run_date` T-1 缺省日语义 | **2026-12-29 裁决：runtime-only，不补**——编译期不内建系统时钟；无 `--date` 时日期表达式原样下沉（USAGE §1），由执行层/调用方注入基准日 |
| `--@include` 片段内联的跨文件血缘 | **2026-12-29 明确为已知限制**：需 render 期真实文件解析夹具（fixture 目录 + resolve），本轮不纳入验收承诺；跨文件节点可用 `--@after` 显式建边（367 已锁） |

---

*本矩阵由监工巡检轮（第341发后续）落地；M2 已满足（G1-G5 全收官，T0r32 补记在案）。
三个缺口全部经**行为实测确证**（非静态推测）——CLI 实跑 ok/RC 为证。
M3/M4/M5 已在本轮（deveco 巡检）收口，遗留项见 §16。*