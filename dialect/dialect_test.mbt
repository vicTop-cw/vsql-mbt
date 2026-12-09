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
test "select_dialect: spark/pg resolve, others E_DIALECT_UNSUPPORTED" {
  match @dialect.select_dialect("spark") {
    Ok(d) => assert_eq(d.name(), "spark")
    Err(m) => abort("select_dialect: \{m}")
  }
  match @dialect.select_dialect("pg") {
    Ok(d) => assert_eq(d.name(), "postgres") // 内部实现名不动(§6)
    Err(m) => abort("select_dialect: \{m}")
  }
  // 合法但无渲染器 → E_DIALECT_UNSUPPORTED(标注不报错由 lint 处理)。
  assert_true(@dialect.select_dialect("mysql") is Err(_))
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
