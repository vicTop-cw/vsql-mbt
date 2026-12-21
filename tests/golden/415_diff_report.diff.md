# vsql dialect diff: spark vs postgres

Scope (W3): prove the Dialect trait is pluggable; syntax full-coverage out of scope.

## 1. Identifier escaping

| identifier | spark | postgres |
|---|---|---|
| my_table | `my_table` | "my_table" |
| order | `order` | "order" |
| we`ird | `we``ird` | "we`ird" |
| we"ird | `we"ird` | "we""ird" |

## 2. Parameter placeholders

vsql template placeholders are named `${name}` and are consumed at render time in **both** dialects (substitution happens before the dialect transform). Native parameterized-query conventions differ:

- PostgreSQL: positional $1, $2, … (no named parameters)  |  Spark SQL: no positional placeholders (literals or catalog bind variables)

## 3. Type mapping (spark -> postgres)

| spark | postgres |
|---|---|
| string | text |
| int | int4 |
| bigint | int8 |
| double | float8 |
| boolean | boolean |
| decimal | numeric |
| timestamp | timestamp |
| date | date |
| binary | bytea |

## 4. Same template, both dialects

The PostgreSQL transform rewrites every Spark `INSERT OVERWRITE TABLE` statement in the document (DELETE + INSERT overwrite semantics, applied per statement via `transform_document`), so the postgres emit below differs from spark accordingly. Escaping / placeholders / type mapping differences live above.

Template:

```vsql
--@var {
  dt <- '2026-11-28';
--}
INSERT OVERWRITE TABLE dwh.orders_daily PARTITION (dt='${dt}')
SELECT id FROM ods.orders WHERE dt = '${dt}';

```

Emit under `spark`:

```sql
INSERT OVERWRITE TABLE dwh.orders_daily PARTITION (dt='2026-11-28')
SELECT id FROM ods.orders WHERE dt = '2026-11-28';

```

Emit under `postgres`:

```sql
DELETE FROM dwh.orders_daily WHERE dt='2026-11-28';
INSERT INTO dwh.orders_daily SELECT id FROM ods.orders WHERE dt = '2026-11-28';
```