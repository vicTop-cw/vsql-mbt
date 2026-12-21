# vsql-mbt 语法对齐计划：消除实现侧自造（2026-12-03）

> **真源**：本仓 `AGENTS.md` **R3「不自造语法」** + **§4 语法 v2 速查表** + `docs/GRAMMAR_NOTES.md` + `PLAN_DAG_MODES_20261201.md`。
> **定位**：本文件是**规格/实现对齐**增量（不新增语法）；目标是让 `core/scan.mbt` 的实现与本仓**自家文档/现网**一致，从而「**同一份 vsql 三方（Clip / vools / mbt）都能解析且出同一任务 DAG**」。
> **关联**：对端视图见 `vools/docs/PLAN_vsql_align_mbt_v2_20261202.md` §9-D5/D7/D8 与 §11（handoff 来源）。本仓不改 vools/Clip。
> **红线**：R1 不做执行器 / R2 不连库 / R3 不自造语法 / R4 不采信未实测。**本计划全部动 R3 违规项**。

---

## 1. 背景：三处「实现 vs 自家规范」漂移

本仓 `AGENTS.md §4 速查表` 与本仓 `GRAMMAR_NOTES.md` / `PLAN_DAG_MODES` **已明确**现网构件文法「一律沿用」；
但 `core/scan.mbt` 的实现在三处偏离自家规范，**且对应金样也按偏离形态固化**。逐条如下（证据为 2026-12-03 源码快照）。

| # | 构件 | 本仓**规范怎么说** | 本仓**实现怎么写** | 违规 |
|---|---|---|---|---|
| **A1** | `@loop` | `AGENTS §4` / `PLAN_DAG_MODES §F5` / `GRAMMAR_NOTES L11,L24`：`--@loop [名](var[, 'sep']) [parallel_work_id="…"] { … --}`（**paren**，sep 缺省 `,`，无名 → `loopN`） | `core/scan.mbt L123-200`：只认 `--@loop <名> in <start>..<end>`（**range**）；`E_LOOP_SYNTAX` 写死 range 文案 | R3 |
| **A2** | `@sql` | `PLAN_DAG_MODES §4 / L41`：`@sql` 名 = **合法标识符、文件内唯一**（段命名） | `core/scan.mbt L359-365`：`--@sql <path>` 当**片段内联**（并入 `includes`）；`L1047-1048` 注释「include 兼任段名」——与「段命名」语义重叠/冲突 | R3 |
| **A3** | `@save` | `GRAMMAR_NOTES L12`：两形态 `--@save dir:'目录'` / `--@save '…sql'`（**引号**） | `core/scan.mbt L366-374`：`--@save <裸路径>`（`out/t1.sql`，无 `dir:`/无引号）；金样 `106` 还**堆叠**两条 | R3 |

**金样证据**（按偏离形态固化，需随实现一并订正）：

- **A1 range**：`tests/golden/105_plan_loops.vsql`、`project/303_bare_file`、`306_loop_target`、`308_only`、`317_*`、`301_lint_unclosed_loop`、`310_lint_multi_errors`、`311_lint_loop_ok`、`418_preflight_unclosed_loop`、`09_unknown_annotation`。
- **A2 include**：`tests/golden/07_sql_inline.vsql`（`--@sql 07_frag.sql`）、`08_fragment_vars.vsql`、`407_pg_fragment.vsql`。
- **A3 裸路径**：`tests/golden/06_save_consumed.vsql`、`106_plan_saves.vsql`（双 `@save`）、`121_plan_mixed.vsql`、`409_pg_save_consumed.vsql`、`414_pg_save_and_check.vsql`。

> 说明：`@var` 的 **legacy 行式**（`--@var dt 2026-11-28`，`scan.mbt L288`）**不是漂移**——vools 已补吃（对端计划记录），保留即可。

---

## 2. 改动点（四件套：parser + plan schema + golden + 文档）

> 每条按本仓 `AGENTS §5「四件套纪律」`同批交付；**严禁为凑绿改期望**（§6）；`moon test --update` 后逐条人工复核。

### A1 `@loop` → canonical paren（保留 range 为 mbt 私有扩展）

1. `core/scan.mbt` `--@loop` 分支：在现 range 分支**旁**新增 **paren 分支**——`--@loop <名>(<VAR>[, '<sep>'])`（`sep` 缺省 `,`；名可省 → `loopN`），闭包 `--}` / `--@endloop` 不变。
   - 建议**保留** range 分支（zero-golden-churn，且 range 可作 mbt 私有扩展）；`E_LOOP_SYNTAX` 文案改为「`--@loop <名>(<var>[, 'sep'])` 或 `--@loop <名> in A..B`」。
2. `core/scan.mbt` `LoopSpec`：paren 款增 `var` / `sep` 字段（range 款保留 `start`/`end`）。
3. `emit/plan.mbt` `loops[]`：paren 款落 `{name, var, sep, line, end_line, mode}`；range 款保留 `{name, start, end, …}`。
   → 与对端 vools `job_to_plan.loops[]`（`name/var/sep/line/mode`）**逐字段对齐**。
4. `analyze/lint.mbt`：`E_LOOP_*` 按形态分流（range → `E_LOOP_RANGE`；paren → `E_LOOP_NAME` / `E_VAR_UNDEFINED`）；模块上限 `mode`：字面量 ≤100 → `static`，否则 `dynamic`（同 `loop_mode`）。
5. 金样：**新增** paren 用例（如 `105b_plan_loops_paren.vsql` + `.plan.json`），断言 `loops[]` 含 `var`/`sep`；range 金样**保留**。
6. 文档：`GRAMMAR_NOTES` / `PLAN_DAG_MODES §F5` **已是 paren，无需改**；仅补一句「range 形式为 mbt 私有扩展，非三方规范」。

### A2 `@sql` → 段命名（片段内联另立注解）

1. `core/scan.mbt` `--@sql` 分支：改为**纯段命名**——`--@sql <名>`，名须**合法标识符**（复用 `is_ident`）；**移除** `includes.push(...)` 的内联副作用。
2. 片段内联若仍需要，**另立独立注解**（如 `--@include <path>`，仅负责 `includes`，不兼任段名），与「段命名」解耦；这是**新增**，须走 R3「仅新增工程级构件」的说明。
3. `core/scan.mbt` `L974` / `L1047-1048` 注释同步改（删「include 兼任段名」）。
4. lint：`@sql` 名重复 → `E_SQL_DUP`（已有）；名非法 → 明确错误码（如 `E_SQL_NAME`）。
5. 金样：`07_sql_inline` / `08_fragment_vars` / `407_pg_fragment` 改为**命名形态**（或迁到 `--@include`）；`.sql`/`.plan.json` 期望同步复核。
6. 文档：`GRAMMAR_NOTES` 增「`@include`（片段内联）」条目；`@sql` 明确「段命名」。

### A3 `@save` → 引号路径两形态

1. `core/scan.mbt` `--@save` 分支：canonical = `--@save dir:'目录'` / `--@save '…sql'`（**引号**）。裸路径（`out/a.sql`）——**可选**保留为兼容（映射到 file 形态），或按规范拒绝并给稳定错误码（建议前者，避免存量语料爆）。
2. 若保留：提交前确认 `dir:` 每段出**一个**文件的契约（`GRAMMAR_NOTES L19`）不被「裸路径 + 堆叠」破坏。
3. 金样：`06` / `106` / `121` / `409` / `414` 的裸路径改**引号形态**；`106` 的**双 `@save`** 按「段出一个文件」契约收敛为一条（或按文档多形态表达，交拍板）。
4. 文档：`GRAMMAR_NOTES §12` 已写两形态，无需改；金样订正即可。

---

## 3. 验收（本仓）

- `moon fmt && moon info`（`.mbti` diff 必看）→ `moon check --deny-warn` → `moon test --target all`（js+native+wasm）全绿。
- 新增 paren/命名/引号用例绿；range 等 mbt 私有扩展用例同绿（若保留）。
- **跨实现验收**：取对端 `vools` 的 `tests/sql/test_vsql_conformance.py` 语料口径——本仓改完应能**解析现网形态**的 vsql；同一份 paren/`@sql 名`/`dir:'…'` 的 vsql，mbt 出的 `loops[]` / 段名与 vools `job_to_plan` 逐字段一致。

---

## 4. 可选（护栏）：`{{a${dt}}}` 渲染金样

对端发现 `{{a${dt}}}`（`{{...}}` 内嵌 `${X}`）本仓无金样覆盖。建议补一格：输入 `{{a${dt}}}`、`dt=2026-11-28` → 期望渲染 `{{a2026-11-28}}`（`project/327_escape` 旁），锁死该格真值防未来漂移。

---

## 5. 风险与纪律

- **R3 是红线**：本计划三改**全部是「去掉自造、回到现网/自家规范」**；唯一「新增」是 A2 的 `--@include`（如需），须按 R3「仅新增工程级构件」的口径说明。
- **金样政策**（`AGENTS §6`）：订正为**人工复核逐条**，**严禁为提高绿而改期望**。
- **别名/兼容**：range-loop、裸 `@save` 若保留，只在文档标「mbt 私有扩展」；**不得反向要求 vools/Clip 接受**。
- 不擅自动 vools/Clip；跨仓仅以本文件 + 对端 §11 为 handoff。
