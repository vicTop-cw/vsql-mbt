# vsql-mbt：带注解 SQL 工作流的编译与静态检查工具

> 2026 年 12 月 MoonBit 新生态项目申报/验收口径稿。由参赛者本人按真实经历确认后提交；详细证据见 `docs/acceptance/`。

## 1. 项目名称

vsql-mbt：注解 SQL 工作流编译器，输入 `.vsql` 文本，输出方言 SQL、plan.json、表级依赖和 lint 诊断。

## 2. 项目简介

数据 SQL 的变量、循环、到达检查、落盘和依赖关系常散落在模板与调度脚本里，提交前难以检查。我把这些语义放进 SQL 注解，用 MoonBit 实现编译前端，让同一份模板能生成可审查的 SQL 与计划。本期聚焦**离线编译与静态检查**，不做数据库连接、完整 SQL AST 或调度器。

## 3. 项目方向与通用性

面向数据工程和 Agent 生成 SQL 的提交前检查。输入是纯文本，输出是 SQL/JSON/文本，不依赖内部业务表或私有协议。本期只保证 **Spark、PostgreSQL 两个编译器方言及文档列出的有限差异**；仓库另有 MySQL 第三实现（R222，反引号标识 / 类型映射 / 语句透传），不纳入本期必验承诺；其他数据库和运行时不在承诺内。

## 4. 三个完整使用场景

1. **Spark→PG 有限迁移**：用 `examples/daily_etl.vsql` 编译 Spark SQL，再用 `--dialect postgres` 查看标识符、类型及 `INSERT OVERWRITE TABLE` 的有限改写；产物是可人工复核的 SQL，不声称任意 SQL 无损等价。
2. **提交前 lint/preflight**：对含未闭合 loop 的样例运行 `lint`，得到 `E_LOOP_UNCLOSED` 并非 0 退出；对正常模板得到可审查诊断，CI 可直接使用退出码。
3. **计划与表级依赖**：运行 `emit-plan`、`deps` 或 `graph`，得到 schema v1、read/write 表边和 Mermaid 图，供下游 DAG 或人工审计消费；编译器不自动编造跨文件执行依赖。

## 5. 本期核心功能与预期验收物

- MoonBit 库与 CLI：已覆盖的注解渲染、`emit-sql`、`emit-plan`、`deps`、`graph`、`lint`、`preflight`、`doctor`。
- Spark/PostgreSQL 两个方言（另有 MySQL 扩展实现）；未知方言明确失败，不静默回退。
- 至少一个可运行示例及合法/违规金样；JS/native 测试、README、CHANGELOG、清晰提交历史、Apache-2.0 LICENSE。
- 公开 CI 的 check、格式、JS 构建和 JS/native 测试记录；mooncakes 发布版本与申报版本一致。

**不在本期承诺内**：p3 普通账号与生产接入、Linux/musl 静态包、通用黑盒 zip、MySQL 等更多编译器方言、JVM/JDBC/Spark 完整执行、JS SQLite 执行、Java 8/Spark 2.4.3 兼容、任意 SQL 无损迁移和生产落地。MCP/playground 仅作附加展示。

## 6. 原创与参考说明

原创注解 DSL、扫描/渲染、计划与依赖实现。仅参考 sqlglot 的方言分层思路，未复制其代码；依赖与许可证按 `moon.mod` 和 LICENSE 如实披露。

## 7. 仓库与可核验状态

仓库：https://github.com/vicTop-cw/vsql-mbt 。验收以指定提交/tag、CI success、测试命令、mooncakes 版本和 `docs/acceptance/` 的当次记录为准；未取得证据前不写“全绿、已发布、已部署、已通过”。
