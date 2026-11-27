# vsql-mbt

> Annotated SQL → Plan. 方言无关的 SQL 工作流编译前端（MoonBit 实现）。

**vsql-mbt** 把带注解的 SQL 工作流（`--@var` / `--@check` / `--@sql` / `--@save`）
编译成目标方言 SQL。**不做执行器、不连接数据库**：执行由下游 runtime 负责。

- **core** 零第三方依赖，`js` 与 `native` 双后端可编（另见 wasm/wasm-gc）。
- 未识别语句原样透传（`pass_through`），宁可少解析，不可阻断真实工作流。
- 示例数据全部脱敏；许可证 Apache-2.0。

## 状态（W1，2026-11-28）

- [x] 行级注解扫描器（`@var` / `@check` / `@sql` / `@save`，行号与错误定位）
- [x] `@var` 字符串替换渲染 + `@check` 透传渲染
- [x] `Dialect` trait + `SparkDialect`（默认方言）
- [x] CLI `emit-sql`（JS 后端，node 可跑）
- [x] golden case 起步 ≥10，双后端 `moon test` 全绿
- [ ] `@loop` 单层展开（W2）
- [ ] 表级依赖抽取 / `plan.json`（W2）
- [ ] `PostgresDialect` / MCP server（W3）

## 快速开始

```sh
moon test --target js --target native   # 双后端测试
moon build --target js                  # 构建 JS CLI
node _build/js/adapters/cli/cli.mjs examples/daily_etl.vsql   # 见 USAGE
```

## 目录结构

| 目录 | 职责 |
|---|---|
| `core/` | 注解词法、AST、render、错误定位（零依赖） |
| `dialect/` | `Dialect` trait + `SparkDialect` |
| `analyze/` | pass-through 报告（W2：依赖反演、血缘） |
| `emit/` | `emit-sql` 管线（W2：plan / mermaid / dot） |
| `adapters/cli/` | JS/native CLI 入口 |
| `examples/` | 脱敏模板 |
| `tests/golden/` | golden case（`.vsql` + 期望 `.sql`） |

详见 `PLAN.md` 与 `项目立项卡.md`。
