# 两阶段渲染 + 日期表达式对齐计划（2026-12-03）

> 状态：**已实施**（2026-12-04 用户批准;D1 日期引擎 + D2 RenderMode/base_ctx + D3 CLI 参数 + D4 lint + D5 金样 346–354（vools 对拍）+ D6 文档,提交 9abf6f8/70c88e6/1248977/a26fdcd）。
> 语法真源：`SYNTAX/vsql_syntax.md` §2/§3；行为基准：vools `vools/datetime/dates_format.py::EnhancedDateFormatter` + Clip `vsql_runtime.render` 实测。
> 关联：`PLAN_DUAL_CTX_20261203.md` T15.2（未绑定透传已由本仓实现，本计划是其上层增量）。
> 红线：R1 不做执行器（build 永不执行 SQL）、R2 不连库、R3 不自造语法、R4 不采信未实测结论。

---

## 1. 用户裁定（2026-12-03）

渲染分两层，严格度不同：

| 层 | 典型载体 | 未绑定普通变量 | 日期占位符 |
|---|---|---|---|
| **上层渲染层**（预生成模板项目，待下层补充修正后再次渲染） | vsql-mbt build/emit、未来的预生成器 | **放过**：原样保留，不报错 | 调用方给了 base 日期且可算 → 算掉；否则原样下沉 |
| **执行层**（真正出数） | Clip `tasks_worker.exec_vsql` → `vsql.run` | **严格**：抛 MissingVar，禁止静默透传 | **必须**有 `run_date <- run_date` 显式绑定，在本层把日期全部渲染完再交给 Spark |

要点：

1. strict/lenient 是**按调用层选择的渲染模式**，不是全局放宽。Clip 执行层保持严格，不跟随 mbt 的 lenient 默认。
2. `run_date <- run_date` 是执行层的**日期接管声明**：右值查 base_ctx，左值写入 flow_ctx。
3. mbt 作为上层需要补齐 **formatEx 兼容的日期渲染能力**；否则预生成项目里的 `{run_date-1}` 等无法在编译期消化或原样保留。
4. 同一份模板要能被多次渲染：上层只替换已确定的变量，剩余占位符留给下层；下层补充后可再次渲染。

---

## 2. 现状与证据

### 2.1 vsql-mbt（本仓）

- `core/render.mbt:90-149` `substitute_vars`：未绑定 `${name}` 已原样透传（lenient 语义已落地），但：
  - 变量名必须通过 `is_ident`；`${run_date-1}`、`${run_month-1&1}` 会走 `E_VAR_BAD_NAME`。
  - 只处理 `${...}`；单花括号 `{run_date-1}` 由 `write_brace_escaped` 原样保留，不做日期计算。
  - 无 RenderMode / base_ctx 参数，CLI 无 `--date`、无 strict 开关。
- `PLAN_DUAL_CTX_20261203.md` T15.2 的透传部分已完成；引用绑定、循环注入的完整程度实施前需按代码再核。
- 全仓 `.mbt` 未发现 `--date` / run_date 渲染实现；`docs/GRAMMAR_NOTES.md:51` 的“默认当天（--date 覆盖）”目前无对应实现，属文档先行。

### 2.2 Clip（生产执行实现，仅作行为基准与对齐知会）

- `vsql_runtime.py::render` 先把 `${任何内容}` 归一成 `{任何内容}`，再交给 `formatter`（p3 上是 vools `vicText.formatEx`；本地兜底 formatter 对未知 `{X}` 原样保留）。
- 2026-12-03 实测（rt run_date=20261203，ctx 显式含 run_date）：

```text
${run_date}        -> 20261203
${run_date-1}      -> 20261202
{run_date-1}       -> 20261202
${run_month-1&1}   -> 20261101
{run_month-1&1}    -> 20261101
refs_of("${run_date-1} {run_month-1&1} ${X}") -> ["run_date-1", "X"]
```

- **待核对回归**：当前 `render` 的 missing 检查使用 `known = set(self.namespace(ctx).keys())`，而 `namespace()` 含 `run_date`、`extra_ns`。这会让未显式 `run_date <- run_date` 的 `${run_date}` 也通过检查，与“执行层必须显式绑定”冲突。该段不是本次 deps_of 修改的内容（文件 sha `0bbd7ce13feb`，2026-12-03 16:47），来源待查（可能来自并行会话）。Clip 对齐时需改回 **flow_ctx 集合**，并单独处理带运算符的日期表达式；不要盲目覆盖并行改动。
- `tasks_worker.py:341-344`：`.vsql` 不做预渲染，直接 `exec_vsql`；`.sql` 才走 `render()`。因此“下层渲染”对 vsql 而言就是 vsql 引擎自身，不存在另一层自动兜底。

### 2.3 vools formatEx 日期语法（实施基准）

源码：`vools/datetime/dates_format.py`。

基础变量（`get_all_date_variables`，L518-541）：

| 变量 | compact（默认） | standard（`_std`） |
|---|---|---|
| run_date / run_date_std | `yyyyMMdd` | `yyyy-MM-dd` |
| run_week_begin[_std] | 本周一 | 同，带 `-` |
| run_week_end[_std] | 本周日 | 同 |
| run_month_begin[_std] | 本月 1 日 | 同 |
| run_month_end[_std] | 本月最后一天 | 同 |

单日期（L365-432，正则 L390）：

```text
^run_(date|day|week|month)(_begin|_end)?(_std)?([+-]\d+)(&(\d+))?$
```

- `run_date±N` / `run_day±N`：按天偏移。
- `run_week±N[&w]`：基准周周一 + `(w-1)` 天 + N 周；`w∈1..7`（周一=1），省略 w 用 run_date 的星期；`_begin` 强制 w=1，`_end` 强制 w=7。
- `run_month±N[&d]`：基准月 + N 月，取 d 号；`d∈1..31`，超过当月天数按**月末截断**；省略 d 用 run_date 的日；`_begin` 强制 d=1，`_end` 强制 d=31（→月末）。
- 解析顺序：先查基础变量表，再匹配单日期正则；`_std` 位于 `_begin/_end` 之后、运算符之前。

日期列表（L435-498，正则 L463）：

```text
^run_(days|weeks|months)(_std)?([<>]\d+)(&(\d+))?$
```

- `>` 向未来、`<` 向过去；count 个目标日期。
- days：连续日期；weeks/months：按 w/d 对齐，规则同单日期。
- **结果总是包含基准 run_date 本身**，再叠加 count 个目标日（L449-451 注释）。
- 输出：每项单引号包裹，项间用**中文逗号 `，`**；日期格式由 `_std` 决定。
- 非法 w/d（0、8、32 等）抛 ValueError；formatter 的 `format()` 捕获异常后**保留原占位符**（L931-934）。

非日期表达式：formatEx 还支持 `{len(...)}`、`{price*qty}` 等 Python 表达式。**mbt 不实现这部分**（安全与 R3），遇非日期表达式按普通未知内容处理：lenient 原样保留，strict 报未绑定/不支持。

---

## 3. 实施方案（vsql-mbt 本仓）

### D1 新增纯函数日期引擎 `core/datefmt.mbt`

- 零第三方依赖、不读系统时钟（基准日期必须显式传入；未传即 `None`）。
- API 草案（实施时以 `moon info` 为准）：

```text
pub fn eval_date_expr(expr : String, base : String) -> Result[String, DateExprError?]
pub fn is_date_expr(expr : String) -> Bool
pub fn date_expr_base_name(expr : String) -> String   // run_date / run_week / ... 供 lint
```

- 接受 base：`yyyyMMdd` 或 `yyyy-MM-dd`；内部统一日期结构，输出 compact/standard 由表达式决定。
- 完整实现 §2.3 的基础变量、单日期、日期列表；包括：
  - 周/月偏移与跨年；
  - 日截断到月末；
  - w/d 越界返回错误（不静默降级）；
  - 列表含基准日、中文逗号、单引号。
- 不做 Python 表达式求值，不引入时区/当前时间。

### D2 渲染管线增加模式与 base_ctx

- 新增 `RenderMode`：`Lenient`（默认，兼容现有金样）/ `StrictExecute`。
- `substitute_vars` / `render` 增加参数（具体签名实施时定，尽量保留旧入口包装，避免一次性改爆调用方）：
  - `mode`
  - `base : String?`（显式日期，不读当天）
  - 现有 `vars : Array[(String, VarDef)]` 即 flow_ctx。
- 替换优先级（每个占位符）：
  1. **flow_ctx 命中**：按现有变量替换（含循环变量、文件延迟变量）。
  2. **日期表达式**（`is_date_expr`）：
     - base 存在且可计算 → 输出结果；
     - base 不存在/表达式非法：
       - Lenient：原样保留（`${...}` 与 `{...}` 各自保持原形态）；
       - Strict：报错（建议新码 `E_DATE_UNBOUND` / `E_DATE_EXPR`，实施前在 SYNTAX §6 定名）。
  3. **普通未绑定**：
     - Lenient：原样 `${X}`（现状）；
     - Strict：`E_VAR_UNDEFINED`（与 Clip MissingVar 对齐；是否保留旧码名由真源裁定）。
  4. 转义优先：`$${X}`、`$$`、`{{...}}` 规则不变；不得让日期扫描破坏 `327_escape` 金样。
- 同时识别 `${run_date-1}` 与归一后的 `{run_date-1}`；**先于 `is_ident` 判断**，避免 E_VAR_BAD_NAME。
- 引用绑定 `run_date <- run_date`：右值按 flow_ctx → base_ctx 查找（与 T15.2 一致）；命中后写入 flow_ctx，后续段可见。
- **strict 日期接管校验**：若模板使用任何 `run_date*` 日期占位符，但 @var 未显式绑定 `run_date`，StrictExecute 应报错（错误信息指明需要 `run_date <- run_date ;`）。Lenient 不做此校验，只由 lint 提示。

### D3 CLI / MCP 入口

- `emit-sql`、`render`（及 MCP 对应工具）增加：
  - `--date YYYYMMDD`：注入 base_ctx；不传 = 无 base（Lenient 下日期表达式透传）。
  - `--render-mode lenient|strict`：默认 `lenient`；`strict` 用于本地模拟执行层。
- `build` 子命令仍**永不执行 SQL**；`--date` 只影响纯函数渲染，不触发 `@run`。
- 输出中若仍有未绑定占位符，Lenient 在 stderr 汇总数量与名字（不改变 stdout SQL 契约）。

### D4 lint

- 复用/完善 `W_VAR_UNBOUND`：普通未绑定变量告警。
- 新增 `W_DATE_WITHOUT_BIND`（暂定名）：使用 `run_date*` 表达式但未显式 `run_date <- run_date`，提示“执行层将拒绝，请补绑定；上层预渲染可忽略”。
- `W_UNKNOWN_ANNOTATION` 等既有项不在本计划范围。

### D5 金样（编号 346–355，避开 300–314 与 331–336）

固定 base = **20261203（周四）**，至少覆盖：

1. 基础变量：`run_date`、`run_date_std`、`run_week_begin/end`、`run_month_begin/end` 及 `_std`。
2. 单日期：`run_date-1`、`run_date+1`、`run_week-1&5`、`run_week+0&3`、`run_month-1&1`、`run_month-1&31`（验证 30 日月末截断）、`run_month_begin`/`run_month_end` 偏移。
3. 日期列表：`run_days>2`、`run_weeks>1&3`、`run_months<1&15` 各一份逐字节期望（先与 vools 对拍再钉死，特别是“含基准日”的顺序与中文逗号）。
4. Lenient：无 base 时 `${run_date-1}` / `{run_month-1&1}` 原样保留；已绑定 `${MONS}` 同时正常替换。
5. Lenient + `--date`：未显式 `run_date <- run_date` 也能用 base 计算日期表达式（上层预渲染）。
6. Strict：未绑定普通变量报错；未绑定 run_date 日期表达式报错；有 `run_date <- run_date` 时全部通过。
7. 多次渲染：第一次 Lenient 只替换 `MONS`、保留 run_date；第二次带 base/绑定渲染后无残留。
8. 转义回归：`327_escape` 零改动；新增 `${{...}}`/混合嵌套若涉及，按真源 §2 单独钉。
9. 非法日期：`run_week&0`、`run_month&32` 在 Strict 报表达式错误，Lenient 保留原文并由 lint 提示。

**对拍要求（R4）**：先用 vools 对同一组表达式生成参考输出，再作为金样期望值；禁止凭记忆写周/月边界。对拍脚本放 `scripts/` 或临时目录，不引入 Python 运行时依赖到 MoonBit 产物。

### D6 文档（四件套纪律）

- `SYNTAX/vsql_syntax.md`：
  - §3 增加“两阶段渲染：上层 lenient / 执行层 strict”和 `run_date <- run_date` 的执行层强制约定；
  - 新增日期表达式附录（上表的基础变量/单日期/列表语法、输出格式、含基准日、错误保留规则），明确这是 **formatEx 兼容子集**，非新造语法；
  - §6 增加新错误码/警告码（定名后）。
- `SYNTAX/HANDOFF_20261203.md`：向 Clip/vools 发对齐项：执行层 strict、显式 run_date 绑定、日期表达式基准一致。
- `USAGE.md` / `README.md`：`--date`、`--render-mode` 示例。
- 本计划实施后在标题与各项状态勾销。

---

## 4. Clip / vools 侧知会（不在本仓实施）

1. Clip 执行层保持/恢复 strict：missing 集合应是 **flow_ctx（@var + loop + params）**，不能直接用含 rt 内置变量的 `namespace(ctx)`；带运算符的日期表达式单独交给日期引擎。
2. Clip 全量模板审计：凡使用 `run_date*` 的 `.vsql` 必须有 `run_date <- run_date`；目前 stat2027 的 nql_flow/nql_me/nql_lpd/vintage 已补，其余工程（statistics/backfill 等）需在部署前跑 lint。
3. Clip 的 lint 继续按阻断级执行，直到“上层 lenient / 执行层 strict”开关在生产落地。
4. vools 作为 formatEx 行为基准；若发现 vools 与本文 §2.3 不符，以实测为准并回写真源，不得让 mbt 盲目复刻 bug（如已修的越界 weekday 静默降级）。

---

## 5. 实施顺序与验收

1. D1 日期引擎 + 单元测试（先与 vools 对拍）。
2. D2 模式与 base 接入，保留旧入口；先跑现有全量金样确认 Lenient 默认零变化。
3. D3 CLI 参数。
4. D5 新金样（与 D1/D2 同步提交，严禁为凑绿改期望）。
5. D4 lint + D6 文档。
6. 门禁：

```sh
moon fmt
moon info          # 检查 .mbti diff（公共 API 变化）
moon check --deny-warn
moon test --target all
moon test --target all --release
```

7. 不连库、不跑真实 Spark；build 路径零 SQL 执行。

**完成定义**：固定日期下 mbt 与 vools 的日期输出逐字节一致；Lenient 既有金样零回归；Strict 能拦住未绑定变量和未声明的 run_date；CLI 可完成“先预渲染一部分 → 再二次渲染”的完整示例。

---

## 6. 明确不做

- 不在本计划改 Clip 生产代码或部署（另开任务，避免与并行会话冲突）。
- 不在 mbt 实现 Python 表达式求值、`@run` 执行、数据库连接。
- 不改变 `@loop` / `@check` / sink 等既有语法；相关差异另见 Clip `Jump/docs/vsql_syntax.md` 附录 A。
- 不擅自 commit / push；按 AGENTS.md 先处理在途改动，一主题一提交。
