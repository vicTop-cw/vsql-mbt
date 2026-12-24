# vsql-mbt 与 Clip vsql 对齐计划：`--@transform` / `--@sink` / `--@dialect`（2026-12-02）

> **勾选回写 2026-12-24·监工**：本文档为初始实施计划（Spike/里程碑），项目早已越过全部里程碑——逐项已完成但从未回写勾选（「自述滞后于现状」漂移，同 BUG-514 族）。当前证据：js 575/575 + native 588/588 全绿、golden 127（≥100）、双后端、D3 preflight 拦截（fist-mbt 424e97606）、性能 ~32ms/1000行（<50ms）。全部勾为完成；真实增量进展见各 PLAN_* 专项文档与 CHANGELOG。


> 真源：`D:/work/Clip/docs/PLAN_VSQL_TRANSFORM_ETL_20261201.md`（2026-12-02 修订版）
> 本仓定位：**纯静态分析 + emit**（零执行、零 DB 连接）。本次只对齐**注解语法、段 AST、plan IR、lint/preflight**，不实现执行器。
> 关联：`PLAN_ALIGN_CLIP_20261129.md`（检查站对齐，已完成语法层）；`PLAN.md`（赛事 W1–W4）不变。本文件是新增增量。
> **重要**：Clip 已**删除 `--@etl`**（不实现、不保留别名）。本仓同样**不引入 `--@etl`**；若历史语料出现，按未知注解走 `Raw` 透传。

---

## 1. 本次要对齐的三件事

| 能力 | Clip 语义（执行层） | 本仓要求（静态层） |
|---|---|---|
| `--@transform` | 段执行得到 df 后，按声明顺序链式 `df = fn(df, ctx)`（锚 `DataFrame.transform`）；支持 `py:mod.func` 与 `col= type= / as=` 糖 | **识别 + 结构化**：`transforms: Array[TransformSpec]`，保留原始 spec 逐字透传；校验形态（`py:` 段、`col/type/as` 键），**不导入、不执行** |
| `--@sink` | 段结果分发到 `hive:` / `pg:` / `mail:` / `parquet:`，多 sink 共用同一 df | **识别 + 结构化**：`sinks: Array[SinkSpec]`；校验端点名与必需参数（如 `mail:` 的 `algo/name` 可选、`pg:` 的 `mode` 枚举），**不连库、不写文件** |
| `--@dialect` | 声明该段在哪个**已配置 runtime** 上执行；缺省跟随上下文；未配置 fail-closed | **识别 + 选择渲染方言**：`dialect: String`；映射到本仓 `dialect/` 的 `Dialect` 实现做文本改写；名字校验 + 别名归一；**不连库** |

**不做**（硬边界）：`--@etl`、任何 `from=`、连 PG/Hive、跑 transform 函数、真发邮件、探测 sink 目标是否存在。

---

## 2. 现状快照（2026-12-02）

| 位置 | 现状 |
|---|---|
| `core/scan.mbt` L272-L349 | 已知注解各成一个 `Segment` 变体（`Check` / `After` / `Sql` / `Save` / `Loop…`）；**其余 `--@x` 落到 `Raw` 透传、不报错**。`--@transform/--@sink/--@dialect` 目前都走 `Raw` |
| `core/core.mbt` | `Segment` 枚举 + `CheckSpec`；无 transform/sink/dialect 结构 |
| `core/plan.mbt` | `CheckPlan`（含 `mode/opts`）；段计划无 `transforms/sinks/dialect` |
| `emit/plan.mbt` | `build_plan` + JSON 序列化；`PLAN_VERSION = 1`（只追加字段约定） |
| `dialect/` | `Dialect` trait：`name` / `escape_ident` / `transform_statement`；已有 `SparkDialect`、`postgres`。**W1 只做整文档改写，按语句改写属 W2** |
| `analyze/lint.mbt` / `preflight.mbt` | 注解/循环/危险语句 lint + deps 汇总；不含 transform/sink/dialect 校验 |

---

## 3. 目标语法（与 Clip 一致）

```text
--@transform py:<module>.<func>
--@transform col=<name> type=<dtype>
--@transform col=<name> as=<new_name>

--@sink hive:<db.tb>
--@sink pg:<table> [mode=overwrite|append]
--@sink mail:<pg_table> [algo=lzma|gzip|bz2] [name=<file.csv>]
--@sink parquet:<path>

--@dialect spark | pg | sqlite | mysql | oracle      # 别名：sparksql→spark，postgres|postgresql→pg
```

- 三者都是**段修饰**：只作用于紧随其后的那一段 SQL，用完即清空（与 `@check/@sql/@save` 同规则）。
- 可多次：`--@transform` 链式、`--@sink` 多出口；`--@dialect` 段内重复 → 报错（后写覆盖视为错误，不静默）。
- **不提供** `--@etl`；出现即按未知注解 `Raw` 透传（不报错，也不进结构化字段）。

---

## 4. 实施步骤

### P0 扫描层（core）

**S1 `core/core.mbt`：新增轻量结构（只存文本，不解析语义）**

```text
pub struct TransformSpec { spec : String; line : Int32 }   // 原样 spec
pub struct SinkSpec      { spec : String; line : Int32 }   // 原样 spec
```

- `Segment` 追加三个变体：`Transform(spec, line_no, line)` / `Sink(spec, line_no, line)` / `Dialect(name, line_no, line)`。
- 保持旧变体与构造器不变，避免改爆现有测试。

**S2 `core/scan.mbt`：在 `--@save` 分支之后、`--}` 分支之前插入三个分支**

- `--@transform`：`rest` 非空，否则 `E_TRANSFORM_EMPTY`；`transforms.push(...)` + `segments.push(Transform(...))`。
- `--@sink`：`rest` 非空，否则 `E_SINK_EMPTY`；`sinks.push(...)` + `segments.push(Sink(...))`。
- `--@dialect`：`rest` 非空且为单个标识符，否则 `E_DIALECT_SYNTAX`；`dialects.push(...)` + `segments.push(Dialect(...))`。
- `raw` 保留原行，emit 逐字透传不变。

### P1 结构化解析（`core/transform_parse.mbt` / `core/sink_parse.mbt` / `core/dialect_parse.mbt`）

**S3 `parse_transform_spec(spec, line) -> Result[TransformSpec, VsqlError]`**
- 形态 A `py:<module>.<func>`：`module`/`func` 均为非空标识符链（`a.b.c`）。
- 形态 B 键值：允许键 `col`（必填）、`type`、`as`；`type` 与 `as` 互斥。
- 未知键 `E_TRANSFORM_PARAM`；缺 `col` `E_TRANSFORM_VALUE`。

**S4 `parse_sink_spec(spec, line) -> Result[SinkSpec, VsqlError]`**
- `endpoint:target` 必须两段；endpoint ∈ `hive|pg|mail|parquet`，否则 `E_SINK_UNKNOWN`。
- 参数按 `k=v` 解析：`mode`（`overwrite|append`，非枚举 `E_SINK_MODE`）、`algo`（`lzma|gzip|bz2`）、`name`（非空字符串）。
- `hive:` 不允许多余参数（除 `mode`）；`parquet:` 仅路径。

**S5 `parse_dialect_spec(name, line) -> Result[String, VsqlError]`**
- 归一：`sparksql→spark`、`postgres|postgresql→pg`；其余原样小写。
- 合法集：`spark|pg|sqlite|mysql|oracle`（与 Clip 一致）；未知 `E_DIALECT_UNKNOWN`。
- **不做可用性判断**（本仓无 runtime 配置，可用性由 Clip 运行时负责）。

### P2 plan IR 与方言渲染

**S6 `core/plan.mbt` / `emit/plan.mbt`：段计划追加字段**

```text
pub struct SegmentPlan {
  ...                                   // 现有字段不动
  transforms : Array[String]            // 新增，按声明顺序
  sinks      : Array[String]            // 新增，按声明顺序
  dialect    : String                   // 新增，缺省 ""
}
```

- `PLAN_VERSION` 仍为 **1**：只追加字段，读取方忽略未知键（与 `PLAN_ALIGN_CLIP_20261129` 同一兼容规则）。
- 挂载规则：扫描时按出现顺序记 pending，遇到**下一条非注解段**（SQL 语句）时归属它；遇到文件结束仍 pending → `W_ANN_DANGLING`（warning，不报错，保持"透传优先"）。
- `emit/plan.mbt` 的 JSON：`transforms` / `sinks` 输出字符串数组；`dialect` 输出 Clip 归一后的名字（`pg`，不是 `postgres`）。

**S7 `dialect/`：按段选择方言**

- 新增 `select_dialect(name : String) -> &Dialect`：`spark→SparkDialect`、`pg→postgres` 实现；其余返回错误 `E_DIALECT_UNSUPPORTED`（本仓只实现 spark/postgres 两个渲染器）。
- **注意 W1 限制**：现有 `transform_statement` 是整文档级。段级 `--@dialect` 在 W1 只能做**标注 + lint**；真正按段改写要等 W2 语句切分。计划里明确：`--@dialect` 的**渲染生效**依赖 W2，本阶段先保证 plan IR/透传正确。

### P3 lint / preflight / 测试 / 文档

**S8 `analyze/lint.mbt` 新增规则**

| 规则码 | 级别 | 触发 |
|---|---|---|
| `E_TRANSFORM_PARAM` | error | 未知键 / `type` 与 `as` 同现 |
| `E_SINK_UNKNOWN` | error | 未知 sink 端点 |
| `E_SINK_MODE` | error | `mode` 非 `overwrite/append` |
| `E_DIALECT_UNKNOWN` | error | `--@dialect` 名字不在合法集 |
| `W_DIALECT_UNSUPPORTED` | warning | 合法但本仓无渲染实现（如 `mysql`）—— Clip 侧可用，本仓只标注 |
| `W_ANN_DANGLING` | warning | transform/sink/dialect 之后没有 SQL 段 |
| `W_MULTI_DIALECT` | warning | 同一段多个 `--@dialect` |

**S9 `analyze/preflight.mbt`**：报告增加 `sinks: Array[String]`、`transforms: Int32`、`dialects: Array[String]`；`render_preflight_text` 增一行 `sink: N / transform: M / dialect: X`。

**S10 golden（新增，不改旧语义）**
- `301_transform_py.vsql/.plan.json`
- `302_transform_col_type.vsql/.plan.json`
- `303_sink_multi.vsql/.plan.json`（hive + mail + pg）
- `304_dialect_pg.vsql/.plan.json`
- `305_ann_chain.vsql/.plan.json`（transform + sink + dialect 同段）
- 错误用例：`E_SINK_UNKNOWN` / `E_SINK_MODE` / `E_TRANSFORM_PARAM` / `E_DIALECT_UNKNOWN` 各 1 条。
- 旧 golden 因 `SegmentPlan` 追加字段需 `moon test --update` 刷新，人工复核仅新增字段。

**S11 文档**
- `USAGE.md` 增「结果出口 / 变形 / 方言」一节，注明**只产 plan，不执行**。
- `docs/GRAMMAR_NOTES.md` 补三段语法与错误码。
- 明确写：`--@etl` **不支持**（Clip 已删除），历史文件按 `Raw` 透传。
- `PLAN.md` W2 勾选补「sink/transform/dialect 结构化」子项，引用本文件。

---

## 5. 边界与不变量

- **零执行**：不引入 psycopg2 / pyspark / pack；sink/dialect 只做结构化和 lint。
- **透传优先**：无法识别的注解仍走 `Raw`，不报错；`--@etl` 属此类。
- **旧 API 不破**：`Segment` 旧变体、`CheckPlan`/`SegmentPlan` 旧字段、`scan/render/emit` 签名保持；旧 golden 除新增字段快照外语义不变。
- **plan v1 只增不改**：新增字段可选，读取方忽略未知键。
- **跨仓一致**：注解名、错误码前缀（`E_SINK_*` / `E_TRANSFORM_*` / `E_DIALECT_*`）、`dialect` 归一值（`pg` 而非 `postgres`）与 Clip 逐字对齐。
- **方言渲染降级**：本仓只实现 spark/postgres 文本改写；其它方言合法但只标注（`W_DIALECT_UNSUPPORTED`），执行与改写由 Clip 负责。
- **许可证**：Apache-2.0；只参考 Clip 语法与语义，clean-room，不做代码级复制。

---

## 6. 风险与对策

| 风险 | 对策 |
|---|---|
| 段修饰归属歧义（连续多个注解后跟一条 SQL） | 明确"全部归属紧随的下一条 SQL 段"；有 golden `305_ann_chain` 锁定 |
| W1 整文档改写 vs 段级 `--@dialect` | 本阶段只做标注 + plan IR；渲染生效挂 W2，文档写清 |
| plan.json 字段漂移影响 fist-mbt / Clip 消费方 | 只追加字段；`docs/GRAMMAR_NOTES.md` 固化字段表；消费方按未知键忽略 |
| 旧 golden 大面积变动 | 只刷新受 `SegmentPlan` 影响的快照；其余逐字节不变 |
| mbt 与 Clip 对 `pg/postgres` 命名不一致 | plan 层统一输出 Clip 归一值 `pg`；内部实现名不动 |

---

## 7. 验收清单

- [x] `--@transform` / `--@sink` / `--@dialect` 被 scan 识别为独立段并进入结构化数组，`raw` 逐字保留
- [x] 三种 spec 解析器覆盖正常/错误用例，错误码稳定（`E_SINK_UNKNOWN/MODE`、`E_TRANSFORM_PARAM`、`E_DIALECT_UNKNOWN`）
- [x] `plan.json` 段级输出 `transforms/sinks/dialect`；`PLAN_VERSION` 仍为 1
- [x] `dialect` 输出归一值（`pg`），别名 `postgres/postgresql/sparksql` 均正确归一
- [x] lint 能拦：未知端点、非法 mode、未知方言、`type`+`as` 同现；`W_ANN_DANGLING` 生效
- [x] preflight 汇总 sink/transform/dialect 计数与清单
- [x] 新增 5 个 golden + 4 个错误用例；旧 golden 除新增字段快照外全绿
- [x] **不存在** `--@etl` 的任何解析/文档/测试（历史输入按 `Raw` 透传）
- [x] `moon check` / `moon test`（js + native）全绿；最后 `moon info && moon fmt`
