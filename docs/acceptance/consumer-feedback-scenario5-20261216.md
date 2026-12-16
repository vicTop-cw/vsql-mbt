# 消费体验记录（scenario5-file-runtime，2026-12-16）

子项目作为 vsql-mbt 第一代真实外部消费者的打磨记录（对应 docs/subproject_autonomy_plan_20261216.md §5 预登记反馈点）。

## 反馈点 1：doctor 内建样例

- 现状：doctor 已含 @var 样例的 scan/render/双方言编译 + emit-plan version=1 校验 + lint 门禁。
- 本批扩充：新增 @sql/@save 注解扫描样例检查（R187），doctor 输出 `annotations scan (@sql/@save)`。
- 结论：已覆盖核心注解家族的编译通路，够用；后续按注解家族扩展节奏跟进。

## 反馈点 2：plan.json schema 版本协商

- 现状：plan.json 无版本协商机制，runtime 只能盲信结构。
- 本批落地：scenario5 端校验 `version` 字段（R185），≠1 时输出 `[WARN] plan schema version mismatch (expected 1)` 后尽力继续；缺失字段同样警告。
- 建议：父项目侧在 emit-plan 输出与文档中显式声明 schema version 的语义承诺（当前恒为 1）。

## 反馈点 3：cli.js node 兼容承诺

- 现状：已写入 README 自治契约节——Node 18 LTS+，实测 Node 25 通过，零 npm 依赖。
- 后续：Node 新主版本出现 breaking change 时按主版本评估修复。

## 性能基线（R193，Windows native debug 构建）

| 输入 | 规模 | 耗时 |
|---|---|---|
| xlsx（mbtexcel 解析） | 5000 行 × 2 列 | ~4.2s（含磁盘 IO） |
| csv（内置解析器） | 5000 行 × 2 列 | ~0.13s |

xlsx 路径为 OOXML 解压+解析主导，符合预期；csv 接近线性。

## 边界寻虫记录（R189/R190/R191）

- emit-sql 未绑定变量 `${y}`：RC=0 透传（双 ctx 设计行为），配合 lint W_VAR_UNBOUND 使用。
- `--@check` 空体：lint RC=0 优雅处理。
- plan.json 字段齐全性：version/checks/loops/saves/segments/statements/template/vars 全在。
- 多类型单元格：get_cell_rc 统一 String 透传，无类型分支缺陷。
