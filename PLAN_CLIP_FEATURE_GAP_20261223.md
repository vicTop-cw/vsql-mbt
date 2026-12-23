# PLAN_CLIP_FEATURE_GAP_20261223.md — vsql-mbt 对照 clip vkit 的特性差距计划

> 状态：**活跃计划**——按优先级逐条推进，每完成一条回写「已完成」标记。
> 依据：`D:\work\clip\source\vkit`（Scala 2.11 + Spark 2.4.3 的 vkit 工具库）对照
> vsql-mbt 现状（注解 DSL + 判定内核 + CLI，js/native 双后端，零第三方依赖）。
> 纪律：vsql-mbt 是**编译期前端**（no executor, no database connections）——clip vkit 是
> **运行期库**（SparkSession/JDBC/重试）。差距计划只汲取**编译期可落地**的特性，
> 运行期执行（真连库/真重试/真 Spark）不越 vsql-mbt 边界（见 AGENTS.md「已知边界」）。

## 0. 两侧定位（先划清边界，防漂移）

| | clip vkit（D:\work\clip\source\vkit） | vsql-mbt（本仓） |
|---|---|---|
| 语言/运行时 | Scala 2.11 + Spark 2.4.3（JDK 8） | MoonBit（js/native 双后端） |
| 定位 | **运行期库**：SparkSession/JDBC/检查点/重试/压缩 | **编译期前端**：注解 DSL → plan/SQL，no executor |
| 依赖 | Spark/Hadoop（provided）+ PG/MySQL 驱动 | 零第三方（core 包纯净） |
| 凭据 | EnvConf（SparkConf/env，jar 内不落凭据） | project.yaml credential_refs（env:/file:，P5-4） |
| 产出 | DataFrame（真执行） | plan.json/plan.db/目标方言 SQL（不执行） |

**汲取原则**：clip 的**声明/检查/渲染语义**可落到 vsql-mbt 编译期；clip 的**执行语义**
（Spark 真跑、JDBC 真连、Thread.sleep 真重试）不落地——vsql-mbt 只产「执行就绪产物」，
真执行由下游 runtime（pyspark 薄运行时/jvm-runtime，W8 后续）承担。

## 1. clip vkit 特性清单（摸底读数）

| clip 模块 | 特性 | vsql-mbt 现状 |
|---|---|---|
| `sql/SqlParser.scala` | 轻量 SQL 结构抽取：reads/writes/ctes/dynamic（剥注释+字符串字面量；CTE 名不当物理表；`{var}`/`${var}` 动态表名标 dynamic=true；写入目标从 reads 剔除） | **已有**：analyze/deps.mbt（extract_deps，R266/R267 美元引用/CTE/分区收敛）——**但缺 dynamic 表名标记** |
| `sql/SqlRender.scala` | 变量替换：`{run_date}`/`{run_date_std}`/`{run_date±N}`/`${run_date}`/`{biz}`；未知变量**原样保留**（不半成品）；run_date 缺省 T-1 | **已有**：core/datefmt.mbt + render（{run_date±N}/$X/裸标识符裁定，R261/R265）——**但缺 `_std` 后缀形态与「未知变量原样保留」显式对账** |
| `sql/Checker.scala` | 检查模式 5 种：PartitionOnly/NonEmpty/MinRows/**PartitionGrowth**（当日分区行数>前日）/Custom；Retry（interval+times）；preCheck/postCheck；failFast | **部分**：@check 判据 7 类（command/file/http/metric/file-content/command-exists/json-path）——**缺 PartitionGrowth 语义与「依赖就绪检查」的 plan 期声明** |
| `sql/SqlRunner.scala` | 带检查点执行：渲染→抽取依赖→逐表重试检查→执行→产出校验；failFast 抛异常/告警 | **不落地**（运行期）——但 **plan 期可声明「依赖就绪门 + 产出校验门」的元数据** |
| `impl/CompressProtocol.scala` | 压缩/还原协议：xh=0 根 meta（ALGO/ENC/N/ORIG/ORIG_SIZE/COMP_SIZE/ROWS）；xh=1..N base64 切片；多文件链（FILES/NEXTH）；与 Python pack 完全一致 | **无**——vsql-mbt 无数据搬运语义（**明确不汲取**：运行期数据协议，越编译期边界） |
| `impl/DataFrameApi.scala` | insert（Hive 分区写）/push（PG JDBC）/compress/toCsv/selectEx；SaveMode 4 态（overwrite/append/ignore/error） | **部分**：@save/@sink 注解（S9）——**缺 SaveMode 4 态显式声明**（现 @save 无 mode 语义？） |
| `conf/EnvConf.scala` | 连接配置：SparkConf 优先→env（VKIT_PG_URL/USER/PASS/DRIVER）；MissingConfigException 点名缺失项 | **已有**：project.yaml credential_refs（env:/file:，P5-4）+ E_RUN_CONFIG fail-closed——**但缺「缺失配置点名」的友好报错** |
| `PyApi.scala` + `python/vkit.py` | PySpark 薄封装（Java 类型门面，避 py4j 集合坑）；兼容 py2.7/py3 | **无**——vsql-mbt 是 MoonBit（**明确不汲取**：Python 封装越界；W8 pyspark 薄运行时是下游 runtime 职责） |
| `implicits/package.scala` | 隐式语法糖（df.push/df.compress/sql.render/sql.deps/sql.runSql） | **不落地**（MoonBit 无 Scala 隐式；扩展方法另论） |

## 2. 差距特性（编译期可落地，按优先级）

### G1 · dynamic 表名标记（高优先，clip SqlParser 对账）

- **clip 语义**：`{var}`/`${var}` 动态表名**不猜**，标 `dynamic=true`（SqlParser.SqlRefs）。
- **vsql-mbt 现状**：analyze/deps.mbt 对动态表名（`${dt}` 替换后）按替换结果抽边——**替换前**
  的动态表名未显式标记「这是动态的，依赖图可能不完整」。
- **落地**：deps 报告补 `dynamic_reads : Array[String]`（替换前的 `{X}`/`${X}` 表名位清单），
  lint 补 `W_DYNAMIC_TABLE`（动态表名⇒依赖图可能漏边，提示人工核对）。
- **边界**：纯编译期文本分析，不执行不连库。
- **✅ 已完成（2026-12-23，提交 f64e05a + R275 增强 1db78ea）**：`DepStmt.dynamic_reads` 落地——
  FROM/JOIN 后 `{X}`/`${X}` 占位探测（不进 reads 避免幽灵边，修复静默丢失）+ `render_deps_text`
  dynamic_table 行 + lint `W_DYNAMIC_TABLE` warning。R275 增强：`dynamic_placeholder_of` 统一函数
  （整段表表达式，前缀与内嵌 `dwd.t_${X}` 同一口径）。5 例 deps 测试 + 2 例 lint 测试。
  门禁 js 542/542 + native 全绿。实测 `{dt_tbl}`/`${part_tbl}`/JOIN 混合均点名，固定表名仍正常 read。

### G2 · PartitionGrowth 依赖就绪门（中优先，clip Checker 语义）

- **clip 语义**：CheckMode.PartitionGrowth——「当日分区行数必须大于前一日分区行数」
  （ds 全量分区的关键校验，防「分区存在但空」的假就绪）。
- **vsql-mbt 现状**：@check 有 metric 判据（阈值比较），但**无「分区日增」这一特定语义**；
  @depgate 有 need=/resgate（依赖门），但无 growth 维度。
- **落地**：@depgate 补 `growth=<col>` 维度（plan 期声明「该依赖表须日增」，产 plan.db 的
  depgate 行带 growth 标记，下游 runtime 执行真校验）；lint/preflight 识别 growth 声明。
- **边界**：plan 期**声明**语义，真行数比较由下游 runtime 做（vsql-mbt 不连库）。
- **✅ 已完成（2026-12-23，提交 0f902f3）**：`@depgate growth=<col>` 维度落地——is_known_key
  白名单 + 解析分支（空值拒 E_CHECK_PARAM）+ opts 构造（need 后 canonical 序）。实测
  emit-plan checks opts `{"need":"ods.t1","growth":"dt"}` + emit-plan-db SQL checks INSERT 携带。
  3 例测试（growth opts/空值拒/非 dep 模式 resgate 也收）。门禁 js 540/540 + native 全绿。

### G3 · SaveMode 4 态显式声明（中优先，clip DataFrameApi 对账）

- **clip 语义**：SaveMode 4 态（overwrite/append/ignore/error），mode 非法即 IllegalArgumentException。
- **vsql-mbt 现状**：@save/@sink 注解（S9）——需核对是否有 mode 语义（INSERT OVERWRITE vs
  INSERT INTO 的方言差异，vsql-mbt 已有 PG 改写 R260+）。
- **落地**：@save/@sink 补 `mode=overwrite|append|ignore|error`（plan 期声明写模式，
  目标方言 SQL 按 mode 渲染——overwrite→INSERT OVERWRITE、append→INSERT INTO）；
  mode 非法 fail-closed（E_SAVE_MODE）。
- **边界**：纯渲染期，真写表由下游 runtime 做。
- **✅ 已完成（2026-12-23，提交 a729602）**：`SaveSpec.mode` 字段 + `is_valid_save_mode` 白名单
  校验 + scan.mbt `@save path mode=<m>` 尾部 token 解析（非法 mode fail-closed E_SAVE_MODE，
  与引号路径形态组合）+ emit/plan.mbt saves JSON 序列化补 mode。5 例测试（mode append/默认
  overwrite 存量兼容/非法拒/引号组合/白名单）+ 金样 106/121 saves 补 mode:overwrite + CRLF→LF
  行尾对齐。门禁 js 548/548 + native 561/561 全绿。实测 mode=append 进 plan.json saves。

### G4 · run_date_std 后缀形态 + 未知变量原样保留对账（低优先，clip SqlRender 对账）

- **clip 语义**：`{run_date_std}`（yyyy-MM-dd 形态）与 `{run_date}`（yyyyMMdd）并存；
  未知变量**原样保留**（避免把 SQL 改成半成品）。
- **vsql-mbt 现状**：datefmt 有 {run_date±N}，需核对 `_std` 形态与「未知变量原样保留」
  是否已显式（R265 裁定裸标识符 {X} 不计渲染引用——相关但需对账）。
- **落地**：datefmt 补 `{run_date_std}`/`{run_date_std±N}`（标准日期形态）；lint 对账
  「未知变量原样保留」语义（已有 R261/R265 裁定，补显式测试对账 clip 语义）。
- **边界**：纯日期计算，不执行。
- **✅ 已完成（2026-12-23，提交 f3afde2）**：**对账验证非新功能**——`_std` 形态已完整支持
  （take_std + fmt_date 输出 yyyy-MM-dd）。实测 `run_date_std`→`2026-11-28` / `run_date`→`20261128` /
  `{unknown_var}` 原样保留（clip SqlRender「未知一律原样保留」语义）。2 例对账测试（run_date_std
  vs run_date 双形态同源 + looks_like_date_expr run_date_std 族白名单）；未知变量透传已有测试
  （core_test substitute undefined var passes through 双 ctx）对齐 clip。门禁 js 550/550 全绿。

### G5 · 缺失配置点名报错（低优先，clip EnvConf 对账）

- **clip 语义**：MissingConfigException 点名**所有**缺失项（不首个即停）。
- **vsql-mbt 现状**：credential_refs E_RUN_CONFIG fail-closed——需核对报错是否点名全部缺失。
- **落地**：credential_refs / project.yaml 校验报错补「一次点名全部缺失项」（与 contract.validate
  「返回全部断链问题」同口径，P5 已有先例）。
- **边界**：纯校验报错，不连库。
- **✅ 已完成（2026-12-23，提交 dae3409）**：`parse_config` 加 `cfg_problems` 收集器——
  credential_refs 校验首停改收集（多凭据配置全错时一次点名全部，clip MissingConfigException
  「点名所有缺失项」+ contract.validate「返回全部断链问题」同口径）+ `cfg_join_problems` join 报
  （计数头「N credential ref problem(s)」+ 逐条换行点名）。非法 ref 收集报全但不进
  credential_refs（fail-closed 语义保持）。结构性错误（malformed line/空值）仍首停（YAML 解析
  中断后续不可信）。4 例测试（多缺失报全/单缺失/合法全收/非法不消费）。门禁 js 554/554 +
  native 567/567 全绿。实测 2 处问题一次报全（pg_ref + mysql_ref 全点名）。

## 3. 明确不汲取（范围纪律，防漂移）

- ❌ **CompressProtocol 压缩/还原协议**——运行期数据搬运（xh/meta/base64 切片），越编译期边界。
- ❌ **PyApi/python 薄封装**——Python 封装越 MoonBit 界；W8 pyspark 薄运行时是下游 runtime 职责。
- ❌ **implicits 隐式语法糖**——MoonBit 无 Scala 隐式；扩展方法另论（非本期）。
- ❌ **SqlRunner 真执行/真重试（Thread.sleep）**——运行期语义；vsql-mbt 只产「执行就绪产物」，
  G2 的 growth 门是 plan 期**声明**，真校验由下游 runtime 做。
- ❌ **真连库（JDBC/SparkSession/Hive）**——vsql-mbt 已知边界「no executor, no database connections」。

## 4. 推进节奏（委派 deveco）

| 批次 | 特性 | 验收 |
|---|---|---|
| 第 1 批 | G1 dynamic 表名标记 | deps 报告补 dynamic_reads + lint W_DYNAMIC_TABLE + 测试 + js/native 全绿 |
| 第 2 批 | G2 PartitionGrowth 依赖门 | @depgate growth= 维度 + plan.db depgate 行带 growth + lint/preflight 识别 |
| 第 3 批 | G3 SaveMode 4 态 | @save/@sink mode= + 方言渲染 + E_SAVE_MODE fail-closed |
| 第 4 批 | G4 run_date_std + 未知变量对账 | datefmt _std 形态 + lint 显式对账测试 |
| 第 5 批 | G5 缺失配置点名 | credential_refs/project.yaml 报错点名全部缺失（contract.validate 同口径） |

**每批完成回写本文件**（勾选 + 读数），不一次铺开——范围纪律是本仓立身之本。
委派形态：任务池建单（T0r23 族）→ deveco 经 actus 通道逐批认领（P5 已打通）。

## 5. 与既有计划的关系

- **PLAN_ALIGN_CLIP_20261129.md**：已对齐 clip 的 check-spec 解析（depgate/resgate 归一）——
  本计划是其**特性面延伸**（G1-G5 是 ALIGN_CLIP 未覆盖的 clip 语义）。
- **PLAN_DAG_MODES_20261201.md**：W5-W8 主干（已全清）——本计划 G2 的 growth 门与 W8 的
  @run 家族方言化互补（growth 是 plan 期声明，@run 是运行期方言选择）。
- **P4 明确不做清单**（ROADMAP-2026-12.md）：本计划 §3 不汲取清单与 P4 一致（不越边界）。