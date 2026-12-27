# vsql 语法规范

> 本文件是 vsql 语法的**唯一真源**。三方实现(Clip = 生产执行实现;vools = Python 参考实现;vsql-mbt = 编译前端 + jvm-runtime 载体)的语法判定一律以本文为准,不得各自复制或派生定义。任何一方修改语法,必须先改本文、三方齐动。
> 共享金样语料真源:`vsql-mbt/tests/golden/`(单文件 `100–327`、工程级 `project/301–336`)。
> 职责边界:三方中只有 Clip 与 vools 实现执行;vsql-mbt 为纯静态分析与 emit(**零执行、零数据库连接**)。

---

## 1. 总则

| 项 | 规则 |
|---|---|
| 输入 | 一个工程目录:`project.yaml` + `**/*.vsql` |
| 输出 | `plan.json`(唯一交换契约)+ 可选 `plan.db`(同内容 sqlite 视图)+ 目标方言 SQL + workflow |
| 注解形态 | 行首 `--@<名> [参数…]`,行注释语法,与 SQL 共存于同一文件 |
| 未知注解 | `--@x` 一律**原样透传**(进段正文),解析不报错;lint 亦无告警(拼写防呆暂缺) |
| 终结符 | 块统一以 `--}` 收尾(`@var{` / `@block` / `@loop`);`--@endloop` 作为 loop 收尾的兼容形态保留 |
| 方言注册表 | `spark` / `pg` 由运行环境直接提供;`sqlite` / `mysql` / `oracle` 等由 `dialects:` 配置(发现顺序:`--config` > `project.yaml` > `~/.vsql/config.yaml`)。名字归一:`sparksql→spark`、`postgres|postgresql→pg` |

---

## 2. 占位符与转义

| 写法 | 语义 |
|---|---|
| `${X}` | 变量占位符(canonical 形态) |
| `$${X}` | 字面 `${X}`(转义,不替换) |
| `$$` | 字面 `$` |
| `{{X}}` | 字面 `{X}`(纯标识符内容:剥一层花括号,不替换) |
| `{{a${X}}}` | 双括号保留、内部 `${X}` 照常替换 → `{{a2026-11-28}}`(混合嵌套) |
| `{{$X}}` | `{{$X}}`(不带花括号的 `$X` 形态保字面) |

规则:

1. 替换只发生在渲染期,替换集合由 §3 双上下文模型决定。
2. 无配对 `}}` / 孤立 `}}` / 未终止 `${` 保持字面量。
3. 渲染产物中不得残留未转义的 `{名}` 占位符。

---

## 3. 双上下文渲染模型

| 上下文 | 建立方 | 内容 | 渲染器行为 |
|---|---|---|---|
| `base_ctx` | 执行器侧注入 | 运行时变量(如 `run_date`) | **不消费、不校验**;未绑定的 `${X}` 原样透传 |
| `flow_ctx` | `--@var` 区域 | 渲染态命名空间 | `${X}` ∈ flow_ctx → 本次渲染替换 |

1. `${X}` 的可替换集合 = `flow_ctx`;`X ∉ flow_ctx` → 原样保持,由 lint 出 `W_VAR_UNBOUND` 提示拼写风险。
2. `flow_ctx` 的变量来源:
   - 定义:`NAME <- '字面量'` / `NAME <- 表达式`;
   - 文件:`NAME <~ 'path' [KEY="v"]`(文件变量延迟到段渲染,能取循环当前值);
   - **引用绑定**:`run_date <- run_date` —— 右值先查 `flow_ctx`(已定义变量),再查 `base_ctx`;命中即写入 `flow_ctx`,本次渲染生效。
3. 可见性链:`flow_ctx` 内后面的定义可用前面的;循环变量(§4.2)渲染期注入 `flow_ctx`。
4. `@run` 家族(含 `<~` 文件形态)在 bind 期执行求值;`@run` 无方言后缀走配置 `dialects.default`,缺省 `sqlite`。

> mbt 实现对本模型的落地状态见 `PLAN_DUAL_CTX_20261203.md`(T15.2)。

### 3.1 两阶段渲染(上层 lenient / 执行层 strict)

| 层 | 典型载体 | 未绑定普通变量 | 日期占位符 |
|---|---|---|---|
| **上层渲染层**(预生成模板项目) | vsql-mbt build/emit | **放过**:原样保留,不报错 | 调用方给了 base 日期(`--date`)且可算 → 算掉;否则原样下沉 |
| **执行层**(真正出数) | Clip `tasks_worker.exec_vsql` | **严格**:报 `E_VAR_UNDEFINED` | **必须**有 `run_date <- run_date` 显式绑定,本层把日期全部渲染完再交给引擎 |

- 渲染模式由调用方选择(`--render-mode lenient|strict`,默认 lenient);strict/lenient 是按调用层选择的渲染模式,不是全局放宽。
- 同一份模板可被多次渲染:上层只替换已确定的变量,剩余占位符留给下层;下层补充后可再次渲染。
- 日期表达式(formatEx 兼容子集,非新造语法):
  - 基础变量:`run_date`/`run_date_std`、`run_day`/`run_day_std`、`run_week_begin[_std]`/`run_week_end[_std]`、`run_month_begin[_std]`/`run_month_end[_std]`(compact `yyyyMMdd` / standard `yyyy-MM-dd`)。
  - 单日期:`run_(week|month)(_begin|_end)?(_std)?([+-]N)?(&K)?`(周 w∈1..7 周一=1,月 d∈1..31 超月末截断,`_begin`/`_end` 强制对齐);`run_(date|day)(_std)?([+-]N)?`——date/day 系**不支持** `_begin`/`_end` 与 `&K` 截断组,带之报 `E_DATE_EXPR`。
  - 日期列表:`run_(days|weeks|months)(_std)?([<>]N)(&K)?`;`>` 向未来、`<` 向过去;结果含基准日,单引号包裹、中文逗号连接。
  - 非法 w/d(0、8、32 等)报表达式错误,不静默降级;lenient 下非法/无 base 的日期表达式原样保留。
  - 值域:`yyyyMMdd` / `yyyy-MM-dd` 的年份域与基准日同口径(1..9999),**算出的日期**(而非只有字面量偏移/计数)越域即非法——`${run_date+2147483647}`、`${run_month-24313}`、`${run_month+100000}` 报表达式错误(lenient 原样保留、strict `E_DATE_EXPR`);列表整体越域(`run_days>2147483647`)同样立即判非法。
- 执行层强制:使用 `run_date*` 表达式的模板必须显式 `run_date <- run_date ;`(strict 报 `E_DATE_UNBOUND`;lenient 仅 lint 出 `W_DATE_WITHOUT_BIND`)。

---

## 4. 注解

> 段修饰符(`@check` / `@sql` / `@save` / `@depgate` / `@resgate` / `@transform` / `@sink` / `@dialect`)只作用于紧随其后的那一段 SQL,用完即清空。

### 4.1 `--@var` — 变量定义

块式(置顶、文件内至多一个):

```sql
--@var {
  dt <- '2026-11-28' ;
  run_date <- run_date ;
  src <~ 'vars/base.sql' ;
  ids <- @run 'select id from t' ;
--}
```

- 条目**必带 `;`**,块以 `--}` 收尾;支持内联形态 `--@var { A <- 'x' ; }`。vsql-mbt 另接受省略 `;` 的宽容超集(三方交集以本条为准)。
- 行式 `--@var a 1` 为兼容形态(打弃用标记)。
- 定义形式:字面量 / 表达式(bind 期求值:命名空间 `run_date`、`get_months/get_days/get_weeks`、`vDF/vPg` + 本条目之前已定义的变量;`list/tuple/set` → `,` 拼接、`None` → 空串、其余 `str()`)/ `<~` 文件 / `@run` 家族取值。
- `@run` 家族:置于条目右值,**无括号**:`NAME <- @run 'sql'`(走 `dialects.default`,缺省 sqlite)/ `NAME <- @run_pg 'sql'` / `NAME <- @run_mysql 'sql'` / `NAME <- @run_oracle 'sql'` / `NAME <- @run_spark 'sql'`。取值规则:select/with 白名单、单列、limit 1000、多行 `,` 拼接、NULL 跳过、0 行空串。未知方言后缀 → `E_RUN_DIALECT`。
- 错误码:`E_VAR_POS`(不在置顶)/ `E_VAR_DUP`(多块)/ `E_VAR_BLOCK_UNCLOSED`(块未收尾)/ `E_VAR_MISSING`(缺值)/ `E_VAR_NAME`(名非法)/ `E_VAR_ENTRY`(条目非法)/ `E_VAR_REDEFINE`(重定义)。

### 4.2 `--@loop` — 循环

canonical(paren 形态):

```sql
--@loop [名](<VAR>[, '<sep>']) [parallel_work_id="…"] {
  … ${VAR} …
--}
```

- 名可省 → 自动名 `loopN`(文件内第 N 个 loop);`sep` 缺省 `,`。
- 循环变量 `VAR` 渲染期注入 `flow_ctx`。
- `mode`:字面量范围可解且实例数 ≤ 100 → `static`(编译期逐迭代展开);否则 `dynamic`(图上 1 个 loop 节点 + 实例数;动态实例 ≤ 5000)。
- `parallel_work_id` 可省 ≡ `''` = 并行;非空 = 全部迭代钉该 id 串行(纯调度属性,不改图)。未知头部参数 → `E_LOOP_PARAM`。
- range 形态 `--@loop <名> in A..B` 为 **vsql-mbt 私有扩展**(非三方规范),仅 mbt 支持。
- 错误码:`E_LOOP_SYNTAX`(双形态文案)/ `E_LOOP_NAME` / `E_LOOP_RANGE`(range)/ `E_LOOP_NESTED`(不嵌套)/ `E_LOOP_UNCLOSED`(未收尾)/ `E_LOOP_DANGLING`(悬挂引用)/ `E_LOOP_LIMIT`(> 5000)/ `E_LOOP_PARAM`。

### 4.3 `--@check` — 闸门

模式:`meta` / `assert` / `tb` / `result`;`legacy` 三元组(`target op expected`)兼容保留(不额外告警)。未识别 mode 头 → `legacy` 判定。
- 错误码:`E_CHECK_CONFLICT`(模式冲突)/ `E_CHECK_PARAM`(参数缺失或非法)/ `E_CHECK_INT`(期望值非整数)。

### 4.4 `--@depgate` / `--@resgate`

- `--@depgate [result=off]`:依赖表新鲜度闸门。
- `--@resgate [max=N|min=N]`:结果行数闸门。

### 4.5 `--@sql` — 段命名

```sql
--@sql <名>
```

- 名 = 合法标识符,文件内唯一;错误码:`E_SQL_EMPTY`(缺名)/ `E_SQL_NAME`(名非法)/ `E_SQL_DUP`(重复,lint)。
- **纯段命名**,不做片段内联;片段内联走 `--@include`(§4.6)。

### 4.6 `--@include` — 片段内联

```sql
--@include <path>
```

- render 期经 `resolve_fragment` 读入片段内容并做变量替换;不兼任段名。
- 错误码:`E_INCLUDE_EMPTY` / `E_SQL_NO_FILE`。

### 4.7 `--@save` — SQL 文本落盘

canonical 两形态:

```sql
--@save dir:'目录'
--@save '/path/f_${VAR}.sql'
```

- 引号形态:完整路径、以 `.sql` 结尾;循环体内路径必须含循环变量(防互相覆盖)。
- `dir:` 形态:路径是**目录**,每段出一个文件,文件名由段名生成:
  - 无名段用 `seg<段序号>`(如 `seg3.sql`);
  - 静态展开的循环每迭代一个文件:`<循环名>=<值>.sql`(循环名与绑定变量不同名时 `<循环名>_<变量>=<值>.sql`);
  - `mode=dynamic` 的循环无法在编译期枚举迭代值 → `E_SAVE_DIR_LOOP`(fail-closed,不猜文件名;循环内请改用引号全路径形态 `--@save 'out/m_${m}.sql'`)。
- 写模式 `mode=overwrite|append|ignore|error` 只认**空白分隔的尾 token**;路径里出现 `mode=` 三个字符不算写模式(`--@save out/mode=1.sql` 是合法路径)。
- 裸路径(`--@save out/a.sql`)为兼容形态,映射到文件形态。
- 堆叠合法:一段可堆叠多条 `--@save`,产出多个文件;**file 形态的单条 save 永远只产出一个文件**(`dir:` 每段一个)。
- plan 契约:`saves[]` 带 `{path, line, mode, kind}`,`kind ∈ file|dir`;`plan.db` 的 `saves` 表同列同口径。
- 错误码:`E_SAVE_EMPTY` / `E_SAVE_SYNTAX`(`dir:` 未引号)/ `E_SAVE_MODE`(mode 非法)/ `E_SAVE_DIR_LOOP`(`dir:` + dynamic 循环无法命名)。

### 4.8 `--@after` — 跨文件依赖

```sql
--@after <file>[#N | #[1,3,5] | #<段名>]
```

- 可堆叠,重复声明去重;吸附到紧随其后的段。
- 错误码:`E_AFTER_SYNTAX` / `E_AFTER_OUTSIDE` / `E_AFTER_SEG`。

### 4.9 `--@block` — 原子块

```sql
--@block <名> {
  stmt1;
  stmt2;
--}
```

- 多语句合并为单个原子节点,可被 `--@after #<名>` 寻址;不嵌套、体内禁 loop、仅顶层、必须有名。
- 错误码:`E_BLOCK_LOOP`(体内 loop)/ `E_BLOCK_NAME`(名非法)/ `E_BLOCK_NESTED`(嵌套)/ `E_BLOCK_SYNTAX` / `E_BLOCK_UNCLOSED`(未收尾)/ `E_BLOCK_UNMATCHED`(野生 `--}`)。
- 段修饰与 block 的边界: `--@sink` / `--@transform` / `--@dialect` 都锚定**单条语句**,挂在多语句 `--@block` 上语义不明,故 fail-closed 拒绝——`E_SINK_BLOCK` / `E_TRANSFORM_BLOCK` / `E_DIALECT_BLOCK`(与 Python 真源 `vsql.py:549/551` 同口径)。修饰符与 block 之间若已夹一条 SQL 语句,该修饰符由那条语句消费,不触发本组错误。

### 4.10 `--@transform` — 段修饰:算中变形

```sql
--@transform py:<module>.<func>
--@transform col=<name> type=<dtype>
--@transform col=<name> as=<new_name>
```

- 锚定 `DataFrame.transform`:按声明顺序链式 `df = fn(df, ctx)`;函数体由参数 `df`/`ctx` 传入,不得引用模块级变量。
- `col= type=` → 单列类型收敛;`col= as=` → 重命名。
- 可多次(链式);失败即段失败。静态层只识别 + 结构化(`transforms: Array[TransformSpec]`,spec 逐字透传),**不导入、不执行**。
- 错误码:`E_TRANSFORM_EMPTY`(缺 spec)/ `E_TRANSFORM_PARAM`(spec 参数非法,lint)。

### 4.11 `--@sink` — 段修饰:结果出口

```sql
--@sink hive:<db.tb>
--@sink pg:<table> [mode=overwrite]
--@sink mail:<pg表> [algo=lzma] [name=<file>.csv]
--@sink parquet:<path>
```

- 可多次 = 多出口;多 sink 时同一 df 只算一次。
- `hive:` = 落 Hive;`pg:` = 原样表;`mail:` = 压缩分片;`parquet:` = 单文件。
- 与 `@save` 分工:`@save` 落 SQL 文本,`--@sink` 落结果集。
- 静态层:识别 + 结构化(`sinks: Array[SinkSpec]`),校验端点名与必需参数,**不连库、不写文件**;错误码:`E_SINK_EMPTY`(缺 spec)/ `E_SINK_MODE`(mode 非法)/ `E_SINK_UNKNOWN`(端点未知,lint)。

### 4.12 `--@dialect` — 段修饰:执行方言

```sql
--@dialect <name>
```

- 声明该段在哪个**已配置 runtime**上执行:配好哪个 `xx-runtime` 就能用哪个,未配置 fail-closed(不做隐式兜底)。
- 名字归一复用 §1 注册表;缺省不写 = 继承运行上下文。
- 与相邻概念分工:`@run_<dialect>` 管**变量取值**的连接;`--@dialect` 管**段 SQL 执行**的 runtime;`--@sink pg:` 管**结果落到哪**。三者共用同一份 `dialects` 注册表。
- 静态层:名字合法/段内不重复 → 违反报 `E_DIALECT_SYNTAX`;运行期未配置 → `E_DIALECT_UNKNOWN`(列出可用方言);lint `W_DIALECT_UNSUPPORTED` 软警告。

### 4.13 `--@dep`

依赖声明,与 `--@after` 同族;`--@after` 为跨文件形态。

### 4.14 `--@render` — 渲染守卫

```
--@render auto          # 缺省声明, 无守卫
--@render none          # 断言: 本段无任何渲染引用
--@render vars=a,b      # 白名单断言: 实际渲染引用集合 == {a,b}
```

三态语义(Clip 生产对拍):

- `auto`(缺省):直接通过,无守卫。
- `none`:断言本段**无任何渲染引用**——段内存在占位符引用即 `E_RENDER_GUARD`(典型场景:纯 DDL/静态段,保证执行层绝对不碰该段)。
- `vars=a,b`:双向白名单断言——`missing`(实际有未声明)与 `extra`(声明了未出现)均报 `E_RENDER_GUARD`,消息含双向明细。

约束与要点:

- 同一段重复 `--@render` → `E_RENDER_SYNTAX`;非法值 → `E_RENDER_SYNTAX`。
- 引用集(refs)三分类:日期表达式 / 纯标识符变量 / 其它表达式;转义(`{{…}}`/`$$`)与字面量(`{N}` 数字量词、引号型字面量)**不计入** refs。
- 与 lenient/strict **正交**:守卫只加断言,不改替换行为;`none`/`vars` 不一致时渲染被拒绝(事前拒绝,与 lint 的 `W_VAR_UNBOUND` 事后提示互补)。

### 4.15 未知注解

`--@x` 一律透传进段正文,解析不报错;lint 亦无告警(拼写防呆暂缺)。

---

## 5. 段与节点

1. **节点 = 段**(修饰符绑定的 SQL 区域);段内顶层 `;` 切出的多语句属同一节点,执行期顺序跑。
2. 段序即执行序:同文件段 k → 段 k+1 建 `order` 边;跨文件依赖只认 `--@after`。
3. 节点命名:有 `@sql` 名 / block 名 → `{名}`;loop 展开实例 → `{名}__N`(无名 `loopN__N`)。
4. 血缘**不建边**:读写作对照由 `@check` 闸门清单与 lint 审计消费。
5. 工程级 DAG:段序边 + loop 组边 + `--@after` 显式边 → 传递冗余消除(直接前驱);`E_AFTER_*` / `E_CYCLE` 校验。

---

## 6. 静态检查码

| 码 | 级别 | 触发 |
|---|---|---|
| `E_ORDER_CONFLICT` | error | 修饰符顺序冲突 |
| `W_UNCOVERED_DEP` | warning | 文件内无任何 `--@after` 时本地不产出的读表 |
| `E_SQL_DUP` | error | `@sql` 段名重复 |
| `E_SQL_NAME` | error | `@sql` 名非法 |
| `E_LOOP_LIMIT` | error | 动态实例 > 5000 |
| `E_LOOP_DANGLING` | error | loop 名被引用但无对应 loop |
| `E_LOOP_UNCLOSED` | error | loop 未收尾 |
| `E_SAVE_NO_WRITE` | error | 有 save 无写段 |
| `E_SAVE_LOOP_FIXED` | error | 循环体内 save 路径未含循环变量 |
| `E_SAVE_MODE` | error | `--@save` 写模式非法(非 overwrite/append/ignore/error) |
| `E_SAVE_DIR_LOOP` | error | `dir:` 形态落在 `mode=dynamic` 循环内(编译期无法命名文件;改用引号全路径形态)(R278) |
| `E_PARALLEL_VAR` | error | `parallel_work_id` 引用未定义变量(判据按引用而非整串形态:`"job-${x}"` 同样生效,`$${x}` 是字面量不报;R275) |
| `E_RUN_DIALECT` | error | `@run` 家族方言后缀不在可用集 |
| `E_DATE_UNBOUND` | error | strict 下日期表达式无 base 日期,或 run_date* 未显式绑定 |
| `E_RENDER_GUARD` | error | `--@render` 守卫断言失败(none 段存在引用 / vars 双向不一致) |
| `E_RENDER_SYNTAX` | error | `--@render` 三态语法非法或同段重复声明 |
| `E_DATE_EXPR` | error | strict 下日期表达式非法(如 w/d 越界) |
| `W_DATE_WITHOUT_BIND` | warning | run_date* 表达式未显式 `run_date <- run_date`(执行层将拒绝) |
| `E_BLOCK_IN_LOOP` | error | `--@block` 出现在 loop 内(禁) |
| `E_RUN_CONFIG` | error | `@run` 执行配置缺失或 eval 失败(如 sqlite 未就绪) |
| `E_RUN_DENIED` | error | `@run` 取值不满足只读白名单(非单句 / 首词非 `SELECT`/`WITH`),执行前即拒绝 |
| `E_TRANSFORM_VALUE` | error | transform 参数值非法 |
| `E_VAR_BAD_NAME` | error | 渲染期占位符变量名非法 |
| `W_AFTER_PRUNED` | warning | `--@after` 在去重/裁剪中被移除 |
| `W_AFTER_REDUNDANT` | warning | 冗余 `--@after`(已被其它 after 覆盖) |
| `W_ANN_DANGLING` | warning | 注解悬置(其后无内容) |
| `W_VAR_LINE_DEPRECATED` | warning | 行式 `--@var a 1` 为弃用形态(请改块式) |
| `E_SINK_UNKNOWN` | error | sink 端点未知 |
| `E_TRANSFORM_PARAM` | error | transform spec 参数非法 |
| `E_DIALECT_UNKNOWN` | error | dialect 名不在可用集 |
| `E_DIALECT_PARTITION` | error | PG 改写 `INSERT OVERWRITE … PARTITION` 时遇到动态分区列(无 `=`,如 `PARTITION (dt)`),静态 `DELETE … WHERE` 表达不了 → 拒绝改写(R277) |
| `W_VAR_UNBOUND` | warning | `${X}` 未绑定(不在 flow_ctx) |
| `W_DIALECT_UNSUPPORTED` | warning | dialect 名不在静态可用集 |
| `W_MULTI_DIALECT` | warning | 段内多个 `--@dialect` |
| `W_DANGEROUS` | warning | 危险语句 |
| `W_FULL_TABLE_SCAN` | warning | 全表扫描 |
| `W_MISSING_ANNOTATION` | warning | 缺少必要注解 |
| `W_DANGLING_AFTER` | warning | `--@after` 悬挂(其后无段可吸附) |
| `W_DYNAMIC_TABLE` | warning | 动态表名占位(`{X}`/`${X}`,含 `dwd.t_${X}` 这类内嵌形态;依赖图可能漏边,R275) |
| `E_DANGLING_MODIFIER` | error | 修饰符悬空(其后无段可吸附) |
| `E_SINK_BLOCK` | error | `--@sink` 挂在多语句 `--@block` 上(只支持单条语句) |
| `E_TRANSFORM_BLOCK` | error | `--@transform` 挂在多语句 `--@block` 上(只支持单条语句) |
| `E_DIALECT_BLOCK` | error | `--@dialect` 挂在多语句 `--@block` 上(只支持单条语句) |
| `W_NO_SEGMENT` | warning | 文档只有注解、无任何 SQL 段(plan 为空;Python `E_NO_NODE` 的编译期可见化) |

severity 可经配置块 `lint:` 调整。

---

## 7. plan.json 契约

- `version = 1`:**只追加**字段,不改名/不删除;读取方忽略未知键;破坏性变更才升 version。
- 顶层:`version` / `template` / `vars[]` / `loops[]` / `checks[]` / `statements[]` / `saves[]` / `segments[]`。
- `vars[]`:`{name, value, line}` + `kind` / `dialect` / `run_form`(kind ∈ `str/file/expr/run/run_file`,run 家族落 `dialect`+`run_form`,旧键 `pg`/`run_file` 读取兼容)。
- `loops[]` 分形态:
  - paren 款:`{name, var, sep, line, end_line, parallel_work_id, mode}`;
  - range 款(mbt 私有扩展):`{name, start, end, line, end_line, parallel_work_id, mode}`。
  - `parallel_work_id` 两形态都必带(空串 = 并行);它是纯调度属性,不进 DAG,但执行器只能从 plan 读到它(R264 补齐)。
- `segments[]`:`{key, transforms, sinks, dialect}`,key = `<file>#<idx>`;块节点带 `kind="block"`;`after` 随段。
- `saves[]`:`{path, line, mode, kind}`——`mode ∈ overwrite|append|ignore|error`(SaveMode 4 态)、`kind ∈ file|dir`(`file` = 整段渲染结果写到该路径;`dir` = 每段一个文件,`path` 是目录);`plan.db` 的 `saves` 表同列同口径(R278 补齐 `mode`/`kind`)。
- `checks[]`:`{rule, target, op, expected, spec, line, mode, opts}`。`spec` 是门禁原文、`opts` 是选项对象(`need`/`wait`/`expect`/`min`/`max`/`result`/`skip`/`rule`/`tb`/…按解析序);`target/op/expected` 只承载 v0 legacy 三元组,结构化模式(`dep`/`assert`/`tb`/`result`)恒为空串——**消费方必须读 `spec`/`opts`**,只读三元组会拿到一条空门禁(R265: `plan.db` 的 `checks` 表同列同口径)。
- `statements[]`:`{line, deps[], partitions[], full_table_scan, text}`(mbt 契约)。`deps[]` 的 `kind ∈ read|write`,`table` 是表名;`read` 侧覆盖 `FROM`/`JOIN` 的**整条表引用列表**(逗号列表、JOIN 链、括号表引用 `(t)`,以及 PostgreSQL `DELETE … USING` 的源表),`write` 侧是 `INSERT`/`CREATE`/`UPDATE`/`DELETE`/`MERGE` 目标(R279 补齐列表语义;此前只取关键字后第一张表)。`JOIN` 表位与 `FROM` 表位同口径(R280):表函数 `UNNEST(…)`/`EXPLODE(…)`/`TABLE(…)`、`LATERAL (…)`、查询组 `(SELECT …)` 都不是表、不产 `deps[]` 项;列表枚举不设「够用就停」的小上限(23 张表以上、65 个 CTE 以上都不截断)。`write` 侧的语句头修饰符不算表名(R281):`INSERT IGNORE [INTO] t`、`INSERT OR REPLACE|IGNORE|ABORT|FAIL|ROLLBACK [INTO] t`、`INSERT [LOW|HIGH]_PRIORITY|DELAYED …` 都写出真实目标;MySQL `REPLACE [INTO] t` 按 `Insert` 记写边。**条目只对应真有 SQL 的块(R282)**:单独成段的注解组(`--@check` / `--@depgate` / `--@resgate` / 悬空 `--}` / `--@endloop`)与纯注释块不产条目(它们与 SQL 之间隔空行时,旧实现各多出一条 `deps: []` 的幽灵条目);带 SQL 的注解行不受影响(`--@block b { SET x=1; --}`、`SELECT 1 --}` 仍算语句)。
- 血缘:`lineage`(表级 reads/writes)预留/由 mbt `lineage_json` 产出。

---

## 8. 三方 parity

1. 同一份 vsql,三方解析必须产出**一致的任务 DAG**(解析失败 = 无 DAG,为最高优先级对齐项)。
2. 渲染文本差异(如注解行呈现方式、段头)属输出契约差异,登记于各自计划文档,不影响 DAG 判据。
3. 金样语料以 vsql-mbt `tests/golden/` 为真源;任何一方改语义必须三方齐动并先行改本文。
