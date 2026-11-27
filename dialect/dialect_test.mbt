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
