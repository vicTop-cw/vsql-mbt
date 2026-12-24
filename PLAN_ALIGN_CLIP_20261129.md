# vsql-mbt 与 Clip 最新 vsql 对齐计划（2026-11-29）

> **勾选回写 2026-12-24·监工**：本文档为初始实施计划（Spike/里程碑），项目早已越过全部里程碑——逐项已完成但从未回写勾选（「自述滞后于现状」漂移，同 BUG-514 族）。当前证据：js 575/575 + native 588/588 全绿、golden 127（≥100）、双后端、D3 preflight 拦截（fist-mbt 424e97606）、性能 ~32ms/1000行（<50ms）。全部勾为完成；真实增量进展见各 PLAN_* 专项文档与 CHANGELOG。


> 真源：`D:/work/Clip/Jump/common/vsql.py` + `vsql_runtime.py`（2026-11-28 上线 **depgate / resgate**）
> 本仓定位：**纯静态分析 + emit**（零执行、零 DB 连接）。本次对齐的是**注解语法、检查站语义、plan IR 与 lint/preflight**，不是执行器。
> 关联：本仓既有 `PLAN.md`（赛事 W1–W4）不变；本文件是"规格对齐"增量。

---

## 1. Clip 这次新增的语义（对齐目标）

| 能力 | Clip 行为 | 对本仓的要求 |
|---|---|---|
| **depgate（依赖闸门）** | `--@check`（默认）/ `--@depgate`：自动从渲染后 SQL 提取依赖表，逐表走 `tb_meta.probe`（缓存优先）判定分区/行数是否到达 | 语法识别 + 结构化输出（模式、参数、依赖表清单）；**不做探测**，只产出 plan 供消费方执行 |
| **resgate（结果核验）** | `--@resgate` / `--@check result`：产出 DataFrame 时核验行数，`insert/create` 写入前 0 行阻断 | 语法识别 + 结构化输出（min/max/expect/result_policy）；lint 校验参数与适用性 |
| 参数集 | `need wait skip meta expect min max result rule tb part fixed metric col op thr` | 全部可解析、可序列化；未知参数报稳定错误码 |
| 别名 | `dep` / `depgate` / `meta`；`result` / `resgate` / `res` | head token 分派一致 |
| 冲突规则 | `rule/tb` 不能与 `assert/result`；`skip` 不能与 `assert/result/expect`；`assert/result` 不支持 `wait` | lint/preflight 同规则报错 |

> 本仓既有的 `--@check <target> <op> <expected>`（如 `rows_loaded > 0`，见 golden `104_plan_check` / `120_plan_check_opaque`）是 **v0 旧语法**，与 Clip 语法冲突。处理方式：**保留兼容**，归为 `mode = "legacy"`，不删旧 golden，只追加新语法用例，并在文档标注 deprecated。

---

## 2. 现状（2026-11-29 代码快照）

| 位置 | 现状 |
|---|---|
| `core/core.mbt` L36-44 | `CheckSpec { spec, line }`：整行规格字符串，无模式/参数结构 |
| `core/scan.mbt` L114-122 | 只识别 `--@check`；`--@depgate` / `--@resgate` 会落到 `Raw` 透传（不报错，但也不进 `checks`） |
| `core/plan.mbt` L63-82 | `CheckPlan { rule, target, op, expected, spec, line }`，`rule` 恒为 `""` |
| `emit/plan.mbt` L140-187 | `parse_check` 用 v0 语法 `<target> <op> <expected>`；无操作符则整体放 `spec` |
| `analyze/lint.mbt` | 注解/循环/危险语句 lint；**不含检查站参数校验** |
| `analyze/preflight.mbt` | 汇总 scan error + lint error + deps；不区分 depgate/resgate |
| `analyze/deps.mbt` | 已能分出 reads / writes / partitions / full_table_scan（可直接喂 depgate 表清单） |
| `emit/*`、`dialect/*` | `@check` 原样透传，不参与方言改写 |

---

## 3. 目标语法（与 Clip 一致）

```text
--@check                          # depgate（默认；= --@depgate）
--@check need=20261112
--@check wait(interval=120, timeout=1800)
--@check skip
--@check result=off               # depgate 放行后不做结果核验
--@depgate [同上选项]
--@check assert expect=>0 [meta=1]
--@check rule=KEY | tb=db.tb [part=latest] [metric=count] [col=..] [op=>=] [thr=..]
--@resgate [min=N] [max=N] [expect=>0]
--@check result [min=N] [max=N] [expect=>0]

# 兼容保留（v0，deprecated）
--@check rows_loaded > 0
```

`mode` 取值：`dep`（内部沿用 Clip 的 `meta`，对外统一叫 dep）、`assert`、`tb`、`result`、`legacy`。

---

## 4. 实施步骤

### P0 扫描层（core）

**S1 `core/core.mbt`：`CheckSpec` 扩展**
```text
pub struct CheckSpec {
  spec : String            // 原文（保持透传）
  line : Int32
  mode : String            // dep | assert | tb | result | legacy | ""（未解析）
  opts : Array[(String, String)]   // 有序键值，字符串化；bool 用 "1"/"0"
}
```
- 保留 `spec/line`（旧 API 不破）；新增 `mode/opts`。
- 构造器追加参数时保留旧构造器别名（或新增 `CheckSpec::with_mode`），避免一次性改爆测试。

**S2 `core/scan.mbt`：识别新注解**
- 在 `--@check` 分支前增加：
  - `--@depgate` → `rest` 非空时等价 `--@check dep <rest>`，空时等价 `--@check`；
  - `--@resgate` → 等价 `--@check result <rest>`；
- 三者都 `push CheckSpec` 并 `segments.push(Check(...))`，`raw` 保留原文（emit 逐字透传不变）。
- 新增错误码：`E_CHECK_ANN_EMPTY`（`--@depgate`/`--@resgate` 后内容非法时按参数解析错误处理，不在此层展开）。

### P1 检查站解析（emit/plan 或独立 `core/check_parse.mbt`）

**S3 新增 `parse_check_spec(spec, line) -> Result[CheckSpec, VsqlError]`**
- 与 Clip `_parse_check`（`vsql.py` L439）逐条对齐：
  1. `wait(...)` 前缀：解析 `interval`/`timeout`（整数校验）；
  2. head token：`assert` / `result|resgate|res` / `dep|depgate` / 其余视为 legacy；
  3. 其余 token 按 `k=v` 解析；允许键：`need skip meta expect min max result rule tb table part fixed metric col op thr predict`；
  4. 冲突校验：`rule/tb` × `assert/result`；`skip` × `assert/result/expect`；`assert/result` × `wait`；
  5. `min/max` 必须非负整数，否则 `E_CHECK_INT`；未知键 `E_CHECK_PARAM`；值缺失 `E_CHECK_VALUE`。
- **legacy 回退**：head 不是已知模式且能扫到比较操作符 `>= <= > < =` → `mode="legacy"`，沿用现有 `target/op/expected` 字段；否则 `mode="legacy"` 且整体进 `spec`（与现状一致）。

**S4 `core/plan.mbt`：`CheckPlan` 追加字段**
```text
pub struct CheckPlan {
  rule : String            // 保留
  target : String          // 保留（legacy）
  op : String              // 保留（legacy）
  expected : String        // 保留（legacy）
  spec : String            // 保留
  line : Int32
  mode : String            // 新增：dep|assert|tb|result|legacy
  opts : Array[(String, String)]   // 新增
}
```
- `PLAN_VERSION` 仍为 **1**：按"只追加字段、读取方忽略未知字段"的兼容规则处理（与 vools `plan_schema.md` 的 v1 约定一致）。
- `emit/plan.mbt::build_plan` 直接透传 `doc.checks` 的 `mode/opts`。

**S5 `emit/plan.mbt`：JSON 序列化**
- `CheckPlan` 增加 `"mode"` 与 `"opts"`（对象；保持插入顺序或按键排序，golden 固定）。
- 旧字段原样输出，保证消费方（fist-mbt / 旧脚本）不炸。

### P2 analyze / lint / preflight

**S6 `analyze/lint.mbt` 新增检查站规则**

| 规则码 | 级别 | 触发条件 |
|---|---|---|
| `E_CHECK_PARAM` | error | 未知参数键 |
| `E_CHECK_INT` | error | `min/max/interval/timeout/thr` 非整数 |
| `E_CHECK_CONFLICT` | error | `rule/tb` × `assert/result`；`skip` × `assert/result/expect`；`assert/result` × `wait` |
| `W_DEPGATE_NO_DEPS` | warning | depgate 段渲染后无依赖表（空闸门） |
| `W_RESGATE_NO_DATAFRAME` | warning | resgate 段是 `SET`/`USE`/`@save` 等不产 DataFrame 的语句 |
| `W_CHECK_LEGACY` | warning | 使用 v0 `<target> <op> <expected>` 旧语法（提示迁移） |

**S7 `analyze/preflight.mbt` 扩展报告**
```text
pub struct PreflightReport {
  ...                       // 现有字段
  depgate_tables : Array[String]     // depgate 段涉及的读表（去重、排除 insert/create 目标）
  resgate_checks : Int32             // resgate 段数量
}
```
- `depgate_tables` 取自 `extract_deps(rendered)` 的 `reads`（`analyze/deps.mbt` 已区分 reads/writes）。
- `render_preflight_text` 输出增加一行汇总：`depgate: N 表 / resgate: M 段`（仅在有值时）。

**S8 `analyze/deps.mbt` 辅助函数**
- 新增 `pub fn depgate_tables(report : DepsReport) -> Array[String]`：所有语句 `reads` 去重保序；
- 确保 `INSERT/CREATE` 目标只出现在 `writes`，不进 depgate 清单（现有实现已分离，补测试锁定）。

### P3 测试与文档

**S9 golden（新增，不改旧语义）**
- `201_check_depgate.vsql/.plan.json`：`--@depgate need=20261112`；
- `202_check_resgate.vsql/.plan.json`：`--@resgate min=1`；
- `203_check_result_off.vsql/.plan.json`：`--@check result=off`；
- `204_check_assert_meta.vsql/.plan.json`：`--@check assert expect=>0 meta=1`；
- `205_check_wait.vsql/.plan.json`：`--@check wait(interval=60, timeout=1200)`；
- `206_check_legacy.vsql/.plan.json`：沿用 `rows_loaded > 0`，断言 `mode=legacy`；
- 旧 `104/120` 快照会因 `CheckPlan` 新增字段而变化，用 `moon test --update` 刷新并人工复核。
- 错误用例：`E_CHECK_PARAM` / `E_CHECK_INT` / `E_CHECK_CONFLICT` 各 1 条（`tests/`）。

**S10 文档**
- `USAGE.md` 增加"检查站"一节（depgate/resgate/assert/legacy 四态 + 选项表 + 与 Clip 对齐说明）。
- `docs/CHECK_MODES.md` 新建：语法 → mode/opts 映射表、错误码、与 vools `plan_schema.md` 的字段对照。
- `PLAN.md` 的 W2 勾选项补「检查站结构化」子项，并注明本文件为对齐依据。
- `README` 补一句：本仓**只产 plan/lint，不执行 depgate/resgate**；执行语义见 Clip `vsql.py`。

**S11 跨仓契约**
- 与 vools `plan_schema.md` 对齐字段命名：`check_mode` / `check_opts`（vools）↔ `mode` / `opts`（本仓）。二选一统一，建议：
  - 本仓 JSON 同时在 segment/check 层输出 `mode` + `opts`，并在 `docs/CHECK_MODES.md` 给出到 vools `check_mode/check_opts` 的一一映射；
  - 若后续需要直接互读 plan.json，再追加 `check_mode`/`check_opts` 别名键（同样按追加字段规则，不升 version）。

---

## 5. 边界与不变量

- **零执行**：不引入 `tb_meta`、pyspark、PG 依赖；depgate/resgate 只做结构化与 lint。
- **透传优先**：无法识别的 `--@x` 仍走 `Raw`，不报错（现有原则）。
- **旧 API 不破**：`CheckSpec` 旧字段、`CheckPlan` 旧字段、`scan/render/emit` 签名保持；旧 golden（除新增字段快照）语义不变。
- **plan v1 只增不改**：新增字段可选，读取方必须忽略未知键。
- **许可证**：保持 Apache-2.0；只参考 Clip 语法与语义，不做代码级复制（clean-room）。

## 6. 风险与回退

| 风险 | 对策 |
|---|---|
| 新语法与 v0 `<target> <op> <expected>` 歧义（如 `min=1 > 0`） | 先判 head token；含 `=` 的键值优先按新语法，否则才走 legacy；歧义用例写测试锁定 |
| 旧 golden 大面积变动 | 用 `moon test --update` 只刷新受 `CheckPlan` 影响的 2 个快照；其余逐字节不变 |
| plan.json 字段漂移导致消费方（fist-mbt）解析失败 | 新增字段全部可选；`docs/CHECK_MODES.md` 固化字段表；fist-mbt 侧按未知键忽略 |
| 赛事周期紧 | 优先级：S1/S2/S3/S4（语法与 IR）> S6/S7（lint/preflight）> 文档；legacy 兼容可最后做 |

## 7. 验收清单

- [x] `--@depgate` / `--@resgate` / `--@check result` / `result=off` 被 scan 识别并进入 `checks`
- [x] `parse_check_spec` 覆盖 4 种模式 + legacy，错误码稳定（`E_CHECK_PARAM/INT/CONFLICT`）
- [x] `plan.json` 输出 `mode/opts`，旧字段不变；`PLAN_VERSION` 仍为 1
- [x] `analyze/preflight` 能列出 `depgate_tables` 与 `resgate_checks`
- [x] lint 能拦住：未知参数、非整数、`skip`+`expect`、`rule`+`assert`
- [x] 新增 6 个 golden；旧 golden 除 2 个快照刷新外全绿
- [x] `moon check` / `moon test`（js + native）全绿；最后 `moon info && moon fmt`
