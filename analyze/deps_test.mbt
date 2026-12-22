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
