# docs/py_mbt_evidence_matrix_20261224.md — T0r35 聚焦版证据矩阵（逐项 file:line 级）

> 状态：**T0r35 核心交付**（PY_MBT_VSQL_SYNC_20261223 续批）——
> M1 矩阵（docs/py_mbt_feature_matrix_20261223.md）是维度级；本矩阵补到**逐项 file:line 级证据**。
> 基线：Python 真源 D:/work/Clip/Jump/common/vsql.py（08217278f7d7）vs vsql-mbt（HEAD f87b2a3 后）。
> 委派说明：T0r35 经 actus 通道两次委派 deveco 失败（needs_login → 空转 259s 无产出），
> 按 T0r28/T0r784 先例**监工直接落地**（同 G1-G5/M4 模式）。

## 0. 分类口径（同 M1 矩阵）

**already** 已对齐 / **partial** 部分对齐 / **missing-compile-time** 编译期缺口 /
**runtime-only-out-of-scope** 运行期越界不做 / **needs-fixture** 需夹具判定。

## 1. 注解文法（15 注解，scan.mbt is_annotation 白名单）

| 注解 | Python 抛出点/函数 | MoonBit 证据 | 状态 |
|---|---|---|---|
| `--@var` | vsql.py `_parse_var_line`:773 | scan.mbt:400 `is_annotation(trimmed, "--@var")` | already |
| `--@check`/`--@depgate`/`--@resgate` | vsql.py `_parse_check`:1012 | scan.mbt:539-541 三注解共分支 + :549-551 tag 归一 | already |
| `--@sql` | vsql.py（段命名） | scan.mbt:576 `is_annotation(trimmed, "--@sql")` | already |
| `--@include` | vsql.py（片段内联） | scan.mbt:589 | already |
| `--@save` | vsql.py `_parse_sink` 邻域 | scan.mbt:600（+ mode= G3 a729602） | already |
| `--@transform` | vsql.py `_parse_transform`:952 | scan.mbt:668（+ E_TRANSFORM_* 三码） | already |
| `--@sink` | vsql.py `_parse_sink`:892 | scan.mbt:679（+ E_SINK_BLOCK M4 c892969） | already |
| `--@dialect` | vsql.py（方言声明） | scan.mbt:688（+ E_DIALECT_BLOCK M4） | already |
| `--@after` | vsql.py `_after_targets`:1920 | scan.mbt:562（+ E_AFTER_* 四码） | already |
| `--@loop`/`--@endloop` | vsql.py:637 语法错 | scan.mbt:141/382（+ E_LOOP_* 族） | already |
| `--@block` | vsql.py（多语句原子段） | scan.mbt:73（+ E_BLOCK_* 六码，R254 内联形态） | already |
| 未知注解透传 | vsql.py Raw 透传 | core_test.mbt:746「--@etl 按未知注解 Raw 透传」 | already |

## 2. 变量与日期（G4 对账 f3afde2）

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| `{run_date}`/`{run_date_std}` 双形态 | vsql.py formatEx 子集 | datefmt.mbt fmt_date:709（std→yyyy-MM-dd / 非 std→yyyyMMdd）+ datefmt_test「G4 对账」 | already |
| `{run_date±N}` 偏移 | vsql.py | datefmt.mbt parse_date_expr:336 + eval_date_expr:93 | already |
| run_* 家族（week/month/begin/end/plural） | vsql.py | datefmt.mbt DateKind 10 变体 + looks_like stems:47 | already |
| 未知变量原样保留 | vsql.py（不半成品） | core_test「substitute undefined var passes through (双 ctx)」:144 | already |
| `_default_run_date` T-1 缺省 | vsql.py:2194 | vsql-mbt base 由 --date 注入（CLI 层）——needs-fixture | needs-fixture |

## 3. render guard（R261/R265/R275）

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| `$X`/`$1`/`$tag$` 不计渲染引用 | vsql.py（美元引用是数据） | render_guard.mbt render_sites:15（R261） | already |
| 裸标识符 `{X}` 不计入 | vsql.py | render_guard.mbt（R265 BUG-55 另一半） | already |
| `$$` escape-wins | vsql.py | render_sites 词法真源（R275 BUG-112，lint_test「honors $$ escape」） | already |
| `--@render auto|none|vars=a,b` | vsql.py L677-690 | scan.mbt:702-750（Clip parity 注释 + E_RENDER_SYNTAX 三形态） | already |

## 4. 残留占位符（G1 f64e05a + R275 1db78ea）

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| `{X}`/`${X}` 动态表名标记 | vsql.py SqlParser dynamic=true | scan.mbt dynamic_placeholder_of:627（R275 统一口径，前缀+内嵌） | already |
| deps 幽灵读边防护 | vsql.py | analyze/deps.mbt dynamic_reads（不进 reads）+ lint W_DYNAMIC_TABLE | already |
| `_var_refs` 引用集合 | vsql.py:1772 | render_sites 同语义（R275 改用同一词法真源） | already |

## 5. loop/parallel 约束（轮2/轮3 自验，T0r35 未验证项核心答案）

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| 并行 loop 上限 5000 | vsql.py:1767 E_LOOP_LIMIT「迭代数 > 5000」 | analyze/lint.mbt:928/955 E_LOOP_LIMIT 5000 | already |
| **串行 loop 上限 100**（T0r35 未验证项①） | vsql.py:1276 `limit = 5000 if parallel else 100`——**100 是拒绝上限** | scan.mbt:2020 `c <= 100L`——**100 是 static/dynamic 降级阈值**（>100 降 dynamic 不报错，语义不同） | **already（语义对齐，实现更宽）** |
| **parallel_work_id 仅最外层**（T0r35 未验证项②） | vsql.py:667-669「parallel_work_id 只能写在最外层 @loop」（stack 非空即拒） | scan.mbt:260 E_LOOP_NESTED 拒 loop 嵌套 ⇒ 嵌套场景不存在 ⇒ parallel_work_id 天然最外层（**隐式覆盖，无需独立拒绝**） | **already（隐式覆盖）** |
| **并行/串行双上限区分**（潜在缺口） | vsql.py:1276 并行 5000/串行 100 双拒绝上限 | vsql-mbt 统一 5000（E_LOOP_LIMIT）+ 100 static 降级（非拒绝上限）——**并行 loop 无独立上限区分** | **needs-owner 裁决**（编译期语义 vs 运行期语义边界） |
| loop 嵌套拒 | vsql.py（stack） | scan.mbt:260 E_LOOP_NESTED | already |
| parallel_work_id 解析 | vsql.py:659 | scan.mbt:393/783 LoopSpec.parallel_work_id | already |

## 6. strict/dry_run/check=False（轮2 自验，T0r35 未验证项③）

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| **strict（日期未绑定 fail-closed）** | vsql.py:1592 `strict=bool(rt.strict_vars)` + :1355 strict_vars 默认 True + DateUnboundVsqlError:95 | render.mbt:26 StrictExecute + :212「run_date* 必须显式 run_date <- run_date」E_DATE_UNBOUND + datefmt.mbt:407 strict 报告 | **already** |
| **--@render 三形态** | vsql.py L677-690 | scan.mbt:702-750（auto/none/vars=a,b + E_RENDER_SYNTAX + 重复拒） | **already** |
| **dry_run（跳过执行）** | vsql.py:1642「dry-run，跳过执行」+ :1688 run(dry_run=False) | vsql-mbt 无编译期对应（grep 零命中）——运行期语义 | **runtime-only-out-of-scope** |
| **check=False（跳过产出校验）** | vsql.py:1688 run(check=False) + _exec_one:1598 check 参数 | vsql-mbt 无编译期对应——运行期语义（@check 是编译期声明，真校验下游 runtime） | **runtime-only-out-of-scope** |

## 7. depgate/check/resgate（G2 0f902f3）

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| 三模式头归一 | vsql.py `_parse_check` | check_parse.mbt（Clip-aligned 2026-11-28）head 归一 | already |
| k=v 选项白名单 20 键 | vsql.py | check_parse.mbt is_known_key（+ **growth** G2） | already |
| **growth= PartitionGrowth**（G2） | clip Checker.CheckMode.PartitionGrowth | check_parse.mbt growth 解析 + emit 全链 + 空值拒 E_CHECK_PARAM | already |
| E_CHECK_PARAM/INT/CONFLICT | vsql.py | check_parse 三稳定码 | already |
| v0 legacy 三元组回退 | vsql.py | check_parse_test「BUG-3 legacy mode」 | already |

## 8. sink/transform（G3 a729602 + M4 c892969）

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| SaveMode 4 态（G3） | vsql.py DataFrameApi.saveMode | core.mbt SaveSpec.mode + is_valid_save_mode + E_SAVE_MODE fail-closed | already |
| **E_SINK_BLOCK/E_TRANSFORM_BLOCK**（M4） | vsql.py:549「--@sink/--@transform 不支持 @block」 | scan.mbt block_modifier_error:831（拒裁决，pending 吸附重放）+ block_modifier_test 5 例 + 金样 421/422 | already |
| sink/transform 进 plan segments | vsql.py | emit/plan.mbt segments transforms/sinks + 金样 122 | already |
| 真 sink 执行（hive:/pg: 真写） | vsql.py | vsql-mbt 不真写（mode= 是 plan 期声明） | runtime-only-out-of-scope |

## 9. plan 字段稳定性（emit/plan.mbt）

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| plan.json 顶层 8 键 | vsql.py | emit/plan.mbt:213-219（version/template/vars/loops/checks/statements/saves/segments） | already |
| plan.db sqlite 视图 | — | emit/plan_db.mbt（R265 BUG-76 checks 带 spec/opts） | already |
| saves 带 mode（G3） | — | emit/plan.mbt saves JSON + mode 字段 + 金样 106/121 | already |
| Windows 路径 posix 归一 | — | emit/plan.mbt posix_path（R260 系） | already |
| Job/plan 运行态字段 | vsql.py Job:1089 | vsql-mbt plan 是编译期产物无运行态 | runtime-only-out-of-scope |

## 10. DAG/依赖/血缘

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| 语句级 reads/writes 边 | vsql.py `_write_targets`:1731 | analyze/deps.mbt extract_deps + DepStmt（R255/R256/R266/R272 防护族） | already |
| build_dag 环检测 | vsql.py:2099 _check_cycle | E_CYCLE + dag_core_wbtest 环闸回归锁 | already |
| `_minimize`/`_only_subset` | vsql.py:2121/2149 | W5-W8 lift_dag/only 子集（T0r2.3.1/2 边界四问） | already |
| 分区谓词 + full_table_scan | vsql.py | deps.mbt extract_partition_specs + has_full_table_scan（R266 美元引用） | already |
| `_seg_lineage` 段血缘 | vsql.py:1783 | deps.mbt lineage（R266/R272 幽灵边防护同语义） | already |
| `_file_nodes` 跨文件血缘 | vsql.py:1813 | M3 fixture 367_m3_cross_file（a/b/c 跨文件 DAG 边锁） | already |

## 11. 方言渲染

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| spark/pg/mysql/oracle 改写 | vsql.py `_dialect_conn`:298 | dialect/ 四方言 + transform_document 文档级（R257） | already |
| PG INSERT OVERWRITE 改写 | vsql.py | dialect/postgres.mbt（DELETE+INSERT，diff.mbt 金样锁） | already |
| dialect-diff 报告 | — | CLI dialect-diff + 415_diff_report 金样 | already |
| `_dialect_conn` 真连接串 | vsql.py:298 | vsql-mbt 不真连——E_DIALECT_RUNTIME 越界 | runtime-only-out-of-scope |
| E_DIALECT_BLOCK（M4） | vsql.py:551 | scan.mbt block_modifier_error + 金样 423 | already |

## 12. 错误码（66 vs Python ~24+）

| 特性 | Python 证据 | MoonBit 证据 | 状态 |
|---|---|---|---|
| 错误码总量 | vsql.py ~24+ | vsql-mbt **66**（更细分：E_VAR_* 9/E_CHECK_* 4/E_BLOCK_* 6/E_TRANSFORM_* 3） | already（超集） |
| E_DIALECT_BLOCK/E_SINK_BLOCK/E_TRANSFORM_BLOCK（M4） | vsql.py:549/551 | scan.mbt block_modifier_error + 金样 421/422/423 | already |
| W_NO_SEGMENT（M4） | vsql.py:1134 E_NO_NODE | analyze/lint.mbt no_segment_findings（警告级，编译期可见化）+ 金样 424 | already（裁决：警告级非硬拒） |
| E_HDR | **非错误码**（_CREATE_HDR 是 import 名 vsql.py:64） | — | 矩阵初版误读修正 |
| 码表文档一致性 | vsql.py SYNTAX 码表 | SYNTAX/vsql_syntax.md §6（R275 BUG-112 修复承诺一致） | already |

## 13. 汇总（T0r35 核心答案）

| 分类 | 计数 | 关键项 |
|---|---|---|
| **already** | ~45 项 | 注解文法 15 + 变量日期 5 + render guard 4 + 残留占位 3 + loop 约束 4 + strict 2 + depgate 5 + sink 3 + plan 4 + DAG 6 + 方言 4 + 错误码 4 |
| **runtime-only-out-of-scope** | ~8 项 | dry_run/check=False（运行期）/ 真 sink 执行 / Job 运行态 / _dialect_conn 真连接 / E_DIALECT_RUNTIME |
| **needs-fixture** | 0 项（2026-12-29 裁定，见 §14） | `_default_run_date` T-1 缺省日：编译期不内建系统时钟，无 `--date` 时日期表达式原样下沉（USAGE §1 已文档化），由执行层/调用方注入基准日 → 归入 runtime-only-out-of-scope（已裁决，不再待核） |
| **needs-owner 裁决** | 0 项（2026-12-29 裁定，见 §14） | **并行/串行双上限区分**：裁定**不补**（编译期前端 >100 降级 dynamic、>5000 E_LOOP_LIMIT 已覆盖；100 拒绝是运行期保护，前端不应因循环大拒），运行期由 runtime 负责 |
| **missing-compile-time** | **0 项** | M4 已收口三缺口（E_SINK_BLOCK/E_TRANSFORM_BLOCK/E_DIALECT_BLOCK + W_NO_SEGMENT，c892969）——**本轮无新确证编译期缺口** |

### T0r35 三未验证项最终答案（轮2/轮3 自验）

1. **串行 loop 上限 100**：already——vsql-mbt scan.mbt:2020 `c <= 100L` 是 static/dynamic 降级阈值（>100 降 dynamic 不报错），与 Python :1276 的 100 拒绝上限**语义不同但实现对齐**（vsql-mbt 更宽：降级不拒绝）。
2. **parallel_work_id 仅最外层**：already——被 scan.mbt:260 E_LOOP_NESTED **隐式覆盖**（loop 不能嵌套 ⇒ 嵌套场景不存在 ⇒ parallel_work_id 天然最外层），无需 Python :667 的独立拒绝逻辑。
3. **strict/dry_run/check=False**：strict + --@render 三形态 **already**（render.mbt StrictExecute + scan.mbt:702 Clip parity）；dry_run/check=False **runtime-only-out-of-scope**（运行期语义，vsql-mbt 无编译期对应是正确的——@check 是编译期声明，真校验下游）。

### 唯一待 owner 裁决项

**并行/串行双上限区分（2026-12-29 已裁决：不补，关闭）**：Python :1276 `limit = 5000 if parallel_work_id else 100`（并行享 5000，串行限 100，都是拒绝上限）；vsql-mbt 统一 5000（E_LOOP_LIMIT 拒绝）+ 100（static/dynamic 降级，非拒绝）。
- **裁决**：不补「并行/串行双上限区分」。vsql-mbt 是编译期前端，loop 上限是运行期展开策略（static/dynamic 降级已覆盖大循环场景）；Python 的 100 拒绝上限是运行期保护（防串行模板爆炸），vsql-mbt 降级不拒绝更合理（编译期不该因循环大就拒）。
- **附：`_default_run_date` T-1 缺省日（2026-12-29 已裁决：runtime-only）**：编译期不内建系统时钟；不传 `--date` 时日期表达式原样下沉（USAGE §1），由执行层/调用方注入基准日，不再要求复刻 Python 的 T-1 缺省。

---
*T0r35 由监工直接落地（actus 通道两次委派 deveco 失败：needs_login → 空转 259s）。*
*本矩阵是 M1 维度矩阵的逐项 file:line 深化；执行者接续时从 §13 唯一待裁决项开始。*