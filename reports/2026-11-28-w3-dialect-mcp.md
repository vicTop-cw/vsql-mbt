# W3 报告：第二方言 + MCP server + fist-mbt 接入 spike（2026-11-28）

> 任务：T0r172 / vsql-mbt（管家派发）。基线：W1 2460bce（41/41）、W2 1155997（109/109）。
> 执行：fist-auto（AtomGit qwen3.8-27b 签名后端，经 18657 聚合网关）。

## 1. 结论速览

| 项 | 结果 |
|---|---|
| PostgresDialect | `dialect/postgres.mbt`：双引号标识符转义、$1 位置占位、INSERT/CTE 覆盖 |
| 方言差异报告 | `dialect/diff.mbt` + golden 415（同一模板 Spark/PG emit 差异对照） |
| MCP server | `adapters/mcp`（协议层）+ `adapters/mcp_stdio`（stdio 入口）：vsql_emit / vsql_plan / vsql_deps / vsql_lint 四工具 |
| fist-mbt 接入 spike | FIST-Mbt `spike/vsql_preflight`：任务发布前注解/依赖检查门，import vicTop-cw/vsql-mbt@0.1.0 |
| golden | 累计 80 条（W2 59 + W3 PG/preflight/diff 21） |
| 双后端 | js 149/149、native 149/149（含 perf 记录） |

## 2. 提交

- vsql-mbt：`53a308c`（55 文件：PG 方言 + diff + MCP + preflight + golden）
- FIST-Mbt：`aca40d9e`（moon.mod 加 vicTop-cw/vsql-mbt@0.1.0 + spike/vsql_preflight，5/5 测试过）

## 3. 发布

- vsql-mbt 0.1.0 已发布 mooncakes（Server 200）——W4 的发布项提前完成，
  解锁 fist-mbt 的 registry 依赖解析（此前 spike 被堵：未发布则 moon.mod
  引用无法离线解析）。

## 4. 方言差异要点（Spark vs PG）

- 标识符转义：反引号（Spark）vs 双引号（PG）
- 占位符：Spark 用 `@var` 渲染常量内联；PG 支持 `$1` 位置参数形态
- 分区语法 / INSERT OVERWRITE：PG 无 OVERWRITE，emit 走透传

## 5. 验收对照（PLAN.md §2 W3）

- [x] PostgresDialect 可插拔（Dialect trait 第二实现）
- [x] 方言差异报告（golden 415 diff 对照）
- [x] MCP 四工具（stdio 实现于 adapters/mcp_stdio）
- [x] fist-mbt 拦截非法注解任务（preflight：scan_error/unclosed_loop/未定义变量均测，golden 417/418）
- [x] golden 80 条（实为 80：59 + 21）
- [x] 双后端全绿

## 6. 遗留（W4）

- WASM playground、README/USAGE/申报书、v0.1.0 已发（W4 只剩演示与文档收尾）
- MCP server 的 HTTP/SSE 传输层（现仅 stdio）
- diff 报告的语句级节点（现表级）
