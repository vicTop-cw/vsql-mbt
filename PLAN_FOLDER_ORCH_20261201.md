# PLAN — vsql 文件夹编排（**已降级为指针**，2026-12-01）

> **本文件不再承载任何规范内容。**
>
> 语法 / 节点模型 / DAG 生成 / plan schema / 金样口径 的**唯一真源**：
> - `PLAN_DAG_MODES_20261201.md`（v0.6+，节点模型与双 DAG 生成、plan schema、金样 301–336）
> - `docs/GRAMMAR_NOTES.md`（语法裁定：现网兼容语义 + v2 差异）
> - `docs/PLAN_DB_SCHEMA.md`（待 W6 落文，plan 产物 schema 单源）
>
> 本文件此前的旧内容（「1 文件 = 1 节点」、PLAN_VERSION=2 的旧 schema、金样 301–310）已作废，
> 历史原文存档于 `docs/archive/PLAN_FOLDER_ORCH_20261201.full.md`，**不得作为实现依据**。
>
> 作废原因：① 节点粒度与 v2「节点 = 段」冲突；② schema 字段（`lang/backend`、缺 `lineage_json` /
> `parallel_work_id`）与 v2 冲突；③ 金样 301–310 与工程级套件 `tests/golden/project/` 撞号。
