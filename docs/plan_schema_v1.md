# plan.json Schema v1 契约（版本协商正式化）

> R224：回应 scenario5 消费体验反馈点 2——runtime 不再"盲信"plan 结构。
> 本文档是 emit-plan 输出的字段承诺；破坏性变更必须递增 version 并在此记录。

## 版本语义

- `version: 1`（当前）：下述全部字段与语义成立。
- runtime 消费规则：`version == 1` → 正常消费；`version > 1` → 字段兼容性未知，
  runtime 应输出版本警告并按"尽力继续"或"拒绝"策略自决（scenario5 当前选择警告后继续）；
  `version < 1` 或缺失 → 视为非法输入。
- 承诺：v1 生命周期内不删除、不改名任何既有字段；只允许追加可选字段。

## v1 顶层字段承诺

| 字段 | 类型 | 语义 | runtime 可依赖？ |
|---|---|---|---|
| `version` | number | schema 版本，恒为 `1` | ✅ |
| `template` | string | 模板文件绝对/相对路径（平台相关，仅展示用） | ❌ 不作键 |
| `vars` | array | `--@var` 变量定义（名称/默认值/来源） | ✅ |
| `loops` | array | `--@loop` 声明（名称/范围/展开策略 static\|dynamic） | ✅ |
| `checks` | array | `--@check` 闸门声明 | ✅ |
| `statements` | array | 语句列表，每项含 `text`（方言化 SQL）、`line`、`deps`、`partitions`、`full_table_scan` | ✅ `text` 为核心 |
| `saves` | array | `--@save` 落盘声明 | ✅ |
| `segments` | array | 段级注解（`name`/`sinks`/`transforms`/`dialect`），key 形如 `<file>#<idx>` | ✅（R204 起 loop 内注解归属 loop 段） |

## runtime 消费示例（scenario5）

- 数据装载：runtime 自行生成 `CREATE TABLE`/`INSERT`（表名 = 数据文件名去后缀）。
- 业务查询：`statements[].text` 逐条执行——语句引用的表名必须与装载表名一致。
- 方言：`statements[].text` 由 emit 时 `--dialect` 决定；sqlite 可执行的前提是
  模板语句本身为 SQL 标准子集（p3 反馈 §8.2：CLI 不连接数据库，执行在 runtime）。

## 变更记录

- v1（2026-12-15）：初版契约；R204 补 loop 段注解归属；R224 文档化本承诺。
