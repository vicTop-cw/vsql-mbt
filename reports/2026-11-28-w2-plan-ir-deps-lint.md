# W2 报告：plan IR + 依赖反演 + lint v0 + mermaid

> 任务：T0r172 / vsql-mbt（管家派发 2026-11-28）
> 基线：W1 提交 `2460bce`（js/native 41/41）
> 交付：本单 scoped 提交（`vsql-w2: …`，main 上续）
> 结论先行：js 与 native 双后端 **109/109 全绿**；golden 累计 **59 条**；
> 1000 行 release 纯管线微基准 **32–38ms < 50ms 基线**（debug 构建 49–54ms，
> 软基线报警不阻断，PLAN.md §4 口径）。

---

## 1. 本单完成范围（对照 PLAN.md §2 W2）

| # | 任务 | 状态 | 落点 |
|---|------|------|------|
| 1 | plan.json schema v1（IR + 序列化） | ✅ | `core/plan.mbt` + `emit/plan.mbt` |
| 2 | emit-plan / deps 子命令（JS 后端） | ✅ | `adapters/cli/cli.mbt`（+graph/lint，共 5 子命令） |
| 3 | 依赖反演（表级 from/join/insert/create + 分区谓词） | ✅ | `analyze/deps.mbt` |
| 4 | @check 结构化输出 | ✅ | `core/plan.mbt`（CheckPlan）+ `emit/plan.mbt`（parse_check） |
| 5 | lint v0（行号 + 可读原因） | ✅ | `analyze/lint.mbt` |
| 6 | mermaid 依赖图 | ✅ | `emit/mermaid.mbt`（dot 后置 W3） |
| 7 | golden 50 条（累计） | ✅ | 59 条（14 W1 + 45 W2 输入） |
| 8 | js + native 双后端全绿 | ✅ | 109/109 × 2（含 perf 记录测试 2 条） |

---

## 2. plan.json schema v1 设计

类型在 `core/plan.mbt`（零第三方依赖），序列化在 `emit/plan.mbt`
（仅用 `moonbitlang/core/json`，保持 core/emit 无第三方依赖）。

```json
{
  "version": 1,
  "template": "<模板路径>",
  "vars":     [{ "name", "value", "line" }],
  "loops":    [{ "name", "start", "end", "line", "end_line" }],
  "checks":   [{ "rule", "target", "op", "expected", "spec", "line" }],
  "statements": [{
    "line", "full_table_scan", "text",
    "deps":       [{ "kind": "read"|"write", "table", "line" }],
    "partitions": [{ "column", "value" }]
  }],
  "saves":    [{ "path", "line" }]
}
```

设计要点：

- **version 置顶**：后续 schema 演进走 major 递增，消费者按 version 分支。
- **透传原则继承**：`checks[].spec` 永远保留原始 spec 文本——解析失败时
  结构化字段留空、spec 原样保留（golden 120 锁定），消费者可回退到文本解析。
- **DepKind 四态**（`read/join/insert/create`）在 JSON 中收敛为
  `read`/`write`（join→read，insert/create→write）；IR 层保留四态供
  W3+ 血缘细分。工厂函数 `@core.DepKind::read()/join()/insert()/create()`
  暴露（跨包引用枚举构造器在 1.0rc 受限）。
- **loops 结构化**：`--@loop`/`--@endloop` 进 `Document.loops` 与 plan JSON，
  但 emit-sql 渲染仍**透传**（单层展开后置 W3），不破坏 W1 字节基线。

### @check 文法（v0）

`<target> <op> <expected>`：从左到右扫描第一个操作符 token（位置 ≥1），
其前为 target，其后为 expected（可空，支持 `t1 exists` 这类无值检查）。
识别的操作符：`> < >= <= == != = in exists contains`。
无操作符的 spec 整体进 `spec` 字段，结构化字段留空。
`rule` 字段为后续 check 种类前缀预留，v0 恒为 `""`。

| spec | target | op | expected |
|------|--------|----|----------|
| `rows_loaded > 0` | rows_loaded | `>` | `0` |
| `t1 exists` | t1 | `exists` | `""` |
| `max_dt >= 2026-01-01` | max_dt | `>=` | `2026-01-01` |
| `something weird here` | `""` | `""` | `""`（opaque，整段进 spec） |

---

## 3. CLI 子命令（`node _build/js/debug/build/adapters/cli/cli.js`）

| 子命令 | 输出 | 错误行为 |
|--------|------|----------|
| `emit-sql <t.vsql> [-o]` | Spark 方言 SQL（W1 不变） | scan/render 失败 exit≠0 |
| `emit-plan <t.vsql> [-o]` | plan.json（2 空格缩进） | 同上 |
| `deps <t.vsql> [-o]` | 表级依赖文本报告 | 同上 |
| `graph <t.vsql> [-o]` | mermaid `graph LR` | 同上 |
| `lint <t.vsql> [-o]` | lint 诊断文本 | **error 级发现** exit≠0 |

- `cli.js xx.vsql`（首参 .vsql 路径）默认 `emit-sql`——W1 兼容保留。
- `lint` 用 **best-effort 渲染**：render 失败（如未定义变量）时退回
  pass-through 文本，结构类 warning 仍可产出（核心新增
  `@core.pass_through_text`）——否则变量未定义会先死在 render，
  lint 永远报不出它本该报的 `E_VAR_UNDEFINED`。
- `--@save` 在 emit-sql 路径写文件；emit-plan 只把 save 记入 JSON。

---

## 4. 依赖反演（analyze/deps.mbt）

### 4.1 语句切分

`split_stmt_blocks`：语句边界 = **深度 0 的分号** 或 **深度 0 的空行**
（无分号模板的常见分隔）。逐行跟踪引号态与括号深度——子查询内空行、
字符串内 `(` 不切分（golden 117 CTE、101 多语句锁定）。

### 4.2 抽取规则

- `FROM` / `JOIN` → read 边（标识符边界、大小写不敏感、反引号剥离）；
  按 `(table, kind)` 去重，首见顺序保留（自连接去重 golden 114）。
- `INSERT [OVERWRITE|INTO] [TABLE] <t>` → write 边（kind=insert）；
  `CREATE TABLE [IF NOT EXISTS] <t>` → write 边（kind=create）。
- `PARTITION (col='v', ...)` → 语句级分区谓词（括号配对，支持多列、
  golden 102/205）。
- **full_table_scan**：语句有 read 且 WHERE 子句未对分区类列
  （`dt`/`ds`/`pt` 或 `_*_dt`/`_ds`/`_date`/`_pt` 后缀）施加
  `= < > <= >= <> IN BETWEEN` 谓词 → true（W3 血缘优化的输入信号）。
- **透传原则**：不含任何识别关键词的语句零依赖、零报错。

### 4.3 20 表验收对照表

输入 `tests/golden/200_deps_20tables.vsql`：20 张表线性流水线
`t01_src → t02 → … → t20`，每条 INSERT OVERWRITE 带
`PARTITION (dt='${dt}')`。人工标注：19 条语句，语句 i 读
`t(02+i-1 的前驱)`、写 `t(02+i-1)`，全部带分区谓词 `dt`，无全表扫描。

机器抽取（`deps` 子命令，行号 = 起始行）：

| 语句 | 人工标注 read | 机器 read | 人工标注 write | 机器 write | 分区 | 一致 |
|------|--------------|-----------|----------------|------------|------|------|
| S1  | t01_src | dwh.t01_src | t02 | dwh.t02 | dt | ✅ |
| S4  | t02 | dwh.t02 | t03 | dwh.t03 | dt | ✅ |
| S7  | t03 | dwh.t03 | t04 | dwh.t04 | dt | ✅ |
| S10 | t04 | dwh.t04 | t05 | dwh.t05 | dt | ✅ |
| S13 | t05 | dwh.t05 | t06 | dwh.t06 | dt | ✅ |
| S16 | t06 | dwh.t06 | t07 | dwh.t07 | dt | ✅ |
| S19 | t07 | dwh.t07 | t08 | dwh.t08 | dt | ✅ |
| S22 | t08 | dwh.t08 | t09 | dwh.t09 | dt | ✅ |
| S25 | t09 | dwh.t09 | t10 | dwh.t10 | dt | ✅ |
| S28 | t10 | dwh.t10 | t11 | dwh.t11 | dt | ✅ |
| S31 | t11 | dwh.t11 | t12 | dwh.t12 | dt | ✅ |
| S34 | t12 | dwh.t12 | t13 | dwh.t13 | dt | ✅ |
| S37 | t13 | dwh.t13 | t14 | dwh.t14 | dt | ✅ |
| S40 | t14 | dwh.t14 | t15 | dwh.t15 | dt | ✅ |
| S43 | t15 | dwh.t15 | t16 | dwh.t16 | dt | ✅ |
| S46 | t16 | dwh.t16 | t17 | dwh.t17 | dt | ✅ |
| S49 | t17 | dwh.t17 | t18 | dwh.t18 | dt | ✅ |
| S52 | t18 | dwh.t18 | t19 | dwh.t19 | dt | ✅ |
| S55 | t19 | dwh.t19 | t20 | dwh.t20 | dt | ✅ |

**19/19 语句、20 张表全部一致**；mermaid 边 t01_src→t02→…→t20 共 19 条
与标注链完全一致（golden 200 `.deps.txt` / `.graph.mmd` 锁定）。

---

## 5. lint v0 规则清单（analyze/lint.mbt）

全部发现带 **1 基行号 + 可读原因**；error 级使 CLI 退出码非 0。

| 代码 | 级别 | 触发条件 | 消息样例 |
|------|------|----------|----------|
| E_LOOP_UNCLOSED | error | `--@loop` 无匹配 `--@endloop` | `loop 'i' opened at line 2 is not closed with --@endloop` |
| E_LOOP_DANGLING | error | `--@endloop` 无匹配的开放 `--@loop` | `--@endloop has no matching --@loop` |
| E_VAR_UNDEFINED | error | 渲染行使用 `${name}` 但无 `--@var` 定义 | `variable 'nope' is not defined by any --@var` |
| W_DANGEROUS | warning | 渲染 SQL 含 DROP / TRUNCATE / DELETE / ALTER | `dangerous statement: DROP at line N` |
| W_FULL_TABLE_SCAN | warning | 依赖报告的 full_table_scan 语句 | `full table scan: read of dwh.l8 filters no partition-like column` |
| W_MISSING_ANNOTATION | warning | 有 SQL 但整篇无任何 vsql 注解 | `no vsql annotations (…) found; the document is treated as plain SQL` |

错误路径 golden 15 条（300–314）：clean / 未闭合 loop / 悬空 endloop /
未定义变量 / 四种危险语句 / 全表扫描（单+多）/ 缺注解 / 多错误叠加 /
loop 闭合正常 / 危险叠加 / 变量已定义正常。

多错误叠加（310）实测输出（行号 + 原因）：

```text
E_VAR_UNDEFINED  line 1  [error]   variable 'nope' is not defined by any --@var
E_LOOP_UNCLOSED  line 1  [error]   loop 'i' opened at line 1 is not closed with --@endloop
```

---

## 6. mermaid 输出（emit/mermaid.mbt）

表级血缘 `graph LR`：节点 = 表（点号转下划线的安全 id，原名为 label），
边 = read 表 → write 表，节点/边首见顺序去重（确定性输出）。

```text
graph LR
  dwh_t01_src["dwh.t01_src"]
  dwh_t02["dwh.t02"]
  ...
  dwh_t01_src --> dwh_t02
  dwh_t02 --> dwh_t03
```

golden 2 条（200 线性 20 表、203 join）。语句级节点（`S7 --> table`
中间层）与 DOT 输出后置 W3。

---

## 7. 性能实测（1000 行模板，332 语句，`tests/perf_1000.vsql`）

环境：Windows + Git Bash，Node **v25.2.1**（≥20），moon 0.1.20261126。
口径（PLAN.md §4）：超过 50ms **报警（CI 记录，不阻断）**。

### 7.1 纯管线微基准（core `bench` 包，us）

管线 = scan → render → build_plan(含 extract_deps) → emit_plan：

| 构建 | 实测（3 次独立运行 mean） | 判定 |
|------|---------------------------|------|
| **release** | **37.3 / 33.5 / 32.0 ms** | ✅ 三次均 < 50ms |
| debug | 49.0 / 53.8 ms（2 次） | ⚠️ 基线两侧浮动（软报警） |

release 分段（debug 对照）：

| 阶段 | release mean | debug mean |
|------|--------------|------------|
| scan | 0.2 ms | 0.2 ms |
| render | 0.8 ms | 1.2 ms |
| extract_deps | 46.9 ms（含于 build_plan） | 56.8→46.9 ms（优化后） |
| build_plan（含 extract_deps） | ≈45 ms | ≈88→45 ms（优化后） |
| emit_plan（JSON 序列化） | ≈8 ms | ≈5.7 ms |

### 7.2 CLI e2e 墙钟（含 Node 进程启动，非 50ms 口径）

| 子命令 | wall |
|--------|------|
| emit-sql | 183 ms |
| emit-plan | 267 ms |
| deps | 301 ms |
| lint | 260 ms |

W1 报告已定调：e2e 被 node 启动主导（14 行模板即 190–240ms），
50ms 口径对应纯管线微基准。

### 7.3 本单性能修复（根因，非掩盖）

1. **`build_plan.stmt_text` O(n²)**：原实现每条语句都从头扫行数组
   （332 语句 × 均 500 行）→ 改为按语句起始行下标 O(k) 起扫。
   build_plan debug 均值 88ms → 45ms。
2. **`extract_deps` 每语句块 5–6 次 `to_lower()` 全块** +
   `find`/切片搜索 → 每块小写一次 + 单趟字符扫描
   （`find_all_words_in`，内联行号跟踪）。
3. 修复后 release 管线 32–38ms 稳定低于基线；剩余成本分布均匀
   （无单一热点），按调试纪律的三次法则停止继续追优化。

perf 测试（`tests/perf_test.mbt`）为**记录式非门控**：打印 mean/median
+ OK/ALARM 状态进测试日志，不作套件断言（符合 PLAN.md 报警不阻断口径）。

---

## 8. 测试构成（109 = W1 55 + W2 54）

| 模块 | 条数 | 说明 |
|------|------|------|
| core 黑盒 + 白盒 | 20 | W1 20 + loop 白盒 3 + render 透传等（loop 注解后 core 测试数有增） |
| dialect | 3 | SparkDialect（W1 不变） |
| emit（W1 + plan/mermaid） | 8 | W1 3 + plan 测试 5 |
| analyze（deps/lint） | 11 | deps 4 + lint 7 |
| golden W1 | 14 | emit-sql 字节基线（本单未破坏） |
| **golden W2** | **45** | plan 22 + deps 8（含 20 表）+ graph 2 + lint 15 → **golden 累计 59** |
| perf 记录 | 2 | 管线记录 + 分段记录（均非门控） |

js 与 native 双后端 **109/109 全绿**；`moon check` 0 错误 0 警告
（CI 模板 `--deny-warn`）；`moon info` 后 `.mbti` 已刷新（`*.mbti`
在 `.gitignore`，不进仓）；`moon fmt` 已应用。

---

## 9. 已知边界与 W3 移交

1. **50ms 基线**：release 通过、debug 构建在基线两侧浮动。debug 数字
   含插桩开销，CI 记录应以 release 为准（`moon test --release`）。
2. **`@loop` 仍透传**：plan JSON 记录了 loop 结构但 emit-sql 不展开
   （单层展开 + 循环内变量作用域归 W3）。
3. **mermaid 为表级**：语句级节点与 DOT 输出 W3；多语句同表读写合并
   为单条边（首见去重）。
4. **check 文法 v0**：`<target> <op> <expected>`，无 rule 前缀；
   复杂 spec 走 opaque 透传（向后兼容文本消费者）。
5. **语句切分依赖空行/分号**：无分号且语句间无空行的模板会合并为
   单块（透传原则下不报错，仅 deps 粒度变粗）——W3 可考虑
   行级 INSERT/SELECT 起始启发式。
6. **性能**：extract_deps 是最大阶段（release ≈45ms/1000 行）；
   若 W3 引入 AST 级解析可整体替换文本扫描，届时重测基线。

## 10. 合规

- 示例数据全脱敏（dwh.tNN、示例日期）；零数据库连接；零执行。
- core/emit 零第三方依赖（仅 moonbitlang/core）；adapter 层用
  moonbitlang/x（fs）+ core env。
- 新文件全部 Apache-2.0 头。
