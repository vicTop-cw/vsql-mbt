// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: SparkDialect tests.
//
// Note (toolchain): trait methods dispatch through the trait reference,
// so the concrete dialect is upcast with `as &Dialect` first.

///|
test "spark dialect name" {
  let d = @dialect.SparkDialect() as &@dialect.Dialect
  assert_eq(d.name(), "spark")
}

///|
test "spark escape_ident wraps in backticks" {
  let d = @dialect.SparkDialect() as &@dialect.Dialect
  assert_eq(d.escape_ident("my_table"), "`my_table`")
  assert_eq(d.escape_ident(""), "``")
  assert_eq(d.escape_ident("we`ird"), "`we``ird`")
}

///|
test "spark transform_statement is identity in W1" {
  let d = @dialect.SparkDialect() as &@dialect.Dialect
  let s = "SELECT 1;\n"
  assert_eq(d.transform_statement(s), s)
}

///|
test "select_dialect: spark/pg/mysql resolve, others E_DIALECT_UNSUPPORTED" {
  match @dialect.select_dialect("spark") {
    Ok(d) => assert_eq(d.name(), "spark")
    Err(m) => abort("select_dialect: \{m}")
  }
  match @dialect.select_dialect("pg") {
    Ok(d) => assert_eq(d.name(), "postgres") // 内部实现名不动(§6)
    Err(m) => abort("select_dialect: \{m}")
  }
  // R222: mysql 有专属渲染器（反引号标识符 + 类型映射）。
  match @dialect.select_dialect("mysql") {
    Ok(d) => assert_eq(d.name(), "mysql")
    Err(m) => abort("select_dialect: \{m}")
  }
  // 合法但无渲染器 → E_DIALECT_UNSUPPORTED(标注不报错由 lint 处理)。
  assert_true(@dialect.select_dialect("sqlite") is Err(_))
  assert_true(@dialect.select_dialect("oracle") is Err(_))
}

///|
test "render_dialect: --@dialect selects renderer (identity) and drops the line" {
  match @core.scan("--@dialect pg\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT 1;\n")
      }
    }
  }
}

///|
test "render_dialect: unsupported dialect keeps verbatim passthrough" {
  // oracle 合法但无渲染器:verbatim 透传(lint 另报 W_DIALECT_UNSUPPORTED)。
  match @core.scan("--@dialect oracle\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT 1;\n")
      }
    }
  }
}

///|
test "render_dialect: no --@dialect behaves like render" {
  match @core.scan("--@var dt 1\nSELECT '${dt}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT '1';\n")
      }
    }
  }
}

///|
test "render_dialect: --@render guard line dropped, body unchanged (W8)" {
  // 守卫行在方言渲染路径与 Var/Save/Dialect 同策略: 声明行不透传。
  match @core.scan("--@render auto\n--@dialect pg\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT 1;\n")
      }
    }
  }
}

///|
test "rewrite_insert_overwrite: 边界语料(Clip 对拍)" {
  // 1. 无 TABLE 关键字的 INSERT OVERWRITE(裸表名形态)— pass through
  //    Clip 语义: INSERT OVERWRITE <table> 也是合法形态
  let s1 = "INSERT OVERWRITE dwd.t1 PARTITION (dt='1') SELECT * FROM s;"
  // 本仓 v1 只识别 "insert overwrite table " 前缀 — 裸形态 pass through
  assert_eq(@dialect.rewrite_insert_overwrite(s1), s1)
  // 2. DIRECTORY 目标 pass through
  let s2 = "INSERT OVERWRITE DIRECTORY '/x/y' SELECT 1;"
  assert_eq(@dialect.rewrite_insert_overwrite(s2), s2)
  // 3. 普通语句不动
  let s3 = "SELECT 1;"
  assert_eq(@dialect.rewrite_insert_overwrite(s3), s3)
  // 4. 带 schema 表名
  let s4 = "INSERT OVERWRITE TABLE dwd.t1 SELECT * FROM s;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s4),
    "DELETE FROM dwd.t1;\nINSERT INTO dwd.t1 SELECT * FROM s;",
  )
  // 5. 大小写不敏感
  let s5 = "insert overwrite table dwd.t1 SELECT * FROM s;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s5),
    "DELETE FROM dwd.t1;\nINSERT INTO dwd.t1 SELECT * FROM s;",
  )
  // 6. PARTITION 未闭合括号 — 安全退化 pass through
  let s6 = "INSERT OVERWRITE TABLE dwd.t1 PARTITION (dt SELECT * FROM s;"
  assert_eq(@dialect.rewrite_insert_overwrite(s6), s6)
}

///|
test "rewrite_insert_overwrite: PARTITION literal keeps case (R250)" {
  // R250: 旧实现从 stmt.to_lower() 切片 PARTITION 子句,DELETE 的 WHERE
  // 被整体小写化 → PARTITION (region='EU-West') 变成 WHERE region='eu-west',
  // 删除落错分区。必须从原始文本切片,保留列名与字面量大小写。
  let s1 = "INSERT OVERWRITE TABLE dwd.t PARTITION (Region='EU-West') SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s1),
    "DELETE FROM dwd.t WHERE Region='EU-West';\nINSERT INTO dwd.t SELECT 1;",
  )
  let s2 = "INSERT OVERWRITE TABLE dwd.t PARTITION (dt='2026-11-28') SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s2),
    "DELETE FROM dwd.t WHERE dt='2026-11-28';\nINSERT INTO dwd.t SELECT 1;",
  )
}

///|
test "rewrite_insert_overwrite: quoted ) inside PARTITION value (R250)" {
  // R250: 旧实现取首个 ')' 作闭合,引号内的 ')' 会截断子句——
  // PARTITION (label='a)b') 产出 WHERE label='a 并让后续 INSERT 前半截断,
  // 整条重写损坏。改为引号感知 + 括号配对的闭合定位。
  let s1 = "INSERT OVERWRITE TABLE t PARTITION (label='a)b') SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s1),
    "DELETE FROM t WHERE label='a)b';\nINSERT INTO t SELECT 1;",
  )
  // 引号内 '' 转义不误判闭合。
  let s2 = "INSERT OVERWRITE TABLE t PARTITION (p='x'')y') SELECT 2;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s2),
    "DELETE FROM t WHERE p='x'')y';\nINSERT INTO t SELECT 2;",
  )
}

///|
test "transform_document: every INSERT OVERWRITE in a multi-stmt document (R251)" {
  // R251: MCP / playground handed the whole rendered document to the
  // statement-level transform, so only the FIRST `INSERT OVERWRITE` matched
  // the prefix and a later one leaked through as invalid PostgreSQL syntax.
  let d = @dialect.PostgresDialect() as &@dialect.Dialect
  let doc = "INSERT OVERWRITE TABLE t1 SELECT a FROM s1;\nINSERT OVERWRITE TABLE t2 PARTITION (dt='2026-12-01') SELECT c FROM s2;\n"
  assert_eq(
    @dialect.transform_document(d, doc),
    "DELETE FROM t1;\nINSERT INTO t1 SELECT a FROM s1;\nDELETE FROM t2 WHERE dt='2026-12-01';\nINSERT INTO t2 SELECT c FROM s2;\n",
  )
}

///|
test "transform_document: unchanged document is byte-identical (R251)" {
  // Identity must stay identity: a document with no `INSERT OVERWRITE` is
  // returned verbatim (trailing newline and blank lines included), so spark /
  // mysql / plain-postgres pass-through keeps its exact bytes.
  let d = @dialect.PostgresDialect() as &@dialect.Dialect
  let doc = "SELECT 1;\n\nSELECT 2;\n"
  assert_eq(@dialect.transform_document(d, doc), doc)
  // Single statement also keeps the old single-statement path.
  let one = "INSERT OVERWRITE TABLE t SELECT 1;"
  assert_eq(
    @dialect.transform_document(d, one),
    "DELETE FROM t;\nINSERT INTO t SELECT 1;",
  )
  // Non-postgres dialects go straight through unchanged.
  let spark = @dialect.SparkDialect() as &@dialect.Dialect
  assert_eq(@dialect.transform_document(spark, doc), doc)
}

///|
test "transform_document: quoted ident / block comment semicolons do not split (R255)" {
  // R255: core.split_statements only understood single quotes and `--`
  // comments, so a `;` inside a double-quoted identifier (`"a;b"`) or a
  // `/* ... */` block comment split the statement — the rewritten document
  // had a line break injected mid-identifier and an unrewritten tail.
  let d = @dialect.PostgresDialect() as &@dialect.Dialect
  let doc = "INSERT OVERWRITE TABLE t1 SELECT \"a;b\" /* x;y */ FROM s1;\nSELECT 2;\n"
  assert_eq(
    @dialect.transform_document(d, doc),
    "DELETE FROM t1;\nINSERT INTO t1 SELECT \"a;b\" /* x;y */ FROM s1;\nSELECT 2;\n",
  )
}

///|
test "rewrite_insert_overwrite: multi-column PARTITION joins with AND (R257)" {
  // R257: `PARTITION (dt='x', region='EU')` is legal Spark. The rewrite pasted
  // the raw pair list into WHERE, emitting `WHERE dt='x', region='EU'` --
  // invalid SQL, silently (exit 0).
  let s = "INSERT OVERWRITE TABLE dwd.t PARTITION (dt='2026-11-28', Region='EU-West') SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s),
    "DELETE FROM dwd.t WHERE dt='2026-11-28' AND Region='EU-West';\nINSERT INTO dwd.t SELECT 1;",
  )
  // a comma inside a quoted value is data, not a separator
  let q = "INSERT OVERWRITE TABLE t PARTITION (label='a,b', dt='1') SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(q),
    "DELETE FROM t WHERE label='a,b' AND dt='1';\nINSERT INTO t SELECT 1;",
  )
  // double space after the table name still finds PARTITION
  let sp = "INSERT OVERWRITE TABLE t  PARTITION (dt='1') SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(sp),
    "DELETE FROM t WHERE dt='1';\nINSERT INTO t SELECT 1;",
  )
}

///|
test "rewrite_insert_overwrite: leading comment does not disable rewrite (R257)" {
  // R257: the prefix check looked at the raw head of the chunk, so any comment
  // above the statement (the normal way to document a load) silently disabled
  // the rewrite and leaked Spark syntax into PostgreSQL output.
  let s = "-- refresh daily\n-- second line\nINSERT OVERWRITE TABLE dwd.t PARTITION (dt='1') SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(s),
    "-- refresh daily\n-- second line\nDELETE FROM dwd.t WHERE dt='1';\nINSERT INTO dwd.t SELECT 1;",
  )
  let b = "/* load */\nINSERT OVERWRITE TABLE t SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(b),
    "/* load */\nDELETE FROM t;\nINSERT INTO t SELECT 1;",
  )
  // comment-only text is not an INSERT: identity
  let only = "-- nothing here\n"
  assert_eq(@dialect.rewrite_insert_overwrite(only), only)
}

///|
test "dialect diff report rewrites EVERY insert overwrite (R257)" {
  // The report's postgres block used the statement-level transform on the whole
  // document, so a second INSERT OVERWRITE showed up as Spark syntax in a
  // section that claims to be the postgres emit.
  let doc = "INSERT OVERWRITE TABLE t1 SELECT 1;\nINSERT OVERWRITE TABLE t2 SELECT 2;\n"
  let report = @dialect.render_diff_report(doc)
  assert_true(report.contains("DELETE FROM t1;"))
  assert_true(report.contains("DELETE FROM t2;"))
  // t2 appears in the template block and in the spark emit only (2 hits = 3
  // split parts); a statement-level transform leaked a third hit.
  assert_eq(report.split("INSERT OVERWRITE TABLE t2").count(), 3)
}

///|
/// R263: the diff report embeds the template verbatim inside a fenced block,
/// while both emits come out of `@core.scan` (BOM stripped, CRLF folded). The
/// raw-text path used to print U+FEFF right after ```vsql and CRLF-authored
/// templates produced a report with mixed line endings — prerequisite
/// contamination the scan boundary already rejects, missed here.
test "dialect diff report normalizes BOM and CRLF in the template block (R263)" {
  let bom : String = "\u{FEFF}"
  let report = @dialect.render_diff_report(
    bom + "INSERT OVERWRITE TABLE t1 SELECT 1;\r\n",
  )
  assert_false(report.contains(bom))
  assert_false(report.contains("\r"))
  assert_true(report.contains("```vsql\nINSERT OVERWRITE TABLE t1 SELECT 1;"))
}

///|
/// R269: the table name ends at ANY whitespace byte, not just the ASCII space.
/// The scan used to run to the first `0x20`, so a newline after the table name
/// (the ordinary layout) was swallowed into the name and the rewrite emitted
///     DELETE FROM dwd.t
///     SELECT;
///     INSERT INTO dwd.t SELECT * FROM ods.s;
/// — an unqualified, malformed DELETE of the entire table (= data loss) at
/// exit 0. A `<TAB>` before `PARTITION (...)` did the same and dropped the
/// predicate.
test "rewrite_insert_overwrite: newline/TAB after table name (R269)" {
  let nl = "INSERT OVERWRITE TABLE dwd.t\nSELECT * FROM ods.s;\n"
  assert_eq(
    @dialect.rewrite_insert_overwrite(nl),
    "DELETE FROM dwd.t;\nINSERT INTO dwd.t SELECT * FROM ods.s;",
  )
  // CRLF and a TAB+PARTITION variant: name ends correctly, predicate kept.
  let crlf = "INSERT OVERWRITE TABLE dwd.t\r\nSELECT * FROM ods.s;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(crlf),
    "DELETE FROM dwd.t;\nINSERT INTO dwd.t SELECT * FROM ods.s;",
  )
  let tab = "INSERT OVERWRITE TABLE dwd.t\tPARTITION (dt='x')\nSELECT * FROM ods.s;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(tab),
    "DELETE FROM dwd.t WHERE dt='x';\nINSERT INTO dwd.t SELECT * FROM ods.s;",
  )
  // two-line layout with a partition clause
  let both = "INSERT OVERWRITE TABLE dwd.t\nPARTITION (dt='x')\nSELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(both),
    "DELETE FROM dwd.t WHERE dt='x';\nINSERT INTO dwd.t SELECT 1;",
  )
}

///|
/// R271: trivia is consumed **by character**, not by whole line. A block
/// comment that shares its line with the statement used to swallow the code
/// after it (the whole line was classified as trivia), so the prefix check saw
/// no `insert overwrite table` and the Spark statement leaked into PostgreSQL
/// output at exit 0 with no diagnostic.
test "rewrite_insert_overwrite: same-line block comment does not disable it (R271)" {
  let inline = "/* note */ INSERT OVERWRITE TABLE dwd.t SELECT * FROM ods.s;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(inline),
    "/* note */ DELETE FROM dwd.t;\nINSERT INTO dwd.t SELECT * FROM ods.s;",
  )
  // The closing line of a multi-line block comment may also carry the code.
  let multi = "/* multi\n   line */ INSERT OVERWRITE TABLE dwd.t PARTITION (dt='x') SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(multi),
    "/* multi\n   line */ DELETE FROM dwd.t WHERE dt='x';\nINSERT INTO dwd.t SELECT 1;",
  )
  // A comment-only document stays identity (nothing to rewrite).
  let only = "/* note */\n"
  assert_eq(@dialect.rewrite_insert_overwrite(only), only)
  // The document-level path (the one the CLI/MCP actually use) agrees.
  let d = @dialect.PostgresDialect() as &@dialect.Dialect
  let got = @dialect.transform_document(
    d, "--@sql s1\n/* note */ INSERT OVERWRITE TABLE dwd.t SELECT * FROM ods.s;\n",
  )
  assert_true(got.contains("DELETE FROM dwd.t;"))
  assert_true(got.contains("INSERT INTO dwd.t SELECT * FROM ods.s;"))
  assert_false(got.contains("INSERT OVERWRITE"))
}

///|
/// R273: a leading CTE clause does not take the write out of reach. Spark
/// accepts `WITH src AS (...) INSERT OVERWRITE TABLE t SELECT ...`; the old
/// head-only prefix check saw `with`, so the whole statement passed through
/// verbatim and Spark syntax leaked into PostgreSQL output at exit 0 with no
/// diagnostic. The CTE belongs to the INSERT in PostgreSQL too, so it rides
/// along after the DELETE.
test "rewrite_insert_overwrite: CTE-prefixed statement is rewritten (R273)" {
  let plain = "WITH src AS (SELECT * FROM ods.s WHERE dt = '2026-12-01')\nINSERT OVERWRITE TABLE dwd.t\nSELECT * FROM src;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(plain),
    "DELETE FROM dwd.t;\nWITH src AS (SELECT * FROM ods.s WHERE dt = '2026-12-01')\nINSERT INTO dwd.t SELECT * FROM src;",
  )
  // A partition clause after the table name is still turned into WHERE.
  let part = "WITH src AS (SELECT * FROM ods.s) INSERT OVERWRITE TABLE dwd.t PARTITION (dt='x') SELECT * FROM src;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(part),
    "DELETE FROM dwd.t WHERE dt='x';\nWITH src AS (SELECT * FROM ods.s)\nINSERT INTO dwd.t SELECT * FROM src;",
  )
  // Guards: not a rewrite site.
  let explain = "EXPLAIN INSERT OVERWRITE TABLE dwd.t SELECT 1;"
  assert_eq(@dialect.rewrite_insert_overwrite(explain), explain)
  let literal = "WITH src AS (SELECT 'insert overwrite table t' AS note FROM ods.s)\nSELECT * FROM src;"
  assert_eq(@dialect.rewrite_insert_overwrite(literal), literal)
  // A CTE whose body holds a nested statement is not mistaken for the head.
  let nested = "WITH src AS (SELECT * FROM ods.s)\nINSERT OVERWRITE TABLE dwd.t\nSELECT * FROM src;"
  let got = @dialect.rewrite_insert_overwrite(nested)
  assert_true(got.contains("DELETE FROM dwd.t;"))
  assert_false(got.contains("INSERT OVERWRITE"))
  // The document-level path (what CLI / MCP use) agrees.
  let d = @dialect.PostgresDialect() as &@dialect.Dialect
  let doc = @dialect.transform_document(
    d, "--@sql s1\nWITH src AS (SELECT * FROM ods.s)\nINSERT OVERWRITE TABLE dwd.t\nSELECT * FROM src;\n",
  )
  assert_true(doc.contains("DELETE FROM dwd.t;"))
  assert_false(doc.contains("INSERT OVERWRITE"))
}

///|
/// R277: 动态分区（Spark 的 `PARTITION (dt)` / `PARTITION (dt, hr)`，分区列没有
/// `=`）无法表达成 PostgreSQL 的静态 `DELETE … WHERE`。旧实现把裸列名直接塞进
/// WHERE，产出 `DELETE FROM t WHERE dt;` / `DELETE FROM t WHERE dt='x' AND hr;`
/// —— 非法 SQL（boolean 表达式缺失语义）却 rc=0、无诊断。checked 形态显式报错；
/// 旧 String 形态保持原样透传（不产生更坏的 SQL）。
test "rewrite_insert_overwrite: dynamic partition key is rejected, not pasted into WHERE (R277)" {
  let dynamic = "INSERT OVERWRITE TABLE dwd.t PARTITION (dt) SELECT dt, 1 FROM ods.s;"
  match @dialect.rewrite_insert_overwrite_checked(dynamic) {
    Ok(got) => abort("dynamic partition must not be rewritten, got: " + got)
    Err(message) => {
      assert_true(message.contains("E_DIALECT_PARTITION"))
      assert_true(message.contains("dynamic partition key 'dt'"))
    }
  }
  // 混合形态：静态列 + 动态列同样拒绝（旧的 `… AND hr` 就是这里产生的）。
  let mixed = "INSERT OVERWRITE TABLE dwd.t PARTITION (dt='x', hr) SELECT 1;"
  assert_true(@dialect.rewrite_insert_overwrite_checked(mixed) is Err(_))
  // 旧 String 形态：原样透传（不半改写、不产非法 SQL）。
  assert_eq(@dialect.rewrite_insert_overwrite(dynamic), dynamic)
  // 文档级 checked 同样报错，且不返回半改写的文档。
  let d = @dialect.PostgresDialect() as &@dialect.Dialect
  let doc = "--@sql s1\nINSERT OVERWRITE TABLE dwd.t SELECT 1;\n--@sql s2\nINSERT OVERWRITE TABLE dwd.t PARTITION (dt) SELECT 1;\n"
  assert_true(@dialect.transform_document_checked(d, doc) is Err(_))
  // 静态分区仍然正常改写（正对照），值里的 `=` 不误判为动态列。
  match
    @dialect.rewrite_insert_overwrite_checked(
      "INSERT OVERWRITE TABLE dwd.t PARTITION (dt='a=b') SELECT 1;",
    ) {
    Ok(got) =>
      assert_eq(
        got, "DELETE FROM dwd.t WHERE dt='a=b';\nINSERT INTO dwd.t SELECT 1;",
      )
    Err(message) => abort("static partition must rewrite, got: " + message)
  }
}

///|
/// R282: `--@dialect` is a **segment modifier** — it binds the SQL segment that
/// immediately follows and is cleared there (SYNTAX 搂4 preamble / USAGE 搂9).
/// The old wiring kept `has_renderer` for the rest of the document, so every
/// later segment was rendered under the same dialect: `--@dialect pg` followed
/// by two `INSERT OVERWRITE TABLE` rewrote **both** into DELETE + INSERT while
/// plan.json gave only the first segment a `dialect` — declaration and execution
/// disagreed.
test "render_dialect: modifier scope ends with the segment it binds (R282)" {
  let src = "--@dialect pg\nINSERT OVERWRITE TABLE dwd.a SELECT 1;\nINSERT OVERWRITE TABLE dwd.b SELECT 2;\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => {
          // segment 1 carries the modifier -> rewritten to DELETE + INSERT
          assert_true(s.contains("DELETE FROM dwd.a;"))
          assert_true(s.contains("INSERT INTO dwd.a SELECT 1;"))
          // segment 2 has no modifier -> stays byte-identical Spark
          assert_false(s.contains("DELETE FROM dwd.b;"))
          assert_true(s.contains("INSERT OVERWRITE TABLE dwd.b SELECT 2;"))
        }
      }
    }
  }
}

///|
/// R282: a loop is ONE node (AGENTS §4), so a modifier in front of it covers the
/// whole body and still ends with the loop, not with the document.
test "render_dialect: modifier covers a whole loop then ends (R282)" {
  let src = "--@dialect pg\n--@loop lp(i) {\nINSERT OVERWRITE TABLE dwd.c SELECT 3;\n--}\nINSERT OVERWRITE TABLE dwd.e SELECT 5;\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => {
          assert_true(s.contains("INSERT INTO dwd.c SELECT 3;"))
          // the loop consumed the modifier: the next statement is untouched
          assert_true(s.contains("INSERT OVERWRITE TABLE dwd.e SELECT 5;"))
        }
      }
    }
  }
}

///|
/// R284: keyword whitespace is not limited to a single ASCII space. The fixed
/// `"insert overwrite table "` prefix check let newline/TAB/double-space
/// layouts leak Spark syntax into PostgreSQL output at exit 0.
test "rewrite_insert_overwrite: whitespace-flexible keyword head (R284)" {
  let expected = "DELETE FROM dwd.t;\nINSERT INTO dwd.t SELECT 1;"
  assert_eq(
    @dialect.rewrite_insert_overwrite(
      "INSERT\nOVERWRITE TABLE dwd.t\nSELECT 1;",
    ),
    expected,
  )
  assert_eq(
    @dialect.rewrite_insert_overwrite(
      "insert  overwrite\tTABLE dwd.t SELECT 1;",
    ),
    expected,
  )
  // CTE path also tolerates newline-separated head
  let got = @dialect.rewrite_insert_overwrite(
    "WITH src AS (SELECT 1 AS a)\nINSERT\nOVERWRITE TABLE dwd.t\nSELECT a FROM src;",
  )
  assert_true(got.contains("DELETE FROM dwd.t;\nWITH src"))
  assert_true(got.contains("INSERT INTO dwd.t SELECT a FROM src;"))
  // EXPLAIN is still not rewritten
  let explain = "EXPLAIN INSERT OVERWRITE TABLE dwd.t SELECT 1;"
  assert_eq(@dialect.rewrite_insert_overwrite(explain), explain)
}

///|
/// R284: per-segment `--@dialect pg` render path must fail closed on a
/// dynamic partition like CLI/MCP/playground (R277), not silently pass the
/// Spark statement through with Ok.
test "render_dialect: dynamic partition fails closed (R284)" {
  let src = "--@dialect pg\nINSERT OVERWRITE TABLE dwd.t PARTITION (dt) SELECT 1;\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @dialect.render_dialect(doc, resolve) {
        Ok(s) => abort("dynamic partition must not pass through: " + s)
        Err(e) => assert_eq(e.code, "E_DIALECT_PARTITION")
      }
    }
  }
}

///|
/// R284: dialect-diff must not print Spark syntax under "Emit under postgres"
/// when the partition is dynamic; render_under fails closed with the same
/// E_DIALECT_PARTITION diagnostic as emit-sql.
test "render_diff_report: dynamic partition fails closed (R284)" {
  let report = @dialect.render_diff_report(
    "INSERT OVERWRITE TABLE dwd.t PARTITION (dt) SELECT 1;\n",
  )
  assert_true(report.contains("dialect error: [E_DIALECT_PARTITION]"))
}
