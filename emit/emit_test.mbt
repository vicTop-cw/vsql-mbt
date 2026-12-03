// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: end-to-end emit_sql tests.

///|
test "emit_sql end to end with fragment" {
  match
    @core.scan(
      "--@var schema dwh\n--@include frag.sql\nSELECT '${schema}' AS s;\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(p : String) {
        if p == "frag.sql" {
          Ok("INSERT INTO ${schema}.t1 VALUES (1);\n")
        } else {
          Err("no such fragment: " + p)
        }
      }
      let dialect = @dialect.SparkDialect() as &@dialect.Dialect
      match @emit.emit_sql(doc, dialect, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(r) => {
          assert_eq(
            r.sql,
            "INSERT INTO dwh.t1 VALUES (1);\nSELECT 'dwh' AS s;\n",
          )
          assert_eq(r.saves.length(), 0)
        }
      }
    }
  }
}

///|
test "emit_sql carries save targets" {
  match @core.scan("--@save out/a.sql\n--@save out/b.sql\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(p : String) { Err("no such fragment: " + p) }
      let dialect = @dialect.SparkDialect() as &@dialect.Dialect
      match @emit.emit_sql(doc, dialect, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(r) => {
          assert_eq(r.saves.length(), 2)
          assert_eq(r.saves[0].path, "out/a.sql")
          assert_eq(r.saves[1].line, 2)
        }
      }
    }
  }
}

///|
test "emit_sql missing fragment error" {
  match @core.scan("--@include missing.sql\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(p : String) { Err("no such fragment: " + p) }
      let dialect = @dialect.SparkDialect() as &@dialect.Dialect
      match @emit.emit_sql(doc, dialect, resolve) {
        Err(e) => {
          assert_eq(e.code, "E_SQL_NO_FILE")
          assert_eq(e.line, 1)
        }
        Ok(_) => abort("expected E_SQL_NO_FILE")
      }
    }
  }
}
