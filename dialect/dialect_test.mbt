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
