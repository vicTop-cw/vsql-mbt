# plan.db 消费方执行路径样例

> `plan.db` = 编译器产出的 `plan.sql`(sqlite 视图脚本)经 sqlite 执行后的数据库文件。编译器只产 `plan.sql`,**不内嵌执行**;本文给出消费方的标准执行与查询路径。

## 1. 产出 plan.sql

编译期(vsql-mbt)与 `plan.json` 同批产出:

```bash
# plan.json 与 plan.sql 同目录同主题(编译器零连接、零执行)
# plan.sql = CREATE TABLE + INSERT 的确定性脚本(六表 + __plan_meta)
```

## 2. 执行得到 plan.db

```bash
sqlite3 plan.db < plan.sql
# 或脚本化一键:
#   emit → sqlite3 plan.db < plan.sql → 下游消费
```

任何标准 sqlite(3.x+)均可执行;`plan.sql` 为幂等脚本(全新库文件上执行)。

## 3. 表结构速览

| 表 | 列 | 说明 |
|---|---|---|
| `__plan_meta` | key, value | 版本与模板路径 |
| `vars` | name, value, line, kind, dialect, run_form | 变量定义(kind: str/file/expr/run) |
| `loops` | name, start, end, line, end_line, parallel_work_id, mode, var, sep | 循环(paren 款 var/sep 有值;range 款 start/end) |
| `checks` | rule, target, op, expected, line, mode | 闸门 |
| `statements` | line, full_table_scan, text | 语句级文本与全表扫描标记 |
| `saves` | path, line | SQL 文本落盘目标 |
| `segments` | key, transforms, sinks, dialect | 段级修饰(transform/sink/dialect) |

血缘(表级 reads/writes)见 `lineage_json`(mbt 产出),不在本视图。

## 4. 消费方查询样例

```sql
-- 全部落盘目标
SELECT path FROM saves ORDER BY line;

-- 所有依赖的读表(按出现顺序)
SELECT line, text FROM statements ORDER BY line;

-- 动态循环(paren 形态)清单
SELECT name, var, sep FROM loops WHERE mode = 'dynamic';

-- 段级执行方言与出口
SELECT key, dialect, sinks FROM segments WHERE sinks != '';
```

## 5. 与 plan.json 的关系

`plan.json` 是唯一交换契约;`plan.db`(及其中间产物 `plan.sql`)是同内容的 sqlite 视图,便于消费方用 SQL 直接检索任务表。两者同批产出、内容一致;破坏性 schema 变更需同步升 `version`。
