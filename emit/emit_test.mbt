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

///|
test "emit_sql rewrites every insert overwrite (R257)" {
  match
    @core.scan(
      "INSERT OVERWRITE TABLE t1 SELECT 1;\nINSERT OVERWRITE TABLE t2 SELECT 2;\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      let dialect = @dialect.PostgresDialect() as &@dialect.Dialect
      match @emit.emit_sql(doc, dialect, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(r) => {
          assert_false(r.sql.contains("INSERT OVERWRITE"))
          assert_true(r.sql.contains("DELETE FROM t1;"))
          assert_true(r.sql.contains("DELETE FROM t2;"))
        }
      }
    }
  }
}

///|
/// R284: emit_sql must fail closed on a dynamic partition instead of
/// swallowing the dialect error and returning Spark syntax under PostgreSQL.
test "emit_sql dynamic partition fails closed (R284)" {
  match @core.scan("INSERT OVERWRITE TABLE dwd.t PARTITION (dt) SELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      let dialect = @dialect.PostgresDialect() as &@dialect.Dialect
      match @emit.emit_sql(doc, dialect, resolve) {
        Ok(r) => abort("dynamic partition must not emit: " + r.sql)
        Err(e) => assert_eq(e.code, "E_DIALECT_PARTITION")
      }
    }
  }
}
