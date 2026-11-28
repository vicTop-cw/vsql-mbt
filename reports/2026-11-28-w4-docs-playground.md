# W4 报告：文档 + WASM playground + 演示材料（2026-11-28）

> 任务：T0r172 / vsql-mbt（管家派发）。基线：W1 2460bce、W2 1155997、W3 53a308c（149/149）。
> 执行：fist-auto（本地聚合网关 18657）。发布项 v0.1.0 已在 W3 提前完成，W4 收窄为演示与文档收尾。

## 1. 结论速览

| 项 | 结果 |
|---|---|
| README.md 重写 | 项目定位（AI 时代 SQL 工作流编排）/ quickstart / 方言矩阵 / mermaid 架构一页图 / 状态更新到 W4 |
| USAGE.md | 覆盖全部 8 个子命令（emit-sql/emit-plan/deps/graph/lint/dialect/dialect-diff/preflight）参数说明 + 脱敏示例各一 + MCP/playground 接入 |
| WASM playground | 最小可用：`adapters/playground`（JS-only 包）+ 单页 `playground/index.html`，零构建依赖 |
| 演示脚本 | `docs/demo-script.md`：5 分钟 5 镜头流程，含 3 个脱敏模板输入输出真实样例 |
| 架构说明 | `docs/ARCHITECTURE.md`：分层 / 数据流 / golden 测试体系 / fist-mbt 集成 / 已知边界 |
| 双后端回归 | js 149/149、native 149/149（perf `[ALARM]` 为 native 基线记录，记录不阻断，非失败） |
| 文档期修复 | `moon fmt` 统一 8 个 `.mbt` 缩进风格 + moon.mod bump 0.1.1（见 §6） |

## 2. 交付物清单

| 文件 | 说明 |
|---|---|
| `README.md` | 重写：定位 / quickstart / 子命令 / 注解 DSL / 方言矩阵 / mermaid 架构一页图 / 目录 / W4 状态 |
| `USAGE.md` | 8 子命令参数 + 脱敏示例（真实 CLI 输出节选）+ lint 规则表 + MCP/playground 接入 |
| `adapters/playground/playground.mbt` | 浏览器 JS API：6 函数挂 `globalThis`（emit/plan/deps/graph/lint/version） |
| `adapters/playground/moon.pkg` | `pkgtype(kind:"executable")` + `supported_targets="js"`（JS-only 隔离） |
| `playground/index.html` | 单页：左编辑 / 右 6 标签（Spark/PG/deps/graph/plan/lint），Ctrl+Enter 运行 |
| `playground/build.sh` | `moon build --target js` + 拷贝 bundle（零 npm） |
| `playground/playground.js` | moon 产出自包含浏览器脚本（211 KB，提交入库保证开箱即用） |
| `playground/README.md` | 构建与打开方式 |
| `docs/demo-script.md` | 5 分钟演示脚本：5 镜头 + 3 脱敏模板真实输入输出 + 录屏 checklist |
| `docs/ARCHITECTURE.md` | 分层（core/dialect/analyze/emit/adapters）+ 数据流 + golden 体系 + fist-mbt 集成 |
| `moon.mod` | version 0.1.0 → 0.1.1（文档期 fmt 修复） |
| 8 × `.mbt`（fmt） | cli/mcp/mcp_test/mcp_stdio/preflight/diff/postgres/w3_golden_test：纯缩进风格统一 |

## 3. playground 可用性结论

**可用。** 技术路径：MoonBit 1.0rc 的 js 后端可执行包产出自包含浏览器脚本，单页 HTML 直接 `<script>` 引入，无 npm / 无打包 / 无框架。

关键工程点：
- **JS-only 隔离**：`moon.pkg` 用 `supported_targets="js"`，使含 `extern "js"` 的 playground 包在 native/wasm 构建中被完全跳过（`moon build --target native` 对该包报 no work to do），dual-backend CI 保持全绿。
- **零构建**：`playground.js`（moon 产物）提交入库，打开 `index.html` 即跑；`build.sh` 仅为重编时刷新 bundle。
- **自包含输入约束**：浏览器无文件系统，`--@sql` 片段无法解析，页面提示输入需自可用 `--@var`/内联 SQL（与 CLI 文件加载路径区分）。
- **验证**：node 加载 bundle 模拟浏览器，6 个 API 全在；对 daily_etl 模板 emit/spark、emit/pg、deps、graph、plan、lint 均返回正确结果。

## 4. 演示脚本要点

`docs/demo-script.md`——5 分钟 5 镜头：
1. **镜头 0（:00–:30）** 定位：注解 SQL → 编译前端，不做执行器不连库；一次 `moon build --target js`。
2. **镜头 1（:30–1:40）** 模板 A `examples/daily_etl.vsql`（全注解）→ `emit-sql` / `deps` / `graph`，展示变量替换、片段内联、四级依赖链。
3. **镜头 2（1:40–2:50）** 模板 B CTE+CTAS → `dialect --dialect spark/postgres` + `dialect-diff`，讲清"迁移只复核标识符转义/占位符/类型映射三处"。
4. **镜头 3（2:50–4:00）** 模板 C 坏模板 → `lint` / `preflight`（未闭合循环 error + 全表扫描 warning，exit=1），落到 fist-mbt 拦截门。
5. **镜头 4（4:00–5:00）** 浏览器 playground 六标签收尾 + `moon test` 双后端全绿背书。

三模板输入输出均为真实 CLI 抓取（daily_etl 自带；demo_cte / demo_bad 在脚本附录给全文，照抄可复现）。

## 5. 验收对照（PLAN.md §2 W4 收窄版）

- [x] WASM playground（粘贴 SQL → 方言转换 + 依赖图）——js 产物路线，最小可用
- [x] README / USAGE / 架构说明（申报书八段式底稿在 `项目立项卡.md`，未在本单范围改动）
- [x] 演示脚本（演示视频留待录屏；脚本已备）
- [x] v0.1.0 已发布（W3 提前完成）；文档期 fmt 修复 → 0.1.1
- [x] 全量 `moon test` js + native 双后端全绿后方可提交
- [ ] dot 输出、语句级方言改写、MCP HTTP/SSE（后续，见 ARCHITECTURE §6）

## 6. 文档期修复（触发 0.1.1）

- `moon fmt` 统一 8 个既有 `.mbt` 文件的缩进/换行风格（match arm 括号、长行折行），`git diff -w` 之外均为空白级调整，双后端 149/149 复跑全绿，语义无变化。
- `moon.mod` version `0.1.0` → `0.1.1`。按任务单"文档期有修复 → 0.1.1"的授权。本单**不重新发布** mooncakes（0.1.1 留待发布窗口）。

## 7. 提交

- scoped 提交（仅 W4 交付物 + 文档期 fmt + 0.1.1 bump），`git log` 记 `vsql-w4`。
- 未纳入本单提交的既有 untracked（非本单产物，保留在工作区）：`.fist-mbt/`、`PLAN.md`、`项目立项卡.md`、`reports/2026-11-28-w3-dialect-mcp.md`。

## 8. 遗留（后续）

- 0.1.1 发布 mooncakes（留待发布窗口）。
- MCP HTTP/SSE 传输层（现仅 stdio）。
- 语句级方言改写（INSERT OVERWRITE → PG 等价式）、dot 输出、列级血缘（P2）。
- 演示视频录屏（脚本已备）。
