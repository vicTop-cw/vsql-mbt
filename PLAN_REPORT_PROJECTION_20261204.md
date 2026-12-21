# 独立报表投影 v1 提案（注册表 + 显式槽位 + 结构化 plan）

> 状态：**待批准，未实施**。本文是提案与部署定案，不代表已经修改代码或部署 p3。
> 输入：`E:/temp/vsql_upgrade1.txt`；上午评审结论：采纳“注册表 + 显式槽位 + 结构化 plan”，降级为独立报表能力，不做任意 SQL AST 裁剪。
> 红线：R1 不做执行器、R2 不连数据库服务、R3 不改动现网业务语义、R4 不采信未实测结论。
> 关联：`SYNTAX/vsql_syntax.md` §7 plan v1 只追加；`PLAN_DAG_MODES_20261201.md` §12 运行时矩阵；`PLAN_TWO_PHASE_RENDER_20261203.md` 两阶段渲染。

---

## 1. 目标与边界

### 1.1 要解决的问题

同一份独立报表查询需要按选择集输出不同维度、指标和数据范围，例如：

```text
dimensions = date,region
metrics    = revenue,orders
filters    = biz_date,region
```

变更会同时影响 SELECT 列表、WHERE 过滤和 GROUP BY。普通 `${X}` 变量只能替换文本，不能承担名称白名单、表达式展开、必选范围保护、依赖校验和 plan 留痕。

### 1.2 v1 目标

1. 用独立注册表定义允许选择的维度、指标和过滤条件及其 SQL 表达式。
2. 用模板中的**显式 SQL 注释槽位**生成查询，不解析、不改写任意 SQL AST。
3. 将实际选择集、过滤范围和展开结果追加到 `plan.json`；最终 SQL 仍落在 `statements[].text`。
4. 提供一个独立 CLI 入口，不改变现有 `emit-sql` / `emit-plan` / 工程 DAG 的默认行为。
5. 先服务独立报表、邮件附件和临时取数；不改变 stat2027 固定 Hive 表的字段、sink、血缘和调度。

### 1.3 明确不做

- 不做任意 SQL 的 SELECT/GROUP BY/ORDER BY/HAVING 自动裁剪或重新序列化。
- 不做指标间依赖闭包；指标表达式只能引用物理列、SQL 函数和字面量，不能引用其他逻辑指标。
- 不把 `@dims` / `@metrics` 加成新的通用 vsql 注解，不要求 Clip/vools 同步实现新的扫描文法。
- 不支持 INSERT OVERWRITE、CTE、多语句、@loop、@block、@sink、@transform 与 report projection 混用。
- 不把动态选择集接入每日 stat2027 主链，不改变 `vic_stat2027_task_tpl` 的 `output_tables/input_tables/depends_on`。
- 不让 mbt 连接 Spark/Hive/PostgreSQL，也不让 build 路径执行 SQL。

### 1.4 对上午方案的修正

上午材料中的 `/*@dimensions*/`、`/*@metrics*/`、`/*@group_dimensions*/` 三个槽位，在“只选指标”或“只选维度”时容易留下多余逗号或悬空 `GROUP BY`。v1 改为三个完整子句槽位：

```sql
select
    /*@select*/
from sales
where 1 = 1
    /*@where_cond*/
/*@group_by*/
```

- `@select`：替换为完整 SELECT 列表；至少包含一项。
- `@where_cond`：替换为零到多个 `AND (<过滤表达式>)`，控制本次出数范围；没有可选条件时为空串。
- `@group_by`：有维度时替换为 `GROUP BY <维度表达式>`；无维度时替换为空字符串。
- 模板作者不再手写维度块与指标块之间的逗号，也不拼接 WHERE/AND 关键字。
- 仍保留结构化的 `dimensions[]`、`metrics[]`、`filters[]`，只是不把维度/指标分别做成独立 SQL 槽位。

---

## 2. 注册表格式

### 2.1 采用独立 JSON，不塞进当前 project.yaml

v1 使用 `*.report.json`。原因是当前 `core/config.mbt` 只识别 `dialect`、`dialects`、`lint` 等简单行级结构，不具备通用嵌套 YAML 解析能力；为少量报表配置扩展完整 YAML 解析会扩大改动面。JSON 可直接复用仓内 `@json`，且无第三方依赖。

示例 `examples/reports/sales.report.json`：

```json
{
  "schema_version": 1,
  "query": "sales_report",
  "defaults": {
    "dimensions": ["date"],
    "metrics": ["revenue"],
    "filters": ["biz_date"]
  },
  "required_filters": ["biz_date"],
  "allow_empty_where": false,
  "dimensions": {
    "date": {
      "expr": "date",
      "type": "date"
    },
    "region": {
      "expr": "region",
      "type": "string"
    }
  },
  "metrics": {
    "revenue": {
      "expr": "sum(amount)",
      "type": "decimal(38,10)"
    },
    "orders": {
      "expr": "count(*)",
      "type": "bigint"
    }
  },
  "filters": {
    "biz_date": {
      "expr": "dt = '${RUN_DATE}'",
      "type": "date_range"
    },
    "region": {
      "expr": "region = 'Jakarta'",
      "type": "string"
    },
    "channel": {
      "expr": "channel = '${CHANNEL}'",
      "type": "string"
    }
  }
}
```

profile 解析采用 fail-closed：任何层级出现未定义键、类型错误或 `schema_version` 不支持，都报 `E_REPORT_PROFILE`，避免把拼写错误的 `expr` 当成有效配置。

规则：

| 项 | 规则 |
|---|---|
| `schema_version` | 必须为 `1` |
| `query` | 与模板 `--@sql <name>` 的段名一致 |
| 名称 | `[A-Za-z_][A-Za-z0-9_]*`，dimensions、metrics、filters 各自唯一，三类之间也不得重名 |
| `expr` | 非空字符串；只做白名单注册表展开，不接受 CLI 直接传表达式 |
| `type` | 仅用于 plan 留档和后续结果校验，v1 不做数据库类型推断；filter 的 `type=date_range/string_list/string` 不自动改写值 |
| `defaults` | CLI 未传 `--dims/--metrics/--filters` 时使用；dimensions 可按 `none` 为空，metrics 默认至少一项 |
| `required_filters` | 必选且不可被 CLI 清除的 filter 名；自动并每次注入，忽略 defaults/CLI 中的重复项。未在 `filters` 注册即 profile 错误 |
| `allow_empty_where` | 默认 `false`：required + 本次可选 filters 为空时拒绝生成。编译器不猜测固定 WHERE 是否足以限范围；若条件已写死在模板中，或确实允许全量扫描，需显式置 `true`，由评审对固定条件/全量语义负责，并在 plan 留痕 |
| 指标依赖 | 不提供 `depends_on`；表达式中出现 `@metric(...)`、`${...}` 或其他逻辑指标名时按普通 SQL 文本处理，因此评审必须确认表达式只引用真实列 |

> 指标依赖闭包留到有真实需求时另立提案。不能在没有 AST 的情况下可靠判断 `orders` 是物理列还是逻辑指标。

### 2.2 选择集来源

新增 CLI 参数：

```text
--profile <path>       必填，report.json
--dims a,b             可选；覆盖 defaults.dimensions；none=空集
--metrics x,y          可选；覆盖 defaults.metrics；none 仅在允许空指标时合法
--filters a,b          可选；覆盖 defaults.filters；none=不选可选条件
```

v1 的名称在普通变量渲染完成后解析，但只允许来自 CLI 或 profile 默认值。未绑定的 `${DIMS}` / `${FILTERS}` 不参与选择集，不把字符串直接拼进 SQL。

`--filters none` **只清除可选条件**，不能清除 `required_filters`。最终过滤集合按以下顺序去重：`required_filters`（profile 声明顺序）→ CLI/defaults filters（输入顺序，跳过已存在项）。plan 分别记录 `required_filters` 与实际 `filters`，便于区分“强制数据范围”和“本次选择范围”。

---

## 3. 模板形式与渲染语义

### 3.1 最小模板

`examples/reports/sales_report.vsql`：

```sql
--@var {
RUN_DATE <- run_date ;
--}
--@sql sales_report
select
    /*@select*/
from sales
where 1 = 1
    /*@where_cond*/
/*@group_by*/
```

执行：

```bash
vsql emit-report examples/reports/sales_report.vsql \
  --profile examples/reports/sales.report.json \
  --date 20261204 \
  --dims date,region \
  --metrics revenue,orders \
  --filters biz_date,region \
  -o out/sales.sql \
  --plan-out out/sales.plan.json
```

生成 SQL 的形态：

```sql
select
    date as date,
    region as region,
    sum(amount) as revenue,
    count(*) as orders
from sales
where 1 = 1
    AND (dt = '20261204')
    AND (region = 'Jakarta')
GROUP BY date, region
```

是否给维度也加 `as name`：v1 **统一添加** `as <name>`，保证结果列名稳定。若目标引擎不允许某些关键字作为别名，注册表名称必须避开；编译器不自动引用标识符。

### 3.2 只有指标

```text
--dims 不传或传空字符串
--metrics revenue,orders
```

- SELECT 只含两个指标；
- `@group_by` 替换为空串；
- 不生成 `GROUP BY`；
- 若 profile 的 defaults 含维度，而本次明确只要指标，使用 `--dims none` 表示空集。`--dims ""` 在 argv 中容易被 shell 吞掉，不作为唯一写法。

### 3.3 只有维度

```text
--dims date,region
--metrics none
```

v1 默认要求至少一个指标，避免把“报表投影”退化成普通维表查询。若确有纯维度查询需求，在 profile 显式声明：

```json
"allow_empty_metrics": true
```

此时 `--metrics none` 才合法。`allow_empty_metrics` 默认 `false`。

### 3.4 过滤范围与槽位规则

过滤槽位统一采用“模板提供 `WHERE 1=1`，编译器只追加 AND”的形式：

```sql
where 1 = 1
    /*@where_cond*/
```

- 每个启用 report 的段必须恰好出现一次 `/*@select*/` 和一次 `/*@where_cond*/`。
- `/*@group_by*/` 无论是否选维度都必须保留且最多一次。
- 每个过滤项渲染为一行 `AND (<expr>)`，各项之间换行；表达式外层统一加括号，避免 OR 条件与后续 AND 发生优先级污染。
- 最终过滤集合非空时，不得用 `--filters none` 删除 required 项；最终集合为空且 `allow_empty_where=false`，报 `E_REPORT_WHERE_EMPTY`。
- 最终集合为空但 `allow_empty_where=true` 时，`@where_cond` 替换为空，保留 `WHERE 1=1`；plan 必须记录 `allow_empty_where=true` 和实际 `filters=[]`。
- 如果模板已有固定业务条件，仍可使用 `WHERE 1=1 AND <固定条件> /*@where_cond*/`；`allow_empty_where` 仍需按上述规则显式放行，因为编译器不判断固定条件的选择性。
- 禁止把 CLI 传入的任意字符串当条件；只能选择已注册名称，值由 profile 表达式、@var/flow_ctx 和日期渲染产生。
- 禁止手写 `/*@dimensions*/`、`/*@metrics*/`、`/*@group_dimensions*/`；出现即报 `E_REPORT_SLOT_UNKNOWN`，避免形成两套未定义语义。
- 注释允许前后空白；编译器按精确注释 token 替换，不解析其所在 SQL 行。
- 替换只发生在选中的单个段，不做全文件正则删除。
- 最终 SQL 的多余空行允许存在，但需固定换行和缩进，并纳入 golden 逐字节比较。

### 3.5 渲染顺序

1. 按现有流程扫描注解、解析 `@var`、片段和普通变量。
2. 对模板正文执行当前模式的变量与日期渲染；`--date`、lenient/strict 的含义不变。
3. 解析已渲染 SQL 中的 `@select` / `@where_cond` / `@group_by` 槽位。
4. 校验 profile 与选择集；对 dimension/metric/filter 的 `expr` 再执行一次同样的变量/日期渲染，使 `sum(case when dt='${RUN_DATE}' ... end)` 和 `dt='${RUN_DATE}'` 这类表达式都能解析。
5. 先合并 required/可选 filters 并执行空范围保护，再展开 SELECT/WHERE/GROUP BY，最后执行不支持子句检查、依赖提取和 plan 生成。

表达式渲染只能替换已绑定的普通变量和可计算日期，**不允许**把 CLI 传入的名称或表达式当 SQL 片段。strict 模式下任何残留占位符都失败；lenient 模式下若 profile 表达式仍有未解析 `${...}`，也必须报 `E_REPORT_VAR_UNRESOLVED`，因为结构化投影不能把未知表达式下沉为合法 SQL。

### 3.6 v1 SQL 限制

为防止“裁掉的指标仍被 ORDER BY/HAVING 引用”：

1. 只允许一个顶层 `SELECT` 语句；是否为 `WITH` 开头在 v1 直接拒绝。
2. 不允许 `INSERT`、`CREATE`、`DROP`、`ALTER`、`UPDATE`、`DELETE`、多语句。
3. 不允许 `ORDER BY`、`HAVING`；排序和过滤由外层报表/邮件处理。
4. 不允许 `@loop`、`@block`、`@sink`、`@transform`、`@dialect` 与 report 同段使用。
5. 允许 WHERE、JOIN、子查询、UNION？v1 **不允许 UNION**，因为无法保证各分支槽位语义一致。
6. 上述检查使用已有语句切分和保守关键词扫描；无法确认的复杂输入直接报 `E_REPORT_UNSUPPORTED`，不能静默生成可能错误的 SQL。

---

## 4. plan 契约

### 4.1 mbt plan.json v1：只追加

在对应 `segments[]` 元素增加可选 `report` 字段；未使用 report 的段不输出该键，保证旧 golden 零变化：

```json
{
  "key": "examples/reports/sales_report.vsql#1",
  "transforms": [],
  "sinks": [],
  "dialect": "",
  "report": {
    "profile": "sales.report.json",
    "mode": "explicit_slots_v1",
    "query": "sales_report",
    "dimensions": ["date", "region"],
    "metrics": ["revenue", "orders"],
    "required_filters": ["biz_date"],
    "filters": ["biz_date", "region"],
    "allow_empty_where": false,
    "select": [
      {"kind": "dimension", "name": "date", "expr": "date", "type": "date"},
      {"kind": "dimension", "name": "region", "expr": "region", "type": "string"},
      {"kind": "metric", "name": "revenue", "expr": "sum(amount)", "type": "decimal(38,10)"},
      {"kind": "metric", "name": "orders", "expr": "count(*)", "type": "bigint"}
    ],
    "where": [
      {"name": "biz_date", "expr": "dt = '20261204'", "required": true},
      {"name": "region", "expr": "region = 'Jakarta'", "required": false}
    ],
    "group_by": ["date", "region"]
  }
}
```

`statements[]` 不复制完整表达式数组；现有 `text` 保存最终 SQL，`line/deps/partitions/full_table_scan` 继续按该最终 SQL 提取。这样满足“segments 保存声明、statements 保存最终结果”，又避免同一数据写两遍。

### 4.2 plan.sql / plan.db

当前 `emit/plan_db.mbt` 的 `segments` 表只有四列。实施时追加第五列：

```sql
report_json TEXT
```

- 新生成的 plan.sql 使用五列；旧 plan.db 不做原地迁移，重新生成即可。
- `docs/plan_db_consumer.md` 增加该列及查询示例：

```sql
SELECT key, report_json FROM segments WHERE report_json IS NOT NULL AND report_json <> '';
```

- `PLAN_VERSION` 仍为 `1`，因为 JSON 只追加可选键；不得改已有键名或删除旧字段。

### 4.3 Clip plan v2 不混改

`D:/work/Clip/Jump/common/vsql_project.py` 当前 `PLAN_VERSION = 2`，nodes 结构与 mbt 的单文件 plan v1 不同。本提案第一阶段**不要求** Clip 消费 mbt report 字段，也不把 mbt v1 直接塞进 Clip v2。

若后续需要让 Clip 工程编译器支持同一 profile，另做一个小增量：

- 在 nodes 行增加 `report_json` 或在既有 `lineage_json` 旁追加可选字段；
- 不修改 `output_tables/input_tables/deps` 的既有含义；
- 不修改模板任务表，除非用户另行批准新增报表任务。

---

## 5. 错误码与诊断

新增以下错误码，统一带文件、行号和可用名称列表：

| 错误码 | 触发条件 |
|---|---|
| `E_REPORT_PROFILE` | JSON 无法解析、schema_version 不支持、query 不匹配 |
| `E_REPORT_NAME` | 名称不符合标识符规则 |
| `E_REPORT_UNKNOWN` | 选择了注册表中不存在的 dimension/metric/filter；分别列出可用项 |
| `E_REPORT_DUP` | 选择集重复，或 dimension/metric/filter 跨类重名 |
| `E_REPORT_EMPTY` | select 为空、默认选择为空，或未声明允许空指标却选了 `none` |
| `E_REPORT_WHERE_EMPTY` | required + 可选 filters 最终为空，且 `allow_empty_where=false` |
| `E_REPORT_SLOT` | 缺少/重复 `@select`、`@where_cond`，或 `@group_by` 数量错误 |
| `E_REPORT_SLOT_UNKNOWN` | 使用未定义的旧版三槽位或拼错槽位 |
| `E_REPORT_UNSUPPORTED` | 多语句、DML/DDL、CTE、UNION、ORDER BY、HAVING、loop/block/sink 等不支持组合 |
| `E_REPORT_VAR_UNRESOLVED` | 普通变量在当前渲染模式仍未解析；dimension/metric/filter 表达式不允许带未知占位符下沉 |

错误示例：

```text
[E_REPORT_UNKNOWN] metric 'revnue' is not registered
available metrics: revenue, orders
```

不新增指标循环错误码，因为 v1 不支持指标依赖。

---

## 6. 代码修改清单

### 6.1 新增文件

| 文件 | 职责 |
|---|---|
| `report/profile.mbt` | profile 数据结构、JSON 解析、名称校验、三类选择集去重、默认值、required filters 与空 WHERE 策略 |
| `report/project.mbt` 或 `report/render.mbt` | 槽位发现、SELECT/WHERE/GROUP BY 展开、限制项检查、最终 SQL 与 report IR |
| `report/report_test.mbt` | 白名单、重复、空集、无维度、无指标、必选过滤不可清除、空 WHERE 放行/拒绝、槽位错误单测 |
| `examples/reports/sales_report.vsql` | 脱敏最小模板 |
| `examples/reports/sales.report.json` | 对应注册表 |
| `tests/golden/project/356_report_select.sql` | 维度+指标+可选 filter 最终 SQL，AND 括号与缩进逐字节 |
| `tests/golden/project/357_report_metrics_only.sql` | 无维度、无 GROUP BY，required 日期 filter 保留 |
| `tests/golden/project/358_report_dimensions_only.sql` | `allow_empty_metrics=true` |
| `tests/golden/project/359_report_defaults.plan.json` | 未传 CLI 选择集时的完整 plan report 字段，含 required/actual/where |
| `tests/golden/project/360_report_unknown.lint.txt` | 未知 dimension/metric/filter 及可用列表 |
| `tests/golden/project/361_report_dup.lint.txt` | 重复/跨类重名 |
| `tests/golden/project/362_report_missing_slot.lint.txt` | 缺 `@select` / `@where_cond`、重复 `@group_by` |
| `tests/golden/project/363_report_unsupported.lint.txt` | ORDER BY、多语句、sink/loop 等拒绝项 |
| `tests/golden/project/364_report_required_where.sql` | `--filters none` 后 required `biz_date` 仍在，可选 region 消失 |
| `tests/golden/project/365_report_where_empty.lint.txt` | 无 required filters 且 `allow_empty_where=false` 时拒绝 |
| `tests/golden/project/366_report_allow_empty_where.sql` | 显式放行后槽位为空，plan 标记 `allow_empty_where=true` |
| `tests/golden/project/367_report_escape.sql` | 普通变量、日期、filter 表达式和转义回归 |
| `tests/golden/project/368_report_no_change.plan.json` | 未启用 report 的旧模板不含 `report` 键，可直接复用现有 golden 对照 |

编号 `356–368` 已避开当前 `300–314` lint、`331–336` check、`346–355` 两阶段日期用例。实施前再次检查是否有并行新增；若被占用，整体顺延，不覆盖他人金样。

### 6.2 修改文件

| 文件 | 改动 |
|---|---|
| `core/plan.mbt` | 增加 `ReportPlan`、`ReportItem` 及 `SegmentPlan.report` 可选字段；保留旧构造函数包装，避免一次性改爆所有调用 |
| `emit/plan.mbt` | 仅在 report 存在时向 `segments[]` 追加 `report` 对象 |
| `emit/plan_db.mbt` | `segments` 追加 `report_json`，并同步 INSERT |
| `adapters/cli/cli.mbt` | 增加 `emit-report` 子命令及 `--profile/--dims/--metrics/--filters/--plan-out`；现有子命令行为不变 |
| `moon.pkg` / 各包 `moon.pkg` | 按实际依赖方向注册 `report` 包；`report` 可依赖 `core`，不得让 `core` 反向依赖 `report` |
| `SYNTAX/vsql_syntax.md` | 增加“独立报表投影 v1”小节和错误码；明确不是通用 `@dims/@metrics` 注解 |
| `docs/plan_db_consumer.md` | 记录 `report_json` |
| `USAGE.md` | `emit-report` 完整示例 |
| `README.md` | 只加一句能力入口，不重写架构 |
| `PLAN_REPORT_PROJECTION_20261204.md` | 实施后勾销状态并记录实际提交/验证证据 |

不修改 `runtime/jvm`：它只消费 plan 中已有的 statements；新增可选 segment 字段不影响 JDBC 执行骨架。

---

## 7. 实施顺序与验收

### Task 1：profile 解析与选择集

1. 先写 `report_test.mbt` 中的失败用例。
2. 实现 JSON 解析和名称校验。
3. 运行：

```bash
moon test --target native report
```

验收：未知、重复、空集、`none`、默认值、跨类重名都有确定错误；合法 profile 的顺序保持 required 声明顺序 + CLI 输入顺序；`--filters none` 不能移除 required 项；空 WHERE 默认被拦截。

### Task 2：槽位渲染与限制检查

1. 为 `@select` / `@where_cond` / `@group_by` 的三种维度指标组合及 required/optional/empty 三类过滤组合写逐字节测试。
2. 实现替换和不支持子句检查。
3. 用普通变量/日期渲染后的文本作为输入，避免绕过两阶段渲染。

验收：不存在多余逗号、空 SELECT、悬空 WHERE/GROUP BY；每个过滤条件都带括号和 AND；无维度时 `@group_by` 为空；required 过滤始终存在；只有显式 `allow_empty_where=true` 才能生成空过滤；复杂 SQL 被明确拒绝。

### Task 3：plan 与 plan.db

1. 先扩展现有 plan 序列化测试，确认未启用 report 时 JSON 完全不变。
2. 增加 `report` 可选字段和 `report_json`。
3. 重新生成并人工复核 `359`。

验收：旧 plan golden 零变化；新 plan 可被标准 JSON 解析；plan.sql 可在全新 SQLite 库执行。

### Task 4：CLI 与金样

1. 接入 `emit-report`。
2. 生成 `356–368` 金样；更新时逐条人工复核，禁止为凑绿修改错误期望。
3. 跑完整门禁：

```bash
moon fmt
moon info
moon check --deny-warn
moon test --target all
moon test --target all --release
```

验收：`moon info` 的 `.mbti` diff 仅包含本次预期公共 API；现有金样除 plan.db 新列等明确变更外无漂移。

### Task 5：真实 SQL 对拍（不连生产库）

使用脱敏样例和一份已获批的真实独立报表模板，在本地完成：

1. 固定 `run_date`，记录选择集；
2. 对同一选择集，将新生成 SQL 与人工维护的基准 SQL 做规范化文本对照；
3. 若有测试库权限，只执行 `LIMIT`/只读查询并核对列名、行数和聚合结果；无权限则明确标记“未做数据库实证”，不能声称对账通过；
4. 验证两次相同输入的 SQL、plan hash 和 JSON 逐字节一致。

### 完成定义

- 三种维度/指标组合均有金样；required、可选、空过滤及显式放行均有金样；
- 未启用 report 的工程输出零变化；
- 所有错误在执行 SQL 前失败；
- plan.json / plan.db 均能追溯实际选择集、required filters、最终 where 表达式及空范围放行状态；
- 全量测试通过；
- 真实模板至少完成渲染对照；若做过数据对账，记录表、分区和结果摘要。

---

## 8. 部署定案（批准后按此执行）

### 8.1 两条部署链严格分离

| 链路 | 产物 | 目标位置 | 同步方式 | 是否影响 stat2027 |
|---|---|---|---|---|
| **A. Clip 生产执行链** | `vsql.py`、`vsql_runtime.py`、tasks worker、业务 `.vsql`、`project.yaml` | p3 `AAAAA/decos` 与 `FLOW_TEMPLATES/stat2027` | zip + 1跳 + 单个 p2 任务；随后按需 `sync_py_to_hdfs.sh` / `sync_flow_templates.sh` | 只有明确部署这些文件并验证后才影响 |
| **B. vsql-mbt 编译链** | `vsql` native CLI / musl 静态二进制、示例与 plan 产物 | 本地 `dist/`；需要 p3 自编译时放独立工具目录 `AAAAA/vsql-mbt/<version>/` | 同一 zip+p2 单任务法，sha256 回读；**不进 decos、不跑 Python HDFS 同步** | 不替换 Clip Python 执行器，不影响每日调度 |

### 8.2 首版发布方式

1. 在 WSL 执行现有 `scripts/build-musl-static.sh`。先修正其输出自检：当前脚本执行 `"$OUT"` 无参数，而 CLI 无参数会 `abort(usage)`，在 `set -e` 下会误判构建失败。发布定案不依赖新增 `doctor`：直接用仓库现有示例执行 `emit-plan` 作为冒烟；若实施时已有返回 0 的 `doctor`/`--version`，可额外使用。
2. 产物命名：

```text
vsql-linux-x86_64-musl-<semver-or-sha12>
vsql-windows-x86_64-<semver-or-sha12>.exe
SHA256SUMS
```

3. 在干净容器验证静态依赖：

```bash
file vsql-linux-x86_64-musl-*
ldd vsql-linux-x86_64-musl-* 2>&1 || true
./vsql-linux-x86_64-musl-* emit-plan examples/daily_etl.vsql -o /tmp/vsql-smoke.plan.json
./vsql-linux-x86_64-musl-* emit-report examples/reports/sales_report.vsql \
  --profile examples/reports/sales.report.json \
  --dims date,region --metrics revenue,orders --filters biz_date,region \
  -o /tmp/vsql-smoke.sql
```

`ldd` 应明确显示 not a dynamic executable；emit-plan 和 emit-report 必须实际返回 0，且输出文件非空、sha 可记录。若新增了 `doctor`，再附加执行。
4. p3 如需该编译器，只部署到：

```text
/mnt/bdap/nabops_victorchen/AAAAA/vsql-mbt/<version>/vsql
/mnt/bdap/nabops_victorchen/AAAAA/vsql-mbt/<version>/SHA256SUMS
```

并可选更新 `current` 软链接或一个普通 `current.txt` 版本指针。不得覆盖 `AAAAA/decos/vsql.py`，不得把二进制加入 `sync_py_to_hdfs.sh`。
5. 若 p3 不需要现场编译，就**不向 p3 部署二进制**。本地 mbt 生成冻结的 `.sql` / `plan.json`，经评审后只把 SQL 作为普通报表模板交付；这是 v1 风险最低的落地方式。

### 8.3 与 p3 出数的衔接

mbt 本身不出数。p3 首版只允许以下两种方式之一：

- **方式一（首选）**：mbt 在本地生成最终 SQL 和 plan，SQL 经人工评审后交给现有 Clip 报表/邮件流程执行。
- **方式二（后续）**：独立 runtime 或显式调用方消费 `plan.json` 的 `statements[].text`；必须另行提供连接配置、状态回写和失败重试，不能把 mbt CLI 当成 Spark 任务提交器。

禁止为了让 report 功能“马上出数”而直接修改 stat2027 两个已启用迁移节点的 SQL/sink，也不把新 profile 注册进每日 DAG。

### 8.4 发布前证据与回滚

每次发布必须留存：

- 源码 commit sha、版本号、构建命令；
- 二进制完整 sha256；
- 全量测试结果；
- 静态二进制的 emit-plan、最小 emit-report 和至少一个 golden 的实际输出；
- p3 写入后的 sha 回读与执行返回码（若部署 p3）。

回滚：

- 编译链：把 `current` 指针改回上一版本，或直接调用上一版本绝对路径；旧版本目录保留至少两个。
- 生成 SQL：每份产物带源码/profile/选择集 hash；异常时停止使用该批 SQL，恢复上一版冻结 SQL，不做数据库结构回滚。
- Clip 链：若同时改了业务模板，按现有 `stat2027/_bak` 恢复并执行 HDFS 同步；本提案本身不包含这类业务模板变更。

### 8.5 明确不做的部署动作

- 不重启 p3 worker、控制台或 p2 relay；本功能不需要。
- 不修改 `vic_stat2027_task_tpl`、`vic_stat2027_run`、runner 状态或 `run_policy`。
- 不删除影子表、邮件测试表，不清理生产数据。
- 不擅自 commit / push。实施前重新执行 `git status --short` 并核对在途 diff，只修改本提案列出的文件；若同一文件已有他人改动，先沟通合并，不覆盖并行工作。提交与否由用户明确指示。

---

## 9. 批准后的最小交付批次

为避免一个提案同时改编译器、Clip 和调度，按以下三个独立批次交付：

1. **R1：mbt 离线能力**
   - profile、槽位、plan、CLI、金样、文档；
   - 本地和 WSL 测试；
   - 不部署 p3。
2. **R2：冻结 SQL 报表试跑**
   - 选一个独立报表，固定选择集；
   - 生成 SQL/plan，人工评审并在授权环境只读试跑；
   - 不接每日调度。
3. **R3：按需 p3 工具化**
   - 只有确实需要 p3 现场编译时，才部署版本化静态 CLI；
   - 若只是定期出同一份报表，继续使用冻结 SQL，不增加 p3 编译器依赖。

---

## 10. 待批准事项

本提案不再保留技术路线上的待定项；批准即表示确认：

1. v1 只做独立 SELECT 报表，不做 AST 裁剪和指标依赖；
2. 使用独立 `*.report.json`，不扩展当前简易 YAML 解析器；
3. 槽位定为 `/*@select*/`、`/*@where_cond*/` 与 `/*@group_by*/`；
4. `required_filters` 不可被 CLI 清除；默认禁止空 WHERE，只有 `allow_empty_where=true` 才能显式放行固定范围或全量出数，并写入 plan；
5. mbt plan v1 只追加可选 `report`，Clip plan v2 不在本批次混改；
6. 首版不接入 stat2027 每日链，不替换 Clip Python 执行器；
7. p3 静态 CLI 仅放独立 `vsql-mbt/<version>` 工具目录，是否实际上传由 R3 的需要决定。
