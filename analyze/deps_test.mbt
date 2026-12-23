// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: table-level dependency extraction tests.

///|
test "extract deps from from clause" {
  let r = @analyze.extract_deps(
    "INSERT OVERWRITE TABLE dwh.orders_daily PARTITION (dt='2026-11-28')\nSELECT order_id FROM dwh.order_items WHERE dt = '2026-11-28';\n",
  )
  assert_eq(r.statements.length(), 1)
  let s = r.statements[0]
  assert_eq(s.start_line, 1)
  assert_eq(s.full_table_scan, false)
  assert_eq(s.partitions.length(), 1)
  assert_eq(s.partitions[0].column, "dt")
  assert_eq(s.partitions[0].value, "2026-11-28")
  assert_eq(s.writes.length(), 1)
  assert_eq(s.writes[0].table, "dwh.orders_daily")
}

///|
test "extract deps from join clause reads multiple tables" {
  let r = @analyze.extract_deps(
    "SELECT a.x, b.y FROM dwh.fct_orders a JOIN dwh.dim_customer b ON a.cid = b.cid;",
  )
  let s = r.statements[0]
  assert_eq(s.reads.length(), 2)
}

///|
test "create table yields write dep" {
  let r = @analyze.extract_deps("CREATE TABLE dwh.orders_new AS SELECT 1 AS x;")
  let s = r.statements[0]
  assert_eq(s.writes.length(), 1)
  assert_eq(s.writes[0].table, "dwh.orders_new")
}

///|
test "deps render text contains statement label and edge" {
  let r = @analyze.extract_deps("SELECT 1 FROM dwh.t1;")
  let text = @analyze.render_deps_text(r)
  assert_true(text.contains("S1"))
}

///|
/// R245: a backtick-quoted table name is carried through verbatim. The old
/// `table_token` stopped at the first non-ASCII unit, so `` `t😀x` `` became
/// `t` (silent lineage corruption; collides with a real table named `t`).
test "backtick-quoted non-BMP table name is not truncated (R245)" {
  let r = @analyze.extract_deps("SELECT * FROM `t😀x`;")
  let st = r.statements[0]
  assert_eq(st.reads.length(), 1)
  assert_eq(st.reads[0].table, "t😀x")
}

///|
/// R245: same for a quoted BMP (CJK) identifier and for a quoted two-part
/// name — the quoted runs may hold any characters, dots still separate parts.
test "quoted CJK and dotted quoted identifiers keep full names (R245)" {
  let r = @analyze.extract_deps(
    "SELECT * FROM `表` JOIN `库`.`表😀` ON 1 = 1;",
  )
  let st = r.statements[0]
  assert_eq(st.reads.length(), 2)
  assert_eq(st.reads[0].table, "表")
  assert_eq(st.reads[1].table, "库.表😀")
}

///|
/// R252: a PARTITION value may contain commas and `)` inside single quotes.
/// The old code split on every comma and closed the clause at the first `)`,
/// reporting `label=''a` instead of the real value.
test "partition value with comma and paren is not corrupted (R252)" {
  let r = @analyze.extract_deps(
    "INSERT OVERWRITE TABLE dwd.t PARTITION (label='a,b', note='x)y') SELECT 1 FROM s;",
  )
  let s = r.statements[0]
  assert_eq(s.partitions.length(), 2)
  assert_eq(s.partitions[0].column, "label")
  assert_eq(s.partitions[0].value, "a,b")
  assert_eq(s.partitions[1].column, "note")
  assert_eq(s.partitions[1].value, "x)y")
  assert_eq(s.writes[0].table, "dwd.t")
}

///|
/// R252: CREATE modifiers (`EXTERNAL` / `TEMPORARY` / `VIEW` / ...) are
/// keywords, not the created object's name — the old skip list stopped after
/// TABLE/OR/REPLACE/IF/NOT/EXISTS and reported `EXTERNAL` / `VIEW` as the
/// write target.
test "create modifiers are skipped, real target reported (R252)" {
  let r1 = @analyze.extract_deps("CREATE EXTERNAL TABLE ext_t (a INT);")
  assert_eq(r1.statements[0].writes[0].table, "ext_t")
  let r2 = @analyze.extract_deps(
    "CREATE OR REPLACE TEMPORARY VIEW v1 AS SELECT 1;",
  )
  assert_eq(r2.statements[0].writes[0].table, "v1")
}

///|
/// R252: `from` / `join` / `insert` inside a string literal or a `--` comment
/// are data, not structure — they used to create phantom read edges.
test "keywords in literals and comments create no deps (R252)" {
  let r = @analyze.extract_deps("SELECT 'from fake_tbl' AS x;\n-- join nope\n")
  let s = r.statements[0]
  assert_eq(s.reads.length(), 0)
  assert_eq(s.full_table_scan, false)
  // A real FROM still counts, and a literal in the same statement is ignored.
  let r2 = @analyze.extract_deps("SELECT 'from fake' FROM real_t;")
  assert_eq(r2.statements[0].reads.length(), 1)
  assert_eq(r2.statements[0].reads[0].table, "real_t")
}

///|
/// R255: PostgreSQL/Spark double-quoted identifiers are tables, not noise.
/// The old `table_token` stopped at the opening `"`, so `FROM "ods"."t"`
/// produced NO read edge at all (silent lineage loss).
test "double-quoted identifiers yield dependency edges (R255)" {
  let r = @analyze.extract_deps(
    "SELECT * FROM \"ods\".\"src_t\" WHERE dt = '2026-01-01';",
  )
  let st = r.statements[0]
  assert_eq(st.reads.length(), 1)
  assert_eq(st.reads[0].table, "ods.src_t")
  // `""` 转义与双引号内的关键字都按标识符处理。
  let r2 = @analyze.extract_deps("SELECT * FROM \"a\"\"b\";")
  assert_eq(r2.statements[0].reads[0].table, "a\"b")
  let r3 = @analyze.extract_deps("SELECT \"from\" FROM real_t;")
  assert_eq(r3.statements[0].reads.length(), 1)
  assert_eq(r3.statements[0].reads[0].table, "real_t")
}

///|
/// R255: a CTE alias is not a table. `WITH c AS (...) INSERT INTO t SELECT *
/// FROM c` used to report a phantom read edge to `c`.
test "CTE aliases create no phantom read edges (R255)" {
  let r = @analyze.extract_deps(
    "WITH c AS (SELECT * FROM ods.a) INSERT INTO dwd.b SELECT * FROM c;",
  )
  let st = r.statements[0]
  assert_eq(st.reads.length(), 1)
  assert_eq(st.reads[0].table, "ods.a")
  assert_eq(st.writes.length(), 1)
  assert_eq(st.writes[0].table, "dwd.b")
  // 多 CTE + 列名清单:两个别名都不进 read 边,真实表照出。
  let r2 = @analyze.extract_deps(
    "WITH x (id) AS (SELECT id FROM t1), y AS (SELECT id FROM t2) SELECT * FROM x JOIN y ON x.id = y.id;",
  )
  let s2 = r2.statements[0]
  assert_eq(s2.reads.length(), 2)
  assert_eq(s2.reads[0].table, "t1")
  assert_eq(s2.reads[1].table, "t2")
}

///|
/// R256: `/* ... */` block comments are data, not SQL structure. The keyword
/// scan skipped `--` comments (R252) but not block comments, so
/// `SELECT /* from fake_tbl */ 1` emitted a phantom read edge, and a block
/// comment inside a WHERE clause could fake a partition predicate and hide a
/// real `full_table_scan`.
test "block comments create no phantom deps (R256)" {
  let r = @analyze.extract_deps("SELECT /* from fake_tbl */ 1 FROM real_tbl;")
  let s = r.statements[0]
  assert_eq(s.reads.length(), 1)
  assert_eq(s.reads[0].table, "real_tbl")
  assert_eq(r.nodes.length(), 1)
  // A multi-line block comment is skipped too (`join` inside is data).
  let r2 = @analyze.extract_deps(
    "SELECT /* join oops\n   from nope */ a FROM t1;",
  )
  assert_eq(r2.statements[0].reads.length(), 1)
  assert_eq(r2.statements[0].reads[0].table, "t1")
  // A block comment must not fake a partition predicate.
  let r3 = @analyze.extract_deps("SELECT a FROM t WHERE /* dt = 'x' */ b = 1;")
  assert_eq(r3.statements[0].full_table_scan, true)
  // A quoted literal must not fake a partition predicate either.
  let r4 = @analyze.extract_deps("SELECT a FROM t WHERE b = 'dt = x';")
  assert_eq(r4.statements[0].full_table_scan, true)
}

///|
/// R256: `UPDATE <t>` / `DELETE FROM <t>` / `MERGE INTO <t>` are write
/// targets. UPDATE used to emit NO edge at all (silent lineage loss),
/// DELETE was reported as a *read* edge, and MERGE had no write target.
test "DML statements yield write targets (R256)" {
  let r = @analyze.extract_deps(
    "UPDATE dwd.t SET x = 1 WHERE dt = '2026-01-01';",
  )
  let s = r.statements[0]
  assert_eq(s.writes.length(), 1)
  assert_eq(s.writes[0].table, "dwd.t")
  assert_eq(@analyze.kind_name(s.writes[0].kind), "write")

  let r2 = @analyze.extract_deps("DELETE FROM dwd.t2 WHERE id = 1;")
  let s2 = r2.statements[0]
  assert_eq(s2.writes.length(), 1)
  assert_eq(s2.writes[0].table, "dwd.t2")
  // The DELETE target is a write, never a read.
  assert_eq(s2.reads.length(), 0)
  assert_eq(s2.full_table_scan, false)

  let r3 = @analyze.extract_deps(
    "MERGE INTO dwd.t3 USING ods.s ON t3.id = s.id WHEN MATCHED THEN UPDATE SET x = 1;",
  )
  let s3 = r3.statements[0]
  assert_eq(s3.writes.length(), 1)
  assert_eq(s3.writes[0].table, "dwd.t3")
  // `USING <s>` is the MERGE source read.
  assert_eq(s3.reads.length(), 1)
  assert_eq(s3.reads[0].table, "ods.s")
}

///|
/// R256: DML keywords only count at statement head. A nested `UPDATE` in
/// `MERGE ... WHEN MATCHED THEN UPDATE SET ...` used to be treated as an
/// `UPDATE <table>` statement (writing to a bogus table `SET`), and a column
/// named `insert` in a SELECT produced a bogus write target.
test "DML keywords only count at statement head (R256)" {
  let r = @analyze.extract_deps("SELECT insert FROM t;")
  let s = r.statements[0]
  assert_eq(s.writes.length(), 0)
  assert_eq(s.reads.length(), 1)
  assert_eq(s.reads[0].table, "t")

  let r2 = @analyze.extract_deps(
    "MERGE INTO dwd.t3 USING ods.s ON t3.id = s.id WHEN MATCHED THEN UPDATE SET x = 1;",
  )
  let w = r2.statements[0].writes
  assert_eq(w.length(), 1)
  assert_eq(w[0].table, "dwd.t3")
  // The only write is the MERGE target; no `SET` phantom.
  assert_eq(r2.nodes.length(), 2)
  // A CTE-prefixed INSERT is still a write (head is after the WITH clause).
  let r3 = @analyze.extract_deps(
    "WITH c AS (SELECT * FROM ods.a) INSERT INTO dwd.b SELECT * FROM c;",
  )
  assert_eq(r3.statements[0].writes.length(), 1)
  assert_eq(r3.statements[0].writes[0].table, "dwd.b")
}

///|
/// R266: PostgreSQL dollar-quoted strings are data. The keyword scanner used
/// to read their body as SQL, so `SELECT $tag$ from fake_tbl $tag$` reported a
/// phantom read edge (and every `partition` word inside one was extracted).
test "dollar-quoted literals do not create read edges (R266)" {
  let r = @analyze.extract_deps("SELECT $tag$ from fake_tbl $tag$ AS c;")
  let s = r.statements[0]
  assert_eq(s.reads.length(), 0)
  assert_eq(s.writes.length(), 0)
  assert_eq(r.nodes.length(), 0)

  let r2 = @analyze.extract_deps("SELECT $$ join fake_tbl $$ AS c;")
  assert_eq(r2.statements[0].reads.length(), 0)

  // A bare positional parameter / a lone `$` is not a delimiter.
  let r3 = @analyze.extract_deps("SELECT $1 FROM real_tbl WHERE x = $2;")
  assert_eq(r3.statements[0].reads.length(), 1)
  assert_eq(r3.statements[0].reads[0].table, "real_tbl")
}

///|
/// R266: a `)` inside a double-quoted identifier / block comment /
/// dollar-quoted string must not close a CTE body early. That used to hide
/// the statement head, so the INSERT write edge disappeared entirely.
test "CTE body parens inside quotes and comments keep the write edge (R266)" {
  let cases : Array[String] = [
    "WITH c AS (SELECT \")\") INSERT INTO t SELECT * FROM c;", "WITH c AS (SELECT 1 /* ) */) INSERT INTO t SELECT * FROM c;",
    "WITH c AS (SELECT $tag$) $tag$) INSERT INTO t SELECT * FROM c;", "WITH c AS (SELECT `a)b`) INSERT INTO t SELECT * FROM c;",
  ]
  for sql in cases {
    let r = @analyze.extract_deps(sql)
    let s = r.statements[0]
    assert_eq(s.writes.length(), 1)
    assert_eq(s.writes[0].table, "t")
    // The CTE alias is never a table read.
    assert_eq(s.reads.length(), 0)
  }
}

///|
/// R266: `''` in a partition value is one quote, not two. The stripped value
/// used to keep the escape (`a''b`), which never matched a real label.
test "partition value unescapes doubled single quotes (R266)" {
  let r = @analyze.extract_deps(
    "INSERT OVERWRITE TABLE dwd.t PARTITION (label='a''b') SELECT 1 FROM s;",
  )
  let s = r.statements[0]
  assert_eq(s.partitions.length(), 1)
  assert_eq(s.partitions[0].value, "a'b")
}

///|
/// R266: a partition-looking predicate inside a dollar-quoted literal is data.
/// It used to suppress the real `full_table_scan` flag.
test "dollar-quoted predicate does not hide a full table scan (R266)" {
  let r = @analyze.extract_deps(
    "SELECT * FROM t WHERE note = $tag$ dt = 'x' $tag$;",
  )
  let s = r.statements[0]
  assert_eq(s.reads.length(), 1)
  assert_eq(s.full_table_scan, true)
}

///|
/// R268: a backtick identifier is a data region for the keyword scanner too —
/// `@core.scan_sql_line` already treats it that way when splitting statements,
/// but the deps keyword scan did not, so one and the same SQL produced two
/// different structures. Symptoms: a phantom read edge
/// (`x from phantom_tbl` inside backticks), a LOST read edge (an apostrophe
/// inside `it's` flipped the quote state and swallowed the rest of the line),
/// and a comment marker inside backticks swallowing the real `FROM`.
test "backtick identifiers are data for the keyword scan (R268)" {
  // Phantom edge suppressed: no table outside the backticks.
  let r0 = @analyze.extract_deps("SELECT `x from phantom_tbl` AS c;")
  assert_eq(r0.statements[0].reads.length(), 0)
  assert_eq(r0.statements[0].full_table_scan, false)
  assert_eq(r0.nodes.length(), 0)
  // Apostrophe inside a backtick identifier must not swallow the real FROM.
  let r1 = @analyze.extract_deps("SELECT `it's` AS c FROM real_tbl;")
  assert_eq(r1.statements[0].reads.length(), 1)
  assert_eq(r1.statements[0].reads[0].table, "real_tbl")
  // A `--` / `/*` marker inside backticks is data, not a comment.
  let r2 = @analyze.extract_deps("SELECT `a--b` AS c FROM real_tbl;")
  assert_eq(r2.statements[0].reads.length(), 1)
  assert_eq(r2.statements[0].reads[0].table, "real_tbl")
  let r3 = @analyze.extract_deps("SELECT `a/*b*/c` AS c FROM real_tbl;")
  assert_eq(r3.statements[0].reads.length(), 1)
  assert_eq(r3.statements[0].reads[0].table, "real_tbl")
  // A keyword-looking identifier is never extracted as a PARTITION clause.
  let r4 = @analyze.extract_deps("SELECT `partition` FROM real_tbl;")
  assert_eq(r4.statements[0].reads.length(), 1)
  assert_eq(r4.statements[0].partitions.length(), 0)
}

///|
/// R268: a quoted partition column still predicates the partition — the shell
/// (backtick / double quote) is not part of the column name. Used to report a
/// bogus `full_table_scan` (and a false W_FULL_TABLE_SCAN) for
/// `WHERE `dt` = 'x'` / `WHERE "dt" = 'x'`.
test "quoted partition column is still a partition predicate (R268)" {
  let r0 = @analyze.extract_deps("SELECT a FROM t1 WHERE `dt` = '2026-01-01';")
  assert_eq(r0.statements[0].reads.length(), 1)
  assert_eq(r0.statements[0].full_table_scan, false)
  let r1 = @analyze.extract_deps(
    "SELECT a FROM t1 WHERE \"dt\" = '2026-01-01';",
  )
  assert_eq(r1.statements[0].full_table_scan, false)
  // Suffix forms and BETWEEN still work through the shell.
  let r2 = @analyze.extract_deps(
    "SELECT a FROM t1 WHERE `order_dt` BETWEEN '2026-01-01' AND '2026-01-02';",
  )
  assert_eq(r2.statements[0].full_table_scan, false)
  // A quoted NON-partition column is still a full scan.
  let r3 = @analyze.extract_deps("SELECT a FROM t1 WHERE `b` = 1;")
  assert_eq(r3.statements[0].full_table_scan, true)
  // An unterminated quote is not a crash and not a predicate.
  let r4 = @analyze.extract_deps("SELECT a FROM t1 WHERE `dt = 1;")
  assert_eq(r4.statements[0].full_table_scan, true)
}

///|
/// R269: a quote character of the OTHER quoting style is data inside an
/// identifier, not a shell. The old `strip_ident_quotes` dropped every
/// backtick and double quote in the token, so `` `tbl"x` `` collapsed to
/// `tblx` and `"a`b"` to `ab` — silent lineage corruption that can collide
/// with a real table of the collapsed name. Doubling the active delimiter is
/// still one literal quote, and each quoted run keeps its own delimiter.
test "quote chars inside the other identifier style are data (R269)" {
  let r0 = @analyze.extract_deps("SELECT a FROM `tbl\"x`;")
  assert_eq(r0.statements[0].reads[0].table, "tbl\"x")
  let r1 = @analyze.extract_deps("SELECT a FROM \"a`b\";")
  assert_eq(r1.statements[0].reads[0].table, "a`b")
  // Doubling the ACTIVE delimiter still unescapes to one quote.
  let r2 = @analyze.extract_deps("SELECT a FROM \"a\"\"b\";")
  assert_eq(r2.statements[0].reads[0].table, "a\"b")
  let r3 = @analyze.extract_deps("SELECT a FROM `a``b`;")
  assert_eq(r3.statements[0].reads[0].table, "a`b")
  // Per-run quoting: a dotted qualified name keeps one delimiter per run.
  let r4 = @analyze.extract_deps("SELECT a FROM `db`.`t`;")
  assert_eq(r4.statements[0].reads[0].table, "db.t")
  let r5 = @analyze.extract_deps("SELECT a FROM \"db\".\"t\";")
  assert_eq(r5.statements[0].reads[0].table, "db.t")
  // A CTE alias with an inner quote matches its reference (no phantom read).
  let r6 = @analyze.extract_deps(
    "WITH \"c`x\" AS (SELECT 1 AS a) SELECT a FROM \"c`x\";",
  )
  assert_eq(r6.statements[0].reads.length(), 0)
  // Non-BMP inside a quoted run is still copied whole.
  let r7 = @analyze.extract_deps("SELECT a FROM `表😀\"x`;")
  assert_eq(r7.statements[0].reads[0].table, "表😀\"x")
}

///|
/// R271: `FROM` inside a **function argument list** is expression syntax, not
/// a table reference. The keyword scan had no parenthesis model, so
/// `EXTRACT(YEAR FROM dt)` and `SUBSTRING(name FROM 2 FOR 3)` each produced a
/// phantom read edge (`read dt` / `read 2`) — bogus DAG nodes, bogus lineage,
/// bogus `W_UNCOVERED_DEP`.
///
/// The rule is per parenthesis group: a group whose first word is
/// `SELECT` / `WITH` is a query group (subquery / derived table), so its
/// `FROM` DOES count — including `EXISTS (SELECT …)` and `IN (SELECT …)`,
/// where a callee-name heuristic would wrongly drop the real read.
test "expression FROM inside a function call is not a read edge (R271)" {
  let r = @analyze.extract_deps(
    "SELECT EXTRACT(YEAR FROM dt) AS y, SUBSTRING(name FROM 2 FOR 3) AS s\nFROM ods.real_tbl WHERE dt = '2026-12-01';",
  )
  let s = r.statements[0]
  assert_eq(s.reads.length(), 1)
  assert_eq(s.reads[0].table, "ods.real_tbl")
  // The partition predicate on the real table still counts (no false FTS).
  assert_eq(s.full_table_scan, false)
  // `TRIM` + a nested expression group.
  let t = @analyze.extract_deps("SELECT TRIM(BOTH 'x' FROM col) FROM ods.t2;")
  assert_eq(t.statements[0].reads.length(), 1)
  assert_eq(t.statements[0].reads[0].table, "ods.t2")
  // Subquery / derived table / EXISTS / IN groups keep their real reads.
  let q = @analyze.extract_deps(
    "SELECT * FROM (SELECT EXTRACT(YEAR FROM dt) FROM ods.inner_t) x WHERE EXISTS (SELECT 1 FROM ods.other_t);",
  )
  let qs = q.statements[0]
  assert_eq(qs.reads.length(), 2)
  assert_eq(qs.reads[0].table, "ods.inner_t")
  assert_eq(qs.reads[1].table, "ods.other_t")
  let i = @analyze.extract_deps(
    "SELECT * FROM ods.t3 WHERE cid IN (SELECT cid FROM ods.dim_c);",
  )
  assert_eq(i.statements[0].reads.length(), 2)
}

///|
/// R272: a comment between `(` and `SELECT` is trivia — the group is still a
/// query group, so its real `FROM` is a read edge. The old `group_starts_query`
/// skipped only whitespace, so both comment shapes below classified the group
/// as an expression group: every keyword inside was ignored and the subquery's
/// tables vanished from deps (and from plan / lint, which consume deps).
test "comment before SELECT does not hide a subquery read edge (R272)" {
  let line = @analyze.extract_deps(
    "SELECT * FROM (/* leading note */ SELECT id FROM ods.inner_tbl) x;",
  )
  assert_eq(line.statements[0].reads.length(), 1)
  assert_eq(line.statements[0].reads[0].table, "ods.inner_tbl")
  let dash = @analyze.extract_deps(
    "SELECT * FROM (\n-- leading note\nSELECT id FROM ods.dash_tbl) x;",
  )
  assert_eq(dash.statements[0].reads.length(), 1)
  assert_eq(dash.statements[0].reads[0].table, "ods.dash_tbl")
  // The expression-group rule is unchanged: `FROM` inside a function call is
  // still not a read edge.
  let fnex = @analyze.extract_deps(
    "SELECT EXTRACT(YEAR FROM dt) FROM ods.real_tbl;",
  )
  assert_eq(fnex.statements[0].reads.length(), 1)
  assert_eq(fnex.statements[0].reads[0].table, "ods.real_tbl")
}

///|
/// R273: leading trivia is trivia for the CTE scan too. A statement block
/// keeps its leading comment / `--@sql` directive line, so `WITH ...` was not
/// seen at the head: no CTE alias was collected and `FROM <alias>` produced a
/// phantom read edge (plus a phantom DAG node and a bogus `W_UNCOVERED_DEP`).
test "comment before WITH does not turn a CTE alias into a read edge (R273)" {
  let dash = @analyze.extract_deps(
    "-- just a note\nWITH c AS (SELECT * FROM ods.t1) SELECT * FROM c;",
  )
  assert_eq(dash.statements[0].reads.length(), 1)
  assert_eq(dash.statements[0].reads[0].table, "ods.t1")
  let block = @analyze.extract_deps(
    "/* leading note */\nWITH c AS (SELECT * FROM ods.t2) SELECT * FROM c;",
  )
  assert_eq(block.statements[0].reads.length(), 1)
  assert_eq(block.statements[0].reads[0].table, "ods.t2")
  let directive = @analyze.extract_deps(
    "--@sql s1\nWITH c AS (SELECT * FROM ods.t3) SELECT * FROM c;",
  )
  assert_eq(directive.statements[0].reads.length(), 1)
  assert_eq(directive.statements[0].reads[0].table, "ods.t3")
  // The CTE alias is filtered in a JOIN position as well.
  let joined = @analyze.extract_deps(
    "-- note\nWITH c AS (SELECT * FROM ods.t4) SELECT * FROM ods.t5 JOIN c ON 1 = 1;",
  )
  assert_eq(joined.statements[0].reads.length(), 2)
  assert_eq(joined.statements[0].reads[0].table, "ods.t4")
  assert_eq(joined.statements[0].reads[1].table, "ods.t5")
}

///|
/// G1（PLAN_CLIP_FEATURE_GAP_20261223）：动态表名 `{X}` 不进 reads（避免幽灵边），
/// 单独收集到 dynamic_reads（clip vkit SqlParser dynamic=true 同口径）。
test "dynamic_table_brace_collected_not_in_reads" {
  let r = @analyze.extract_deps("SELECT * FROM {dt_tbl};\n")
  let s = r.statements[0]
  // 动态表名不进 reads（当前静默丢失的修复：改为点名）
  assert_eq(s.reads.length(), 0)
  // dynamic_reads 收集占位符
  assert_eq(s.dynamic_reads.length(), 1)
  assert_eq(s.dynamic_reads[0], "{dt_tbl}")
}

///|
/// G1：`${X}` 形态动态表名同样收集到 dynamic_reads（不进 reads）。
test "dynamic_table_dollar_brace_collected" {
  let r = @analyze.extract_deps("SELECT * FROM ${part_tbl};\n")
  let s = r.statements[0]
  assert_eq(s.reads.length(), 0)
  assert_eq(s.dynamic_reads.length(), 1)
  assert_eq(s.dynamic_reads[0], "${part_tbl}")
}

///|
/// G1：混合——固定表名进 reads、动态表名进 dynamic_reads（两视图并存）。
test "dynamic_table_mixed_fixed_and_placeholder" {
  let r = @analyze.extract_deps("SELECT * FROM real_tbl JOIN {x_tbl} ON 1=1;\n")
  let s = r.statements[0]
  // 固定表名仍正常抽边
  assert_eq(s.reads.length(), 1)
  assert_eq(s.reads[0].table, "real_tbl")
  // 动态表名单独点名
  assert_eq(s.dynamic_reads.length(), 1)
  assert_eq(s.dynamic_reads[0], "{x_tbl}")
}

///|
/// G1：边界四问·空输入——无动态表名的普通 SQL，dynamic_reads 为空（不误收）。
test "dynamic_table_empty_when_no_placeholder" {
  let r = @analyze.extract_deps("SELECT * FROM real_tbl;\n")
  let s = r.statements[0]
  assert_eq(s.reads.length(), 1)
  assert_eq(s.dynamic_reads.length(), 0)
}

///|
/// R275：占位符**埋在表名里**（`dwd.t_${sfx}` / `"${db}".orders`）同样是动态表名。
///
/// 旧判据只看 `FROM`/`JOIN` 后 token 的首字符，于是 `FROM dwd.t_${sfx}` 走
/// `table_token` 在 `$` 处截断，产出一条**幽灵读边** `dwd.t_`（不存在的表进
/// deps/plan/lineage/DAG，lint 还给它配假 W_UNCOVERED_DEP），并且不报
/// W_DYNAMIC_TABLE——G1 要消灭的正是这一类边。现整段表表达式统一判据。
test "R275: placeholder inside a dotted table name is dynamic, not a phantom read" {
  let r = @analyze.extract_deps(
    "SELECT * FROM dwd.t_${sfx} WHERE dt='2026-12-01';\n",
  )
  let s = r.statements[0]
  // 不得产出幽灵读边 `dwd.t_`
  assert_eq(s.reads.length(), 0)
  assert_eq(s.dynamic_reads.length(), 1)
  assert_eq(s.dynamic_reads[0], "dwd.t_${sfx}")
  // JOIN 侧同一口径
  let j = @analyze.extract_deps(
    "SELECT * FROM ods.real_tbl JOIN dwd.t_${sfx} ON 1=1;\n",
  )
  assert_eq(j.statements[0].reads.length(), 1)
  assert_eq(j.statements[0].reads[0].table, "ods.real_tbl")
  assert_eq(j.statements[0].dynamic_reads[0], "dwd.t_${sfx}")
  // 加引号的库前缀同样不得造边
  let q = @analyze.extract_deps("SELECT * FROM \"${db}\".orders;\n")
  assert_eq(q.statements[0].reads.length(), 0)
  assert_eq(q.statements[0].dynamic_reads.length(), 1)
  // 对照：全静态表名仍然抽边（不误收）
  let plain = @analyze.extract_deps("SELECT * FROM dwd.t_20261201;\n")
  assert_eq(plain.statements[0].reads.length(), 1)
  assert_eq(plain.statements[0].dynamic_reads.length(), 0)
  // 边界：紧贴表名的块注释里的 `{` 不是表名的一部分（注释起始 `/` 即止）
  let commented = @analyze.extract_deps("SELECT * FROM ods.t/*{x}*/;\n")
  assert_eq(commented.statements[0].reads.length(), 1)
  assert_eq(commented.statements[0].reads[0].table, "ods.t")
  assert_eq(commented.statements[0].dynamic_reads.length(), 0)
  // 边界：字符串字面量里的 `{` 不属于表表达式
  let literal = @analyze.extract_deps("SELECT * FROM ods.t WHERE c='{' ;\n")
  assert_eq(literal.statements[0].reads.length(), 1)
  assert_eq(literal.statements[0].reads[0].table, "ods.t")
  assert_eq(literal.statements[0].dynamic_reads.length(), 0)
}

///|
/// G1：render_deps_text 渲染 dynamic_table 行（CLI deps 输出点名占位符）。
test "dynamic_table_rendered_in_deps_text" {
  let r = @analyze.extract_deps("SELECT * FROM {dt_tbl};\n")
  let text = @analyze.render_deps_text(r)
  assert_true(text.contains("dynamic_table {dt_tbl}"))
}
