# vsql-mbt p3 深化测试与使用反馈（2026-12-16）

> 范围：CentOS 7.9 / glibc 2.17 / Python 3.6.4 上的真实模板只读编译、诊断、emit 到 `/tmp`、错误路径、性能、PG 只读查询和 Python 子进程集成。
>
> **没有执行任何 emit 出来的 Spark/Hive SQL，没有写 PG，没有创建 schema/触发器，也没有接入 Clip `vic_p3_tasks` 消费逻辑。** 文中“通过”仅指对应命令的进程退出码与已观察输出，不代表 SQL 业务语义或生产可执行性已验收。

## 1. 结论摘要

- p3 部署的 **0.1.2 musl 动态链接 CLI 可运行**，`doctor` 连续 3 次 rc=0；通过随包 loader + `vsql.sh` 绕过宿主机无 musl、无 Node 的限制可行。
- 10 个真实 stat2027 节点、每节点 `deps/lint/preflight`：`deps` 7/10 rc=0，`lint` 3/10 rc=0，`preflight` 3/10 rc=0；加 3 次 doctor 共 **16 项 rc=0、17 项非零**。
- 非零分两类：
  1. **扫描阻断**：`nql_final`、`nql_flow`、`preloan_v5_cache` 的 `--@after` 位于 `--@var` 前，触发 `E_VAR_POS`，三种命令均无法继续。
  2. **诊断错误闸门**：`vintage_minitor`、`user_overdue_status_migration`、`bill_months_performance_part1`、`vic_billed_and_penalty` 分别有 1、1、3、11 个 sink 相关 error；lint/preflight 按预期拒绝，但进程以 **SIGABRT** 而非文档所述 exit 1 退出。
- `nql_lpd` 在 `--date 20261216` 下把 `${run_date}` 和 `${run_date-1}` 分别渲染为 `20261216`、`20261215`；Spark/PG 输出字节一致。`bill_months_performance_part1` 两方言均编译成功，但未与生产期望 SQL 做语义 diff。
- Python 3.6.4 用 `subprocess.Popen(["sh", "vsql.sh", ...])` 调 demo emit 成功；PG 仅查当前会话/目录和 `vic_p3_tasks` 状态聚合，连接正常。
- **当前 0.1.2 部署不宜直接作为全量生产准入门**：至少需先决策 `@after`/`@var` 顺序兼容和 Clip 扩展 sink 元数据（`xlsx`、`task`、`batch` 等）的归属，并统一异常退出契约。

## 2. 环境与部署方式

### 2.1 p3 实测环境

| 项目 | 实测值 | 证据 |
|---|---|---|
| OS | CentOS Linux 7.9.2009，kernel 3.10.0-1160.92.1.el7.x86_64 | `p3_vsql_env_1216b` |
| glibc | 2.17；`/lib/ld-musl-x86_64.so.1` 不存在 | 同上 |
| Node | `node`/`nodejs` 均不存在，rc=127 | 同上 |
| Python | 3.6.4，Anaconda，`/appcom/Install/anaconda3/bin/python` | 同上 |
| CLI 目录 | `/mnt/bdap/nabops_victorchen/AAAAA/vsql_mbt` | 本次任务 |
| CLI | `cli.exe`，6,600,832 B，musl 动态链接构建，`doctor` 报 0.1.2 | `p3_vsql_test_1216g`、`1216j` |
| musl runtime | `ld-musl-x86_64.so.1`，707,056 B，随目录部署 | 文件检查 |
| wrapper | `vsql.sh`，133 B | 文件检查 |
| 模板根 | `/mnt/bdap/nabops_victorchen/FLOW_TEMPLATES/stat2027/nodes` | 本次任务 |
| PG | PostgreSQL 17.5；UTF8；`TimeZone=Asia/Jakarta` | `p3_vsql_deep_pg_py_1216o` |

实际调用形式：

```sh
cd /mnt/bdap/nabops_victorchen/AAAAA/vsql_mbt
sh vsql.sh doctor
sh vsql.sh deps /mnt/.../nodes/nql_lpd.vsql
```

`vsql.sh` 的核心是：

```sh
exec "$DIR/ld-musl-x86_64.so.1" --library-path "$DIR" "$DIR/cli.exe" "$@"
```

因此不要求宿主机安装 musl，也不需要 Node/MoonBit。`ldd cli.exe` 在该混合 loader 场景报 `/lib64/libc.so: invalid ELF header`，该输出不能用于判断 CLI 不可运行；以 wrapper 下真实命令为准。未做其他 Linux 发行版验证。

### 2.2 版本一致性核查（与初始线索不同）

- 委托给出的提交 `7fa1ca4`：`moon.mod` 为 `version = "0.1.2"`，`adapters/cli/cli.mbt` 的 `CLI_VERSION` 也为 `"0.1.2"`。**该提交内未复现 0.1.2/0.1.3 不一致。**
- 测试期间读取到的当前 HEAD 已为 `0506df6`（`release: 0.1.3 ...`）：上述两处均为 **0.1.3**。
- p3 的 `doctor` 仍报 **0.1.2**，与实际部署的旧二进制一致；这是“部署落后于当前源码”，不是已证实的版本常量漂移。
- 当前 [README.md](file:///E:/IDEProjects/AI/vsql-mbt/README.md#L8) 仍写 mooncakes 已发布 `v0.1.2`，发布说明滞后于当前 0.1.3 源码。
- `CLI_VERSION` 与 `moon.mod` 仍是两份手工维护的字符串，建议增加一致性测试或发布脚本校验，防止以后漂移；本次未发现现存不一致。

## 3. 任务与证据索引

所有任务均经 linter 检查后逐个投入 `vic_p3_tasks` 或 `vic_p2_tasks`，载荷使用 lzma+base64 信封。结果写 p3 `Share/<task>.csv`，再经 p2 复制到 1 跳共享并由本机 p0 同步拉回。

| 任务名 | 用途/结果 |
|---|---|
| `p3_vsql_test_1216g` | 既有部署文件、doctor、demo emit、plan、PG smoke；12 条记录 |
| `p3_vsql_verify_1216i` | 7 个部署文件 SHA 前 12 位全部匹配；真实 `nql_lpd deps` rc=0 |
| `p3_vsql_deep_matrix_1216j` | 10 节点 × deps/lint/preflight + 3 次 doctor；报告 21,311 B |
| `p2_vsql_fetch_matrix_1216k` | 拉回 matrix CSV，`fetch_ok bytes=21311` |
| `p3_vsql_deep_emit_errors_1216l` | 真实/夹具 emit、plan、错误路径、性能复测；报告 21,373 B |
| `p2_vsql_fetch_reports_1216m` | 拉回 emit/errors CSV，成功 |
| `p3_vsql_deep_pg_py_1216n` | **测试载荷自身** `clean` 默认参数遗漏，`NameError`；不是 CLI 失败，未计入 CLI 统计 |
| `p3_vsql_deep_pg_py_1216o` | 修正后 PG/Python/文件检查成功，11 条记录，报告 789 B |
| `p2_vsql_fetch_pgpy_1216p` | 拉回 PG/Python CSV，`fetch_ok bytes=789` |

本机辅助文件（生成器、`.task`、原始 CSV、统计脚本）位于：

`D:\work\Clip\20261216\temp\vsql_deep\`

三份主要证据副本：

- `matrix_1216j.csv`
- `emit_errors_1216l.csv`
- `pg_py_1216o.csv`

p3 原始路径为 `/mnt/bdap/nabops_victorchen/Share/<task>.csv`。报告未记录 DSN、密码或业务数据样本。

## 4. 真实模板只读矩阵

### 4.1 逐对象结果

耗时为每次独立进程的墙钟时间（毫秒），包含 shell、musl loader、CLI 启动和文件读取。`0` 表示 rc=0；`134` 表示 shell 看到的 134，Python `subprocess` 对应 `-6/SIGABRT`。

| 模板 | 字节/行 | deps rc / ms | lint rc / ms | preflight rc / ms | 主要结论 |
|---|---:|---:|---:|---:|---|
| `nql_lpd` | 918 / 27 | 0 / 30 | 0 / 29 | 0 / 29 | 三项干净；依赖含读/写及自身结果表 |
| `nql_me` | 1,796 / 43 | 0 / 28 | 0 / 28 | 0 / 29 | rc=0；3 warnings：DROP、2 个未覆盖依赖 |
| `nql_final` | 19,742 / 308 | 134 / 26 | 134 / 26 | 134 / 26 | 第 3 行 `E_VAR_POS`；preflight 另输出 1 error |
| `vintage_minitor` | 4,662 / 88 | 0 / 28 | 134 / 34 | 134 / 38 | `E_SINK_UNKNOWN`：mail 的 `task`；另 4 warnings |
| `preloan_v5_init` | 4,330 / 39 | 0 / 30 | 0 / 33 | 0 / 36 | 有 `--@sql` 却报 `W_MISSING_ANNOTATION`，见 §6.5 |
| `preloan_v5_cache` | 5,902 / 84 | 134 / 27 | 134 / 25 | 134 / 27 | 第 10 行 `E_VAR_POS`；新式 loop 未能进入后续分析 |
| `user_overdue_status_migration` | 6,671 / 149 | 0 / 31 | 134 / 37 | 134 / 38 | mail `task` error；另 7 warnings |
| `bill_months_performance_part1` | 11,233 / 209 | 0 / 33 | 134 / 43 | 134 / 42 | 3 个 mail `batch` errors；另 8 warnings |
| `vic_billed_and_penalty` | 22,388 / 380 | 0 / 41 | 134 / 60 | 134 / 69 | 11 个 `xlsx` endpoint errors；另 7 warnings |
| `nql_flow`（额外第 10 个） | 9,102 / 123 | 134 / 25 | 134 / 27 | 134 / 26 | 第 20 行 `E_VAR_POS` |

覆盖了委托点名的 9 个模板，并额外测试 `nql_flow`。未覆盖 nodes 目录其余 11 个模板。

### 4.2 性能汇总

| 命令 | 样本数 | rc=0 | 非零 | 平均 ms | 最小/最大 ms |
|---|---:|---:|---:|---:|---:|
| `deps` | 10 | 7 | 3 | 29.9 | 25 / 41 |
| `lint` | 10 | 3 | 7 | 34.2 | 25 / 60 |
| `preflight` | 10 | 3 | 7 | 36.0 | 26 / 69 |
| `doctor` | 3 | 3 | 0 | 25.7 | 25 / 26 |

最大真实模板 `vic_billed_and_penalty`（22,388 B / 380 行）复测：

- `deps` 3 次：37、45、41 ms，全部 rc=0；
- `preflight` 3 次：55、54、41 ms，均因已有 11 errors 以 SIGABRT 退出。

二进制体积 6.60 MB；**未采集 RSS、CPU 占比、并发吞吐、长时间运行或缓存冷热差异**。上述数据也不是纯内核编译耗时：每次都新建进程并经过 wrapper。绝对耗时很低，但不能外推到超大批量、NFS 抖动或高并发场景。

## 5. emit、plan 与错误路径

### 5.1 真实模板 emit

仅写入 `/tmp/vsql_mbt_deep_1216l/`，未覆盖 `FLOW_TEMPLATES`，未执行产物。

| 对象 | 方言/参数 | rc / ms | 观察 |
|---|---|---:|---|
| `nql_lpd` | spark + `--date 20261216` | 0 / 24 | 864 B；无残留 `${...}`；`ds='20261216'`、前一天 `ds='20261215'` |
| `nql_lpd` | postgres + `--date 20261216` | 0 / 25 | 同样 864 B，SHA 前 16 位 `b05bd44a74f23077`，与 Spark 相同 |
| `bill_months_performance_part1` | spark + `--date 20261216` | 0 / 32 | 10,938 B；无残留 `${...}`；12 行 `--@` 注释保留 |
| 同上 | postgres + `--date 20261216` | 0 / 26 | 与 Spark 输出同字节，SHA 前 16 位 `b5db6b84e0146f00` |
| `preloan_v5_cache` | spark / pg + `--date` | 134 / 16、26 | 均为 `E_VAR_POS`，无输出文件 |

说明：

- `nql_lpd` 的日期减法得到明确验证。
- `bill` 中的 `get_months`、`day_add`、`wait_modify`、列表推导等运行期表达式**没有通过真实执行验证**；本次只证明 0.1.2 的 emit 流程在该输入上未报错、产物无 `${...}` 残留。不能据此认定等待函数、月份列表和复杂变量的值符合生产预期。
- `--@sql nql_lpd`、`--@sink ...` 等仍以 `--` 注释形式留在 SQL 中。它们不会作为 Spark SQL 注解执行，但下游若要求“纯 SQL/已剥离元数据”，需由消费方处理。

### 5.2 自包含 loop/日期/sink 夹具

在 `/tmp` 创建 `feature.vsql`：定义 `dt=20261216`、`i=7`，写 `--@loop i in 1..2`、`--@sink hive:dwh.result mode=overwrite`、SELECT 和 `--@endloop`。

- Spark/PG `emit-sql` 均 rc=0、输出 146 B，两方言相同。
- 输出保留 `--@loop`/`--@endloop`，只有一条 SELECT；其中 `${i}` 为变量定义值 `7`，**没有按 1、2 展开成两段**。
- `${run_date-1}`、`{run_month-1&1}` 在 `--date 20261216` 下分别成为 `20261215`、`20261101`。
- 同夹具 `emit-plan` rc=0；plan 能识别静态 loop，但该示例 `segments[0].sinks=[]`，尽管 SQL 文本中有 sink。此现象只作为后续回归线索，尚未对真实模板 plan 全面核查。

源码层面，[USAGE.md](file:///E:/IDEProjects/AI/vsql-mbt/USAGE.md#L34) 写的是 render 阶段“`--@loop` 展开”，而 [core/render.mbt](file:///E:/IDEProjects/AI/vsql-mbt/core/render.mbt#L515-L521) 明确区分普通 `render()` 与“executor/dag layer 显式选择”的 `expand_loops()`；当前 CLI `emit-sql` 调用前者。**这是文档、命令行为与执行器契约需要澄清的差异，不应直接判定 loop 功能完全失效。** 对 Clip 的动态 `SLICES` loop，还需与实际 runner 的并行展开方式联调。

### 5.3 错误路径与退出码

| 用例 | rc | 实测结论 |
|---|---:|---|
| `emit-sql demo --dialect mysql` | 134 | stderr 清楚给出 `E_DIALECT_UNSUPPORTED` 和支持的 `spark, postgres/pg`；随后 `PanicError` |
| `preflight demo --dialect mysql`（0.1.2） | **0** | **未拒绝未知方言**，只输出 full-scan/uncovered-dep warnings |
| `deps /tmp/不存在.vsql` | 134 | 明确输出 `error: cannot read template: ...`，随后 panic |
| 无参数 | 134 | usage 重复出现在 stderr，末尾 `PanicError` |
| `--help` | 134 | 未识别为帮助，等同缺模板；不是友好的 help/exit 0 |
| lenient + 未绑定 `${missing}` | 0 | 占位符原样保留；符合 lenient 设计 |
| 同输入 `lint` | 0 | `W_VAR_UNBOUND` + `W_UNCOVERED_DEP`；warning 不阻断 |
| strict + 未绑定变量 | 134 | 清楚给出 `E_VAR_UNDEFINED`，但以 abort 结束 |
| 未闭合 loop 的 `lint` | 134 | stdout 有 `E_LOOP_UNCLOSED` 和 warnings，stderr 有 `lint: 1 error(s) found` 与 panic |
| 同输入 `preflight` | 134 | 同上，并输出 `sink/transform/dialect` 汇总 |

当前 0.1.3 源码已在 [cli.mbt](file:///E:/IDEProjects/AI/vsql-mbt/adapters/cli/cli.mbt#L149-L157) 为 `preflight` 增加未知方言校验，因此“preflight 接受 mysql”应准确描述为 **p3 的 0.1.2 实测缺陷，0.1.3 源码已有对应修复但尚未部署复测**。

另外，[cli.mbt 顶部注释](file:///E:/IDEProjects/AI/vsql-mbt/adapters/cli/cli.mbt#L19-L20) 和 lint 文档写“error 时 exit non-zero / exit 1”，当前 native `abort` 实际产生 SIGABRT。封装方不能只按普通 `exit 1` 编写重试策略。

## 6. 发现的问题、复现与期望

### 6.1 P0：文件级 `--@after` 阻断 `--@var`（3/10 节点）

**复现：**

```sh
sh vsql.sh deps /mnt/.../nodes/nql_final.vsql
```

文件开头为：

```sql
--@after nql_flow.vsql#1
--@after nql_me.vsql
--@var {
```

实测：

```text
scan error at line 3: [E_VAR_POS] --@var block must appear before any SQL / annotation
PanicError
```

`preloan_v5_cache` 是第 1 行 `--@after`、第 10 行 var；`nql_flow` 是第 18 行 after、第 20 行 var，同样失败。

源码 [core/scan.mbt](file:///E:/IDEProjects/AI/vsql-mbt/core/scan.mbt#L352-L357) 会在已有非 var segment 时拒绝 var；[位置判断](file:///E:/IDEProjects/AI/vsql-mbt/core/scan.mbt#L721-L729)只豁免普通注释和空行，不豁免 `--@after`。

**期望：** 明确文件级依赖声明是否允许置于 var 前。若允许，应把 `--@after` 与普通头注释一样视为 var 前的文件级元数据，并补上述真实布局回归；若不允许，应提供自动定位/迁移检查和更准确的错误提示。此决定会影响大量既有模板，不应由各执行器悄悄改写源文件。

### 6.2 P0：Clip 扩展 sink 与 0.1.2 静态 schema 不兼容（至少 16 处）

实测错误：

| 模板 | 数量 | 示例 |
|---|---:|---|
| `vintage_minitor` | 1 | `--@sink mail:... name=... algo=lzma task=vsql_vintage_mail note="..."` |
| `user_overdue_status_migration` | 1 | mail 的 `task` 被拒 |
| `bill_months_performance_part1` | 3 | mail 的 `batch` 被拒 |
| `vic_billed_and_penalty` | 11 | `--@sink xlsx:vic_email1 ...`，endpoint 不在 `hive|pg|mail|parquet` |

[core/sink_parse.mbt](file:///E:/IDEProjects/AI/vsql-mbt/core/sink_parse.mbt#L125-L132) 对未知参数立即报错，且只允许 mail 的 `mode/algo/name` 中一部分；[endpoint 白名单](file:///E:/IDEProjects/AI/vsql-mbt/core/sink_parse.mbt#L43-L52)不含 `xlsx`。

**期望：** 先区分三种契约：

1. 编译器应识别并保留的通用执行元数据；
2. Clip 执行器自定义、编译器不应拒绝的扩展字段；
3. 真正非法的 sink 配置。

可考虑扩展 schema，或对未知 `k=v` 元数据结构化透传而不是判 error；具体方案需与执行器消费格式一起定。当前首个未知参数就报错，`note/sheet/max_rows` 等后续字段尚未全部暴露，因此实际不兼容范围可能大于 16 个错误计数。**不建议为通过 lint 直接批量删除这些生产邮件/Excel 参数。**

### 6.3 P1：预期诊断错误以 SIGABRT 结束，且 usage/help 不友好

**复现：** 对含 error 的模板执行 `lint` 或 `preflight`，或执行 `--help`。

**影响：**

- Python 得到 `-6`，shell 得到 `134`，容易被调度系统误判为 native crash、节点异常或触发不必要重试；
- stderr 同时出现业务错误、`abort` 重复行和 `PanicError`，噪声较大；
- `--help` 无法使用，无参数也不是常规的“usage + exit 2”。

**期望：** 输入错误、渲染错误和诊断闸门使用明确的普通退出码（建议 usage=2、诊断 error=1、环境/IO=其他非零），不要 abort/panic；提供 `--help`、`--version` 及子命令帮助，并保持 stdout 报告与 stderr 摘要的稳定边界。

### 6.4 P1：0.1.2 `preflight --dialect mysql` 假通过

**复现：** p3 0.1.2 上执行：

```sh
sh vsql.sh preflight examples/demo.vsql --dialect mysql
```

实测 rc=0，仅有 warnings。错误配置可能因此绕过准入门。0.1.3 源码已有显式校验，需发布到 p3 后复测 emit/preflight/lint 三条路径，并增加黑盒回归。

### 6.5 P2：`preloan_v5_init` 的 `W_MISSING_ANNOTATION` 是误报

原文第 6 行明确有 `--@sql preloan_v5_init`，但 lint 仍称“no vsql annotations ... treated as plain SQL”。

[analyze/lint.mbt](file:///E:/IDEProjects/AI/vsql-mbt/analyze/lint.mbt#L319-L331) 的 `none` 检查包含 vars/checks/includes/saves/loops/afters/transforms/sinks/dialects，却没有统计 SQL segments。

**期望：** 将 `--@sql` 段纳入“存在注解”的判断并补回归；同时更新提示中漏掉的 `--@after/--@sink` 等注解列表。该 warning 本身不改变 rc，但会降低告警可信度。

### 6.6 P2：依赖/分区 warning 需要基线与分级，而不是和 error 混在一起

`nql_me`、`vintage_minitor`、`user_overdue_status_migration`、`bill`、`billed` 出现较多：

- `W_UNCOVERED_DEP`：真实模板的 `--@after` 链与 SQL 读依赖未完全对齐，或分析器无法理解动态/CTE/多段关系；
- `W_FULL_TABLE_SCAN`：包括结果表 `SELECT *` 邮件导出等未必需要分区过滤的语句；
- `W_DANGEROUS`：`DROP TABLE IF EXISTS` 等可能是受控初始化流程。

这些 warning 不阻断 rc，但会淹没真正问题。建议支持基线文件、按语句/表/规则忽略、区分“导出查询”和“主加工读取”，并在 CI 中分别统计 error/warning 趋势。本次未逐条判定所有 warning 是真风险还是误报。

## 7. 发布包与版本/文档

### 7.1 实测发布包内容

本机 `out/vsql-cli-0.1.2-linux.zip`（2,352,850 B）只含：

```text
cli.exe
cli.js
package.json
README-DEPLOY.md
examples/demo.vsql
```

没有 `ld-musl-x86_64.so.1`、`vsql.sh`、`manifest.json` 或 SHA256 文件。p3 部署目录也实测 `manifest.json exists=False`；本地 `vsql_p3_targets_1216d.json` 同样只列 7 个部署目标、未包含 manifest，因此它没有随 zip 部署。`p3_vsql_verify_1216i` 的 SHA 校验使用此前生成器中的期望值，不是包内 manifest。

[scripts/pack.py](file:///E:/IDEProjects/AI/vsql-mbt/scripts/pack.py#L120-L129) 的 Linux ZIP 逻辑同样只写上述五项；[README_LINUX 示例](file:///E:/IDEProjects/AI/vsql-mbt/scripts/pack.py#L39-L69)直接执行 `./cli.exe`，并写“任何一步失败说明环境不完整”的 `./cli.exe && ./cli.js`，不适用于无 musl、无 Node 的 CentOS 7。

**建议（P1）：**

- 提供真正面向 glibc 2.17 的自包含包：优先全静态二进制；若仍用 musl 动态方案，必须把 loader/libc、`vsql.sh`、可执行位和 `manifest.json` 一起打包。
- 安装文档按 OS 分支：CentOS 7 使用 `sh vsql.sh doctor`；有 Node 时才使用 `cli.js`；不要要求目标机同时有 `cli.js` 才能完成 musl 包自检。
- 打包后在干净 CentOS 7 账号/目录做“解压 → 校验 SHA → doctor → demo emit”验收，而不只在 Alpine 或构建机验证。
- 发布包写入版本、目标平台、构建 commit 和依赖说明；统一 `moon.mod`/`CLI_VERSION`/README 已发布版本的检查。

[scripts/build-musl-static.sh](file:///E:/IDEProjects/AI/vsql-mbt/scripts/build-musl-static.sh) 和实验性 workflow 已存在，但本次没有构建或验证全静态产物，不能声称静态方案已通。

## 8. PG 边界与 Python 3.6 接入建议

### 8.1 PG 只读补充结果

任务 `p3_vsql_deep_pg_py_1216o` 实测：

- `current_setting`：server 17.5、server/client UTF8、`TimeZone=Asia/Jakarta`；
- `public.vic_p3_tasks` 在 `pg_tables` 中可见；
- `information_schema.columns` 中 `value/state/worker_id/result/last_error` 5 个关键列匹配到 4 个（查询只统计数量，未逐列判定缺哪一个）；
- 对 `vic_p3_tasks` 做了 `GROUP BY state` 聚合计数，未读取任务正文、业务样本或敏感字段；
- 全程 `SELECT`，最后 rollback/close，未执行 DDL/DML。

DSN 由既有 `pg_config.py` 调用 `vault.pg_dsn()` 获取，报告只保留数据库版本和状态计数，没有密码。

### 8.2 CLI 与数据库的边界

`emit-sql/emit-plan/deps/lint/preflight/doctor` 是**纯文本编译/诊断入口，本身不连接 PostgreSQL、Hive 或 Spark**。本次 PG 连接来自独立测试 harness（Python + `psycopg2` + vault），不是 CLI 行为。

建议生产衔接方式：

```text
现有模板/变量/调度上下文
  → Python 或 runner 调 vsql.sh 做 emit/plan/deps/lint/preflight
  → 检查 returncode、stdout/stderr、输出文件和告警基线
  → 既有执行器处理变量/run 函数/loop/sink，并提交 Spark 或写 PG
```

不要让 CLI 直接承担任务队列消费、邮件发送、xlsx 打包或数据库写入。Clip 的 `task/batch/sheet` 等参数若由执行器消费，应在 plan 中结构化保留，或明确作为扩展元数据透传。

### 8.3 Python 3.6 调用示例（建议，未作为完整生产封装上线）

以下风格兼容 Python 3.6；示例只做编译，不执行 SQL：

```python
# -*- coding: utf-8 -*-
import os
import subprocess

BASE = "/mnt/bdap/nabops_victorchen/AAAAA/vsql_mbt"
template = "/mnt/.../nodes/nql_lpd.vsql"

env = os.environ.copy()
# CentOS 7 通常没有 C.UTF-8；不要强行设置它。
# 如业务需要中文，先确认 locale -a，或保持现有 UTF-8 运行环境。

p = subprocess.Popen(
    ["sh", "vsql.sh", "preflight", template, "--dialect", "spark"],
    cwd=BASE,
    env=env,
    stdout=subprocess.PIPE,
    stderr=subprocess.PIPE,
)
out, err = p.communicate(timeout=60)
stdout = out.decode("utf-8", "replace")
stderr = err.decode("utf-8", "replace")

if p.returncode != 0:
    # -6/134 在当前 0.1.2 的诊断 error 中也会出现；
    # 先保留 stdout 中的具体 E: 行，不要直接按“进程崩溃”重试。
    raise RuntimeError("vsql rc=%s\n%s\n%s" % (p.returncode, stdout[-4000:], stderr[-2000:]))
```

注意事项：

- 使用参数数组，避免模板路径中的空格和 shell 注入；`cwd=BASE` 或使用 wrapper 绝对路径。
- 给 `communicate(timeout=...)` 设置超时；当前 wrapper 最后 `exec` 到 CLI，直接启动 `sh` 比再套一层 `shell=True` 更容易控制进程。
- 同时收集 stdout 和 stderr：lint/preflight 的报告在 stdout，abort/panic 摘要在 stderr；错误时 stdout 仍可能包含最重要的 `E:行号`。
- 中文按 UTF-8 解码并使用 `replace`，同时保留原始字节或截断文件以便排查编码。实测强制 `LC_ALL=C.UTF-8` 会出现 `setlocale: cannot change locale` 警告；**去掉该设置后再验证 locale**，不要把警告误判为模板中文错误。
- Python 3.6 没有 `subprocess.run(capture_output=True, text=True)` 等较新接口，示例使用 `Popen.communicate`。
- 当前错误闸门会 abort，调用方应先解析诊断码，再决定“模板失败不重试”还是“真正的进程/环境异常可重试”。

## 9. 优化建议（按优先级）

### P0：生产准入前必须决策/解除

1. **解决 `@after` 位于 `@var` 前导致的 `E_VAR_POS`**：涉及 3 个真实节点，阻断 deps/lint/preflight/emit。
2. **对齐 sink 契约**：至少 16 处 `xlsx/task/batch` 等声明被拒；明确编译器通用 schema 与 Clip 扩展字段，不能靠删除生产元数据绕过。
3. **重新部署包含未知方言 preflight 修复的 0.1.3（或更新版本）并实测**；在升级前，0.1.2 的 preflight 不能单独作为方言配置闸门。

### P1：集成与发布体验

1. 用普通退出码替代预期错误的 abort/panic；提供 `--help`/`--version`，稳定 stdout/stderr 契约。
2. 发布自包含、可校验、在 CentOS 7 干净目录验收的 Linux 包；补 loader/wrapper/manifest，修正 README 中不适用的直接执行命令。
3. 澄清 `emit-sql` 与 loop 展开/动态 loop 的边界，并让文档与实现一致；与 Clip runner 的 `SLICES/MONS` 并行语义做端到端联调。
4. 给 Python/runner 提供稳定的 JSON 诊断或至少“错误码 + 行号 + 普通退出码”，避免从自然语言和 panic 文本中解析状态。

### P2：可维护性与增强

1. 修复 `--@sql` 已存在却报 `W_MISSING_ANNOTATION` 的误报，补真实模板布局 golden。
2. 增加 warning 基线/忽略规则，区分预期 DROP、邮件导出全扫、未覆盖依赖与主加工风险。
3. 增加版本一致性测试（`moon.mod`、`CLI_VERSION`、发布说明、ZIP 内 VERSION）。
4. 建立固定性能基准：大模板、多模板循环、并发、NFS 冷读、RSS 与超时；当前仅有顺序小样本。
5. 对真实模板做 plan 字段完整性检查，特别是 loop 内 sink、外部片段和动态变量，不把本次单个夹具的 `sinks=[]` 直接推广到全部模板。

## 10. 适用边界与未测项

本次结论仅适用于上述 p3 目录中的 **0.1.2 Linux CLI** 和被读取的模板版本。以下项目未实测或未承诺：

- 未执行任何 Spark/Hive SQL，未验证查询结果、字段、数据量、分区写入或业务口径；Spark/PG emit 成功不等于目标方言可直接执行。
- 未写 PG，未建 schema/触发器，未验证 scenario4 的 `meta.code_tasks` 执行器，也未消费/修改 `vic_p3_tasks` 任务。
- 未接入或验证 Clip 邮件、xlsx 分片、`pack.mail`、Superset、runner 调度、重试和并行 loop；邮件相关结论仅来自 sink 静态诊断。
- 未构建、部署或复测当前 HEAD 的 0.1.3 二进制；未运行当前仓库完整 `moon test`，也未验证 GitHub Actions、mooncakes 发布或其他平台。
- 未验证 Node/JS 路径（p3 无 Node）、全静态 musl 构建、Alpine、其他 glibc 版本或 macOS/Windows。
- 未覆盖全部 stat2027 模板；未对所有真实模板跑 `emit-plan/graph/dialect-diff/run`，未测试 `--@include` 外部片段、`--@save` 实际写入和 SQLite `@run`。
- 未做并发、长时间 soak、内存占用和大规模目录基准；未对 emit SQL 与生产渲染结果做逐字/语义 diff。
- p2 回传链路出现过快照延迟，期间按既有流程短暂停止 `p0_clip`、执行一次 `p0_sync --once`，随后已恢复 `p0_clip` 常驻；这属于测试通道操作，不是 vsql CLI 行为。

## 11. 本次实测与建议的区分

**已实测：** 上述 rc、耗时、输出片段、文件大小、PG 查询、Python 3.6 子进程、ZIP 内容、版本字符串和任务名。

**仅源码核查：** 0.1.3 的 preflight 方言校验、`E_VAR_POS` 判断、sink 参数白名单、`--@sql` 未计入 missing-annotation、loop 普通 render 与 `expand_loops()` 的差异、打包脚本逻辑。

**仅建议/待验证：** sink 扩展 schema 的具体设计、退出码数值、warning 基线方案、自包含包实现、生产 runner 衔接方式、并发与性能外推、复杂变量的业务正确性。
