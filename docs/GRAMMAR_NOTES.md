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

## G. `--@var` 字符串函数（R232–R238）

- 语法：块式 `--@var { NAME <- func(args) ; --}` 内，右值可为 `func(args)` 调用表达式；参数为单引号字面量 `'...'`、已绑定变量或嵌套调用（`upper(trim(' x '))`）。
- 求值时机：bind 期（扫描后、渲染时），与 `<-` 表达式一致；`<~` 文件形态不挂函数。
- 已实现函数（真源实现 `core/strfunc.mbt`，用户向清单见 `USAGE.md §1`）：
  - 大小写/修剪：`upper` `lower` `trim` `ltrim` `rtrim` `length`
  - 替换/切分：`replace`（全量替换）`split`（结果按 `,` 拼接）
  - 格式化/拼接：`concat` `format`/`sprintf`（`{0}/{1}` 位号）`join` `pad`/`pad_left` `pad_right` `repeat` `substr`
  - 提取/判断：`contains` `startswith` `endswith` `indexof`（未命中 `-1`）`count`
- `substr(s, start[, len])`：负 `start` 从串尾计；`start` 越界（含负向越界）返回空串；`len` 必须非负，负值记 `BadArg`（不 panic）。
- 未实现（不承诺）：`regex_replace` / `like`（见 `docs/var_string_funcs_plan_20261216.md §6`）——它们与其余未知函数名一样按 lenient 语义**原样透传**。
- 失败语义：未识别函数名 / 参数数量不符 / 括号不配对 → **原样透传**（不报 `E_VAR_BAD_FUNC`）。理由：现网 `@var` 右值可引用 runtime 函数（如 `get_months(run_date, 3)`），编译期不应吞掉或报错，透传留给执行层。
- 自引用/循环变量（`A <- upper(A)`）由深度闸门（>5 层回退原值）终止，不死循环。
- 整型参数（`length`/`substr` 起点与长度/`pad` 宽度/`repeat` 次数/`indexof` 起点等）越出 Int32 范围一律记 `BadArg`（不截断、不回绕）；`-2147483648` 这类负向边界同样按越界拒绝。
- 金样：`tests/golden/project/365_strfunc.{vsql,sql}`；白盒锁 `core/strfunc_wbtest.mbt`，单测 `core/strfunc_test.mbt`。

## H. 区块单节点与 plan 语句边界（R240–R241）

- `--@block <name> { … --}`、`--@loop … { … --}` 与 legacy `--@loop … --@endloop` 整块是**一个节点**：体内顶层 `;` 与空行不切分（AGENTS §4）。
- 区块终结行 `--}` / `--@endloop` **不是语句**，不得在 plan/deps 中留下独立节点；它可以内联在 SQL 行尾（`SELECT 1 --}`），该行前的 SQL 必须保留。
- 单行区块形态 `--@block b { SET x=1; --}` 同样按单节点处理，且不会与下一行语句合并。
- `plan.statements[*].text` 严格按语句块自身的 `[start_line, end_line]` 取行，不越过块尾（旧实现按「下一个空行」扫，会把下一条语句文本重复并入）。

## I. 计数字面量与文本切分（R242）

- **循环实例数上限**（AGENTS §4「`dynamic` 实例 ≤ 5000」）按 `end - start + 1` 计算，范围两端必须是十进制整数字面量（可带一个前导 `-`）。计数在 Int64 上做、字面量超过 18 位按「非字面量」处理：负下界（如 `-1..1000000`）与超 Int32 字面量（如 `0..4294967296`）**同样受上限约束**——前者报 `E_LOOP_LIMIT`，后者既不报错也不得标 `static`（只会降级 `dynamic`），避免 `--expand-loops` 展开数十亿次。
- `static` 展开仍只适用于「实例数 ≤ 100 且两端可落进 Int32」的字面量范围；其余一律 `dynamic`。
- **`--@var` 引号字面量里的 `;` 不切分条目**：`A <- 'x;y'` 是一个条目（块式与单行内联式一致）；引号外层的 `;` 才是条目分隔符。
- 文本切分（`--@var` 条目、legacy check 的 `target/op/expected`、结构化 check 的 `k=v` 选项）一律按**整段子串**切割，不得逐字符重建字符串：逐字符重建会拆散 UTF-16 代理对，导致 emoji / 生僻字被静默丢弃。

## J. 字符串函数边界（R243）

- `join(list, sep)`：`list` 按 `split` 的逗号列表语义（`,`）切分，再用 `sep` 拼接。`join('a,b', ';')` → `a;b`；参数顺序不得对调（旧实现按 `sep` 切分、再用 `,` 拼回，任何分隔符都被吞掉）。
- `format` / `sprintf`：模板中的字面文本按**整段子串**复制，不得逐字符 `write_stringview(tmpl[i:i+1])`——非 BMP 字符会被拆成孤立码元丢失（`format('😀{0}', 'x')` 必须得到 `😀x`）。未闭合 `{` 时其余文本原样保留。
- `substr(s, start[, len])`：长度先钳到「有效起点到串尾」的余量（`sl - st`）再与起点相加，禁止直接 `st + n`：`n` 取 Int32 最大值时相加回绕成负数，越界终点判定失效（曾把 `substr('abc','1','2147483647')` 算成空串）。

## K. 字面量溢出的统一口径（R244）

- **Int32 字面量解析一律先比后乘**：累乘前用 `(limit - d) / 10` 预检，溢出返回 `None`，不得让累加器回绕。受此约束的路径：`--@loop` 的 `start` / `end`（`core/scan.mbt::parse_int_lit`）与日期表达式的偏移 / 计数（`core/datefmt.mbt::parse_int_checked`）。
- 后果口径：
  - loop 界溢出 Int32 → `mode=dynamic`（原样透传），不得标 `static`；lint 的 Int64 实例计数不受影响，仍按 5000 上限判定。
  - 日期偏移/计数溢出 Int32 → `InvalidExpr`：lenient 渲染原样透传 `${run_date+N}`，strict 渲染报错；不得把 `+4294967297` 当成 `+1` 算出一个错日期。
- **CLI 选项位置无关**：`rest` 是子命令之后的 argv，`--date` / `--db` / `--render-mode` / `--dialect` 的扫描都必须从 index 0 起（含首位），不得从 1 起扫——否则首个参数位的选项被静默忽略。
## L. 标识符保真与语句切分（R245–R247）

- **反引号标识符整体保真**：`analyze/deps.mbt::table_token` 把 `反引号区间` 作为一个整体消费（区间内任意字符，含 CJK / 非 BMP），`strip_backticks` 按整段子串复制。受此约束：血缘表名、`--@after` 段名解析、mermaid 节点标签都不得按「ASCII 表名字符」逐码元截断——`` `t😀x` `` 的表名是 `t😀x`，不是 `t`（后者会与真实表 `t` 撞名）。点分引用按段拼接：`` `库`.`表😀` `` → `库.表😀`。
- **语句边界只看「代码」**：`analyze/sqltext.mbt::split_stmt_blocks` 先把行尾 `--` 行注释剥离（引号内的 `--` 不算注释）再做判定，边界条件为 `括号深度 == 0` **且** `单引号状态为假`。由此三条裁定：
  1. 多行字面量内部的 `;`（`SELECT 'a;` 换行 `b' AS x;`）不是终结符；
  2. 终结符后的行尾注释（`SELECT 1; -- note`）不影响该 `;` 生效；
  3. 注释里的撇号（`-- don't`）不得改变引号状态（否则后续 `;` 失去终结能力）。
  空行分隔同样要求不在引号内。
- **CLI flag 白名单 + 取值校验（R247）**：未知 flag（`--dtae`）、缺值（`--date` 末尾）、非法取值（`--render-mode strcit`、`--date 20261301`）一律 usage 错误、退出码 `2`，不得静默忽略后输出未渲染结果——与 R198「未知子命令 → 2」同口径。
- **基准日格式**：`--date` 只接受 `yyyyMMdd` 与 `yyyy-MM-dd`；10 位形式必须位置 4/7 是 `-` 且三段全数字，`2026/12/03` 这类一律拒（`core.is_valid_base_date`，CLI 前置校验）。

## M. 日期换算与文本切分的保真（R248）

- **civil 换算的闰年修正项是 `yoe / 100`**：`core/datefmt.mbt::civil_from_days` 计算年内日序时用 `365*yoe + yoe/4 - yoe/100`，不得写成 `/36524`（后者在 year-of-era ≥ 100 时被吞成 0，日期最多提前 3 天）。日期表达式的基准日必须是**输入的当日**（`--date 19991231` → `19991231`）。
- **负日序的取模必须先归一**：`iso_week` 用 `(z + 3) % 7`，1970 年前的 `z` 为负、`%` 向零截断会得到负数；先 `if r < 0 { r + 7 }` 再 `+1`，否则 `run_week*` 的周一/周日锚点错位或直接 `InvalidExpr`。
- **文本切分按整段子串复制**：`core/scan.mbt::split_comma`（`--@after` 目标与 `[...]` 段列表）与 `adapters/mcp/mcp.mbt::json_escape` 都不得用 `s[i:i+1]` 逐码元重建——非 BMP 字符会被拆成孤立代理对后丢失（`--@after 表😀.vsql#1` → `表.vsql`，MCP 工具文本 `表😀x` → `表x`）。同一口径已覆盖 `format`、`split_semis`、`split_words`、`strip_backticks`。

## N. 字符串函数的坐标是「字符(码点)」（R249）

- **`length` / `substr` / `indexof` / `pad*` 一律以 Unicode 码点计**（MoonBit `char_length()` / `to_array()`），不得用 UTF-16 码元口径：`length('😀')` = `1`（不是 `2`），`substr('😀abc','0','1')` = `😀`（不是空串），`indexof('😀a','a')` = `1`（不是 `2`），`pad('😀','3')` = `00😀`。
- 原因：码元坐标下 `substr` 会切出孤立代理项，输出时被静默丢弃——非 BMP 数据（emoji / 罕用 CJK）被无声截断，且 `length` 与文档裁定的「字符长度」不符。
- `split` / `join` / `replace` / `contains` / `startswith` / `endswith` / `count` 仍按码元匹配即可：分隔符与子串来自合法字符串，匹配起点必落在码点边界，结果不受编码口径影响。
- **区块开启判定只认 `--@var {`**（`analyze/sqltext.mbt::region_opens`）：行式 `--@var NAME value` 的 value 可以含 `{`（如 JSON 字面量 `--@var payload {"a":1}`），也可能出现拼错的 `--@var: …`；这类行不是区块头。旧实现用 `line.contains("{")` 判定，会把整份文件后续所有 `;` 的切分全部吞掉（所有语句并成一个 plan 节点）。

## O. PostgreSQL 方言改写的保真（R250）

- **`INSERT OVERWRITE TABLE` → `DELETE + INSERT` 的 PARTITION 子句必须从原始文本切片**：`dialect/postgres.mbt::rewrite_insert_overwrite` 不得从 `stmt.to_lower()` 副本取 `part`——否则 `PARTITION (region='EU-West')` 变成 `WHERE region='eu-west'`，DELETE 锁定错误分区且列名被小写。
- **PARTITION 闭合括号必须引号感知**：取首个 `)` 会在 `PARTITION (label='a)b')` 处截断成 `WHERE label='a` 并把后半截 `INSERT` 拼坏；用 `closing_paren`（括号配对 + 跳过 `''` 转义的单引号字面量）定位。
- **statement-level 改写要逐语句应用**：`adapters/cli/cli.mbt::emit_sql_with_dialect` 不得把整份渲染文本一次交给 `transform_statement`（只有首条 `INSERT OVERWRITE` 命中前缀，其余透传成非法 PG 语法）；按 `@core.split_statements` 逐条改写再拼回，单语句保持原字节路径。

## P. 方言改写的全路径与依赖分析的保真（R251–R253）

- **方言改写只有一个入口 `dialect.transform_document`（R251）**：凡「可能拿到多语句文本」的调用方（MCP `vsql_emit`、playground `vsqlEmit`、按段 `render_dialect`、CLI `--dialect`）都必须走它；它按 `@core.split_statements` 逐条 `transform_statement`，且**文档无任何改写时逐字节原样返回**（identity 必须保持 identity，尾换行与空行不得被归一）。直接调 `transform_statement(整份文档)` 只会命中首条 `INSERT OVERWRITE`。
- **分类分区子句的括号与逗号都要引号感知（R252）**：`analyze/deps.mbt::until_close` 必须跳过 `''` 转义的单引号字面量并按深度配对（`PARTITION (label='a)b')` 里的 `)` 属于值），分区体按**顶层逗号**切分（`label='a,b'` 是一个 kv）。旧实现产出 `label=''a`，plan.json 的 `partitions[]` 与 deps 文本同时失真。
- **deps 关键字只在「代码」里匹配（R252）**：`find_all_words_in` 扫描时跳过单引号字符串与 `--` 行注释；`SELECT 'from fake_tbl'` 不得产生读边，`-- join x` 同理。关键字仍是 ASCII 标识符边界匹配。
- **`CREATE` 的修饰词不是表名（R252）**：`create_target` 跳过 `TABLE/OR/REPLACE/IF/NOT/EXISTS/EXTERNAL/TEMPORARY/TEMP/TRANSIENT/GLOBAL/LOCAL/UNLOGGED/MATERIALIZED/VIEW` 之后的名字才是写入目标；`CREATE EXTERNAL TABLE ext_t` → `ext_t`，`CREATE VIEW v1` → `v1`。
- **plan 内路径一律 POSIX（R253）**：`emit/plan.mbt::build_plan` 对传入模板路径做 `\` → `/` 归一，`template` 与 `segments[].key` 同步；不得把 Windows 原始 argv 写进 plan（否则同一模板跨平台不逐字节一致，plan_hash / 再渲染等性失效）。

## Q. 单行区块形态与语句切分的状态机（R254）

- **单行 `--@block` 的块体必须从 `rest`（`trimmed[8:]`）切，不能从 `trimmed` 切**：`brace` 是 `rest` 内的下标，拿它去切 `trimmed` 会整体错位 8 个字符，把 `lock b1 { …` 当 SQL 渲染出来（plan 多出幽灵语句、同一源码行被输出三次）。块体切分与 `--@var` 单行式的同一写法对齐：`rest[brace + 1 : rest.length() - 3]`。
- **单行区块在段流里归一为「头部 / 块体 / `--}`」三段**（不再把整行当头部 raw 重复输出）：`emit-sql` 输出多行规范形态是允许的，语义仍是一个节点。
- **单行 `--@loop … { body --}` 同样按单节点处理**：范围解析只看头部（`{` 之前），块体不得混进 `end`——否则字面量范围被误判为非字面量（`mode=dynamic`）、`end_line` 停在 -1、`doc_segs` 里连 loop 段都没有。实例数与 `--expand-loops` 行为与多行 loop 完全一致。
- **SQL 在终结符行尾（`SELECT 2; --}`）时，终结段 raw 只承载 `--}`**：块体已作为独立 `Raw` 抽出，终结段再带整行会把该语句渲染两次、下游执行两次。
- **语句切分的状态机必须同时跟踪单引号、双引号标识符与 `/* … */` 块注释（可跨行）**：`--` 只在这三者之外才是行注释；`"a--b"` 的破折号、`/* don't */` 的撇号都不得改动状态。旧实现只跟踪单引号，这两类输入会把后一条语句静默并入前一条（plan 节点与 deps 同时被污染且无诊断）。

## R. 语句切分、doc 级改写与依赖反演的保真（R255）

- **`core.split_statements` 必须同时跟踪单引号、双引号标识符与块注释**：双引号标识符在 PG/Spark 下可以合法含 `;`（`SELECT "a;b"`），`/* … */` 块注释（可跨行）里的 `;` 同样是数据。旧实现只跟踪单引号与 `--`，这两类 `;` 都被当顶层切分点——`emit-sql --dialect postgres` 会把标识符断成两行、把块注释拆开，产出的 SQL 静默损坏且 exit 0。转义口径：`''` 与 `""` 各自按「跳过一对」处理。
- **`emit-sql --dialect postgres` 的 identity 必须保持 identity**：pg 分支不得自行 split+re-join（那会把语句间空行压成单个 `
`，即使整份文档没有任何 `INSERT OVERWRITE`）；统一走 `@dialect.transform_document`，由它做「无改写则逐字节原样返回」的裁决。spark/mysql 路径本就是精确透传，三个分支的保真口径必须一致。
- **依赖反演里「带引号的表名也是表」**：`table_token` 消费反引号与双引号两种标识符（`""` 转义、成对引号折叠为一个），`FROM "ods"."t"` 必须产出 read 边；关键字扫描（`from`/`join`/…）同样要跳过双引号标识符内的文本，`SELECT "from" FROM t` 不得造幽灵边。
- **CTE 别名不是表**：`WITH c AS (…) … FROM c` 的 `c` 是语句内别名，不得进 read 边 / 依赖节点；反演按前导 `WITH` 子句解析别名清单（支持 `WITH a (cols) AS (…), b AS (…)` 形态）后过滤 `from`/`join` 边。金样 `117_plan_cte` 已同步删除 `base` 幽灵边。

## S. PG 改写的完整性与门禁/配置的诊断面（R257）

- **多列 PARTITION 必须按顶层逗号拆成 `AND` 条件**：`rewrite_insert_overwrite` 把 `PARTITION (dt='x', region='y')` 原样拼进 `WHERE` 会产出 `WHERE dt='x', region='y'`（非法 SQL）。按顶层逗号（引号/括号感知、`''` 转义）切分后用 ` AND ` 拼接；表名后的空白要先跳过（`TABLE t  PARTITION` 两个空格同样要识别分区子句）。
- **语句上方的注释不得让改写失效**：语句块文本包含它的前导注释（`-- refresh daily` 是作业的常规写法）。判 `INSERT OVERWRITE TABLE` 前缀前必须剥掉前导空行 / `--` 行注释 / `/* */` 块注释（`split_leading_trivia`），改写结果前置原样保留这段 trivia。旧实现在这类文件上完全不改写，Spark 语法静默漏进 PG 产物（exit 0）。
- **「可能拿到多语句文本」的调用点只有 `transform_document` 一个入口**：`dialect-diff` 报告（`diff.mbt::render_under`）与 `@emit.emit_sql` 也是文档级调用，必须走 `transform_document`；直接 `transform_statement(整份文档)` 只改首条（R251/R255 的同族遗漏）。
- **`--@check` 的解析码必须在 lint/preflight 暴露**：`core.parse_check_spec` 记录的 `E_CHECK_PARAM` / `E_CHECK_INT` / `E_CHECK_CONFLICT` 由 `analyze/lint.mbt::check_spec_findings` 转成 error 级 finding；`scan` 本身仍不因 check 内容失败（该契约不变）。闸门拼错（未知选项、非整数值、不兼容组合）不再静默通过。
- **config 区块头按「键名 + 空值」识别**：`dialects:   # 注释`、`dialects :`（冒号前空格）都算区块头；`dialects: pg` / `lint: X: error` 这类带非空值的区块头一律 `E_RUN_CONFIG`（fail-closed），不得静默忽略成「看起来注册了其实没注册」。

## T. 静态循环展开与图节点标签的保真（R258）

- **静态展开的迭代体必须继承调用层的 `mode` / `base`**：`expand_loops` 把每个迭代体交给段渲染器时，除循环变量绑定外还要传 `RenderMode` 与日期基准。旧实现只用位置参数（落在默认 `Lenient` + `base=None`），于是 `--expand-loops --date 20261231` 的循环体里 `{run_date}` 原样透传（循环外同一表达式正常求值），`--render-mode strict` 在循环体内也不再拒绝未绑定变量——同一份文件的循环内/外渲染口径分叉。
- **lint 的 `{X}` 引用收集要覆盖日期表达式**：单花括号形态里 `{run_date}` 是标识符、`{run_date-1}` 不是，但两者都会被渲染层求值、被严格层以 `E_DATE_UNBOUND` 拒绝。收集条件因此是 `is_ident(X) || is_date_expr(X)`；`{0}` 这类格式位仍是字面量，不产生 ref。
- **图节点标签必须转义**：表名可合法含双引号（PG/Spark 的 `"a""b"` 折叠为 `a"b`），写进 mermaid 的 `["…"]` 会把文档变成不可解析的 `["a"b"]`；mermaid 侧用实体 `#quot;`，DOT 侧用 `\"`（反斜杠按 `\\` 转义）。
- **`emit_dot` 与 `emit_mermaid` 必须结构一致**：两张表清洗后可能撞成同一 id（`a.b` vs `a_b`）。先去重再连边会把第二张表吞掉并留下 `a_b -> a_b` 自环。两者共用同一套两遍式解析：先收集原始表名 → 统计清洗 id → 仅冲突者追加确定性哈希后缀。

## U. 渲染守卫与配置门禁的一致性（R259）

- **渲染守卫的 `{X}` 收集口径必须与渲染层一致**：渲染层在单花括号形态下只对 `is_date_expr(X)` 求值、其余原样透传；守卫（`--@render none` / `vars=`）若只收标识符，`'{run_date-1}'` 就会「声明不渲染、实际被替换」。收集条件与 lint 同源：`is_ident(X) || is_date_expr(X)`。守卫只加断言、不改替换行为（该契约不变）。
- **`lint:` 块的非法 level 必须 fail-closed**：`W_X: Error` / `W_X:` / 缺冒号行都不得静默丢弃——静默丢弃等于「看起来升级了 severity、实际仍是 warning」，危险语句直接假绿通过。level 只认 `error` / `warning`，判定前先剥行尾注释。
