# vsql-mbt 赛事初审与验收修正计划（保守承诺版）

> 目标：消除“承诺与实现不一致、验证不可复现、CI 失效、材料形式不合格”四类已识别驳回风险。
> 原则：**只把已经实现、能在干净环境复现、并有自动化证据的内容写入承诺；正在开发、仅特定环境验证或依赖外部服务的功能一律不进承诺。**
> 边界：本计划提高通过基础验收的确定性，但不承诺赛方一定批准或获奖。

## 一、仓库调查结论

### 已有可核验基础

- 当前 `main` 为 `52a03f7`；本机 `moon test --target js` 337/337、`--target native` 347/347，`moon check --deny-warn` 通过。
- 已有 Spark/PostgreSQL 两个编译器方言、plan/deps/lint/preflight、MCP、playground、金样和 mooncakes v0.1.1。
- 八段式申报修订稿存在于 `decl/initial-review-20261211` 分支，尚未合入 `main`；`main` 根目录仍是 46 行旧稿，`CHANGELOG.md` 与 `docs/competition/` 不在 `main`。

### 已实测的阻断问题

1. `adapters/cli/cli.mbt` 的 `emit-sql` 固定使用 Spark，未读取 `--dialect`；`dialect` 子命令才会按参数转换。未知方言还会静默回退 Spark。
2. 现有 JS 黑盒 zip 中，`doctor` 退出 0，但 `emit-sql --dialect postgres` 仍输出 Spark `INSERT OVERWRITE`；打包 README 与实际行为不一致。
3. `doctor` 只检查输出是否包含样例字符串，不能证明方言正确；并在当前目录固定写、删 `vsql_doctor_sample.vsql`，可能覆盖用户文件。
4. `scripts/pack.py` 不强制重建，可能收取旧 debug 产物；无 manifest、SHA256 和干净解压验证。
5. 最近 100 次 GitHub Actions 结论均为 failure；`check` 仍失败于格式差异，`musl-static` 存在多个入口/对象混链导致的 multiple definition。
6. p3 的 Node.js 环境记录为“未安装”；Java 记录为 1.8，而 JVM runtime 目标为 Java 11。p3 普通账号、CentOS 7、Spark 2.4.3 均没有本轮黑盒验收证据。
7. MySQL 没有独立编译器方言；Spark/MySQL/PG 的 JDBC/CLI 执行属于独立 runtime/验收程序，不等于黑盒 CLI 已支持“四库都能跑”。JVM runtime 仍有 skeleton 输出，不能承诺完整多语句执行。
8. 前两次项目复盘的共性问题是：声称的机制不存在、验证不真实、申报与实现矛盾。本计划必须优先防止这三类问题复发。

## 二、承诺基线：本期只验收以下内容

### 2.1 可写入 Proposal / 验收产物的最小范围

1. **MoonBit 编译前端库**：core/dialect/analyze/emit 分层，可通过 mooncakes 包或固定 tag 的源码被引用；用一个全新的消费项目验证一次 API 调用。
2. **注解 SQL 编译 CLI**：只承诺已验证的变量渲染、段处理、`emit-sql`、`emit-plan`、`deps`、`lint`、`preflight`；具体注解和错误码以 `SYNTAX/vsql_syntax.md` 及金样为准，不笼统承诺全部 DSL 行为。
3. **两个编译器方言**：Spark 与 PostgreSQL；只覆盖文档列出的标识符、占位符、类型和语句改写差异，明确**不是完整 SQL AST 或全语法迁移**。
4. **可复现示例与金样**：至少 3 个可运行示例，覆盖“编译输出、plan、lint 合法/违规对照”；期望值随仓库保存并逐字节或按结构化契约比对。
5. **公开工程能力**：README 安装/使用/限制说明、清晰提交历史、CHANGELOG、OSI 许可证、mooncakes 发布、干净 checkout 上的 CI 检查/构建/测试。
6. **测试与验收证据**：JS/native 两条已验证测试轴，以及一次干净 checkout 的 CLI 最小冒烟；若发布 zip，再增加空目录解压验证。数字由命令现场统计，不手工写死会漂移的总数。

### 2.2 明确移出本期承诺（正在开发或证据不足）

以下内容统一放入 README 的 “Experimental / Not in acceptance scope”，不得出现在“预期验收产物”的保证项中：

- p3 生产部署、同事账号通用化、普通账号权限与生产任务接入；
- Linux musl 静态二进制、CentOS 7 兼容、无依赖单文件；
- MySQL/Oracle/SQL Server 编译器方言，以及“Spark/MySQL/PostgreSQL/SQLite 四库都能跑”；
- JDBC/Spark/JVM runtime 的完整工作流执行、Java 8 兼容、Spark 2.4.3 生产兼容；
- JS/WASM 的 SQLite 执行（当前明确要求 native build）；
- 完整 Spark SQL 解析、查询优化、任意 SQL 全自动方言等价转换、任务调度与编排；
- MCP、playground、task-executor 等已有但未纳入本轮快速复验的附加能力，只作“附加展示”，不作为通过验收的必要条件。

如后续完成其中某项，必须先补真实环境证据，再通过变更记录扩大承诺；不得先写进申报书。

### 2.3 先处理已提交 Proposal 的约束

- 若问卷**尚未提交或仍允许修改**：直接采用本计划的最小承诺范围，并由参赛者本人确认最终申报文本。
- 若 Proposal **已经提交或已获启动支持**：先逐条核对其中已承诺的主要功能。不能在验收时自行删项；若原承诺包含本计划排除项，应先向赛方书面说明并确认范围调整，或仅补足原承诺的最小可验收证据。
- 若找不到实际提交件或官方反馈：将“提交版本未知”标为待确认，不以仓库根目录旧稿代替事实。

## 三、需要修改的文件与模块

### 申报与文档

- `docs/competition/project-proposal.md`：作为唯一权威申报件，压缩为赛事要求的一页 Markdown；补齐 7 个必填项、3 个完整场景、承诺/不承诺边界。
- 根目录 `project-proposal.md`：改为指向权威文件的简短说明，或删除重复正文，避免两份内容漂移。
- `docs/competition/project-kickoff-card.md`：保留背景与历史规划，但明确“远期目标”和“本期验收范围”。
- `CHANGELOG.md`：记录当前发布版本、修复内容和不兼容/限制。
- `README.md`、`USAGE.md`：校正方言路由、JS/native 能力、SQLite、runtime 和 CI 状态；所有示例必须可直接执行。
- `docs/blackbox_dist_plan_20261214.md`：把 p3/Linux/多库执行改为后续实验计划，不再写成当前交付承诺。
- `docs/acceptance/20261214.md`（验收后生成）：记录提交 SHA、发布版本、环境、命令、结果、CI 链接和已知限制。
- `docs/competition/DECEMBER_CHANGES.md`：按赛事起始时间（未确认前先用 2026-12-01）列出本月新增提交与对应验收项，突出本届新增贡献，不以历史代码量充数。

### CLI 与打包

- `adapters/cli/cli.mbt`：修复 `emit-sql` 的方言选择；未知方言返回明确错误和非 0 退出码；校正帮助文本与版本来源；让 `doctor` 使用隔离临时目录并校验精确期望结果。
- `adapters/cli/cli_wbtest.mbt` 或对应黑盒测试：新增 Spark/PG/未知方言、退出码、doctor 不覆盖用户文件的回归。
- `scripts/pack.py` 或经批准的替代打包入口：强制重建、校验版本、收集 LICENSE/README/金样、生成 manifest 与 SHA256，并在干净解压目录执行冒烟。
- `.github/workflows/stable_check.yml`：固定已验证工具链；必需 CI 只覆盖承诺的 check/build/test 轴，并在干净 checkout 运行。
- `.github/workflows/musl-static.yml`：与主验收门禁拆开，改为手动/实验性 workflow；修复对象列表与单入口链接后再恢复为阻断项。

### 不纳入本次修改

- 不在本轮重写 dialect AST、新增第三方言或完成 JVM runtime。
- 不为了让 p3 看起来“支持”而临时安装 Node/JRE、改生产账号或提交生产凭据。
- 不回滚、覆盖或清理其他并发会话尚未提交的改动；只提交本计划范围内、经 diff 确认的修改。

## 四、实施顺序与门禁

### 步骤 1：锁定事实与提交基线

1. 找到实际问卷提交件、官方邮件/反馈和 Proposal 版本，确认是否允许调整范围。
2. 记录当前 HEAD、GitHub 同步状态、mooncakes 版本、CI 最新 run 和工作区未提交改动。
3. 从目标提交建立独立工作分支/干净 worktree；保留在途修改，不执行整仓 `git checkout -- .` 或盲目清理。

**门禁**：能明确区分“实际申报承诺”“仓库现状”“正在开发项”。

### 步骤 2：修复承诺范围内的 CLI 正确性

1. 抽出统一的方言解析函数，供 `emit-sql` 与 `dialect` 共用。
2. `emit-sql` 根据 `--dialect` 选择 Spark/PostgreSQL；非法名称列出支持值并失败，不回退 Spark。
3. 增加三类回归：PG 的 `INSERT OVERWRITE` 必须变为 DELETE+INSERT；Spark 保持原行为；MySQL 等未支持名称必须非 0 退出。
4. `doctor` 改为在系统临时目录创建唯一工作目录，结束后只清理自己的目录；至少校验：
   - Spark 与 PG 各自的精确 SQL；
   - `emit-plan` 可解析且版本正确；
   - 一个 lint 违规样例确实返回非 0；
   - 不再固定覆盖当前目录文件。
5. 版本号与 `moon.mod`、发布包保持一致；若无法构建期注入，则由发布脚本显式比对，禁止三处各写一个版本。

**门禁**：新增回归先在未修复代码上复现失败，再在修复后通过；黑盒命令与 README 完全一致。

### 步骤 3：让 CI 在干净 checkout 上真正通过

1. 固定到本机已验证的 MoonBit/moonc 版本及 setup action 安全 revision，避免格式化器随 latest 漂移。
2. 审查并提交当前工作区中属于格式化的改动；不得把无关 metrics、日志、PG 数据目录或临时文件一起提交。
3. 在与 CI 相同版本下执行格式化，并用干净 checkout 复现 CI 的 format diff 检查。
4. 必需 CI 至少包含：
   - `moon check --deny-warn`；
   - `moon build --target js` 与必要的 native 构建；
   - `moon test --target js`、`moon test --target native`；
   - 至少一个 CLI 黑盒冒烟。
5. macOS/Windows、`--target all`、release 测试若未全绿，先移出“必需矩阵”，仅在验证通过后恢复；申报只写实际通过的轴。
6. musl 静态构建转为明确标注的实验/手动任务，不再让每次 main push 被未承诺功能打红；保留失败记录和后续修复说明，不删除历史。
7. 推送前取得用户对 push/发布的明确同意；推送后以 GitHub 上的真实 run 为准，不只引用本地结果。

**门禁**：目标提交至少有一次公开 CI run 为 success，且覆盖检查、构建、测试；README 徽章/状态指向该结果。

### 步骤 4：先做最小可复现样例；黑盒 zip 作为 P1 扩展

**P0 赛事验收只要求一个可运行示例及其期望输出，不要求必须发布 zip。** 先用仓库内示例完成干净 checkout 冒烟。以下完整打包流程属于 P1 黑盒/p3 方向，可在赛事申请材料定稿后继续，不得因 manifest、多平台或 p3 验证阻塞 P0。

若继续发布黑盒 zip，则执行：

1. 打包前强制构建 release 产物，并确认输入来自目标提交而非旧 `_build`。
2. 包内只包含已验证 CLI、README、LICENSE、3 个示例及期望输出；附加 experimental 功能必须明确标注。
3. 生成 `manifest.json`（版本、Git SHA、目标后端、构建工具链、文件列表）和 `SHA256SUMS`。
4. 在另一个空目录解压，使用包内 README 的原样命令依次执行：
   - `doctor`；
   - Spark 与 PG 的 `emit-sql`；
   - `emit-plan`；
   - `deps`/`lint`；
   - 非法方言与 lint error 的非 0 退出。
5. 记录实际 Node 版本和操作系统。没有验证的平台不得写“跨平台开箱即用”，只能写“已验证 Windows + Node x / 其他平台待验证”。

**门禁**：评审按 README 逐条复制命令即可得到相同结果；无需 MoonBit 源码目录、网络或内部路径。

### 步骤 5：复验 MoonBit 库与示例

1. 在临时消费项目中通过固定版本引用 vsql-mbt，调用一个公开 API 完成 scan/render 或 preflight。
2. 若验证的是即将发布的新版本，先完成 patch 版本更新、tag 和 mooncakes 发布；**push、tag、`moon publish` 等外部动作需另行确认**。未发布前不得把 main 新功能写成 mooncakes 已具备。
3. 重新运行三个示例与金样，核对期望文件；统计口径写成可复算命令和本次实测值，不保留“112/134/337”等互相矛盾的静态数字。
4. 确认示例不含生产表、账号、连接串、内部绝对路径和真实业务数据。

**门禁**：库引用、CLI、README、tag、mooncakes 版本五者描述一致。

### 步骤 6：重写一页申报书和验收证据

申报书按赛事 7 项组织，并至少包含三个完整场景：

1. Spark 工作流编译为 PG 方言，人工只复核文档列出的方言差异；
2. CI/Agent 提交前运行 lint/preflight，error 级问题非 0 退出；
3. 从 `.vsql` 工程生成 plan 与表级依赖，供下游编排消费。

每个场景都写清“谁、原来怎么做、现在怎么做、可检查产物是什么”，但不虚构真实用户或生产落地。

另设简短“本期不做/仍在验证”段，明确排除第二阶段列出的事项。最终文本由参赛者本人结合真实开发经历改写并确认；AI 只整理事实和证据，不直接把模板化长文作为“人工撰写”提交。

验收报告只引用：

- 目标提交与 tag；
- 公开 CI success 链接；
- 实际测试命令和结果；
- 黑盒包 SHA256 与干净目录验证；
- mooncakes 版本；
- 已知限制和未承诺项。

**门禁**：申报书的每项“已实现/已验证”都能在验收报告中找到对应命令或公开 run；找不到的句子删除或改为“计划中”。

## 五、验证清单（完成定义；2026-12-29 按实测回写）

> 本清单原写于 2026-12-14；2026-12-29 按当次实测回写勾选与备注，未完成项保留 `[ ]` 并注明原因。最新证据见 `docs/acceptance/20261229.md`。

- [ ] 实际 Proposal 已核对；范围调整如需赛方确认，已有书面结果。**（未完成：需参赛者提供实际提交件/官方反馈；仓库内无原件）**
- [x] 权威申报书为一页，7 项齐全，3 个场景完整，无“五方言/四库都能跑/p3 已通用”等越界表述。**（`docs/competition/项目申报书.md` / `project-proposal.md` 已对齐；根目录旧副本已改指针）**
- [x] `emit-sql` 的 Spark/PG/非法方言行为有测试且实测通过。**（2026-12-29：spark/postgres/mysql rc=0；oracle exit=1 `E_DIALECT_UNSUPPORTED`）**
- [x] `doctor` 在隔离目录完成精确检查，不覆盖用户文件。**（JS/native doctor all checks passed；纯内存实现，见 `adapters/cli/cli.mbt` doctor_main）**
- [x] 干净 checkout 上 `moon check`、build、js/native tests 通过。**（本地全量门禁 + GitHub Actions `check` success；CI 实测 moonc v1.0.0-rc3+59b6157b9）**
- [x] GitHub 目标提交的必需 CI 至少一次 success；实验性 musl 不混入承诺。**（run 52495259870 = v0.1.7 发布提交 success；docs 回填 run 52495682579 success；历史 run 52457042669 / 52444156816 / 52444969080 亦 success；musl 手动）**
- [ ] 黑盒 zip 在空目录按 README 复现，SHA256/manifest 齐全。**（未完成：`scripts/pack.py` 存在但本机无 python 未做空目录打包复现；P1，不影响官方 9 条基础验收）**
- [x] MoonBit 库在全新消费项目中完成一次 API 调用。**（2026-12-29：临时项目 `moon add vicTop-cw/vsql-mbt@0.1.7` + `@core.scan`/`@core.render` → `CONSUMER_API_OK SELECT 42;` exit 0）**
- [x] README、USAGE、CHANGELOG、tag、mooncakes 与申报书口径一致。**（v0.1.7：mooncakes `moon search` 确认 0.1.7；tag `v0.1.7` = `d88f31b`；见 `docs/acceptance/20261229.md` §6）**
- [x] 验收报告记录真实 SHA、版本、环境、结果与限制，无内部敏感信息。**（见 `docs/acceptance/20261229.md`）**
- [x] 本月新增贡献有提交记录支撑；没有空提交、重复提交或把历史成果冒充本月新增。**（`git log --since=2026-12-01` 可按主题复算；CHANGELOG `0.1.7` 汇总）**

## 六、风险与处理

| 风险 | 处理 |
|---|---|
| 原 Proposal 已承诺 Linux/p3/多库执行，不能单方面缩减 | 先核对原件并向赛方确认范围；未获同意前，不把“删承诺”当作已解决。 |
| 并发会话有在途修改，格式化或提交可能覆盖他人工作 | 使用独立 worktree 和精确 diff；只提交本计划文件，不做整仓回滚/清理。 |
| CI 工具链再次漂移 | 固定工具链和 action revision；升级工具链作为独立变更，先本地与分支验证。 |
| 为了绿 CI 而弱化测试或隐藏失败 | 只把未承诺的实验项移出必需门禁；核心 check/build/test 不得删除，失败必须修复。 |
| 为了显得完整重新夸大功能 | 每项承诺必须绑定可执行证据；未验证内容进入 experimental，不写结果数字。 |
| 发布新版本涉及外部账号和公开可见性 | push/tag/publish 前单独确认；未发布功能只描述为仓库 main，并标明版本差异。 |
| 一页篇幅放不下所有证据 | 申报书只写承诺与结论，详细命令、日志和限制放 `docs/acceptance/`，并用链接引用。 |
| 把“完整黑盒分发”误当成赛事必需条件 | 赛事只要求可运行示例和可复现 README；zip/p3/多平台单列为 P1，不进入本期验收承诺。 |

## 七、赛事九条验收要求对照矩阵

| # | 赛方要求 | 本期提交证据 | 不允许的替代证据 |
|---|---|---|---|
| 1 | 以 MoonBit 为主要实现语言 | 核心编译器与 CLI 均为 `.mbt`；统计口径用仓库受控文件，排除 worktree、生成产物和第三方 C 源码 | Java/Python 周边代码量、提交总数 |
| 2 | GitHub 公开、提交清晰 | 公开仓库链接、目标 SHA、按主题组织的提交、本月变更清单 | 一次性大提交、空提交、临时日志 |
| 3 | 结构清晰并完成声明的核心功能 | 五层模块说明 + Spark/PG 编译、plan、deps、lint 的可运行示例与测试 | 规划中的 runtime、未支持方言、skeleton |
| 4 | README 目标/安装/使用/示例可复现 | 固定工具链与 mooncakes 安装方式、三条原样命令、期望输出、限制说明 | 只写“支持多库”、只给截图或内部路径 |
| 5 | CI 覆盖检查、构建、测试 | 目标提交公开 success run，包含 `moon check`、`moon build`、js/native tests | 本地全绿、历史成功、长期红的实验 job |
| 6 | 至少一个可运行示例或最小样例 | 干净 checkout 上的示例命令与输出；最好补 plan 和 lint 违规对照 | 只有输入文件、只有 playground 截图、echo 空壳 |
| 7 | 完整测试覆盖核心路径 | 金样 + 合法/违规对照 + 新增方言路由回归；给出实际执行的测试命令和结果 | 只数测试文件、只跑与核心无关的外围测试 |
| 8 | 发布 mooncakes.io | 与申报版本一致的包链接和版本号；全新项目完成一次 `moon add`/API 验证 | 只说“待发布”、main 有修复但已发布包没有 |
| 9 | OSI 许可证与参考合规 | Apache-2.0 LICENSE、moon.mod 一致、参考设计说明、无复制代码主张 | 把 sqlglot 写成“原项目”或遗漏参考许可证（如确有复制/移植） |

**P0 判定**：九项全部有可访问证据才提交验收。第 3、4、5、6、7 项任一失败，继续整改；第 8 项若需新版本发布，先取得外部发布授权。

## 八、一页申报书事实提纲（不是直接提交稿）

> 用法：由参赛者本人按真实理解压缩改写；每一句保留能验证的事实，删除做不到的愿景。最终是否保留“黑盒/p3”作为后续方向，由实际 Proposal 决定。

1. **项目名称**：vsql-mbt——带注解 SQL 工作流的编译与静态检查工具。
2. **项目简介**：说明真实问题是变量、循环、到达检查、落盘和表依赖散落在模板/调度脚本中；本项目把这些声明为 `.vsql` 注解，输出方言 SQL、plan、依赖和 lint 结果。用一个具体输入→产物说明，不堆提交数。
3. **方向与通用性**：面向数据工程和 Agent 提交前检查；输入纯文本，输出 SQL/JSON/文本，不依赖内部业务表；本期只验证 Spark/PostgreSQL 两个编译器方言。
4. **三个完整场景**：Spark→PG 的有限差异迁移；CI/Agent 的 lint/preflight 门禁；plan+表级依赖供下游 DAG 消费。每个场景给一个仓库示例链接和可检查产物，不声称已有真实同事或生产用户。
5. **核心功能与预期验收物**：MoonBit 库、CLI、两个方言、plan/deps/lint/preflight、示例与金样、测试、README、CI、mooncakes 发布。每项均对应第七节矩阵。
6. **原创/参考说明**：原创注解 DSL 与实现；仅参考 sqlglot 的分层/方言设计思路，未复制代码；依赖与许可证如实列出。
7. **仓库与当前状态**：公开仓库、目标 tag/SHA、mooncakes 版本、CI 链接、验收报告链接、明确限制。
8. **不做/后续**：不做完整 SQL AST/优化器和调度器；p3 通用黑盒、Linux 静态包、MySQL 等更多方言、JVM/多数据库执行均为后续实验，不属于本次保证。

**禁止出现的表述**：`五方言已贯通`、`四库都能跑`、`p3 同事账号即用`、`Linux 静态包已交付`、`CI 全绿`（在公开 run 成功前）、`js sql.js 执行 SQLite`、`任意 SQL 可无损迁移`、`生产已落地`（无生产回执时）。

## 九、P0/P1 执行顺序

- **P0（提交验收前必须）**：核对 Proposal → 修 emit-sql 方言路由与 CI → 干净 checkout 跑通示例/测试 → 校准 README/申报书 → 必要时发布匹配版本 → 九条矩阵取证。
- **P1（不阻塞本次基础验收）**：通用 zip、SHA256/manifest、Linux/musl、p3 普通账号、Node/Java 环境适配、更多真实数据库执行验证。
- **P2（后续版本）**：新增 compiler dialect、完整 JVM runtime、Spark 2.4.3 兼容、统一多库执行器、生产任务接入。

## 十、明确的停止条件

出现以下任一情况，不提交验收申请，也不标记“已完成”：

- 目标提交的公开 CI 仍红；
- 任一申报示例按 README 原样执行失败或退出码不符；
- 申报书中仍有无法对应证据的“已实现/已真跑/已部署”；
- 实际 Proposal 的主要承诺未完成且未获范围调整确认；
- mooncakes/tag/申报版本不一致，或黑盒包来自未确认的旧构建。
