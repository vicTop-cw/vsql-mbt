# PLAN — vsql 文件夹编排成任务表 · 统一语法规范（**已归档**，2026-12-01）

> **状态：本文件已于 2026-12-01 作废（superseded）**，原因：
> 1. 其「节点粒度：1 个 .vsql = 1 个节点」与 v2「节点 = 段」冲突；
> 2. 其 §二 schema（`lang/backend`、无 `lineage_json`、无 `parallel_work_id`）与 v2 schema 冲突；
> 3. 其金样 301–310 与新工程级套件（`tests/golden/project/`）撞号。
>
> **现行真源**：`PLAN_DAG_MODES_20261201.md`（v0.6+）与 `docs/GRAMMAR_NOTES.md`。
> 本文件仅作历史留档，**不得作为实现依据**。

---

（以下为 2026-12-01 原始内容，原样保留）

# PLAN — vsql 文件夹编排成任务表 · 统一语法规范（唯一真源）

> 2026-12-01 立项。本仓是**语法与 schema 的唯一真源**（宪法），Clip / vools[vsql] / vsql-jvm
> 三处实现一律引用本文件，**不得各自复制语法定义**——防漂移。
> 关联：[PLAN_ALIGN_CLIP_20261129.md]（文件级对齐）、lang-zone `PLAN_TASK_DAG_20261201.md`（@task 图，lang 列预留）。

## 一、统一语法（工程级）

```text
FLOW_TEMPLATES/
├── project.yaml          # 必需：工程清单
└── **/*.vsql             # 一个 .vsql 文件 = 一个任务节点（默认粒度）
```

`project.yaml`：

```yaml
dialect: spark24            # 编译期定方言，必填：spark24 | pg | ...
run:       { run_date: auto }
globals:                    # 全局变量配置区（F9 两级渲染契约）
  run_date: auto            # auto=执行日 | 固定值 | env:XXX
skip_render: [run_date]     # 透传清单：编译期保留 ${var}，执行期渲染
datasources: { pg: ..., mysql: ... }
probe: { part: vic_tb_part_daily, col: vic_tb_col_daily, enum: vic_tb_enum_daily, check: vic_tb_check_rule }  # 探针4表名（账号下可读写）
output: { plan_db: plan.db, task_rows: task_rows.csv }   # 产物路径
```

节点规则（文件级注解语义不变，工程级新增两条）：

| 规则 | 内容 |
|---|---|
| 节点粒度 | 默认 **1 个 .vsql = 1 个节点**；文件内段落按序执行 |
| `--@node 名` | 可选，改节点名（默认取文件名去扩展） |
| 节点 outputs | 文件内全部 `--@save`/`--@sql` 的落表与 CREATE TABLE 目标 |
| 节点 deps | 引用表 ∩ 其他节点 outputs → **图内边**；∩ 不到 → 外部依赖（闸门探针校验） |
| `--@dep db.tb` | 新增：显式钉住外部/动态表名依赖（正则启发式的兜底，两处都有则显式优先） |
| 变量渲染 | 两级契约：编译期渲染局部变量与非透传全局变量；透传清单变量保留 `${var}` |
| 双闸校验 | 编译期：未定义且未透传 → 报错；执行期：透传变量无值 → 报错 |

## 二、统一产物 schema（plan.db，sqlite；PLAN_VERSION=2，工程级扩展向后兼容 v1）

```sql
plan_meta(version, dialect, project, source_hash, plan_hash, compiled_at)
files(path, sha)
nodes(id, name, file, stmt_idx, lang DEFAULT 'sql', backend,
      sql_skeleton, deps_json, outputs_json, check_json, gate, status, batch)
edges(from_node, to_node)
vars(name, kind /*local|global_passthrough*/, source, value_def)
```

导出契约：`plan.db → task_rows.csv / PG 行`（供 Clip 灌 `vic_*_task_tpl` 模板任务表）。
`lang/backend` 为 vsql-mbt/lang-zone 跨语言合流预留（vsql 实现固定填 `sql`）。

## 三、统一金样（golden/project/，3xx 系列）

| 编号 | 用例 |
|---|---|
| 301 | 三文件线性链（A→B→C）节点/边拓扑 |
| 302 | cycle 检测（报完整环路径） |
| 303 | 孤儿节点（无 outputs 无消费者） |
| 304 | 外部依赖走闸门（不建边，gate 校验） |
| 305 | `--@dep` 显式优先于正则提取 |
| 306 | skip_render 透传（骨架保留 `${run_date}`，局部变量已渲染） |
| 307 | 编译期未定义变量报错 |
| 308 | 方言差异编译期 lint（spark24 vs pg 各自骨架） |
| 309 | `--@node` 改名 + 多段落文件 |
| 310 | 导出器：plan.db → 模板任务表行与现网 stat2027 表结构对齐 |

## 四、本仓（vsql-mbt）待办

- [ ] W1 规范落文：本文件即规范；`docs/` 增补工程级语法章节，PLAN_VERSION 升 2。
- [ ] W2 core/plan.mbt 扩展：工程级扫描（多文件、project.yaml、@node/@dep）→ plan IR v2。
- [ ] W3 emit：`emit-plan-db`（sqlite 直出）+ `emit-task-rows`（CSV 导出）。
- [ ] W4 金样 301~310 落 golden/project/，三实现回归共享。
- **验收**：CLI 对真实 FLOW_TEMPLATES 目录出 plan.db，拓扑与 stat2027 模板任务表人工比对无缺边；310 导出行可被 Clip 直接灌表。

> 收尾前置：`core/scan.mbt` 等 2026-11-29 对齐改动**未提交**，先 commit 再动 W2。
