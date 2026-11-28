// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: Spark SQL implementation (default dialect).

///|
/// Spark SQL dialect.
///
/// - Identifiers are backtick-quoted; embedded backticks are doubled.
/// - The statement transform is identity in W1: pass-through principle
///   (no statement-level rewriting until statement splitting lands in
///   W2).
pub struct SparkDialect {}

///|
pub fn SparkDialect::SparkDialect() -> SparkDialect {
  SparkDialect::{ }
}

///|
pub impl Dialect for SparkDialect with fn name(_) {
  "spark"
}

///|
pub impl Dialect for SparkDialect with fn escape_ident(_, id : String) {
  let sb = StringBuilder()
  sb.write_stringview("`")
  let mut rest : StringView = id
  while rest.length() > 0 {
    match rest.find("`") {
      None => {
        sb.write_stringview(rest)
        break
      }
      Some(p) => {
        sb.write_stringview(rest[0:p])
        sb.write_stringview("``")
        rest = rest[p + 1:]
      }
    }
  }
  sb.write_stringview("`")
  sb.to_string()
}

///|
pub impl Dialect for SparkDialect with fn transform_statement(_, stmt : String) {
  stmt
}
