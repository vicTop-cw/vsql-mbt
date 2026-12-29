# AGENTS.md — vsql-mbt 开发规范

> 本仓是 vsql **语法与 schema 的唯一真源**（宪法），同时也是**运行时载体的归属仓**。
> Clip / vools[vsql] 引用本仓规范，**不得各自复制语法定义**（防漂移）；
> **jvm-runtime 等运行时内置本仓**（`runtime/jvm/`）——独立仓 `vsql-scala` 已废弃、将删除，不再作为实现载体。

---

## 1. 项目定位与四条红线

| 项 | 内容 |
|---|---|
| 输入 | `FLOW_TEMPLATES/`：`project.yaml` + `**/*.vsql`（一个工程目录） |
| 输出 | `plan.json`（**唯一交换契约**）+ 可选 `plan.db`（同内容 sqlite 视图）+ 目标方言 SQL + `workflow/`（可再次渲染的 vsql 工作流） |
| 外形 | 语言无关：Windows / Linux 单文件可执行；JS bundle 供 node / 浏览器 playground；**运行时（jvm-runtime 等）内置本仓 `runtime/`**，W8 落地 |

| # | 红线 | 说明 |
|---|---|---|
| R1 | **不做执行器** | 唯一例外：内嵌 sqlite 方言（`@run` 默认方言），且**仅 `render`/`run` 期**；`build` 子命令**永不执行任何 SQL** |
| R2 | **不连数据库服务** | `pg` / `mysql` / `oracle` / `spark` 一律 runtime-bound，交对应 runtime 按配置连接 |
| R3 | **不自造语法** | 现网构件（`@var`/`@loop`/`@check`/`@depgate`/`@resgate`/`@sql`/`@save`/`parallel_work_id`/`@run` 系列）文法与语义一律沿用；本仓仅新增四个工程级构件：`--@after`、`--@block`、`--@dep`、块终结符 `--}` |
| R4 | **不采信未实测结论** | 文档/账本里的状态必须实跑核实后才定稿；金样必须真跑，不许"看着对" |

---

## 2. 文档真源链（改前先读，改后同步）

| 文件 | 定位 | 可用作实现依据？ |
|---|---|---|
| `PLAN_DAG_MODES_20261201.md` | 节点模型 / DAG 生成 / plan schema / 金样口径（v0.6+，含 §15 复核报告） | ✅ 是 |
| `docs/GRAMMAR_NOTES.md` | 语法裁定：现网兼容语义 + v2 差异（§D）+ 配置与方言（§E） | ✅ 是 |
| `PLAN_ALIGN_CLIP_20261129.md` | check 模式语料与字段（编号已归位 **331–336**） | ⚠️ 语料可依据，编号以新计划为准 |
| `USAGE.md` / `README.md` | 面向用户；语法/行为变更须同步 | ⚠️ 面向用户 |
| `PLAN_FOLDER_ORCH_20261201.md` | **仅为指针**（旧内容已作废，存档 `docs/archive/`） | ❌ 否 |
| `PLAN.md`、`项目立项卡.md` | 赛事 / 立项背景（历史视角） | ❌ 否（规范以 §2 前两行为准） |

> 冲突裁决：**`PLAN_DAG_MODES` + `GRAMMAR_NOTES` 优先**，其余一律让路。

---

## 3. 目录与依赖方向

| 目录 | 职责 |
|---|---|
| `core/` | 注解扫描 / AST / render / 错误定位（零第三方依赖，双后端） |
| `dialect/` | `Dialect` trait + Spark / PostgreSQL 实现（新增方言只实现 trait，不动 core） |
| `analyze/` | 依赖反演（血缘辅助）/ lint / preflight |
| `emit/` | emit-sql 管线 / plan 产物 / mermaid |
| `adapters/` | `cli`（native + js）/ `mcp` / `playground`（JS-only） |
| `runtime/jvm/` | **jvm-runtime**（内置）：jar 内嵌 musl mbt CLI（子进程拿 `plan.json`）+ JDBC 执行核（pg/oracle/mysql 一核三发行）；只消费 plan 契约，**不实现编译器** |
| `tests/golden/` | 金样（见 §6） |
| `docs/` | 规范、裁定、架构 |

依赖方向单向：`core` 不 import `cli` / `mcp`；`core` 不出现 `extern "js"`；方言实现只依赖 trait 与 core 类型。

---

## 4. 语法 v2 速查（实现与评审对照表）

| 项 | 规则 |
|---|---|
| 节点粒度 | **节点 = 段**（修饰符绑定的 SQL 区域）；段内顶层 `;` 切出的多语句属同一节点、执行期顺序跑 |
| 段序 | 段序即执行序；同文件段 k → 段 k+1 建 `order` 边 |
| 跨文件 | **只认 `--@after`**：`file` / `file#N` / `file#[1,3,5]` / `file#<段名>`，可堆叠，吸附到紧随段 |
| 血缘 | **不建边**，只喂 `@check` 闸门清单 + lint 审计（`E_ORDER_CONFLICT` / `W_UNCOVERED_DEP`） |
| `@var` | 块式、置顶、文件内至多一个；`<-` 字面量/表达式、`<~` 文件（+KEY 映射）、`@run` 家族 |
| `@run` 家族 | `@run`（走配置 `dialects.default`，缺省 sqlite）/ `@run_sqlite` / `@run_pg` / `@run_mysql` / `@run_oracle` / `@run_spark`；取值规则同现网（select/with 白名单、单列、limit 1000、`,` 拼接、NULL 跳过、0 行空串）；内嵌 sqlite 执行面在**执行前**按该白名单硬校验（违者 `E_RUN_DENIED`，R274） |
| `@loop` | `--@loop [名](var[, 'sep']) [parallel_work_id=".."] { ... --}`；节点名 `{name}__N`；无名为 `loopN__N`；不支持嵌套 |
| 展开策略 | 编译期可解且 **≤100 → 静态展开**；否则 `mode=dynamic`（图上 1 个 loop 节点 + 实例数）；`dynamic` 实例 ≤ **5000** |
| `parallel_work_id` | 可省略，**省略 ≡ `''` = 并行**；非空 = 全部迭代钉该 id 串行（纯调度属性，不改图） |
| `--@block` | `--@block 名 { ... --}`：多语句合并单节点；不嵌套、体内禁 loop、仅顶层、必须有名 |
| 块终结符 | 统一 **`--}`**（行尾判定，支持内联）；**无裸 `}` 兼容** |
| 占位符 | **实际替换形态只有 `${X}`**（+ 单花括号日期算术 `{run_date±N}`）；`$X` / 裸 `{X}` 按 GRAMMAR_NOTES §C 2026-12-02 裁定是**字面量**，不参与替换（也称占位符，但只在文档语法层面）。转义 `$${X}`→`${X}`、`$$`→`$`、`{{X}}`→`{X}` |

---

## 5. 工具链与门禁

**版本地板**：MoonBit `0.1.20261207`（454d7df）；官方验收要求 `moonc ≥ 1.0.0-rc3`——GitHub Actions 实测 `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9` 通过 `check`（run 52444969080）。JS 后端本机开发环境实测 Node v25.2.1；对外兼容承诺见 README（Node.js 18 LTS+，Node 18 本轮未现场复验）。

```sh
moon fmt                     # 格式
moon info                    # 更新 .mbti；diff 必看（变了=对外接口变了）
moon check --deny-warn       # 零告警
moon test --target all       # js + native + wasm + wasm-gc（+llvm）全量
moon test --target all --release
```

**四件套纪律**：任何语法/行为变更必须同时交付 ① 解析器/实现 ② plan schema（如涉及）③ 金样 ④ 文档（§2 真源链）。

---

## 6. 金样政策

| 范围 | 归属 | 备注 |
|---|---|---|
| `tests/golden/`（0xx–4xx） | 单文件级套件（既有） | **300–314 是 lint 用例，勿占用** |
| `tests/golden/project/`（**301–336**） | 工程级 DAG 套件 | 独立编号体系；旧 301–310 语义作废 |
| check 语料 | 归位 **331–336** | 原 201–206 编号停用 |

- 命名：`NNN_<描述>.vsql` + 期望 `.sql` / `.plan.json` / `.deps.txt` / `.lint.txt` / `.preflight.txt`
- 更新快照：`moon test --update` 后**逐条人工复核**；**严禁为了让测试变绿而修改期望值**
- 新增用例必须断言可机械判定（状态码 / 逐字节 / 拓扑集合），禁止"看起来对"

---

## 7. 平台与编码坑（本机实测，务必遵守）

1. PowerShell 5.1 写 UTF-8 **带 BOM** 会被 moon 拒绝 → 一律写**无 BOM**。
2. **Windows 反斜杠路径**：`cli.mbt::dirname_of` 等早期实现只认 `/`，传 `E:\...` 会挂（已在 W5 修复，回归锁见 `adapters/cli/cli_wbtest.mbt`）。plan 内路径一律 **POSIX 相对**。
3. CRLF/LF 会漂 `plan_hash` 与逐字节比对 → 统一 **LF 归一**后再哈希/比对。
4. 复杂转义与中文内联命令 → **写临时脚本执行**（不留残留），不要内联硬塞。
5. 找文件先查 `mcp-watcher` 索引（见 §10），**禁止** `Get-ChildItem -Recurse` / `find` / `grep -r` 全盘遍历。

---

## 8. 提交与协作纪律

- 结构性改动**先 commit 在途改动**，不留半截状态在主干。
- 一提交一主题；跨主题拆分提交。
- **不擅自 push**；破坏性 git 操作先请示。
- 语言无关分发目标：native CLI（musl 静态）+ JS bundle；产物带 `doctor` 自检。

---

## 9. 当前路线（W5–W8）

| 轮次 | 内容 | 验收 |
|---|---|---|
| W5 | 修 Windows 反斜杠路径 bug；两仓在途 commit；`PLAN_FOLDER_ORCH` 指针化收尾 | 双平台路径用例通过 |
| W6 | 段切分器（段边界 + `;` 执行切分）、`@var`/`@loop`/`@block`/`@run` 家族、`--@after`、图最小化、配置读取；存量 golden 重生成 | 301–309、315–318、322–323、328–330 绿 |
| W7 | plan 落库 + 血缘辅助 + lint 规则 + severity 配置 | 311–314、319–321、324–326 绿 |
| W8-0 | **1h spike**：native `-static` + `sqlite3.c` amalgamation 静态链接实证 | 无 libsqlite3 的干净容器可跑 `@run` |
| W8 | 再渲染幂等 + native CLI 吐 plan.json + **jvm-runtime（内置 `runtime/jvm/`）** + `@run` 家族实证 + 分发 | 两次渲染逐字节一致；每方言 3 用例通过 |

> **验收范围注记（2026-12-29）**：W8 中的 jvm-runtime / JDBC 真跑 / 分发增强不纳入本期基础验收承诺（见 README「状态与验收边界」、`runtime/jvm/README.md` 状态 banner 与 `docs/acceptance/20261229.md`）；本期只保证 MoonBit 编译前端库、Spark/PostgreSQL 两个必验方言（MySQL 为 R222 扩展实现）、CLI 与测试。

---

## 10. 本机文件搜索（先查索引，别全盘遍历）

本机常驻 `mcp-watcher` 文件索引守护（登录自启、实时增量同步），`E:\IDEProjects\AI` 与 `D:\work\clip` 已建库。找文件先跑：

```powershell
& 'E:\IDEProjects\AI\_build\native\debug\build\cmd\main\main.exe' search 'E:\IDEProjects\AI' --keyword '<关键词>'
```

可追加 `--ext mbt`、`--type file|dir`、`--limit n`、`--format jsonl`；参数详解与守护管理见 `E:\IDEProjects\AI\mcp-watcher\AGENTS.md`。

---

## 11. MoonBit 工程约定（工具链侧）

- 代码按 `///|` 分块，块内顺序无关，可逐块独立重构。
- 包按目录组织，每目录一个 `moon.pkg`；黑盒测试 `*_test.mbt`、白盒 `*_wbtest.mbt`。
- 弃用块集中到各目录 `deprecated.mbt`。
- 末步固定 `moon info && moon fmt`，并检查 `.mbti` diff 是否符合预期。
- 断言优先 `assert_eq` / `assert_true(pattern is ...)`；结构化调试输出用 `derive(Debug)` + `debug_inspect`，不要为调试 derive `Show`。
- 覆盖率：`moon coverage analyze > uncovered.log`。
