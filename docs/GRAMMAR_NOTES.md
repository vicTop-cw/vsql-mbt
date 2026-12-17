# vsql 语法裁定笔记（GRAMMAR_NOTES）

> **语法唯一真源已迁移：`SYNTAX/vsql_syntax.md`（现行态规范）。** 本文件降级为裁定笔记与历史依据，与真源冲突时以 `SYNTAX/` 为准。
>
> 裁定来源：`D:\work\Clip\Jump\docs\vsql_syntax.md`（2026-12-01 读档，21561 B，含 2026-11-24/11-30 修订）。
> 用途：冻结 vsql-mbt 语法 v2 的现网兼容语义；是 `PLAN_DAG_MODES_20261201.md` v0.6 的裁定依据。
> 纪律：现网构件**文法与语义一律沿用**；本仓新增工程级注解共四个（`--@after` / `--@block` / `--@dep` / 终结符 `--}`）。

## A. 核对清单裁定（PLAN §0.2 四项，全部有据）

| 项 | 裁定 | 依据（vsql_syntax.md） |
|---|---|---|
| loop `sep` | 头部第二位置参数、带引号：`--@loop mon_loop(DSS, '\|') {`；缺省 `,` | §4 |
| loop `range` 形态 | `--@loop <名> in A..B` 为 **mbt 私有扩展**（非三方规范）；canonical 以 paren 形态 `--@loop [名](var[, 'sep'])` 为准 | 本仓裁定 |
| `@sql` 段命名 | `--@sql <名>`：名 = 合法标识符、文件内唯一（重复 → `E_SQL_DUP`，非法 → `E_SQL_NAME`）；**纯段命名，不再兼任片段内联** | §4 |
| `@include` 片段内联 | `--@include <path>`：仅负责片段内联（render 期 `resolve_fragment`），不兼任段名——**新增工程级构件**（R3 口径），与 `@sql` 段命名解耦 | 本仓裁定 |
| 嵌套花括号 `{{a${X}}}` | 实测锚定（core_test 护栏格）：双括号保留 + 内部 `${X}` 照常替换 → `{{a2026-11-28}}`，与对端期望一致，无漂移；与 `{{dt}}` → `{dt}`（纯标识符折叠）并存 | 本仓裁定 |
| `@save` 形态 | 两形态：`--@save dir:'目录'`（自动命名 `<段名>_<循环名=值>.sql`）/ `--@save '/path/f_${VAR}.sql'`（完整路径、以 `.sql` 结尾）；**循环体内路径必须含循环变量，否则编译期报错**（防互相覆盖） | §6.2 |
| expr 求值时机 | `<-` 表达式 **bind 期**求值：命名空间 `run_date`、`get_months/get_days/get_weeks`、`vDF/vPg` + 此前已定义变量；`list/tuple/set` → `,` 拼接、`None` → 空串、其余 `str()`。`<~` 文件变量**延迟到段渲染**（文件里能拿到循环当前值）。`@run`（含 `<~` 文件形态）、`@run_pg` **bind 期执行**；**现网无 `@run_file` 注解名**（该名称为本仓早期自造，已废弃，v2 归并为 `@run` 的 `<~` 形态）。**v2 增补（R233-R237）**：字符串函数族 `upper/lower/trim/ltrim/rtrim/length/replace/split/concat/format/join/pad/pad_left/pad_right/repeat/substr/contains/startswith/endswith/indexof/count` 以 `NAME <- func(args)` 形态挂入 bind 期求值，支持嵌套调用（`upper(trim(' x '))`）与变量引用实参；引号内逗号/括号不参与切参；求值失败（未知函数等）按 lenient 回退原样透传（回归锁：`core/strfunc_wbtest.mbt` + 金样 365） | §3.1/3.2、§8 + 本仓裁定 |
| 头部未知参数 | 现网未明说；本仓裁定：**已知注解头部出现未知参数 → `E_LOOP_PARAM`**（防漂移）；未知注解（`--@x`）仍透传不报错 | 本仓裁定 |

## B. 兼容性修正（v0.5 三处，其中 B1 需用户确认）

**B1. 节点 = 段（不是语句）。**
现网定义：「`@check/@sql/@save` 只作用于紧随其后的那一段 SQL，用完即清空」「一段 SQL 可含多条语句（内部按顶层 `;` 切分**执行**）」「`@save dir:` 按段出**一个**文件」。
⇒ 修饰符与 `@save` 都以段为单位，**图节点 = 段（修饰符绑定的 SQL 区域）**；段内顶层 `;` 切出的多语句属同一节点、执行期顺序跑。
用户此前说的「按 `;` 分割分段」落在**段内切分执行**这一层，不是 DAG 切分层。连写多条无修饰符语句（如 `drop; create; insert`）= 一个段一个节点，顺序天然保序。

**B2. loop 名可省。**
现网：`--@loop(DSS) { ... }` → 自动名 `loopN`（文件内第 N 个 loop）。
⇒ v0.4 的「loop 名必填」作废；节点名规则不变：有名 `{name}__N`，无名 `loopN__N`。

**B3. `@run` 家族只识别不执行（`sqlite` 例外）。**
现网 `@run` / `@run_pg` 在 bind 期真执行 SQL。v2 拆成方言家族（见 §D5/D6）：`sqlite` 由 mbt 内嵌执行（唯一例外，§12；**仅在 `render`/`run` 期，`build` 永不执行**）；`pg` / `mysql` / `oracle` / `spark` 只做**语法识别 + 结构化**（`kind=run` + `dialect` + `run_form` + SQL 原文入 `value_def`），**求值归对应 runtime**；依赖它们的段骨架保留 `${VAR}` 并标 `bound=run`。

## C. 现网语义摘录（渲染引擎与执行器必须遵守）

- **占位符**：`${X}` / `$X` / `{X}`；转义 `$${X}` → `${X}` 字面量、`$$` → `$`、`{{X}}` → `{X}` 字面量。**渲染结果不应残留未转义的 `{名字}`**（保留字面花括号必须转义）。
  - **裁定（2026-12-02）**：替换形态仅实现 `${X}`；`$X` 与 `{X}` 保持字面量不参与替换。理由：① escape-wins 语义下 `{{X}}` → `{X}` 字面若再参与替换则逃逸失效；② `$X` 会与 pg 美元参数（`$1` 等）及 `$$` 转义产生分词冲突；③ 现网模板未使用该两形态（误报面为零）。`{X}` 替换需求由 `${X}` 承担。
- **缺变量**：一次性列出全部缺失名，不只报第一个。
- **`@run` 只读白名单**：单语句、首词 `select/with`；`insert/update/delete/merge/drop/truncate/alter/create/load/msck/overwrite/grant/revoke/refresh` 直接拒绝；必须单列；自动 `limit 1000`；值 `,` 拼接；`NULL` 跳过；0 行返回空串。（v2 方言归属见 §B3 / §D5-D6）
- **loop 上限**：串行展开 > **100** 报错；`parallel_work_id` 并行循环 ≤ **5000**（每迭代入队一条任务）。不支持嵌套。
- **`parallel_work_id`**（现网）：不写 = 串行走原逻辑；`""` = 自动并行（PG 任务表，任何 engine 可领）；`"eng-1"` = 固定该 engine 领。只能写最外层 loop。
  **v2 语义差异**：本仓「不写 ≡ `""`（并行）」——DAG 模型里迭代天然是节点，不存在「单进程整跑」模式（用户 2026-12-01 拍板）。
- **`run_key`** = sha1(模板绝对路径 + 模板全文 + 所有变量取值)：同模板同入参幂等复用，改一字或改入参即新批次。（执行器概念；本仓 `plan_hash` 是编译产物哈希，两者并存。）
- **ctx 优先级**：调用方注入 `ctx` > `@var`；模板**不要写死业务日期默认值**（污染 run_key / 静默跑错一天）；CLI `--loop VAR=值` 可注入。
- **修饰符**：`@check/@sql/@save` 只作用紧随其后一段，用完清空；悬空（文件/块尾只有修饰符无 SQL）→ 解析报错；`@sql` 名合法标识符、**文件内唯一**。
- **`@check` 选项全集**：`need=` / `wait(interval=,timeout=)` / `skip` / `result=off` / `assert expect=>0 [meta=1]` / `resgate min,max,expect`。
- **depgate**：渲染后提取依赖（剥注释/字符串 → `db.table` → 去伪前缀 → 排除 insert 目标 → 去重保序）；tb_meta 四表探针、缓存优先（TTL 6h）；期望日 = `run_date`。
- **DDL 直写**：vsql 只对 `insert/create` 开头语句特殊处理，其余原样交给引擎；删分区直接 `alter table ... drop if exists partition(...)`。
- **run_date**：默认当天（`--date` 覆盖）。
- **其他**：UTF-8 无 BOM；注解行/变量定义行不要带行尾 `-- 注释`；失败即停不回滚；py 3.6 兼容（现网实现侧）。

## D. v2 语法差异（vsql-mbt 相对现网的全部差异，共九条）

1. 新增 `--@after`（文件级依赖：`file` / `file#N` / `file#[1,3,5]`，可堆叠）。
2. 新增 `--@block name { ... --}`（多语句合并单节点；不嵌套、体内禁 loop、仅顶层）。
3. 块终结符统一 **`--}`**（现网为裸 `}`）；**不提供裸 `}` 兼容**（用户 2026-12-01 拍板：不宽松，py 版后续同步改造）。
4. `parallel_work_id` 缺省语义：不写 ≡ `''`（并行）（用户 2026-12-01 拍板；现网「不写=串行原逻辑」在 DAG 模型下不存在）。
5. 新增 `@run_<方言>` 家族：`@run_sqlite` / `@run_pg` / `@run_mysql` / `@run_oracle` / `@run_spark`（现网只有 `@run` 与 `@run_pg`）。
6. `@run` 默认方言语义：v2 走配置 `dialects.default`（缺省 `sqlite`，mbt 内嵌执行）；现网 `@run` 走当前会话（`#sql#`→Spark、`#pg#`→PG）。
7. 新增 `--@dep db.tb`（显式钉住外部/动态表名依赖；进闸门清单，**不建边**）。
8. loop 展开策略：v2 编译期可解且 **≤100 → 静态展开**，超出**自动降级 `mode=dynamic`**（图上 1 个 loop 节点 + 实例数，实例上限 5000）；现网「串行展开 >100 直接报错」。（D3 采纳，2026-12-01）
9. `--@node` **废弃**（与 `@sql` 命名重叠；段名统一 `@sql` / block 名 / `file#seg_idx`）。（D1 采纳）

## E. 配置与方言裁定（四轮拍板 2026-12-01，详见 PLAN §13/§14）

| 项 | 裁定 |
|---|---|
| 求值时机 | **`build` 子命令永不执行任何 SQL**；`sqlite` 内嵌求值只发生在 `render`/`run` 子命令或 runtime；`pg/mysql/oracle/spark` 归 runtime |
| 方言名 canonical | `sqlite` / `pg` / `mysql` / `oracle` / `spark`（小写）；别名归一 `sparksql`→`spark`、`postgres`/`postgresql`→`pg` |
| Oracle dsn | 宽容三形态：`host:port/service`（easy connect，缺省）/ `jdbc:oracle:thin:@...` / 裸别名（TNS，读 `tns_admin:` 或 `TNS_ADMIN`） |
| 凭据 | 只允许 `env:NAME` / `file:path` 引用；plan.db / manifest 不落凭据 |
| 发现顺序 | `--config` > 工程 `project.yaml` > `~/.vsql/config.yaml` |
| 校验 | `vsql config check` / `vsql doctor` fail-closed，精确到「方言名 + 字段」，错误码 `E_RUN_CONFIG` |
| 与输出方言解耦 | `dialect:`（输出 SQL 形态）与 `dialects.*`（运行时连接）两轴互不推断 |

## F. transform / sink / dialect 对齐(2026-12-02,详见 PLAN_SYNC_SINK_TRANSFORM_DIALECT_20261202.md)

三者为**段修饰**:只作用于紧随其后的那一段 SQL,吸附后清空(与 `@check/@sql/@save` 同规则)。

### 语法

```text
--@transform py:<module>.<func>        # module/func 为非空标识符链
--@transform col=<name> type=<dtype>   # type 与 as 互斥
--@transform col=<name> as=<new_name>
--@sink hive:<db.tb> | pg:<table> [mode=overwrite|append]
--@sink mail:<pg_table> [algo=lzma|gzip|bz2] [name=<file.csv>] | parquet:<path>
--@dialect spark | pg | sqlite | mysql | oracle   # 别名:sparksql→spark,postgres|postgresql→pg
```

### 错误码

| 码 | 触发 |
|---|---|
| `E_TRANSFORM_EMPTY` / `E_SINK_EMPTY` | 注解缺 spec |
| `E_TRANSFORM_PARAM` / `E_TRANSFORM_VALUE` | 未知键、type+as 同现 / 缺 col |
| `E_SINK_UNKNOWN` / `E_SINK_MODE` | 未知端点或参数 / mode 非枚举 |
| `E_DIALECT_SYNTAX` / `E_DIALECT_UNKNOWN` / `E_DIALECT_UNSUPPORTED` | 语法 / 非法集 / 本仓无渲染器 |
| `W_DIALECT_UNSUPPORTED` / `E_DANGLING_MODIFIER` / `W_MULTI_DIALECT` | 无渲染器 / 悬挂(§5:文件尾只有修饰符没有 SQL,升级为 error) / 同段多 dialect |

### 边界

- `--@etl` 已被 Clip 删除:本仓**不实现不保留别名**,历史输入按未知注解 `Raw` 透传。
- 本仓只实现 spark/pg 两个渲染器;其余方言合法但仅标注(`W_DIALECT_UNSUPPORTED`)。
- plan v1 只增不改:段级 `transforms` / `sinks` / `dialect` 为追加字段。
