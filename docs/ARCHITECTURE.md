# vsql-mbt 架构说明（docs/ARCHITECTURE.md）

> vsql-mbt：MoonBit 实现的方言无关 SQL 工作流编译前端。
> 一句话：注解 SQL 文本 → 方言无关 IR → 目标方言 SQL / plan.json / 表级依赖 / 血缘图 / lint 诊断。**不做执行器，不连数据库。**

## 1. 设计目标与红线

| 目标 | 落点 |
|---|---|
| core 后端无关 | core 包零第三方依赖、零 `extern "js"`；`js`/`native`/`wasm`/`wasm-gc` 均可编 |
| 方言可插拔 | `Dialect` trait，新增方言只加一个实现，不动 core |
| 透传优先 | 未识别语句原样输出（`pass_through`），宁可少解析，不可阻断真实工作流 |
| 可静态检查 | 每个诊断带 1-based 行号 + 错误码 + 可读原因 |
| 数据合规 | `examples/`、`tests/golden/` 无生产库表字段；全程零执行零连接 |

依赖方向**单向**：`core` 不 import `cli`/`mcp`/`playground`；`dialect`/`analyze`/`emit` 只依赖 `core`（及彼此单向）；`adapters/*` 在最外层，引用所有库。

## 2. 分层

```
┌─────────────────────────────────────────────────────────────────────┐
│  adapters（外层，IO / 协议 / 宿主绑定）                                │
│   cli/  ·  8 子命令 JS/native 入口（@env.args、@xfs 文件 IO）          │
│   mcp/  ·  MCP JSON-RPC 协议层（纯函数）+ mcp_stdio/（@async/stdio）   │
│   playground/ · 浏览器 JS API（supported_targets="js"，extern "js"）  │
├─────────────────────────────────────────────────────────────────────┤
│  emit（输出格式层）                                                   │
│   emit_sql 管线 · build_plan/emit_plan(plan.json) · emit_mermaid     │
├─────────────────────────────────────────────────────────────────────┤
│  analyze（语义分析层，纯函数）                                         │
│   extract_deps(依赖反演) · lint(诊断) · preflight(编排门) · 透传报告   │
├─────────────────────────────────────────────────────────────────────┤
│  dialect（方言层）                                                    │
│   Dialect trait + SparkDialect + PostgresDialect + 差异报告           │
├─────────────────────────────────────────────────────────────────────┤
│  core（编译前端核心，零第三方依赖）                                     │
│   scan(行级注解扫描→Document) · render(变量/循环/片段/pass_through)    │
│   Plan / Document / VsqlError 等 IR 类型                              │
└─────────────────────────────────────────────────────────────────────┘
```

### core（编译前端）

- **scan**：行级扫描注解（`--@var/--@loop/--@check/--@sql/--@save`），保留行号，产出 `Document`（`segments` / `vars` / `checks` / `includes` / `saves` / `loops`）。错误带 `VsqlError{code,line,message}`。
- **render**：变量替换（`${name}`）、单层循环展开、`--@sql` 片段内联、`--@check` 透传渲染、`--@save` 收集。片段内容由调用方以 `resolve : (String) -> Result[String, String]` 注入——**core 不碰文件系统**，把 IO 责任推给 adapter。
- **pass_through**：未识别语句原样保留，保证真实工作流不被阻断。

### dialect

- `Dialect` trait：`name` / `escape_ident` / `transform_statement`。
- `SparkDialect`（默认）：反引号标识符转义、分区语法、`INSERT OVERWRITE` 透传。
- `PostgresDialect`：双引号转义（内嵌翻倍）、`$1` 位置占位约定、spark→pg 类型映射（`pg_type`）。
- `MysqlDialect`（R222 扩展实现）：反引号转义（内嵌翻倍）、spark→mysql 类型映射（`mysql_type`）、`INSERT OVERWRITE` 透传。
- `transform_statement` 的方言差异锁定在标识符转义 / 占位符约定 / 类型映射 / 语句级改写四处（PG 侧 `INSERT OVERWRITE TABLE` → DELETE+INSERT 等价式），`render_diff_report` 输出对照报告（golden 415 锁定）。

### analyze（纯函数，双后端可测）

- `extract_deps`：从渲染后 SQL 反演表级依赖——按语句分块（`split_sql_lines`/`split_stmt_blocks`），抽 `from/join/insert/create` 边 + 分区谓词 + 全表扫描标记，产出 `DepsReport`。
- `lint`：v0 规则（`E_LOOP_UNCLOSED`/`E_LOOP_DANGLING`/`E_VAR_UNDEFINED` error 级；`W_DANGEROUS`/`W_FULL_TABLE_SCAN`/`W_MISSING_ANNOTATION` warning 级），带行号。
- `preflight`：在**原始文本**上运行（不因渲染失败中止），把扫描错误 + lint 发现结构化，供 fist-mbt 任务 publish/execute 前拦截。
- `pass_through_report`：记录被透传的行，便于审计"哪些没被解析"。

### emit

- `emit_sql`：`render` → `Dialect.transform_statement`，产出目标方言 SQL + saves。
- `build_plan`/`emit_plan`/`plan_to_json`：把 `Document` + 渲染文本 + 依赖装配成 `Plan`（schema v1）并序列化为 JSON。
- `emit_mermaid`：`DepsReport` → mermaid `graph LR` 依赖图。

### adapters

- **cli**：8 子命令（`emit-sql`/`emit-plan`/`deps`/`graph`/`lint`/`dialect`/`dialect-diff`/`preflight`），直接传 `.vsql` 默认 `emit-sql`（W1 兼容）。所有子命令共享管线：读 → scan → 解析片段 → render，再各取所需。`lint`/`preflight` 在 error 级发现时非 0 退出。
- **mcp**：MCP JSON-RPC 协议层（`handle_line` 等**纯函数**，双后端可单测）+ `mcp_stdio`（`@async/stdio` 的 IO 循环）。四工具 `vsql_emit/vsql_plan/vsql_deps/vsql_lint`，`template` 自包含、可选 `fragments` 对象替代文件加载。
- **playground**：JS-only 包（`supported_targets="js"`），`extern "js"` 把 emit/plan/deps/graph/lint 挂到 `globalThis`，产出自包含浏览器脚本。`moon build --target js` 生成，单页 HTML 直接 `<script>` 引入，零 npm / 零打包。

## 3. 数据流

```
.vsql 模板
   │
   ▼  core.scan
Document { segments, vars, checks, includes, saves, loops }
   │
   ▼  core.render(doc, resolve_fragment)   ← adapter 注入片段加载
渲染后 SQL 文本（变量替换 / 循环展开 / 片段内联 / 透传）
   │
   ├────────────┬───────────────────┬──────────────────┐
   ▼            ▼                   ▼                  ▼
 dialect     emit.build_plan     analyze.extract_deps  analyze.lint/preflight
 transform   (plan.json v1)      (DepsReport)          (LintReport)
   │            │                   │                  │
   ▼            ▼                   ▼                  ▼
 方言 SQL     plan.json          deps 文本 /          lint 诊断
                                  emit_mermaid
                                  (mermaid 图)
   └────────────┴───────────────────┴──────────────────┘
                       ▼
              adapters（cli / mcp / playground / fist-mbt preflight）
```

关键点：

- **render 是唯一分叉点**——所有下游（方言 emit / plan / deps / lint）都消费同一份渲染后文本，保证"emit 后的 SQL 与 deps/lint 看到的一致"。
- **片段加载由 adapter 注入**（`resolve` 闭包），core 保持 IO-free，这是 dual-backend 与"core 零依赖"能成立的前提。
- **deps 与 plan 同源**：`build_plan` 内部复用 `analyze.extract_deps`，plan.json 的 `statements[].deps` 与 `deps` 子命令输出一致。

## 4. golden 测试体系

- **golden（`tests/golden/`，含 `project/` 子集）**：输入 `.vsql` + 期望输出（`.sql`/`.plan.json`/`.deps.txt`/`.graph.mmd`/`.lint.txt`），**逐字节比对（除空白规范化**——`normalize_ws` 把 token 流压平后比较）。三类来源：
  - **emit golden**（`golden_test.mbt`）：`scan → emit_sql(Spark) → 空白规范化 == 期望 .sql`。
  - **plan golden**（`w2_golden_test.mbt`）：`build_plan → emit_plan == 期望 .plan.json`。
  - **deps / graph / lint golden**（`w2_golden_test.mbt`/`w3_golden_test.mbt`）：依赖、mermaid、lint 诊断的逐行/逐 token 比对。
- **方言快照**：同一模板分别 Spark/PG/MySQL emit（MySQL 为 R222 扩展），锁定差异（W3 diff 对照 golden 415）。
- **错误快照**：非法注解、未闭合循环、未定义变量，断言行号与错误码（golden 3xx / preflight golden 4xx）。
- **双后端**：CI 同时 `moon test --target js` 与 `moon test --target native`；core/analyze/dialect/emit 的纯函数两边都跑，验证"成为依赖"（fist-mbt native 能 import core）。
- **性能基线**（`tests/perf_*`）：1000 行模板编译耗时**仅记录、不阻断、非验收门禁**；PLAN §4 的 50ms 是 release 目标准线。2026-12-29 release js 实测 pipeline mean≈57.6ms / no-json≈46.9ms，debug 更慢（见 `docs/acceptance/20261229.md`）；未优化到 50ms 以下，不宣称性能达标。
- **数据合规**：`examples/` 与 `tests/golden/` 禁用生产库表字段；提交前关键词扫描。

## 5. 与 fist-mbt 的集成

- **包级**：fist-mbt 的 `moon.mod` 加 `vicTop-cw/vsql-mbt@0.1.0`，任务 publish/execute 前调 `preflight`：不合法直接拒绝（结构化原因带行号），合法则把 `deps` 合并进 `depends_on`（可配置开关，默认关闭）。
- **进程级**：MCP server 暴露 `vsql_*` 四工具，mcp-watcher 的 `mcp_tool_call` 可触发 lint/emit。
- **数据流**：`deps`/`lineage` 输出直接喂 fist-mbt 的 DAG 视图。
- 前提约束：core 必须后端无关——若 core 依赖 JS API，native 的 fist-mbt 无法 import，"依赖"就只能停留在进程调用。

## 6. 已知边界与后续

- `INSERT OVERWRITE TABLE` 的 PG 等价式改写已落地（`rewrite_insert_overwrite`：DELETE+INSERT，DIRECTORY 目标仍透传）；更细的语句级切分（分区谓词下推等）为后续。
- 依赖反演为**表级**（`from/join/insert/create`），列级血缘未做（PLAN P2）。
- MCP 现仅 stdio 传输，HTTP/SSE 未实现。
- 方言仅 Spark/PostgreSQL；Trino/DuckDB 等按 trait 可扩展。
- 砍功能顺序（PLAN §6）：playground → lineage → 第二方言 → MCP → lint；core 的 emit + deps 是底线。
