# vsql jvm-runtime(W8)

> **本期验收状态（2026-12-29）**：本目录是**实验性骨架**，不在 README / `docs/competition/项目申报书.md` 的本期基础验收承诺内；下方未勾选项（JDBC 真跑验收、musl mbt CLI 内嵌 jar 打包）与 `SparkExec` 的 `TODO(W8)` 保留为后续工作，不作为本期交付声明。
>
> 消费 plan 契约的 JVM 执行载体(AGENTS.md §3:runtime/jvm 内嵌 musl mbt CLI + JDBC 执行核,一核三发行)。本仓**只产出 plan**;本模块只**消费** plan——不实现编译器。

## 架构

```
┌────────────────────────────────────────────────────┐
│  vsql.jar                                          │
│  ┌──────────────────┐   ┌────────────────────────┐ │
│  │ musl mbt CLI     │   │ JDBC 执行核            │ │
│  │ (内嵌二进制,     │   │ ├ PostgreSQL(pg)      │ │
│  │  子进程拿 plan)  │   │ ├ MySQL(mysql)        │ │
│  └──────────────────┘   │ └ Oracle(oracle)      │ │
│                         └────────────────────────┘ │
│                         ┌────────────────────────┐ │
│                         │ SparkExec(第四发行)    │ │
│                         │ SparkSession 嵌入式,   │ │
│                         │ 非 JDBC —— 见下        │ │
│                         └────────────────────────┘ │
└────────────────────────────────────────────────────┘
```

- **Spark 方言 = 第四发行(非 JDBC)**:spark 不是"被连接的数据库"而是宿主计算引擎——对拍 Clip 生产实现(`vsql_runtime.run_pipeline`:`dialect=spark` → `run_sql_dialect` → SparkSession df API)。`SparkExec`(规划中)以 SparkSession 接口执行 spark 方言段,jvm-runtime 需部署在 Spark 集群 driver 端(classpath 含 spark-sql)。plan 契约与 pg/mysql 完全相同,仅执行核接口不同。

- **plan 来源**:`vsql emit-plan`(mbt CLI,musl 静态)产 `plan.json` / `plan.db`。
- **执行核**:JDBC `one-core-three-distributions`——同一执行流,按 plan 段的 `dialect` 选择 JDBC URL/驱动。
- **R1/R2 合规**:jvm-runtime 是执行期载体;mbt build 路径永不执行 SQL;连接参数全部由部署侧配置。

## 使用

```sh
# 编译器侧(产物:plan.json)
vsql emit-plan daily_etl.vsql -o plan.json

# 消费侧(jvm-runtime)
java -jar vsql-runtime.jar --plan plan.json --config runtime.yaml
```

## 状态

- [x] 目录骨架与架构说明
- [x] plan.json 最小解析(PlanStats:version/template/dialect 分布/statements/vars/deps 血缘)
- [x] JDBC 执行核骨架(JdbcExec:单列白名单/NULL 跳过/limit 1000/逗号拼接,与 sqlite 桥同契约;驱动 classpath 部署侧提供)
- [x] 方言 URL 构建器(DialectUrls:pg/mysql/oracle 一核三发行)
- [x] musl mbt CLI 子进程接线(PlanEmitter:emit-plan 端到端真跑)
- [ ] JDBC 真跑验收(需部署侧驱动;W8 每方言 3 用例)
- [ ] musl mbt CLI 二进制内嵌 jar 打包
