# 子项目自治与直接应用计划（2026-12-16）

> 目标：实战子项目"拷走即用"——copy 整个文件夹即可独立编译运行；父项目（vsql-mbt）
> 绝不依赖子项目；子项目作为真实消费者反向打磨父项目。

## 1. 现状盘点（本机实测）

| 子项目 | 形态 | 直接应用就绪度 |
|---|---|---|
| scenario1-pg-taskdb | 纯工作流（taskdb.vsql） | ⚠️ 拷走即编译，但无 README 声明运行前提（需 vsql CLI） |
| scenario2-spark-batch | 纯工作流 | ⚠️ 同上 |
| scenario3-abstract-layer | 纯工作流 | ⚠️ 同上 |
| scenario4-task-trigger | Python 子项目（pyproject.toml + 22 模块） | 🟡 pyproject 已有；**隐性耦合**：`compile_vsql` 的 cli.js 探测默认"父仓根向上四级"路径假设 |

**父仓隔离现状**：父仓构建图（core/dialect/adapters 等 moon 包）不引用 examples/，
单向依赖已满足。`examples/realworld/scenario4-task-trigger/` 中 `_r*.py`、
`pg.log`、`pgdata/` 等本地运行时产物已 gitignore（0.1.2 发布 zip 污染修复）。

**已识别的隐性耦合（唯一一处）**：`scenario4` 运行时需要 `cli.js`（编译器产物），
当前探测顺序为「`VSQL_CLI_JS` 环境变量 → 父仓根向上四级相对路径」。第二条路径
就是"子项目依赖父项目目录结构"的耦合点，必须显式化。

## 2. 子项目自治契约（三原则）

1. **依赖显式化**：编译器获取途径只有两条，且必须写进子项目 README——
   a) `moon add vicTop-cw/vsql-mbt@X.Y.Z`（版本钉死）后从 mooncakes 缓存取；
   b) 环境变量 `VSQL_CLI_JS` 指向分发版 `cli.js`。
   禁止出现指向父仓目录结构的相对路径。
2. **零相对引用**：子项目内任何代码/脚本不得出现 `../../` 形式回指父仓的路径。
3. **自包含交付物**：每个子项目 README 首屏声明运行前提
   （CLI 版本 / node / python 版本），并附一条可复制粘贴的冒烟命令。

## 3. 改造清单（按依赖顺序）

| # | 内容 | 批次 |
|---|---|---|
| C1 | scenario4 `compile_vsql` 探测顺序改造：`VSQL_CLI_JS` → mooncakes 安装位置 → 显式报错（删除四级向上推断）；报错文案给出两条获取途径 | 第十五批 R172 |
| C2 | scenario1-3 各补 README.md（自治契约声明 + 冒烟命令） | 第十五批 R173 |
| C3 | 新子项目 **scenario5-file-runtime**：目录骨架 + 自包含 moon.mod（`moon add vicTop-cw/vsql-mbt@0.1.2` + `moon add moonbitlang/mbtexcel`） | 第十五批 R174 |
| C4 | scenario5 核心：mbtexcel 读 xlsx/xls/csv → 行数据 → SQLite 内存表（CREATE TABLE + INSERT） | 第十五批 R175 |
| C5 | scenario5 执行器：消费 plan.json（sqlite 方言）逐句执行 → 结果落盘 | 第十五批 R176 |
| C6 | scenario5 端到端验收：xlsx 进 → SQL 编译执行 → 结果出（真实数据样例） | 第十五批 R177 |
| C7-C9 | scenario5 寻虫打磨三轮（边界/错误路径/大文件） | 第十五批 R178-R180 |
| C10 | 双平台分发验证（linux zip 内含 scenario5，或独立发布 mooncakes 包） | 第十五批 R181 |
| C11 | 文档：USAGE/README 增补子项目自治契约与 scenario5 说明 | 第十五批 R182 |
| C12 | 第十五批收官：全量回归 + CI 绿 + 推送 | 第十五批 R183 |

## 4. scenario5-file-runtime 最小架构

```
数据文件 (xlsx/xls/csv)
   │ mbtexcel / moonleaf-csv 读取
   ▼
行数据 → SQLite 内存表 (CREATE TABLE + INSERT, 表名=文件名去后缀)
   │
plan.json (vsql 编译产物, sqlite 方言)
   ▼
逐句执行 → 结果 (csv / json)
```

- **依赖**：`vicTop-cw/vsql-mbt@0.1.2`（plan schema 与 sqlite 方言约定）、
  `moonbitlang/mbtexcel`（xlsx）、moonleaf csv（xls/csv）——全部 mooncakes 声明，
  拷走文件夹后 `moon install` 即可解析。
- **与 R1 红线的关系**：执行发生在 scenario5（runtime 角色），vsql-mbt 本体
  保持纯编译前端不变；scenario5 消费 plan.json 的行为同 scenario4 的既有模式。
- **sqlite3 amalgamation**：scenario5 若走 MoonBit native FFI，直接复用
  adapters/cli 的 native-stub 先例（sqlite3.c + sqlite_bridge.c 同源拷贝）。

## 5. 打磨父项目的反馈环

子项目是 vsql-mbt 的第一代"真实外部消费者"，每个子项目跑通后必须在
`docs/acceptance/` 追加一条消费体验记录。已知预期反馈点（先行登记）：

1. mooncakes 发布包是否包含 sqlite 方言所需全部运行时约定文档；
2. plan.json schema 是否有版本协商机制（runtime 需要知道 schema 版本）；
3. CLI 分发的 cli.js 在 node 新版本下的兼容承诺（当前实测 node 25 通过）。

## 6. 排期

第十五批组合迭代（R172-R183，12 链）承载 C1-C12；若 C4-C6 原型验证失败
（mbtexcel + SQLite 方案走不通），R177 起降级为纯 CSV 路线（moonleaf csv + SQLite），
xlsx 支持挂起待 mbtexcel 成熟。
