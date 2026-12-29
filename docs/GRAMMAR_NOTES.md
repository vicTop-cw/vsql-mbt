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
- **输出规模上限（R270）**：`repeat` 的输出字符数（`字符数 × 次数`）与 `pad`/`pad_right` 的宽度超过 1,000,000 记 `BadArg`，不得进入物化循环——Int32 内的次数/宽度本身合法，但 `2147483647` 次逐字符写入会挂死渲染器（详见 §AF）。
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

## V. 日期表达式形态、plan 路径与 CLI flag 的保真（R260）

- **单日期的 `&K` 可单独出现**：`vsql_syntax §3` 把文法写作 `run_(week|month)(_begin|_end)?(_std)?([+-]N)?(&K)?`，两组修饰都可省；求值器对 `DWeek` / `DMonth` 本就按 `spec.wd` 解算。判「是否定型」的条件因此是 `has_off || be != 0 || wd != -1`，裸 `run_week` / `run_month`（既不偏移也不 `&K`）仍旧非法（`InvalidExpr`，lenient 透传 / strict 报 `E_DATE_EXPR`）。`date/day` 系不支持 `_begin`/`_end` 与 `&K`（既有裁定不变）。
- **plan 内一切路径都是 POSIX**：`template`、`segments[].key`、`saves[].path` 三处同口径（AGENTS §7.2）。只归一 `template` 会让 `--@save out\x.sql` 在 Windows 上写出带 `\` 的 plan，同一模板跨 OS 的 plan.json 便不再逐字节相等；CLI 自身写盘仍用扫描得到的原始路径（不加归一），归一只发生在上交换契约时。
- **flag 必须被当前子命令真正读取**：`--date` / `--render-mode` 只对渲染类子命令有意义、`--expand-loops` 只对 `emit-sql`、`--db` 只对 `run`、`--json`/`--ignore-warn` 只对 `lint`/`preflight`；其余组合退出 2（与 R247 未知 flag 同口径）。渲染类子命令共用同一入口（`render_with_flags`），以保证 `dialect` / `emit-plan(-db)` / `deps` / `graph` / `lint` 与 `emit-sql` 对同一 flag 的口径不漂移——`dialect --date` 输出未渲染文本、`dialect --render-mode strict` 静默放行未绑定变量，都属「同一份文件、两个渲染口径」。
- **换行在扫描边界归一为 LF**：CRLF 模板的行尾 `\r` 不得进入 `Raw` / SQL 段。它是 plan `statements[].text` 与 emit 输出的字节来源，留着会让 `plan_hash` 与金样比对照编辑器换行符漂移（AGENTS §7.3 以 LF 为准）。

## W. 配置/门禁/渲染守卫的 fail-open 收口（R261）

- **配置文件首行的 UTF-8 BOM 必须在解析前剥离**：`parse_config` 按行取 `trim()`，而 `trim()` 不认 U+FEFF，于是 `\u{FEFF}lint:` 的键名变成 `"\u{FEFF}lint"`，落到「未知顶层键忽略」分支——其下所有缩进条目（severity 覆盖 / `dialects` 注册 / `*_ref` 凭据引用）一起消失，且没有任何诊断。Windows 侧（PowerShell 5.1、记事本另存）默认就写 BOM，这条路径不是理论边界。剥离只做一次前缀（BOM 只可能出现在首行）。
- **severity 覆盖只作用于 lint findings**：`lint:` 块的升降级是针对 lint 规则码的配置面；扫描器在 `scan` 阶段产出的结构性错误（`E_BLOCK_UNMATCHED`、`E_LOOP_SYNTAX`、`E_VAR_*` 等）不是 lint finding，**不得**被同一张级别表降级——否则「无法解析的文档」可以配置成 warning 并通过 `preflight` 门禁（`ok=true` / exit 0）。`preflight_with_severity` 因此先看 `scan_error`：非空即原样返回。
- **渲染守卫只收真正会被替换的引用**：`substitute_vars` 只替换 `${X}`，并对单花括号里的日期表达式求值；裸 `$X` 是字面量（GRAMMAR_NOTES §4 2026-12-02 裁定，且 `$X` 会与 PG 位置参数 `$1` / 美元引用 `$tag$` 冲突）。`render_sites` 必须与渲染层同口径——把 `$X` 计入会让 `--@render none` 对合法 SQL 报 `E_RENDER_GUARD` 硬错（守卫说"会被替换"，渲染器根本没替换）。`$$` / `$${…}` / `{{…}}` 的转义语义不变。
## X. 扫描边界的 BOM、`--dialect` 准入与单行诊断（R262）

- **模板首单元的 UTF-8 BOM 必须在扫描边界剥掉**：`core/scan.mbt::scan` 与 R260 的 CR 归一同处剥**首个** U+FEFF。`trim()` 不认 U+FEFF，BOM 会原样留在第一段 `Raw` 里，进而污染全部下游：`emit-sql` 输出的 SQL 首三字节是 `EF BB BF`（部分数据库直接判语法错误）、`plan.json` 的 `statements[].text` 与 `plan.db` 内嵌 BOM、带 BOM 与不带 BOM 的同一模板产出的 plan 不再逐字节相等（AGENTS §7.3）。PowerShell 5.1 / 记事本默认写 BOM，这不是理论边界。**只剥前缀**：文件中间出现的 U+FEFF 是内容，原样保留。
- **`--dialect` 的准入门必须与「谁真的读它」一致**：只有 `emit-sql` / `dialect`（改写）与 `dialect-diff` / `preflight`（校验）消费它。`flag_honored` 的 `_ => true` 兜底曾让 `emit-plan` / `emit-plan-db` / `deps` / `graph` / `lint` / `run` 静默接受该 flag——`emit-plan --dialect pg` 乃至 `--dialect bogus` 都 exit 0 且输出逐字节不变（R260 已收口的同一类假绿）。新增 flag 时先问「哪个子命令读到了它」，读不到就别落进兜底。
- **一次失败只写一行 stderr**：诊断路径曾先 `eprintln` 详情、再调 `die_*` 打印简短版（`scan error at line N: …` 紧跟 `scan error: …`），用法错误还会把 `usage:` 打两遍——CI 里同一处故障看起来像两个错。统一由 `adapters/cli/cli.mbt::diag_at_line` 组**一行**，调用点只调一次 `die_*`；用法错误是「一句原因 + 一次 usage」（`msg + "\n" + usage`），不是两份 usage。

## Y. 原始文本归一、`--@var` opener 行与 flag 的「接受即生效」（R263）

- **一份归一函数服务所有原始文本消费方**：`core.normalize_source`（BOM 只剥首前缀 + `\r\n`→`\n`，幂等）是唯一真源，`scan` 复用它；CLI 在读取边界调用；`dialect-diff` 报告把模板**原样**嵌进 ```` ```vsql ```` 代码块，因此也必须归一——否则 BOM 以 U+FEFF 出现在代码块首行、CRLF 模板产出混行报告（与 emit 两段已归一的口径自相矛盾，R260/R262 的遗漏路径）。归一不改行号：CRLF 折叠只影响行尾，BOM 只影响首行首个字符。
- **`--@var` block 的 opener 行属于块体**：`--@var { x <- 'a' ;` 后接 `--}` 必须绑定 `x`。块分支旧实现从 opener 的**下一行**才开始读，opener 行 `{` 之后的条目被整段静默丢弃——变量未绑定，lenient 把 `${x}` 原样透传且 exit 0，lint 还报 `W_MISSING_ANNOTATION`（看起来像没写注解）。三种形态（opener 带条目 + 后续 `--}` / 空 opener + 多行块体 / 行内终结 `--@var { … --}`）必须绑定同一结果。
- **`@run` 家族的 RHS 只认单引号**：`NAME <- @run_pg 'SELECT …'` 是唯一声明形态。双引号形态不被 `quoted` 判定（只认 `'`）识别，引号字符会留在绑定值里，`run` / `emit-plan` 输出 `SELECT '"SELECT …"'`（非法 SQL，exit 0）。这不是「多支持一种引号」的机会：按 `E_VAR_ENTRY` fail-closed 并指引单引号，避免第二种引号语法与值语义分叉。
- **`--help` / `--version` 必须任意位置生效**：只在「唯一参数」时处理，交给子命令时会被 command-agnostic flag 分支接受却从不读取——`emit-sql --help t.vsql` 渲染 SQL 并 exit 0。helper（`wants_help` / `wants_version`）取代 `args.length() == 1` 判定；配套单测锁正反例（含「裸 `help` 只在整段 argv 时才算 help」）。
- **位置参数多给一个模板必须报错**：`locate_template` 的语义是「取第一个 `.vsql`」，多给的路径此前被静默跳过（`emit-sql a.vsql b.vsql` 产出 a 的输出、exit 0）。`extra_template_error` 在定位前统计未被 flag 消费的 `.vsql` 位置参数，>1 即 usage 错误——与「flag 接受即生效」同一条原则：**任何输入都不许在无诊断的情况下被忽略**。

## Z. plan 契约字段齐备与 loop 头部参数（R264）

- **plan.json 必须与 plan.db 同内容**（AGENTS §1:唯一交换契约 + 同内容 sqlite 视图）。`vars[]` 缺 `kind` / `dialect` / `run_form`（SYNTAX §7 已列、plan.db 的 `vars` 表一直有这三列），于是 `ids <- @run_pg 'select id from t'` 在 JSON 里与字面量 `ids <- 'select id from t'` 不可区分——消费方只能把整段 SQL 文本当值绑下去。**契约字段不许只落一半视图**：`loops[]` 同理缺 `parallel_work_id`（range 款 §7 已列、paren 款按 §4.2 语义补），串行钉定是纯调度属性，只有 plan 里存在才可能被执行器读到；丢掉它 = 静默从串行变并行。
- **loop 头部参数的分隔符是空白，不是只有空格**：`--@loop … in 1..2<TAB>parallel_work_id="w2"` 与空格分隔等价（`is_annotation` 本来就认注解名后的 `<TAB>`）。旧实现只在 `" ["` 处切参数，裸写形态被整段吞进 `end`——plan 里 `end` = `2 parallel_work_id="w2"`、mode 从 `static` 静默降成 `dynamic`、id 丢失，且 rc=0 无诊断。
- **`[parallel_work_id="…"]` 的方括号是「可省」标记，不是字面量**：SYNTAX §4.2 用 `[名]` / `[, '<sep>']` 表达可选组，故规范写法是 `--@loop lp1(i) parallel_work_id="w1" {`。旧解析把方括号当字面量，于是**规范形态报 E_LOOP_PARAM、非规范的方括号写法反而通过**——三方规范形态解析失败是最高优先级对齐项（§8）。两形态现在同走一个解析器，未知/畸形尾一律 fail-closed。
- **`--@sink` / `--@transform` 的参数表按空白切分**：`--@sink pg:t<TAB>mode=bogus` 曾把 `mode=bogus` 粘在 target 上（target=`t<TAB>mode=bogus`、mode 未设）并 exit 0，`E_SINK_MODE` / `E_TRANSFORM_PARAM` 全部跳过；同一输入的**空格写法却会被拒**。同一份 spec 的两种空白写法必须给同一裁决，故切分统一由 `split_first_ws` / `split_ws_tokens` 承担。

## AA. 视图对齐的另一半与「引用」定义的唯一口径（R265）

R264 修的是「JSON 少了 db 有的列」；本轮三处都是同一个病的镜像——**同一个语义在两个消费方各留一份实现，其中一份按过时的定义走**。

- **`checks` 表的列必须与 `plan.json` 的 `checks[]` 对齐**：表停在 `(rule, target, op, expected, line, mode)`，而 JSON 还带 `spec` / `opts`。结构化门禁（`--@depgate need=…`、`--@check assert expect=>0`、`resgate`、`tb`）把**整条规则都放在 spec/opts 里**，`target/op/expected` 只承载 v0 legacy 三元组（结构化模式恒空串），于是视图里 `--@depgate need=20261112` 变成 `('','','','',2,'dep')`——一条没有任何内容的门禁。两视图同内容（AGENTS §1）因此不是「JSON 补齐就完了」，**任何一侧缺列都是缺陷**；`opts` 以 JSON 文本落库（按解析序、空为 `{}`、引号/反斜杠转义），使 sqlite 侧也能原样还原选项对象。
- **「渲染引用」只有一个定义，守卫与渲染器必须逐字同口径**：`render_sites` 此前把裸标识符 `{X}` 也算作引用（`is_ident(t) || is_date_expr(t)`），但渲染层 `substitute_vars → write_brace_escaped` 对单花括号**只求值日期表达式**，裸 `{col}` 逐字原样输出。结果是 `--@render none` 对合法 SQL `SELECT '{col}' FROM t` 报 `E_RENDER_GUARD` 硬错（守卫说"会被替换"，渲染器根本没替换）——与 R261 修掉的 `$X` / `$1` / `$tag$` 完全同族，只是漏了「裁定的另一半」。**判定依据只能是「渲染器实际做了什么」**，不是文法列表里出现过什么形态：2026-12-02 裁定（§C）已明确替换形态仅 `${X}`。日期算术 `{run_date±N}` 例外（渲染层真求值，故必须计入，见 BUG-55）。
- **lint 的变量提醒只认「变量名」，不认字符串字面量的分片**：PG 美元引用 `$tag$ … $tag$` 是字符串，开标记里的 `tag` 不是变量。旧 `each_subst_ref` 把 tag 当裸 `$X` 提取，闭标记又被当成第二个引用，于是 `SELECT $tag$ hi $tag$;` 一次性报两条一模一样的 `W_VAR_UNBOUND variable \`tag\``——一个字符串字面量被判成两个未绑定变量。修法是**区间消费**：识别到 `$ident$` 开标记后，找到配对的闭标记就整段吞掉（不产生任何 ref），找不到则只越过开标记（仍不报——它不是变量名，语法错由 SQL 层发现）。裸 `$X` / `{X}` 的提醒保留：渲染器不替换它们，提示「你多半想写 `${X}`」仍有价值，且是 warning 不拦构建。

## AB. 依赖反演里的「数据区间」必须覆盖美元引用（R266）

R252/R255/R256 已把单引号、双引号标识符、`--` 行注释、`/* */` 块注释逐类排除；本轮补的是**同一份「只在代码里匹配」清单里漏掉的 PG 美元引用**，以及两个只为单引号写死的边界扫描器。

- **PG 美元引用（`$$ … $$` / `$tag$ … $tag$`）是数据**：`analyze/deps.mbt::find_all_words_in` 与 `has_partition_predicate` 必须先跳过 `dollar_quote_end` 区间。否则 `SELECT $tag$ from fake_tbl $tag$ AS c;` 产出幽灵读边 `fake_tbl`，字面量里的 `partition` 被当分区子句，`WHERE note = $tag$ dt = 'x' $tag$` 还会把真实全表扫描报成 `full_table_scan=false`。开口规则按 PG 标识符：`$$` 或 `$` + 字母/下划线开头的标识符链 + `$`；因此**位置参数 `$1` / `$2` 不开口**，未闭合的开口符不是字符串（按普通字符处理）。跳过区间时按区间内 `\n` 数推进行号，`deps`/`lint` 的行号不得因此漂移。
- **括号配对要跳过所有字符串/标识符/注释区间**：`closing_paren_at` 此前只认 `''`，CTE 体里双引号标识符（`")"`）、反引号标识符（`` `a)b` ``）、块注释（`/* ) */`）、美元引用（`$tag$) $tag$`）中的 `)` 会被当闭合括号。`cte_scan` 的 body end 错位后 `lead_kw_pos` 看不到真正的语句头——`WITH c AS (SELECT ")") INSERT INTO t SELECT * FROM c;` 的 write 边整体消失（rc=0，无诊断）。转义口径与关键字扫描一致：`''` / `""` / ``` `` ``` 各按「跳过一对」处理。
- **分区值要反转义 `''`**：`strip_quotes` 只剥外层引号时，`PARTITION (label='a''b')` 报出 `a''b`；SQL 字面量语义是一个引号（`a'b`），按分区值比对日期/标签的消费方永远不匹配。

## AC. 语句边界是唯一词法事实：美元引用 / 反引号与段语句计数（R267）

R266 把美元引用补进 deps 之后，**语句边界**仍有三份各自为政的实现：`core/split_statements`（方言改写切分）、`analyze.split_stmt_blocks`（plan / deps 的语句块）、`core.count_top_semis`（`DocSeg.stmts` 段语句计数）。口径不同 → 同一段 SQL 在 plan 里 1 条、计数里 2 条、改写里 2 条。

- **唯一真源 `core/sqlscan.mbt`**：`dollar_quote_open` / `dollar_quote_end`（PG 定界符规则，`$1` / 裸 `$` 不开口，未闭合不算字符串）、`scan_sql_line`（跨行词法状态：单引号、双引号标识符、反引号标识符、`/* */`、`--`、`$tag$`）、`count_stmt_blocks`（与切分器同一状态机 + 空格行规则）。四个调用方共用，不再各写一份。
- **美元引用与反引号都是数据**：`split_stmt_blocks` 不再把 `$tag$ it's ; $tag$` 里的撇号当作引号开始（此前两条语句被并成一段，plan 与 deps 同时失真）；`split_statements` 不再把 `` `a;b` `` 或 `$body$ … $body$` 切开（方言改写曾拿到半截语句）。
- **`DocSeg.stmts` 必须等于切分器条数**：现在由 `count_stmt_blocks` 给出——顶层 `;` **与空行**都算语句边界。此前只数 `;`，空行分隔（无分号）模板恒得 0，`lint` 按段归属的游标不前进，`W_UNCOVERED_DEP` / `E_ORDER_CONFLICT` 整类静默。
- **`--@block` 段按 1 条参与归属**：块的 `stmts` 仍报体内语句数（信息量），但 deps 把整个 `--@block … --}` 区域当 1 条语句；`lint` 归属时按 1 计（体内为空按 0）。此前按体内条数计，块段吞掉下一段语句，读表行号报到块起始行。
- **限制**：跨段（一个段里开、下一个段里闭合）的美元引用仍按段独立扫描——那种模板本身违反「段内一个语句」的直觉；lint 归属只做顺序近似（精确跨文件覆盖属 `build_dag`）。

## AD. 同一条词法边界要落到**每一个**扫描器；段名与分隔符的引用/引号保真（R268）

R267 把「美元引用 / 反引号是数据」收进 `core/sqlscan.mbt` 后，**仍有扫描器没跟上**，以及两处「名字/分隔符」的绑定与定位不保真：

- **依赖反演的词法扫描必须与 `scan_sql_line` 同口径（反引号）**：`analyze/deps.mbt::find_all_words_in` 跳过单/双引号、`--`、`/* */`、`$tag$`，却不认反引号数据区。后果全部是静默的：`` SELECT `x from phantom` `` 出幽灵读边；`` SELECT `it's` AS c FROM real_tbl `` 里撇号把引号状态翻掉，真正的 `FROM` 被吞掉（`plan.deps` 空、rc=0）；`` `a--b` `` 里的 `--` 被当行注释、吞掉行尾真实依赖。规则与 `strip_ident_quotes` 一致：`` `` `` 是一个反引号。**判据**：任何「跳过数据区间」的扫描器都必须同时认识单引号、双引号标识符、反引号标识符、`--`、`/* */`、`$tag$` 六种形态，缺一种就是同一份 SQL 两套结构。
- **引号标识符的「壳」不属于列名**：`has_partition_predicate` 需要把 `` `dt` `` / `"dt"` 剥壳后再比对分区列（并允许 `BETWEEN` / `IN` / `*_dt` 后缀）。带壳直接比对恒假 → 假报 `full_table_scan`（`W_FULL_TABLE_SCAN` 误报），是「正向自读合法」那一类噪声的反面。
- **`--@sql <名>` 只绑定紧随段**：`--@block` / `--@loop` 段自带名字，前置 `--@sql` 的待定名必须在**那里**消费掉。漏消费会让名字落到再下一个普通 SQL 段，`--@after f#<名>` 静默指到别的节点（DAG 错边，无任何诊断）。
- **loop 头部的定界符定位要引号感知**：`--@loop [名](<var>[, '<sep>'])` 的右括号用 `find(")")` 会在分隔符自带 `)`（`--@loop l(x, ')')`）时提前收尾，整行 `E_LOOP_SYNTAX`——语法允许的 `<sep>` 无法表达；`<sep>` 内的 `''` 按一个引号解。
- **行数口径唯一**：`split_sql_lines` 的行数必须等于 `count_lines`（尾换行不加行）。旧判据 `i + 1 == count_lines(text)` 是偏一，凡以 `\n` 结尾的渲染文本多一行幽灵空行，尾语句（无 `;`）的 `end_line` 落到真实末行之后。
- **`dialects.default` 是选择器不是方言**：`dialects:` 块里的 `default: <名>` 指定 plain `@run` 用哪个方言（AGENTS §4 / §13），**不得**注册成方言名（否则 `@run_default` 能通过、文档写的开关却不生效）。`resolve_run_dialect` 对空后缀按它解析：缺省 sqlite，指向未注册方言 `E_RUN_CONFIG`，空值 `E_RUN_CONFIG`。

## AE. 日期表达式的**值域**也是输出契约；标识符里「另一种引号」是数据（R269）

R244 已裁定「偏移/计数字面量溢出 Int32 → `InvalidExpr`」，但只堵了**解析**这一半：字面量本身合法、**算式**溢出或算出域外日期时，旧实现照样交给 `fmt_date` 无条件格式化。`--date 20260101` 实测三条（均 rc=0）：`${run_date+2147483647}` → `-58775850622`、`${run_month-24313}` → `00000001`（年 0 月 0）、`${run_month+100000}` → `103590501`（5 位年）。这些字符串既不是 `yyyyMMdd` 也不是 `yyyy-MM-dd`，连渲染器自己的 `is_valid_base_date` 都会拒绝。

- **值域 = `parse_base` 的域（年 1..9999，月 1..12）**：日期表达式的输出形态只有 compact `yyyyMMdd` 与 standard `yyyy-MM-dd`，因此算出的日期越域即 `InvalidExpr`（lenient 原样透传、strict `E_DATE_EXPR`），不得格式化出 4 位以外的年份或 0 月。
- **日/周系在 Int64 里算，`fmt_z` 是唯一漏斗**：`z0 + off`、`monday + (w-1) + off*7` 一律 `Int32 → Int64` 相加，再经 `min/max_day_number` + `civil_from_days` 校验；Int32 回绕永远没有机会变成输出。
- **月系 `add_months` 必须双域校验**：`(total / 12, total % 12 + 1)` 只有在 `total ≥ 0` 时才是合法年月；负 `total` 会给出年 0 / 月 0，5 位年份也照样返回。现在 Int64 计算 + 年 `1..9999` 与月 `0..11` 双闸，越界 `InvalidExpr`。
- **日期列表先判远端再物化**：定步长列表（`days` / `weeks`）先算 `anchor + dir*count*step` 是否在域内，月列表先 `add_months(dir*count)` 试算一次；越界立即 `InvalidExpr`。旧实现先按 count 造数组再排序，`run_days>2147483647` 会跑几个小时（且每一项必然在域外）。
- **表名以「任意空白」结束，不是只认 ASCII 空格**（`dialect/postgres.mbt` 的 `INSERT OVERWRITE` 重写）：`INSERT OVERWRITE TABLE dwd.t` 换行接 `SELECT` 是普通写法，旧扫描把下一行吞进表名，产出 `DELETE FROM dwd.t\nSELECT;`——**无条件 DELETE 整表**且语法错；`<TAB>PARTITION (...)` 同理丢掉谓词。
- **标识符里「另一种引号」是数据**（`strip_ident_quotes`）：只剥**开启该 run** 的定界符，并还原同一 delimit 的成对转义；`` `tbl"x` `` / `"a`b"` 都是合法标识符，旧实现把两种引号一起剥，表名静默塌成 `tblx` / `ab`（可与真实表撞名的血缘错），CTE 别名同样受影响。

## AF. 绑定期字符串函数的**输出规模**也是值域；定界符 `{` 与 `$$` 转义同口径（R270）

延续 R269「值域也是契约」：这次三处都是**输出/消费侧没有判据**，而解析侧早已合法，所以全部是静默错误或挂死。

- **绑定期函数不得无界物化**：`repeat` 的次数、`pad`/`pad_right` 的宽度都是 Int32 内的合法整数，但旧实现直接拿它当循环上限——`repeat('ab','2147483647')` / `pad('x','2147483647')` 逐字符写 2^31 次，`emit-sql` 实测 8 s 不返回（挂死，退出码永远不来）。绑定期变量只承载日期/标识/分隔符等元数据，**输出规模上限 1,000,000 字符**（`core/strfunc.mbt::MAX_STRFUNC_OUTPUT`）：`repeat` 用 Int64 先算 `字符数 × 次数`、`pad*` 先判宽度，超限记 `BadArg`（lenient 上层回退原样透传）。判据：凡是「参数直接当循环/分配上限」的函数，都要有一个与语义无关的规模闸。
- **inline `--@loop` 的体起始 `{` 必须引号感知**：`--@loop l(x, '{') { … --}` 里 `<sep>` 自带的 `{` 会被 `trimmed.find("{")` 误当作体起始，头部截断在引号内、丢失 `)` → 整行 `E_LOOP_SYNTAX`。定位用 `find_unquoted_char`（引号感知 + `''` 转义）。这是 R268「`)` 要引号感知」的同一判据在 `{` 上的补齐：**凡是「找一个定界符」的调用，先问它会不会落在引号里**。
- **`$${X}` 是转义，不是引用**：渲染层 escape-wins——`$${X}` 输出字面量 `${X}`（`render.mbt` 连紧跟 `$$` 的整个 `{…}` 一起消费），因此 `X` 永远不被替换。`analyze/lint.mbt::each_subst_ref` 旧实现只吞 `$$`，随后把 `{X}` 当单花括号形态提取，对渲染器根本不动的文本报 `W_VAR_UNBOUND` / `W_DATE_WITHOUT_BIND`。lint 的引用提取必须与渲染器的转义消费**同一口径**（吞 `$$` 后再吞一个 `{…}` 组）。

## AG. `FROM` / 分号 / 注释的**语法位置**也是数据区间判据（R271）

「数据区间」裁定（§AB/§AC）此前一直落在**引号与注释**上。本轮三处缺口说明它还差一层：同一个字符/词，换个**语法位置**就不是 SQL 结构。

- **函数实参里的 `FROM` 不是表引用**：`EXTRACT(YEAR FROM dt)`、`SUBSTRING(name FROM 2 FOR 3)`、`TRIM(x FROM y)` 里的 `FROM` 是表达式语法。`deps` 的 `extract_deps`（plan / lineage / lint 的共同输入）把它们当读边，实测各造一条幽灵依赖（`read dt` / `read 2`）。判据：**按括号组分流**——组内首个词是 `SELECT` / `WITH` 的是查询组（子查询、派生表，含 `EXISTS (…)` / `IN (…)`），其中的 `FROM` 是真读边；其余是表达式组，其中的关键字一律不算 SQL 结构。不要用「函数名黑名单」（`EXISTS` / `ANY` 这类关键字形函数会让真实读被误删）。
- **块注释的 trivia 必须按字符消费，不能按行**：一行里 `/* note */ INSERT …` 的注释与代码共享一行，正是常见的「就地说明」写法。`dialect/postgres.mbt::split_leading_trivia` 按整行判定，把这一整行当注释吞掉，于是 `insert overwrite table` 前缀检查失败、**Spark 语法原样漏进 PostgreSQL 产物且 rc=0**（多行块注释的收尾行同理）。trivia = 空白 / `--` 至行尾 / `/* … */` 整段，逐字符推进；注释前缀逐字保留、代码从第一个真实字符开始。
- **单句白名单里的 `;` 也走同一裁定**：`@run` 取值要求「只读、单句」，旧判据是裸 `contains(";")`，于是字面量/注释里的分号把合法单句判成多句（`SELECT ';' AS sep`、`SELECT 1 -- a; b` 被拒，`@run` 取不到值）。句数判定必须复用 `split_statements`（引号/注释/美元引用/反引号内的 `;` 不切分），并忽略只有注释的尾块（`SELECT 1; -- done` 仍是一句）。

## AH. 「分类前的 trivia」与「参数的别名/未知值」（R272）

两处缺口都在**入口判定**上：一处把注释当成了内容，一处把未知值默默当成默认值。

- **括号组分类必须先跳过注释 trivia**：`deps` 的 `group_starts_query` 用「组内首个词是不是 `SELECT`/`WITH`」区分查询组与表达式组（§AG）。旧实现只跳空白，因此 `FROM (/* note */ SELECT …)`、`FROM (\n-- note\nSELECT …)` 的首词是注释 → 误判表达式组 → 组内的 `FROM`/`JOIN` 一律不计结构，**子查询的真实表从 deps/plan/lint 里整体消失（rc=0）**。判据：分类前把空白、`--` 行注释、`/* … */` 块注释当作 trivia 消费；`/*` 未闭合按「吞到结尾」处理。注释不是组内容。
- **`dialect` 参数必须归一后要求有渲染器，未知值不得回退默认**：MCP `vsql_emit` 旧分支只认精确字符串 `"postgres"`，其余（`"pg"`、`"PostgreSQL"`、拼错的 `"sprak"`）全部静默按 Spark 渲染并返回成功——调用方要 PG 却拿到未改写的 `INSERT OVERWRITE TABLE`，且没有任何诊断（「接受即生效」的假绿类）。判据：与 CLI 共用 `@core.parse_dialect_spec` 归一（`pg`/`postgresql`→`pg`、`sparksql`→`spark`、大小写无关），再经 `@dialect.select_dialect` 要求确有渲染器；合法但无渲染器（`sqlite`/`oracle`）与未知名都返回显式工具错误。

## AI. trivia 盲区（CTE / 逐行词扫描）与「写入不在语句头」（R273）

R272 已在「括号组分类」和「参数归一」两处收口入口判定；本轮三处是同一类盲区的**另外三张脸**：前两处忘了「语句块自带前导注释」，最后一处忘了「写入子句可以不在语句头」。

- **CTE 扫描也必须先跳过 trivia**：`analyze/deps.mbt::cte_scan` 用 `skip_ws` 之后判 `with` 前缀，只跳空白不跳注释；而语句块（`split_stmt_blocks`）会保留前导 `--` 注释、`/* */` 块注释与 `--@sql` 指令行。于是 `--@sql s1` + `WITH c AS (SELECT * FROM ods.t1) SELECT * FROM c;` 一个 CTE 别名都没收集到，`FROM c` 成了**幻灵读边**：plan/lineage 多一个 DAG 节点，lint 多一条假 `W_UNCOVERED_DEP ... c`。判据：同一函数族里 `lead_kw_pos` 早已走 `skip_ws_comments`，**任何「判语句头」的扫描都必须用同一个 trivia 消费者**；返回偏移仍按「视图内绝对偏移」保持一致（`lead_kw_pos` 的 `p + end` 因此无需改动）。
- **逐行词扫描没有跨行状态**：`analyze/lint.mbt::dangerous_findings` 与 `missing_annotation_findings` 的 `has_sql` 探测都拿**裸行文本**做词扫描。行级扫描的引号/注释状态每行重置，于是多行块注释（`/* note` / `DROP TABLE x` / `still note */`）或多行字符串字面量里的危险词被当代码——报**假 `W_DANGEROUS`**（纯注释文档里提到 `SELECT` 也被判「像 SQL」）。判据：需要行号但需要跨行状态时，用 `@core.scan_sql_line` 逐行取 **code**（唯一词法真源），并对「本行起始已在数据区间内」的行整行跳过——为此新增 `@core.SqlScanState::in_data_region()`（引号 / 反引号 / 美元引用 / 块注释任一非空，**忽略 paren 深度**：深度 > 0 是正常 SQL，不是数据）。只换 code 不跳过是不够的：`code` 保留引号内数据（边界判定要看行尾 `;`），多行字面量正文仍会被命中。
- **写入子句不在语句头 ≠ 没有写入**：`dialect/postgres.mbt::rewrite_insert_overwrite` 只在 trivia 之后的首个位置检查 `insert overwrite table `。Spark 允许 `WITH src AS (...) INSERT OVERWRITE TABLE t SELECT ...`，此时前缀是 `with`，整条语句**原样透传 → Spark 语法静默漏进 PostgreSQL 产物**（`emit-sql --dialect postgres` 实测 rc=0、无诊断；§AG 的「同一行块注释」是同一族的浅层，本轮是 CTE 这一层）。判据：语句头是 `with` 时，用 paren + 引号 + 注释感知的扫描定位**顶层** `insert overwrite table `（CTE 体在括号里，深度 > 0 不匹配），拆出 CTE 子句后输出 `DELETE FROM t[WHERE ...];` + CTE 子句 + `INSERT INTO t <select_body>`——PG 里 CTE 属于 INSERT 语句，故 DELETE 必须独立在前。`EXPLAIN …`、字面量与注释里的同形文本一律不匹配（旧透传行为保持）。


## AJ. 「有判据没人调用」与首词/单列的**执行面**（R274）

R271 修好了 `run_query_allowed` 的**判据**（分号走数据区间），却没人问它是否**被调用**：本轮实测证明它自 W6 起就是死代码，§2.2 的只读白名单从来没在真执行路径上生效。同一轮里另有两处「判据判在了错的面上」：首词判在原始文本（注释被当代码）、单列要求从未落到底。

- **判据存在 ≠ 判据生效**：`adapters/cli/sqlite_ffi.native.mbt::sqlite_eval` 直接把 SQL 送进 C 桥，C 注释写着「already whitelisted」，而全仓 `@core.run_query_allowed` 零调用（只有 core_test 用例）。实测（native `run --db`，rc=0）：`@run_sqlite 'PRAGMA journal_mode = WAL'` 真的执行并落库（再读仍是 `wal`）。当前唯一兜底是 C 桥「0 列 → -4」的巧合——它挡掉了 `CREATE/INSERT/DROP`，但 `DELETE/UPDATE/INSERT … RETURNING`（≥1 列）与 `PRAGMA <x>=<y>` 返回列，照样真执行。**R1 唯一允许的执行面（内嵌 sqlite）因此是可写的**。判据：白名单必须落在**唯一真正执行的那一层**（`sqlite_eval`），拒绝码用 `E_RUN_DENIED`（策略拒绝，不是 config/FFI 失败）；FFI 失败码要逐码给可行动 message，不能只回 `failed (code N)`。
- **「首词」判在 code 上，且必须是词**：旧实现 `starts_with_ci(raw, "select")`。① 以注释开头的合法只读单句（`/* nightly */ SELECT 1`、`-- daily\nSELECT 1`）被拒——与 R271/§AI 的「注释不是代码」同一条判据；② 前缀不是词边界，`selectx` / `withhold` 通过白名单、只能在 sqlite prepare 阶段才失败。判据：先消费前导 trivia（空白 + `--` 行注释 + `/* */` 块注释，未闭合块注释 = 没有代码），再按词边界比关键字（后一个字符非标识符字符，故 `SELECT/*c*/1` 合法、`selectx` 不是关键字）。
- **单列是结果契约，不是「取第一列」**：§2.2 写的是「必须单列」，C 桥只判 `column_count < 1`，于是 `SELECT 1 AS a, 2 AS b` 静默返回 `a`（实测 rc=0，错值无诊断）。判据：`sqlite3_prepare_v2` **不执行**语句，所以在 prepare 之后、`sqlite3_step` 之前按 `column_count > 1` 拒绝（-6）零副作用；多语句同理按「单句」拒绝，旧的「只执行首条」不再是契约（它从未校验后续语句，且 §2.2 明确要求单句）。


## AK. 「判据只认一种写法」：内嵌引用 / 内嵌占位 / 转义的一半（R275）

R273/R274 收口的是**判据的入口**（先跳 trivia、判在真执行层）；本轮三处是同一类退化的另外三张脸——**判据只看一种书写形态**，换个等价的写法就静默失效。三处都不是新语法，而是「文档承诺的 error/warning/契约在合法输入上不生效」。

- **`E_PARALLEL_VAR` 的判据必须是「引用」，不是「整串 `${X}`」**：旧实现要求 `parallel_work_id` 首两字符是 `${` 且末字符是 `}`，于是拼接形态 `parallel_work_id="job-${nope}"`（固定前缀 + 变量，最自然的写法）**整段不匹配判据** ⇒ 未定义引用静默通过（rc=0，只有 advisory 的 `W_VAR_UNBOUND`），而同一个名字写成 `${nope}` 才报 error。判据：引用集合取自 `@core.render_sites`（渲染守卫的同一真源），天然带 escape-wins（`$${nope}` 渲染后是字面量，不是引用）与内嵌提取；日期表达式 `{run_date-1}` 仍归 `W_DATE_WITHOUT_BIND` 的 warning 口径，**不把 advisory 升成 error**。同一文件里的 `each_subst_ref` 是这条判据的另一个消费者（`W_VAR_UNBOUND`），两处由此同源。
- **动态表名占位不只看 token 首字符**：`analyze/deps.mbt` 的占位判据原本只看 `FROM`/`JOIN` 后 token 的**首字符**是 `{` 或 `${`。占位埋在名字里的写法（`FROM dwd.t_${sfx}`、`FROM "${db}".orders`）首字符是普通表名/引号，于是走 `table_token`，而 `is_tbl_char` 不含 `$`/`{` ⇒ 在占位符处截断，产出**幽灵读边** `dwd.t_`：不存在的表进了 deps / plan statements / lineage / DAG，lint 还配一条假 `W_UNCOVERED_DEP`，且不报 `W_DYNAMIC_TABLE`（G1 的 `dynamic=true` 语义被绕开）。判据：按**整段表表达式**判定——只收集表名可能出现的字符（标识符字符、`.`、反引号、双引号、`$`、`{`、`}`），遇到空白 / `,` / `;` / `)` / 注释起始 `/` / 字符串起始 `'` 即止；段内出现 `{` 即动态（`${X}` 与 `{X}` 都含它）。**边界在位**：注释里的 `{`（`FROM ods.t/*{x}*/`）与字符串字面量里的 `{` 都不属于表表达式，不得因此丢掉真实读边。写入侧（`INSERT INTO dwd.t_${sfx}`）仍是已知边界，动态写目标尚无载荷字段承载，不在本轮范围。
- **一条转义判据有两份实现时，C0 会漏一半**：`adapters/cli` 与 `adapters/mcp` 各有一份 `json_escape`。mcp 侧 R248 已补 `c < 0x20 → \u00XX`（JSON 规范禁止字符串内出现裸控制字符），CLI 侧只对齐了引号/反斜杠/`\n`/`\r`/`\t`。诊断消息会回显用户输入（`E_SINK_UNKNOWN` 回显整条 `--@sink` spec），于是 `lint --json` / `preflight --json` 产出**非法 JSON**，runner 的 `JSON.parse` 直接抛 `Bad control character in string literal`——结构化诊断通道整体失效，而退出码/人类可读输出都「看起来正常」。判据：JSON 转义必须覆盖全部 C0；两份实现要么同源，要么各自被锁钉住（本轮选择补 CLI 侧并加锁，避免跨包 import 把 adapter 之间耦起来）。

## AL. 「不可静态表达就报错，不要伪造一个」：动态分区 / 协议 id（R277）

§AJ–§AK 收口的是判据入口与书写形态；本轮两条是另一种退化——**输入是合法的，输出却必须替它编一个不存在的语义**，于是实现选了「编一个」：

- **方言改写只能改写「可静态表达」的那一半**：`INSERT OVERWRITE TABLE t PARTITION (...)` → PG 的 `DELETE FROM t WHERE <谓词>` 要求分区是**静态**的（`key = 'literal'`）。Spark 的动态分区写作裸列名（`PARTITION (dt)` / `PARTITION (dt='x', hr)`，语义是「按查询结果写分区」），旧实现把每项原样拼进 `WHERE … AND …`，实测输出 `DELETE FROM t WHERE dt;` / `DELETE FROM t WHERE dt='x' AND hr;`——缺 boolean 表达式，**非法 PostgreSQL，却 rc=0**（与 R250/R257/R269/R273 同族：接受即生效的假绿）。两条「编一个」的诱惑都要拒：补 `IS NOT NULL` 会删错行（静态谓词猜不出查询会产出哪些分区值），退化成全表 `DELETE FROM t` 会删掉不该动的分区（数据丢失）。判据：改写器只接受**带顶层 `=` 的静态谓词**（引号/括号感知——`dt='a=b'` 的值里有 `=` 但仍是静态），不可表达者 fail-closed（`E_DIALECT_PARTITION`），由调用方决定怎么处置；旧 String 接口对不可改写者保持**原样透传**，绝不产出半改写文档（部分语句已 DELETE+INSERT、另一条还是 Spark 语法，比原样更坏）。CLI / MCP / playground 三个调用方都走 checked 形态，否则「有判据但没人用」就是 R274 的老坑。
- **协议字段的回显不做类型收窄**：JSON-RPC 2.0 / MCP 的请求 `id` 可以是 Number 或 String，实现只匹配 `Number` 并把它当唯一形态，其余落到「通知 → 不响应」分支，于是 `{"id":"abc-1",…}` 的 `initialize` / `tools/list` / `tools/call` **一个字节都不回**（native stdio 实测 0 字节；换 `"id":1` 正常）——客户端只能悬挂到超时。判据：请求 id 按**线上原样**回显（Number → 整数文本、String → 转义后的引号文本），不要 `to_int()` 收窄（顺带修好超 Int32 的数字 id 回显失真）；「没有 id」才是通知。**同一语义不要留两份帧构造器**：本轮的 `*_response_raw` 是唯一实现，Int32 版本是薄包装，旧的无前缀版本直接删除。
## AM. 「声明了一半」与「文档承诺了、实现只做了解析」：saves 视图 / `dir:` 落盘（R278）

§AL 是「输入合法却必须编语义」；本轮两条是**同一个承诺只兑现了一半**，而另一半正是消费方需要的：

- **同一契约的列不许只落一个视图**：`plan.json` 的 `saves[]` 是 `{path, line, mode}`，`plan.db` 的 `saves` 表却停在 `(path, line)`——G3 加 `mode` 时只改了 JSON 一侧。两个视图同内容（AGENTS §1；§AA 已为 `vars` / `checks` 立过同一条律），缺列即缺陷：读 sqlite 的执行器拿到的写模式是空串，「覆盖还是追加」无从判断。判据：**任何新列必须两视图同时落**，`kind` 也是（`file` = 整段写该路径 / `dir` = 每段一个文件），否则下游会把目录名当文件名写。
- **canonical 形态「能被解析」不等于「能用」**：`--@save dir:'目录'` 是 SYNTAX §4.7 的 canonical 形态，文档承诺「每段出一个文件」。实际链路四处都只做了前半截——scan 校验引号后把 `dir:'out/d'` **原样**存进 `SaveSpec.path`（于是 plan.json 携带一个不是路径的字符串）、CLI 把它当文件名 `write_or_die` 直接 rc=3 且一个文件都产不出、lint 用「路径必须含循环变量」的 file 形态规则把 `dir:'out'` 判成 `E_SAVE_LOOP_FIXED`。判据：`SaveSpec` 显式带 `kind`，`dir:` 在 scan 层剥掉前缀与引号只留目录；落盘按段命名（无名段 `seg<idx>.sql`、静态展开循环 `<循环名>=<值>.sql`）；`mode=dynamic` 循环无法在编译期枚举迭代值，**不猜名字**（猜出来的会被后一次迭代覆盖，正是 `dir:` 要防的事）而是 fail-closed `E_SAVE_DIR_LOOP`，lint 期同判。
- **写模式 token 只认空白分隔的尾部**：旧实现用 `path.find("mode=")` 任意位置匹配，合法路径 `out/mode=1.sql` 被判成「mode=1.sql」而报 `E_SAVE_MODE`。判据：路径里出现 `mode=` 三个字符不等于作者在声明写模式；只有最后一个非引号空白后的 token 以 `mode=` 开头才算（引号内空白不是分隔）。

三条都是「判据存在但只覆盖一半」的变体：落列只落 JSON、落盘只做解析、匹配只看子串。

## AN. `FROM` 后面是**表引用列表**，不是一个 token（R279）

§R271/§R273 判的是「关键字出现在哪个语法位置」；本轮四条的共性更靠前一层：**位置对了，但只消费了位置的第一个 token**。

- **`FROM` / `JOIN` 引入的是表引用列表**：逗号分隔项、`[LEFT|RIGHT|FULL|INNER|CROSS|NATURAL|SEMI|ANTI] [OUTER] JOIN <项>` 链、以及 `'(' table_ref ')'`（PostgreSQL / Spark 文法里表引用可以加括号）。旧实现「取关键字后的第一个 `table_token`」，于是 `FROM ods.a, ods.b` 只读到 `ods.a`（`ods.b` 从 deps / plan statements / lineage / DAG / lint 里彻底消失，还会给它配假 `W_UNCOVERED_DEP`），`FROM (ods.a)` 与 `JOIN (ods.b JOIN ods.c …)` 更是整体零读边（`table_token` 对首个 `(` 返回空串，而该括号组又被判成 expression group）。判据：**按子句枚举**，不是按 token 取。
- **「看着像表」的东西必须显式排除**：查询组 `(SELECT …)` / `(WITH …)` / `(VALUES …)`（其自身 `FROM` 由全局扫描收边，别在括号里再造一遍）、表函数 `UNNEST(…)` / `EXPLODE(…)` / `TABLE(…)`（名字后面紧跟 `(`）、`LATERAL (…)` 包装、`ONLY t` 的 `ONLY`、以及 `JOIN … USING (col, …)` 的**列清单**。把 `UNNEST` / `LATERAL` 当表名产出读边是同一族的反向错误（幽灵边）。
- **子句关键字是列表的终止符**：`WHERE` / `GROUP` / `ORDER` / `HAVING` / `LIMIT` / `ON` / `USING` / `UNION` / `QUALIFY` / `WINDOW` / `LATERAL` / `TABLESAMPLE` …。`GROUP BY a, b`、`ORDER BY 1, 2`、`IN (1, 2)`、`f(x, y)` 里的逗号都不是表分隔符——它们是「逗号」但不是「这里」。
- **`DELETE … USING <表列表>` 的 USING 也是读源**：PostgreSQL 允许借另一张表过滤删除，旧实现只报写目标（借事实表删除看起来什么都没读）。判据：语句头是 `DELETE` 且 `USING` 后第一个非空白字符不是 `(`（那是 JOIN 的列清单）时，按表列表枚举。

**协议侧的同一条律（`id` 回显）**：判「这是通知还是请求」要看**规范全集**——JSON-RPC 2.0 §4 的 id 是 String / Number / **NULL**（含 null 必须回帧），只有「没有 id 成员」才是通知；数字 id 按**原始词形**回显（`to_int()` 是 32 位且会饱和：`4294967297` → `2147483647`、`1.50` → `1.5`，等于替请求方换了一个 id，比不回帧更难查）。判据：回执里的 id 必须与请求逐字可配对。
## AO. 「同一语义的两条路径」要共用同一个读取器；上限与去重键也是契约（R280）

§AN 把 `FROM` 之后的表引用做成了列表。本轮四条都在问同一个问题：**§AN 的判据是不是只在一条路径上生效**。

- **同一语义两条路径 = 两份实现**：`FROM` 走 `walk_from_clause` / `parse_table_item`（§AN 的表项读取器，排除表函数 / `LATERAL` / 括号组），而 `JOIN` 另有一条独立循环仍用裸 `table_token`——因为 `walk_from_clause` 在 `ON` / `USING` 处停，`… JOIN b ON … JOIN c` 只能靠这条路径。于是**同一个 `JOIN` 关键字，两种行为**：`FROM a CROSS JOIN UNNEST(arr)` 在 FROM 路径不造边、在 JOIN 路径造 `read UNNEST`（同理 `read EXPLODE` / `read TABLE` / `read LATERAL`），幽灵节点进 `graph`、假 `W_UNCOVERED_DEP` 进 `lint`。判据：表位上的**每一个**入口都调同一个读取器，并且按项自己的 `via_join` 定 read/join（否则括号组会在两条路径上落成两种 kind，去重也救不回来）。
- **去重键要含「谁的边」**：`add_edge` 的键 `(table, kind)` 丢掉语句标签，`flatten_graph` 汇总时把**跨语句**的同表同 kind 边折叠成一条：两条 `SELECT … FROM ods.a` 在 statements 里都有 `read ods.a`，edges 里只有第一条；两条 `INSERT INTO dwd.t` 只出一条写边。报告自相矛盾，读 `edges` 的消费者少算。判据：边的身份 = `(stmt, table, kind)`；语句内标签恒定，语句内的双路重复仍照旧折叠。
- **循环上限是静默契约**：`walk_from_clause` 的 `rounds < 64` 配「每表约 3 轮」= 23 张表以上**静默**截断（40 张只报 22 条，rc=0 无诊断）；`cte_scan` 的 `round < 64` = 第 65 个 CTE 别名不收集，`FROM c70` 变成幽灵读边。两处的循环本身都单调推进（各分支要么前进 `pos` 要么 break），上限只该是病态输入护栏。判据：**自终止的循环不要给「看似够用」的小上限**；要给就给到任何合法输入都够不着的量级，并在注释里写明「这是护栏不是语义」。

**共性一句话**：判据写对之后，还要问「它被几个入口调用」「它的键包含哪些维度」「它的上限会不会吃掉合法输入」——这三问分别对应本节的前三条。

## AP. 写语句的**修饰符**也是语句头的一部分；冲突消解要收敛到「全局唯一」（R281）

§AO 收口了读边的入口数、去重键与上限。本轮三条换一个角度问：**语句头的关键字序列是不是「一个关键字 + 一个表名」**，以及**冲突消解跑两遍是不是真的就没有冲突了**。

- **`INSERT` 与表名之间可以有修饰符**：`insert_target` 只跳过 `OVERWRITE` / `INTO` / `TABLE`，于是 MySQL 的 `INSERT IGNORE [INTO] t` 把 `IGNORE` 当表名（写边 `IGNORE`、真表 `dwd.i1` 无边），SQLite 的 `INSERT OR REPLACE|IGNORE|ABORT|FAIL|ROLLBACK [INTO] t` 把 `OR` 当表名——**幽灵节点进 DAG、假 `W_UNCOVERED_DEP` 进 lint、真写表在血缘里彻底不可见，rc=0 无诊断**（与 §AK/R256 的 `UPDATE` 无写边同族）。SQLite 是本仓内嵌默认方言（`@run` 缺省）、MySQL 是 `dialect/mysql.mbt` 已实现的方言，两者都在承诺范围内。判据：修饰符按**白名单**跳过（`OR` / `IGNORE` / `REPLACE` / `ABORT` / `FAIL` / `ROLLBACK` / `LOW_PRIORITY` / `HIGH_PRIORITY` / `DELAYED`），且**只有当它后面还跟着子句关键字或另一个修饰符时才跳过**——否则 `INSERT INTO ignore` 会把一张真叫 `ignore` 的表吃掉（反向缺陷）。
- **`REPLACE` 是写语句，不是「无写边」**：MySQL 的 `REPLACE [INTO] <t>` 是「插入并覆盖」的 upsert，旧实现只收它的 `SELECT` 读源、整条写边消失（同一份文件里的 `INSERT … SELECT` 却有写边）。判据：语句头关键字集合必须把方言里的写语句收全；`REPLACE` 记 `Insert` 类（数据流向相同，且 plan schema 的写 kind 保持闭集）。
- **两遍式冲突消解不闭合**：`emit_mermaid` / `emit_dot` 的 node id 是「清洗 → 统计 **base id** 冲突 → 仅冲突者加哈希后缀」。冲突检测只比 base，于是当某张表的 base id 恰好等于**另一张表追加后缀后的 id** 时（`ods.users` + `ods_users` 撞车得到 `ods_users__50yd`，再加一张真叫 `ods_users__50yd` 的表），两遍式给出**重复 id**，mermaid/DOT 把两张真表画成一个节点——正是 §258 承诺「两张表都保留」所禁止的。判据：消解必须跑到**不动点**（只要还有重复就继续加盐重算，直到无重复或到护栏上限），而不是「假设一遍就够」。

**共性一句话**：语句头不是「关键字 + 表名」的二元组，而是「关键字 + 可能的修饰符序列 + 表名」；冲突消解不是「检测一次」而是「收敛到无冲突」——两处都是「做了一半就宣称做完了」。
## AQ. 「守卫写成恒假」与「吸附后粘住」：无 SQL 的块 / 段修饰符的作用域（R282）

§AN/§AO/§AP 收口的是**读边**（谁被读、被读几次、读边怎么去重）。本轮换到两侧各问一句：**一段文本凭什么算「一条语句」**，以及**一个段修饰符凭什么只作用于一段**。

- **守卫的收尾分支要按「正常路径」写，不是按「空输入」写**：`analyze/sqltext.mbt::is_directive_only` 的循环体已经对每个非空行做了判定（不满足就 `return false`），收尾却写成 `!seen`——这只对**空文本**为真，而两个调用点都已先 `!text.trim().is_empty()` 排除了空文本。于是「纯注解块不是语句」这条守卫**从未生效**（死代码），`--@check` / `--@depgate` 组与 SQL 之间隔一个空行就单独成了一条语句：`plan.statements[]` 多出 `{"text":"--@check …\n--@depgate …","deps":[]}`，`plan.db` / `deps` 同样多一条，按语句派发的执行器会拿到一个只含注释的 no-op 节点（`sqltext.mbt` 自己的注释就写着「免得 plan.json / deps 出现幽灵节点」，只是它没执行）。判据：**全称量化谓词的收尾返回值就是「空集合」那一支**（全为真 → `true`），且新增/收毛这类守卫时先问「它在什么输入下会返真」——恒真/恒假都算没写。
- **「无 SQL」不等于「无一 `--@` 行」**：把上面那条修好后还有一半——纯**注释**块（`-- 说明` + 空行 + SQL）同样不是语句，旧判据只认 `--@` 前缀，于是注释块照样成为 plan 语句。判据：按「剥掉注释后还有没有代码」判（复用 `@core.scan_sql_line`，与 `W_DANGEROUS` / `W_VAR_UNBOUND` 同一数据区间口径）；但**注解行不是注释**——`--@block b { SET x=1; --}` 的 `{` 之后就是真 SQL，必须先走 `is_directive_line`（BUG-8 的口径不能因这次收口而回退）。
- **段修饰符的作用域是「一个逻辑段」，不是「到文档结尾」**：SYNTAX §4 前言 / USAGE §9 都写「段修饰符只作用于紧随其后的那一段 SQL（吸附后清空）」，`plan.json` 的 `segments[].dialect` 也是逐段记账；但 `dialect/render.mbt::render_dialect` 命中 `Dialect` 段后把 `has_renderer` 一路带到末尾 ⇒ 第 2 段起全部按同一方言渲染（`--@dialect pg` + 两条 `INSERT OVERWRITE TABLE` → 两条都变 `DELETE + INSERT`，而 plan 里只有第一段有 `dialect`）：**声明面与执行面各说各话**。判据：状态的生命周期要与它的语义作用域同长——「绑定下一段」的状态必须在那一段落盘后清空；`--@block` / `--@loop` 整块是一个节点（AGENTS §4），故作用域按区块深度计，归零才清。

**共性一句话**：一个「守卫/状态」的失效有两种典型形状——**收尾分支写反**（恒真或恒假，等于没写）与**生命周期比语义长**（该清的时候不清）；两者都不报错，只让下游安静地多出一条幽灵语句或多应用一次改写。
## AR. 关键字分隔只认单空格 / 有错误通道却没走 checked（R284）

§AQ 收口的是「守卫/状态」。本轮问两个更靠边的点：**词边界之间的空白算不算语法**，以及**同一判据的调用点是否都在用 fail-closed 形态**。

- **关键字之间的空白不限于单个 ASCII 空格**：`dialect/postgres.mbt::rewrite_insert_overwrite_checked` 用固定前缀 `"insert overwrite table "` 做 `has_prefix`，于是 `INSERT\nOVERWRITE TABLE t`、`INSERT  OVERWRITE TABLE t`、`<TAB>` 分隔这三种合法排版整条漏改，Spark 语法原样漏进 PostgreSQL 产物（rc=0、无诊断）——与 R269「表名只认空格」同族。判据：语句头按**词边界 + 空白游标**匹配关键字序列（`insert_overwrite_head_end`，与 CTE 路径同一判据），表名与 `TABLE` 之间必须至少有一个空白字符。
- **有错误通道的调用方必须走 checked 形态**：`dialect/render.mbt::render_dialect` 返回 `Result` 却调用非 checked 的 `transform_document`，动态分区（`PARTITION (dt)`）的错误被吞掉 → `--@dialect pg` 段原样透传 Spark 语法；`emit/emit.mbt::emit_sql` 同样。判据：R277 定的 `E_DIALECT_PARTITION` 是「不可改写即 fail-closed」，凡返回 `Result` 的入口都不得回落代表值；旧 String 接口的「原样透传」只留给确实没有错误通道的调用方。

- **同族第三处调用点**：`dialect/diff.mbt::render_under` 用 `transform_document`（无错误通道，失败静默原样返回）——`dialect-diff` 在 postgres 栏原样打印 Spark 动态分区语法、rc=0。它虽无 `Result` 签名，但已有 `scan error`/`render error` 前缀约定，即事实上的错误通道；现改走 `transform_document_checked` 并对齐为 `dialect error: [E_DIALECT_PARTITION] …`。

**共性一句话**：`"a b c "` 这种把分隔符写死的字面量前缀，是「R269 修了后一半、前一半还在」的典型；而「有 Result 却用吞错的包装」等于把判据重新变回 fail-open。