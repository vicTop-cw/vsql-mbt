# @var 字符串处理函数规划（R232，2026-12-16）

> 目标：`--@var` 块的 `NAME <- expr` 表达式补齐常用字符串处理函数。
> 裁定依据：R3 不自造语法——以 vools 现网 `vtext.py`（81 方法）为基线，
> 挑选 SQL 编译期真正需要、纯函数可实现的子集；其余（加解密/压缩/文件 IO）明确排除。

## 1. 现状基线（vools vtext.py，81 个方法）

- 大小写族：upper/lower/title/capitalize/swapcase
- 修剪族：trim/lstrip/rstrip/strip/strip_margin
- 切分族：split/rsplit/splitlines/partition/rpartition/splitEx/regexp_split
- 查找族：replace/translate/expandtabs/zfill/center/ljust/rjust/format/formatEx
- 正则族：regexp_findall/regexp_replace/regexp_like/regexp_substr/regexp_count/regexp_instr
- 判断族：like/contains/startswith/endswith/indexof
- 拼接族：join
- 排除项（runtime 职责，编译期不做）：encrypt/decrypt/toZipB64/unZipB64/replace_run_date/like（SQL LIKE 属执行期语义，仅透传）

## 2. 编译期函数清单（R233-R236 交付，分四级）

### 一级：核心必备（R233）
| 函数 | 语义 | vools 对齐 |
|---|---|---|
| `upper(s)` / `lower(s)` | 大小写 | 同名 |
| `trim(s)` / `ltrim(s)` / `rtrim(s)` | 修剪 | 同名 |
| `length(s)` | 字符长度 | — |
| `replace(s, old, new)` | 字面替换 | 同名 |
| `split(s, sep)` | 切分为列表（`,` 拼接语义同 vlist） | 同名 |

### 二级：格式化与拼接（R234）
| 函数 | 语义 |
|---|---|
| `concat(...)` | 多段拼接 |
| `join(list, sep)` | 列表拼接 |
| `format(s, ...)` / `sprintf(fmt, ...)` | 模板填充（`{0}/{1}` 位号） |
| `pad(s, w)` / `pad_left` / `pad_right` | 补齐（SQL 对齐常用） |
| `substr(s, start, len)` | 截取 |
| `repeat(s, n)` | 重复 |

### 三级：提取与判断（R235）
| 函数 | 语义 |
|---|---|
| `contains(s, sub)` / `startswith(s, p)` / `endswith(s, p)` | 判断 |
| `indexof(s, sub)` / `count(s, sub)` | 查找 |
| `regex_replace(s, pat, rep)` | 正则替换（编译期常用：清洗表名/列名） |
| `like(s, pat)` | SQL LIKE 透传（不执行，仅标注） |

### 四级：链式与嵌套（R236）
- 语法：`NAME <- upper(trim(get_months(run_date)))` —— 函数调用嵌套 + 逗号分隔多参
- 求值时机：bind 期（与现有 `<-` 表达式一致，GRAMMAR_NOTES §3.1）
- 未识别函数名 → `E_VAR_BAD_FUNC`（防漂移，对齐 E_VAR_POS 处置原则）

## 3. 语法裁定（GRAMMAR_NOTES 增量）

- 现有 `NAME <- expr` 已是表达式位（`run_date-1` 等），字符串函数以**同语法族**挂载：
  `NAME <- func(args)`，args 为 `,` 分隔字面量/变量/嵌套调用；
- 字面量单引号 `'...'`；嵌套上限暂不设（深度 >5 报 E_VAR_DEEP）；
- `<~` 文件形态不挂函数（延迟求值语义保持）。

## 4. 排除项与理由

| 排除 | 理由 |
|---|---|
| encrypt/decrypt/zip/base64 | 数据搬运属 runtime（R1 不做执行器） |
| regexp_findall 全族 | 编译期无消费场景；regex_replace 单点覆盖 |
| formatEx/run_date 替换 | vools 运行期语义，vsql 已有日期表达式族 |
| like 执行 | SQL 语义由执行引擎判定 |

## 5. 交付链（R233-R238）——2026-12-17 实测状态

1. [x] R233 一级核心函数（upper/lower/trim/ltrim/rtrim/length/replace/split）
2. [x] R234 二级格式化拼接（concat/format/join/pad/pad_left/pad_right/repeat/substr）
3. [x] R235 三级提取判断（contains/startswith/endswith/indexof/count）
4. [x] R236 链式嵌套（eval_str_func_expr/nested 递归求值栈 + 变量引用实参）
5. [x] R237 金样 365（真跑生成）+ strfunc_wbtest 回归锁（引号内右括号/嵌套逗号切参）+ USAGE/GRAMMAR_NOTES 同步
6. [ ] R238 全量回归 + 推送 + CI

**与规划偏差（如实申报）**：
- `regex_replace` 编译期实现**未交付**——正则依赖各后端行为差异，延后单独立项（届时评估 core 内置 Regex）。
- `like` 未实现——SQL LIKE 语义属执行引擎，编译期透传即可（维持 §2 排除裁定）。
- `E_VAR_BAD_FUNC` 未落为 error 级诊断——实现取 lenient 回退透传（未知函数不阻断编译），与日期表达式 MissingBase 处置一致；strict 侧是否升级为 error 留待后续裁定。
