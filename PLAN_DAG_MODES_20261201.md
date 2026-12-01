# PLAN — vsql 节点模型与 DAG 生成（v0.6，已拍板）

> 2026-12-01。取代 v0.5 及更早版本（v0.4→v0.5 变更见下；v0.5→v0.6 见 §14/§15）。生效后，`PLAN_FOLDER_ORCH_20261201.md` §一「节点粒度」以本文件为准。
> 语法裁定依据：`docs/GRAMMAR_NOTES.md`（现网 `vsql_syntax.md` 读档裁定，2026-12-01 完成）。
>
> **v0.4 → v0.5 变更**：
> 1. **核对清单全部裁定**（`sep` 写法 / `@save` 两形态 / expr 求值时机 / 头部未知参数），详见 GRAMMAR_NOTES §A。
> 2. **兼容性修正三处**（GRAMMAR_NOTES §B）：① 节点 = 段（修饰符绑定区域），段内 `;` 多语句属同一节点执行期顺序跑，不是图切分；② loop 名可省（自动 `loopN`）；③ `@run/@run_pg/@run_file` 只识别不执行，求值归执行器（**该条已由三轮/四轮修订：方言家族化 + sqlite 内嵌例外，见 §1.1 / §14**）。
> 3. 用户拍板收口：`parallel_work_id` 定名、可省略且**缺省 ≡ `''`（并行）**；**不提供裸 `}` 兼容**（严格 `--}`，py 版后续同步改造）。
> 4. 二轮拍板（2026-12-01，§11）：**B1 节点=段确认**（W6 开解析器）；block 前置 `@check`/`@save` 允许（新增 `E_SAVE_NO_WRITE`）；`W_RESIDUAL_BRACE` **P1 收窄**（只扫 `${` 残留，不做全量花括号配对）；新增 **§12 运行时分发架构**（MoonBit 静态链接 native CLI 吐 plan.json，不做 .so；v1 pyspark 薄运行时、jvm-runtime 等 runtime 矩阵（§12））。
> 5. 三轮拍板（2026-12-01）：**`@run` 家族方言化**——`@run` 走配置选定的默认方言（缺省 `sqlite`，由 mbt 内嵌执行），新增 `@run_sqlite/@run_pg/@run_mysql/@run_oracle/@run_spark`；新增 **§13 配置文件 schema**（dialects 注册表，凭据只引用不落明文）。
> 6. 四轮拍板（2026-12-01，§14）：**sqlite 求值时机维持 build 纯编译**（不改）；**方言 canonical=`spark`**（别名归一维持）；**Oracle dsn 宽容三形态**（easy connect 缺省）。
>
> v0.4 变更（沿用）：语法兼容原则——现网构件文法一律沿用；新增 `--@after` / `--@block` / 终结符 `--}`（后有 `--@dep` 加入，**合计四个**，见 §0）。
> v0.3 变更（沿用）：`--@block` 合并多语句；`--@after` 可堆叠；warning 可配置升 error。
> v0.2 变更（沿用）：取消血缘/段序双模式，DAG 唯一由段序生成，血缘降级为推断式辅助；直接前驱制 + 最小化 + 子集上溯。

## 0. 语法兼容原则

| 类别 | 处理 |
|---|---|
| 现网已有构件（`@var` / `@loop` / `@check` / `@depgate` / `@resgate` / `@sql` / `@save` / `parallel_work_id` / `@run` 系列） | **文法与语义一律沿用现网**，裁定记录见 `docs/GRAMMAR_NOTES.md` |
| 工程级新增（四个） | `--@after`（文件级依赖）、`--@block`（语句分组）、`--@dep db.tb`（外部/动态表名钉住）、终结符 `--}`。（`--@node` 已废弃，见 §15.2-D1） |
| 冲突裁决 | 与现网文法冲突处，以现网为准；v2 差异见 GRAMMAR_NOTES §D（语法）与 §E（配置与方言） |

## 1. 文件结构规则（语法层）

| # | 规则 | 说明 |
|---|---|---|
| F1 | **一个文件至多一个 `@var`，必须在顶部，块式**：`--@var { ... --}` | 体用现网文法（§1.1）；重复/段后出现 → `E_VAR_DUP` / `E_VAR_POS` |
| F2 | `@var` **不是节点** | 只声明本文件后续内容如何渲染变量 |
| F3 | **节点 = 段（修饰符绑定的 SQL 区域）**：从修饰符/上一段结束到下一注解或文件尾；段内顶层 `;` 切出的多语句属同一节点、执行期顺序跑 | 依据 GRAMMAR_NOTES §B1；连写多条无修饰符语句 = 一个段一个节点，顺序保序 |
| F4 | 段序即执行序 | DAG 边的来源 |
| F5 | **`@loop` 是一个段**：`--@loop [名](<loopvar>[, 'sep']) [parallel_work_id=".."] { ... --}` | 名可省（自动 `loopN`）；体内可含多条 `;`，体内不再切节点；不支持嵌套 |
| F6 | **`@block` 是一个段**：`--@block <名> { ... --}` | 见 §1.2 |
| F7 | **块终结符统一 `--}`，严格模式** | 见 §1.3；**不提供裸 `}` 兼容**（已拍板） |
| F8 | 无段的文件（只有 `@var`）→ `E_NO_NODE` | |

### 1.1 `@var` 块体文法（现网沿用）

```text
--@var {
  DS   <- '20261113' ;                                # str 字面量（\' \\ 转义）
  MD   <~ 'd:/tpl/month_end.sql' ;                    # file：延迟到段渲染注入（可拿循环当前值）
  MD2  <~ 'path.sql' '{start_ds}'="..." ;             # file + 占位符映射
  MONS <- get_months(run_date, 3) ;                   # expr：bind 期求值
  --@run        CHK  <- 'select max(ds) from db.cal' ; # 默认方言（缺省 sqlite，mbt 内嵌执行）
  --@run_sqlite N    <- 'select count(1) from t' ;     # 显式 sqlite（= 默认形态）
  --@run_pg     RATE <~ 'path/fx.sql' ;                # PostgreSQL（§13 配置连接）
  --@run_mysql  M    <- 'select ...' ;                 # MySQL
  --@run_oracle O    <- 'select ...' ;                 # Oracle
  --@run_spark  S    <- 'select ...' ;                 # Spark SQL
--}
```

- expr 命名空间：`run_date`、`get_months/get_days/get_weeks`、`vDF/vPg` + 此前变量；`list/tuple/set` → `,` 拼接。
- **`@run` 家族 = 方言化取值变量**，方言由注解后缀决定：`@run` 走配置 `dialects.default`（缺省 `sqlite`）；`@run_sqlite` / `@run_pg` / `@run_mysql` / `@run_oracle` / `@run_spark` 各走**显式方言**（不受 `default` 影响）。取值规则全方言一致：单语句 `select/with` 白名单、单列、自动 `limit 1000`、值 `,` 拼接、`NULL` 跳过、0 行空串（规则同现网；**报错文案按方言定制**）。
- **求值归属**：`sqlite` 由 mbt 内嵌执行（§12 唯一内置方言，唯一例外；**仅在 `render`/`run` 期发生，`build` 永不执行**，见 §14.1）；`pg/mysql/oracle/spark` 一律 **runtime-bound**，由对应 runtime 按 §13 配置连接求值；mbt 只做结构化（kind=`run` + `dialect` + `run_form` + SQL 原文），依赖 run 变量的段骨架保留 `${VAR}`，对应变量在 `vars.bound` 记 `run`（未求值态）；run 变量参与循环边界 → `loops.mode=dynamic`。
- 所有定义以 `;` 结尾、自上而下求值；行尾 `;` 规则以核对结论为准（GRAMMAR_NOTES §A）。

### 1.2 `--@block` 规则

| 规则 | 说明 |
|---|---|
| 必须有名 | `--@block prep { ... --}`；缺名 → `E_BLOCK_NAME`；块名作节点显示名 |
| 不嵌套 | → `E_BLOCK_NESTED` |
| 体内禁 `@loop` | → `E_BLOCK_LOOP` |
| 整体一段一节点 | 体内多语句合并执行；`#N` 计数占一位 |
| 位置 | 仅文件顶层（loop 体内不允许） |
| 前置修饰 | 允许 `--@check` / `--@save`（已拍板）：语义 = 作用于块的收尾产出；`@save` 归属块内最后一条写表语句，块内无写表 → `E_SAVE_NO_WRITE`；`--@sql` 禁用（块名即段名） |
| 用途 | `SET/USE/ADD JAR` 会话前导合并为单节点 |

### 1.3 块终结符 `--}`（统一、严格）

| 规则 | 说明 |
|---|---|
| 终结判定 | **行尾**以 `--}` 结束即收块；`--}` 前同行文本仍属块体（支持内联 `--@block prep { a; b --}`） |
| 统一适用 | `@var` / `@loop` / `@block` 三种块共用；`--@endloop` 废弃 |
| 未闭合 | `E_BLOCK_UNCLOSED` / `E_LOOP_UNCLOSED` / `E_VAR_UNCLOSED` |
| 兼容 | **不提供裸 `}` 兼容**（已拍板）；存量模板机械替换，py 版后续同步改造 |

## 2. 节点模型

### 2.1 三定律

1. **节点不跨文件**：`node.file` 必填，禁止跨文件合并。
2. **文件内按段成节点**：一个段（修饰符绑定 SQL 区域 / `@block` / `@loop`）= 一个节点或一组迭代节点。
3. **loop 是节点生成器**：按 loop 变量值序列展开，每个迭代执行完整循环体。

### 2.2 loop 展开（现网语义 + 已拍板差异）

| 项 | 规则 |
|---|---|
| 迭代来源 | loop 变量值序列，按 `sep`（缺省 `,`，可写 `--@loop mon_loop(DSS, '\|')`）拆分 |
| 迭代绑定 | 第 N 次迭代 `${<loopvar>}` 绑定第 N 个值 |
| **节点名** | `{name}__N`（N 从 1 起、按值顺序）；无名 loop 自动 `loopN`，节点名 `loopN__N` |
| 静态/动态 | 变量值编译期可定 → 静态展开；依赖透传/`@run`/运行期 → `loops.mode=dynamic`，执行器按迭代键展开 |
| 0 次迭代 | 组边短路 |
| 上限 | 静态展开（`mode=static`）单 loop 迭代数 ≤ **100**，超出自动降级 `mode=dynamic`（**不报错**，D3 采纳）；`mode=dynamic` 实例数上限 **5000**，超出 `E_LOOP_LIMIT` |
| **`parallel_work_id`** | **可省略；省略 ≡ `''` = 并行**（已拍板）；非空 = 全部迭代钉在该 id 上串行。取值：字面量或 `${var}`；引用未定义 → `E_PARALLEL_VAR` |
| **展开策略（D3 采纳）** | 编译期可解且 ≤100 → 静态展开（节点名 `{name}__N`）；否则 `mode=dynamic`（图上仅 1 个 loop 节点 + 实例数），**防止大规模并行把图撑爆**；`parallel_work_id` 只影响调度，不决定展开方式 |
| 图影响 | 无。parallel_work_id 是调度属性，兄弟节点之间依然无边 |

### 2.3 节点 ID 与名字

```text
node_key = <file>#<seg_idx>[@<iterN>]        # 稳定键：deps_json / edges 用
node name：语句段 = --@sql 名或 file#seg；block 段 = 块名；loop 迭代 = {name}__N
seg_idx：按「非 @var」的段顺序从 1 计（语句段、block 段、loop 段混合编号）
```

`@sql` 名合法标识符、**文件内唯一**（重复 → `E_SQL_DUP`）；loop 迭代名由 loop 决定。**`--@node` 已废弃**（与 `@sql` 命名重叠，D1 采纳）：段命名统一走 `@sql`，block 用块名，未命名段的显示名取 `file#seg_idx`。

## 3. DAG 生成（唯一模式：段序）

### 3.1 边只有三个来源

| 来源 | kind | 说明 |
|---|---|---|
| 段邻接 | `order` | 同文件段 k → 段 k+1 |
| loop barrier | `group` | 迭代扇出与汇聚；0 迭代短路 |
| 显式跨文件 | `after` | 仅 `--@after` |

**血缘不建边**：只进 `@check/@depgate` 闸门清单与 lint 审计。

### 3.2 `--@after` 语法

```text
--@after stat/daily.vsql              # 裸文件：全部节点算前驱（最小化后收敛为汇节点集）
--@after stat/daily.vsql#2            # 单段（block/loop 段同编号体系）
--@after stat/daily.vsql#[1,3,5]      # 段列表
--@after a.vsql, b.vsql#3             # 逗号混合
```

| 规则 | 说明 |
|---|---|
| 位置 | `@var` 之后任意两段之间，**吸附到紧随其后的段** |
| 段名寻址（P1 采纳） | `#N` 之外支持 `file#<段名>`（`@sql` 名 / block 名；文件内唯一即天然唯一）；两种写法可混用 |
| 堆叠 | 同一段前多行合并去重 |
| 校验 | `E_AFTER_UNKNOWN` / `E_AFTER_SEG` / `E_AFTER_CYCLE` / `E_AFTER_OUTSIDE`；`E_AFTER_SEG` 报错须**列出该文件全部段（序号 + 名字）**便于定位 |

### 3.3 依赖图最小化（直接前驱制）

1. 建原始边集（`order`/`group`/`after`）→ 拓扑验环，成环 `E_CYCLE` 报完整路径。
2. **传递冗余消除**：u→v 可由其他前驱链路到达则删除；被消除的显式边打 `W_AFTER_REDUNDANT`。例：`1→2→3→4` 且段 4 显式 `--@after #1` → `4:[3]`。
3. `nodes.deps_json` = 直接前驱（node_key），字典序排序（`plan_hash` 确定性）。
4. **子集构建上溯**（`--only`）：前驱不在构建集 → 沿链上溯到最近存在祖先；全无 → 丢边 + `W_AFTER_PRUNED`。例：`6:[4,5]`，4 被剔除则替换为 4 的存活祖先。

## 4. 血缘辅助（Lineage-Aux，不建边）

每节点产出 `lineage_json { reads:[], writes:[] }`（渲染后提取：剥注释/字符串 → `db.table` → 去伪前缀 → 排除 insert 目标 → 去重保序，与现网 depgate 同法）。

| 用途 | 说明 |
|---|---|
| `@check/@depgate` 闸门 | 依赖表清单 = reads ∪ 显式 `--@dep db.tb`；探针四表执行语义归执行器 |
| lint 审计 | 见 §5 |
| `graph --lineage` | 可选虚线视图，默认关闭 |

## 5. 校验规则

| 码 | 级别 | 触发 |
|---|---|---|
| `E_VAR_DUP` / `E_VAR_POS` / `E_VAR_UNCLOSED` | error | `@var` 重复 / 不在顶部 / 块未闭合 |
| `E_LOOP_NESTED` / `E_LOOP_UNCLOSED` / `E_LOOP_PARAM` | error | 嵌套 / 未闭合 / 头部未知参数 |
| `E_LOOP_LIMIT` | error | `mode=dynamic` 实例数 > 5000（静态展开 >100 不报错，自动降级 dynamic，见 §2.2） |
| `E_BLOCK_NAME` / `E_BLOCK_SYNTAX` / `E_BLOCK_NESTED` / `E_BLOCK_LOOP` / `E_BLOCK_IN_LOOP` / `E_BLOCK_UNCLOSED` / `E_BLOCK_UNMATCHED` | error | block 缺名 / 头部缺 `{` / 嵌套 / 体内含 loop / 位于 loop 体内 / 未闭合 / `--}` 无匹配（T0r2.1 落地时补齐后三者） |
| `E_DANGLING_MODIFIER` | error | 文件/块尾只有修饰符没有 SQL |
| `E_SAVE_NO_WRITE` | error | `@save` 修饰 block 但块内无写表语句 |
| `E_SQL_DUP` | error | `@sql` 名文件内重复 |
| `E_SAVE_LOOP_FIXED` | error | loop 内 `@save` 路径不含循环变量 |
| `E_NO_NODE` | error | 文件无任何段 |
| `E_AFTER_UNKNOWN` / `E_AFTER_SEG` / `E_AFTER_OUTSIDE` / `E_AFTER_CYCLE` | error | after 目标问题 |
| `E_CYCLE` | error | 全图成环 |
| `E_PARALLEL_VAR` | error | parallel_work_id 引用未定义变量 |
| `E_RUN_DIALECT` | error | `@run_xxx` 后缀不是已知方言（`sqlite`/`pg`/`mysql`/`oracle`/`spark`，别名归一后判定） |
| `E_RUN_CONFIG` | error | 该方言在 §13 `dialects:` 无配置，或凭据引用（`env:`/`file:`）不可解析 |
| `E_ORDER_CONFLICT` | error | 同文件**读在前、写在后**（段 k 读 T，而 T 由段 k+1 写）＝数据倒挂；**正向自读合法**（段 k+1 读段 k 写的 T，如 assert 校验段），不报 |
| `W_UNCOVERED_DEP` | warning（可配置升 error） | 读的表由别的文件产出但 `--@after` 链未覆盖 |
| `W_AFTER_REDUNDANT` / `W_AFTER_PRUNED` | warning | 显式边被最小化 / 子集上溯后为空 |
| `W_DROP_UNSAFE` / `W_WRITE_CONFLICT` / `W_ORPHAN_FILE` | warning | 同 v0.2 |
| `W_RESIDUAL_BRACE` | warning（**P1，收窄**） | 只扫渲染后残留 `${`（不在 skip_render 清单）；全量花括号配对不做（误报高，主害已被两级渲染双闸覆盖） |

**severity 配置**（project.yaml，任意 `W_*` 可升）：

```yaml
lint:
  W_UNCOVERED_DEP: error
  W_WRITE_CONFLICT: error
```

## 6. plan.db schema

```sql
-- plan_meta.version 固定为 2（工程级 schema，定稿 D4）

plan_meta(version, dialect, project, source_hash, plan_hash, compiled_at)

files(path, sha, var_hash /*sha1(@var 块规范化文本)，增量用，定稿 D10*/)

loops(id, file, seg_idx, name /*可空=loopN*/, var, sep,
      mode /*static|dynamic*/, parallel_work_id /*''=并行*/, line)

nodes(id /*node_key*/, file, seg_idx, iter_n, kind /*sql|block|loop*/,
      name /*段名|块名|{name}__N*/, sql_skeleton, deps_json, lineage_json,
      outputs_json, check_json, gate, status, batch)

edges(from_node, to_node, kind /*order|group|after*/)

vars(name, scope /*global|file*/, kind /*str|expr|file|run*/,
     dialect /*sqlite|pg|mysql|oracle|spark；仅 run 有*/,
     run_form /*sql|file；仅 run 有*/,
     bound /*literal|expr|file|run|passthrough；求值归属，对应骨架是否已渲染*/,
     source, value_def, mapping_json)
```

**三产物契约**（定稿 D2）：

| 产物 | 定位 | 谁写 / 谁读 |
|---|---|---|
| `plan.json` | **唯一交换契约** | mbt CLI 产出；各 runtime 消费 |
| `plan.db` | 同一内容的 sqlite 落库视图（供审阅 / 增量 diff） | mbt CLI（可选）；人读 / 工具读 |
| `vars.db` | `@run` 默认方言（sqlite）的**变量取值库**（§13） | `render`/`run` 期读写；与 plan 产物无关 |

## 7. 再渲染契约（workflow 目录）

```text
workflow/
├── project.yaml        # 输出方言 + 全局变量锁 + skip_render + lint severity + dialects 注册表（§13）
├── nodes/**/*.vsql     # 保留 @var / @loop / @block / --@after 原样，不预展开
└── manifest.json       # source_hash、plan_hash、loop_values、node_count
```

同参数两次 `vsql render` 逐字节一致；`plan.db` 存本次展开快照；CLI 支持 `--loop VAR=值` / `--set VAR=值` 注入（与现网 `--loop` 对齐）；增量渲染（P1）。

## 8. 金样

| 编号 | 用例 | 断言 |
|---|---|---|
| 301 | 三文件线性链（`--@after` 串起） | 直接前驱 |
| 302 | var + norm + loop + loop + norm（现网 loop 文法） | barrier 结构 |
| 303 | `--@after file` 裸文件 | 收敛为汇节点集 |
| 304 | `--@after file#N`（含 block 段编号） | 精确前驱 |
| 305 | `--@after file#[1,3,5]` | 多前驱并集 |
| 306 | loop 段作目标 | group barrier |
| 307 | 链式 + 冗余显式边 | `4:[3]` + `W_AFTER_REDUNDANT` |
| 308 | 子集构建 `--only` | 上溯替代前驱 |
| 309 | after 错误码三连 | 错误码与路径 |
| 310 | 全集 vs `--only` | 节点集合一致 |
| 311 | 原单文件金样回归 | 输出不变，血缘进 `lineage_json` |
| 312 | drop/create/insert 三连（一个段） | 单节点内保序 |
| 313 | 同文件段 k 读、段 k+1 写 | `E_ORDER_CONFLICT` |
| 314 | 跨文件产出表未覆盖 | `W_UNCOVERED_DEP`（可升 error） |
| 315 | `--@block` 合并 SET/USE | 单节点，`kind=block` |
| 316 | `@var` 两次 / 不在顶部 | `E_VAR_DUP` / `E_VAR_POS` |
| 317 | 嵌套 loop / 嵌套 block / block 含 loop | `E_LOOP_NESTED` / `E_BLOCK_NESTED` / `E_BLOCK_LOOP` |
| 318 | `--}` 终结符：三种块 + 内联形态 | 块体切分正确 |
| 319 | `parallel_work_id` 缺省 vs `""` vs `"w1"` | 缺省 ≡ `''`，调度属性落库，图不变 |
| 320 | parallel_work_id 引用未定义变量 | `E_PARALLEL_VAR` |
| 321 | `--@after` 多行堆叠 | 合并去重 |
| 322 | `@var` 全形态：`<-` str / `<-` expr / `<~` file+映射 / `@run` / `@run_pg` | 结构化正确；**build 期不执行**（sqlite 求值仅在 render/run） |
| 323 | loop 节点名 `{name}__N` 与无名 loop `loopN__N` | 名称与顺序 |
| 324 | `@save` 两形态 + loop 内固定名 | 落盘契约 / `E_SAVE_LOOP_FIXED` |
| 325 | 段内多语句一个节点 + 悬空修饰符 | 单节点 / `E_DANGLING_MODIFIER` |
| 326 | `@sql` 重名 / `mode=dynamic` 实例 >5000 / 静态 >100 自动降级 | `E_SQL_DUP` / `E_LOOP_LIMIT` / `loops.mode=dynamic` |
| 327 | 占位符转义 `$${X}` / `$$` / `{{X}}` | 渲染逐字节 |
| 328 | `@run` 家族识别与落库（`@run`/`@run_sqlite`/`@run_pg`/`@run_mysql`/`@run_oracle`/`@run_spark`） | `vars.dialect`/`run_form` 正确，SQL 原文保真 |
| 329 | 未知方言后缀（如 `@run_sqlserver`） | `E_RUN_DIALECT` |
| 330 | 方言缺配置 / 凭据引用不可解析 | `E_RUN_CONFIG`（精确到方言名与字段） |
| 331–336 | **check 语料归位**（原 `PLAN_ALIGN_CLIP_20261129.md` 的 201–206） | depgate / resgate / `result=off` / `assert meta=1` / `wait` / legacy 六例，字段对齐 v2 |

**金样目录与编号口径**（D6 采纳）：

| 范围 | 归属 | 说明 |
|---|---|---|
| `tests/golden/`（0xx–4xx，既有） | 单文件级（contest 套件） | 已在库里，编号 300–314 为 lint 用例，**不得占用** |
| `tests/golden/project/`（301–336） | **工程级 DAG 套件（本表）** | 独立目录自成编号体系，与既有 lint 用例不冲突；老 `PLAN_FOLDER_ORCH` 的 301–310 作废 |
| 2xx（check 语料） | 归位到 331–336 | 旧编号停用 |

> 存量 165 个 golden（1xx–4xx）按语法 v2（块式 `@var`、`--}` 终结、段式节点）在 W6 重新生成，旧快照不迁移。

## 9. 实施步骤

| 轮次 | 内容 | 验收 |
|---|---|---|
| W5 | ~~核对清单~~（已完成 → `docs/GRAMMAR_NOTES.md`）；本文件拍板；修 Windows 反斜杠路径 bug；两仓在途 commit | 双平台路径用例通过 |
| W6 | 段切分器（段边界 + `;` 执行切分）、`@var`/`@loop`/`@block`/`@run` 家族解析（方言后缀 + 别名归一）、`--@after` 解析器、最小化算法、§13 配置读取与校验；存量 golden 重生成 | 301–309、315–318、322–323、328–330 绿 |
| W7 | plan.db 落库 + lineage 辅助 + lint 规则集 + severity 配置 | 311–314、319–321、324–326 绿；真目录出 plan.db 人工对账 |
| W8-0 | **1 小时 spike（D9 采纳）**：MoonBit native + `-static` + `sqlite3.c` amalgamation 静态链接实证 | 无 libsqlite3 的干净容器可跑 `@run`；失败则退「动态链接 + `doctor` 前置检查」并在 §12 更新 |
| W8 | workflow 再渲染幂等 + **native CLI（musl 静态链接）吐 plan.json** + **pyspark 薄运行时**（落 plan.db、拓扑序 `spark.sql` 文本下发、状态回写）+ `@run` 家族按 §13 配置实证（sqlite 内嵌 + pg/mysql/oracle/spark 各 1 条） | 两次渲染逐字节一致；真目录 CLI 出 plan.json；运行时每方言 3 用例通过 |

## 10. 非目标

- 嵌套 loop；block 内含 loop；block 嵌套。
- 迭代级依赖目标（`file#3@ds_loop__2`）。
- 跨文件共节点。
- 血缘建边。
- 段内细粒度并行（并行单位只有 loop 迭代）。
- loop 体内使用 `--@block`。
- 发明现网已有构件的新文法。
- `@run` 家族求值（**`build` 期零执行是红线**；`sqlite` 内嵌求值仅发生在 `render`/`run` 期，其余方言归 runtime，见 §14.1）。
- 裸 `}` 兼容模式（已拍板不做）。

## 11. 拍板结果汇总（2026-12-01，二~四轮）

1. **节点 = 段（GRAMMAR_NOTES §B1）：确认，W6 开解析器**。段内 `;` 是执行切分不是图切分——与现网 runner 顺序执行语义一致；节点（段）失败可整体重跑，正是 `preloan_v4_report` 拆 4 段实证的刚需。
2. **block 前置修饰：允许**。语义 = 作用于块的收尾产出：`@check` 断言块最终状态；`@save` 归属块内最后一条写表语句；块内无写表挂 `@save` → `E_SAVE_NO_WRITE`。
3. **`W_RESIDUAL_BRACE`：P1 保留但收窄**。主害（拼错变量名 → `${xxx}` 残留）已被两级渲染双闸（未定义且未透传 → 编译期报错）覆盖；P1 只扫 `${` 残留（排除 skip_render 清单），全量花括号配对不做（现网模板无此用法，误报高）。
4. **三轮拍板：`@run` 家族方言化**。`@run` 走配置选定默认方言（缺省 `sqlite`，mbt 内嵌执行）；`@run_sqlite` / `@run_pg` / `@run_mysql` / `@run_oracle` / `@run_spark` 与 §12 runtime 一一对应；连接与凭据进 §13 配置，mbt 侧零明文、零外部连接（sqlite 为唯一例外）。

## 12. 运行时分发架构（定稿；2026-12-01 三轮/四轮修订：runtime 矩阵 + `@run` 归属）

```text
vsql-mbt 解释器（MoonBit，纯字符串核）
  ├─ native CLI（musl 静态链接）── plan.json ──┐
  ├─ JS bundle（node / 浏览器 playground）     │
  └─ 内置 sqlite 执行（唯一例外，见下）         │
                                              ↓
runtime 矩阵（同一 plan 契约：拓扑调度 + 逐节点 SQL 文本下发 + 状态回写）
  jvm-runtime     Spark SQL   jar 分发：执行器 + 捆绑 mbt CLI（内嵌解释器）；
                              pyspark 形态（复用现网 bootstrap）与 Java 形态（Java 8）同核
  pg-runtime      PostgreSQL  JVM 执行核 + JDBC，按方言分别打包命名
  oracle-runtime  Oracle      同上（ojdbc）
  mysql-runtime   MySQL       同上（connector/j）
  sqlite          （mbt 自带） native 后端 FFI libsqlite3 / js 后端 sql.js；
                              编译+执行一体，本地验证 / 小任务 / playground 直跑
```

| 决策 | 内容 |
|---|---|
| vsql-jvm 掐掉，更名 jvm-runtime | 从「重写编译器+执行器」缩成「plan 消费者」；解释器复用 vsql-mbt，解析器移植环节取消 |
| 内嵌解释器形态 | jar 内捆绑 musl 静态 mbt CLI，子进程调用拿 plan.json（文件契约）；GraalJS / wasm 方案要求 JDK 11+，p3 Java 8 场景不用 |
| 一核三发行 | pg / oracle / mysql 共享同一 JVM 执行核，按方言 + JDBC 驱动分别打包命名（pg-runtime / oracle-runtime / mysql-runtime），满足多账号分发 |
| sqlite 归 mbt | sqlite 是嵌入式库而非数据库服务，与「不连数据库服务」红线不冲突；是 mbt 唯一内置执行方言，native 与 js 后端都要实现 |
| `@run` 家族归属 | `@run` / `@run_sqlite` → mbt 内嵌（配置默认方言）；`@run_pg` / `@run_mysql` / `@run_oracle` / `@run_spark` → runtime-bound，按 §13 配置由对应 runtime 求值；mbt `build` 默认不连任何服务 |
| **runtime 归属** | **jvm-runtime 等运行时内置本仓**（源码目录 `runtime/jvm/`）：jar 内嵌 musl mbt CLI（子进程拿 plan.json）+ JDBC 执行核；**独立仓 `vsql-scala` 将删除**，不再作为实现载体 |
| 金样互验 | 各 runtime 同吃**同一份 plan 交换契约**（plan.json，§6 三产物契约）；金样 301~330 + 真目录对账防漂移 |

## 13. 配置文件 schema（dialects 注册表）

```yaml
# 位置：工程 project.yaml（优先）或 ~/.vsql/config.yaml（用户级）
dialect: spark24            # 输出方言（编译期，决定 emit 的 SQL 形态；与运行时连接解耦）

dialects:
  default: sqlite           # @run / @run_sqlite 用；可改为 spark / pg / mysql / oracle
  sqlite: { path: ./.vsql/vars.db }
  pg:     { host: 127.0.0.1, port: 5432, db: dwh, user: v,
            password_ref: env:VSQL_PG_PW }
  mysql:  { host: 127.0.0.1, port: 3306, db: dwh, user: v,
            password_ref: file:~/.vsql/mysql.pw }
  oracle: { dsn: 'host:1521/svc' /*三形态见下*/, user: v, password_ref: env:VSQL_ORA_PW }
  spark:  { mode: thrift | livy | sql-cli, url: 'thrift://host:10000',
            token_ref: env:VSQL_SPARK_TOKEN }
```

| 规则 | 说明 |
|---|---|
| 方言名（canonical） | `sqlite` / `pg` / `mysql` / `oracle` / `spark`；别名归一：`sparksql`→`spark`、`postgres`/`postgresql`→`pg`。**已拍板**：canonical=`spark`（展示文案仍可写 Spark SQL）；schema/CLI 层一律小写 canonical |
| Oracle dsn 三形态 | `host:port/service`（easy connect，缺省）/ `jdbc:oracle:thin:@...`（完整 URL）/ 裸别名（TNS，读 `tns_admin:` 配置或 env `TNS_ADMIN`）；入口按前缀小分发器识别，schema 不变 |
| 凭据 | **只允许引用**：`env:NAME` / `file:path`；禁止明文；plan.db / manifest 只落方言名与连接标识，不落凭据 |
| 发现顺序 | `--config <path>` > 工程 `project.yaml` > `~/.vsql/config.yaml`（与现网 `~/.vsql/config.yaml` 约定对齐） |
| 校验 | `vsql config check` / `vsql doctor`：逐方言校验必填字段、凭据可解析、连接可达；失败精确到「方言名 + 字段」并给 `E_RUN_CONFIG` |
| 与输出方言解耦 | `dialect`（输出形态：spark24/pg/…）与 `dialects.*`（运行时连接：sqlite/pg/mysql/oracle/spark）是两个轴，互不推断 |
| 未配置方言 | 若工程里出现 `@run_<X>` 而 `dialects.X` 缺失 → 编译期 `E_RUN_CONFIG`（fail-closed，不做静默兜底） |
| 内嵌 sqlite | 缺省即可用（`path` 缺省 `./.vsql/vars.db`，首次执行自动建库）；这是 mbt 唯一内置执行路径 |

## 14. 四轮拍板（2026-12-01，小口径三则）

1. **sqlite 求值时机：维持「build 纯编译，`@run` 求值归 render/run 期或 runtime」，不改**。
   理由：① `plan_hash` 稳定 + plan.db 可分发是编译产物可 review / 可版本化的根基（§7「两次 render 逐字节一致」在不连服务时才成立）；② `run_date` 类值天天变，build 期烘死会让 plan 失去复用性；③ §10「`@run` 系列求值归执行器」红线不被打破。
   落地口径：**`build` 子命令永不执行任何 SQL；sqlite 内嵌求值只发生在 `render` / `run` 子命令或 runtime**——「mbt 内嵌 sqlite」与「build 零执行」两条红线靠子命令边界同时成立。
2. **方言 canonical：`spark`（维持 agent 方案，拍板）**。别名归一 `sparksql`→`spark`、`postgres`/`postgresql`→`pg`；展示文案（文档/日志）仍可写 Spark SQL，schema/CLI 层一律小写 canonical。§5 `E_RUN_DIALECT` 按归一后判定，无需改动。
3. **Oracle dsn：easy connect 为缺省形态，字段宽容三形态**（schema 不变，入口按前缀小分发器）：
   `host:port/service`（easy connect）/ `jdbc:oracle:thin:@...`（完整 URL）/ 裸别名（TNS，读 `tns_admin:` 配置或 env `TNS_ADMIN`）。
   理由：多账号分发无法预知目标环境，三种形态现实里都常见；JDBC 三者皆可构造连接；`vsql config check` fail-closed 校验保留（`E_RUN_CONFIG` 精确到方言名与字段）。

## 15. 三轮复核报告（2026-12-01，agent 执行）

### 15.1 已就地修正（无歧义项，共 8 处）

| # | 问题 | 修正 |
|---|---|---|
| 1 | §0「工程级新增（仅三个）」与正文实际使用 `--@dep` / `--@node` 矛盾 | 新增清单改为五个，`--@node` 标待裁定 |
| 2 | §1.1 `bound=run` 无 schema 承载 | §6 `vars.bound` 落地 |
| 3 | §2.2 用 `instances=dynamic`，schema 字段实为 `loops.mode` | 术语统一 `loops.mode=dynamic` |
| 4 | §8-322「run 系列不执行」与 §14.1（render/run 期 sqlite 可执行）冲突 | 限定为「build 期不执行」 |
| 5 | §12 金样范围写 301~327（实际已到 330） | 改 301~330；「同吃一张 plan.db」→「同一份 plan 交换契约」 |
| 6 | §11 / §12 标题版本滞后（二轮 / v0.5 定稿） | 改「二~四轮汇总」/「定稿」 |
| 7 | `@run_sqlite` 被写成「走配置默认方言」 | 改为显式方言，不受 `default` 影响 |
| 8 | GRAMMAR_NOTES §A 出现自造注解名 `@run_file`（现网无此注记，只有 `@run` 的 `<~` 形态） | 删除并改写为「`@run`（含 `<~` 文件形态）」 |

### 15.2 人工裁定结果（2026-12-01，10 条全部采纳建议）

| # | 议题 | 裁定 | 落地位置 |
|---|---|---|---|
| D1 | `--@node` | **废弃**（段名统一 `@sql`，block 走块名） | §0 / §2.3 / GRAMMAR_NOTES §D |
| D2 | 三产物契约 | **采纳**：plan.json 交换 / plan.db 视图 / vars.db 变量库 | §6 |
| D3 | 并行 loop 规模 | **采纳并调整**：静态展开 ≤100，超出自动降级 dynamic；dynamic 实例 ≤5000 | §2.2 / §5 |
| D4 | `plan_meta.version` | **定 2** | §6 |
| D5 | 双真源 | **老计划降级为指针**，历史内容入 `docs/archive/` | `PLAN_FOLDER_ORCH_20261201.md` |
| D6 | 金样编号 | **老 301–310 作废；工程级套件独立目录 `tests/golden/project/`；check 语料归位 331–336** | §8 |
| D7 | vsql-scala `PLAN.md` | ~~加 superseded 头注~~ **作废**（口径更新）：`vsql-scala` 独立仓**将删除**，jvm-runtime 作为**运行时内置在本仓**（`runtime/jvm/`），只消费 plan.json | §12 |
| D8 | 立项卡「不做执行器」 | **加豁免句**（仅内嵌 sqlite，render/run 期） | `vsql-mbt/项目立项卡.md` |
| D9 | musl + sqlite | **加 W8-0 spike**，失败退动态链接 | §9 |
| D10 | `files.var_hash` | **定 `sha1(@var 块规范化文本)`** | §6 |

### 15.5 第四轮复核（D1–D10 落地后）

| # | 发现 | 处理 |
|---|---|---|
| 4-1 | D3 若按原措辞「并行即 dynamic」，与「缺省 ≡ `''` = 并行」叠加会导致**所有 loop 都 dynamic**，静态展开（金样 302/303/323）失去意义 | 已改为**按规模判定**（≤100 静态、超出 dynamic），调度与展开解耦 |
| 4-2 | 新计划 301–330 与既有 `tests/golden/` 的 **300–314 lint 用例撞号** | 已定：工程级套件独立目录 `tests/golden/project/` 自成编号；旧 301–310 作废（D6 细化） |
| 4-3 | loop 静态展开 >100「自动降级」偏离现网（现网直接报错） | 登记为 v2 差异（GRAMMAR_NOTES §D8，D3 衍生物，已采纳） |
| 4-4 | §15.2 与 §14 各有一套「拍板」记录，易被误读为两套结论 | 统一为「§11 汇总 + §14 四轮 + §15.2 裁定结果」三级引用，结论无重叠 |

### 15.3 复核未发现问题（抽查 6 项）

- 段序 DAG 三边来源 / 直接前驱制 / 传递冗余消除 / 子集上溯：自洽，与「节点=段」一致。
- `--@after` 三形态与段号体系：block/loop 各占一位，编号与「节点=段」一致。
- loop 的上限 / `sep` / 命名 / `parallel_work_id` 缺省≡并行：与 GRAMMAR_NOTES §C/§D 一致。
- `--}` 严格终结符：PLAN §1.3 / GRAMMAR_NOTES §D3 / §10 非目标 三处表述一致。
- 错误码表（§5）与正文触发点：`E_RUN_DIALECT` / `E_RUN_CONFIG` / `E_SAVE_NO_WRITE` / `E_ORDER_CONFLICT` 等均有对应描述，无悬空码。
- 金样 301–330 与规则一一对应，无未定义行为编号。

### 15.4 复核建议（非阻塞，P1 采纳）

1. **`--@after` 段号可读性**：`#N` 靠人工数段易错，建议支持段名寻址 `file#<段名|块名>`（`@sql`/block 名唯一即天然唯一）；`E_AFTER_SEG` 报错时列出该文件全部段（序号 + 名字）。
2. **`E_ORDER_CONFLICT` 需写明正向例外**：段 k+1 **读**段 k 写的表是正常（自读校验）；只有「读在前、写在后」才是 error。实现时按方向判定，避免误伤 `assert` 校验段。
3. **`@run` 白名单与 sqlite 不一致处**：sqlite 无 `insert/update` 约束语感差异，白名单照旧（只读、单列）即可，但报错文案按方言定制。
