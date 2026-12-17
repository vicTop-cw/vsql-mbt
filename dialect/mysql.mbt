// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: MySQL implementation.
//
// Scope: prove the Dialect trait stays pluggable beyond the two launch
// dialects. MySQL notes:
// - Identifier quoting: backticks (same as Spark); an embedded ` is doubled.
// - `INSERT OVERWRITE TABLE` has no MySQL equivalent — statements pass
//   through unchanged (identity), consistent with the pass-through principle.
// - Type mapping: Spark SQL -> MySQL logical names; unmapped types pass
//   through unchanged.

///|
/// MySQL dialect.
pub struct MysqlDialect {}

///|
pub fn MysqlDialect::MysqlDialect() -> MysqlDialect {
  MysqlDialect::{ }
}

///|
pub impl Dialect for MysqlDialect with fn name(_) {
  "mysql"
}

///|
/// Quotes an identifier with backticks; embedded backticks are doubled
/// (MySQL escape rule).
pub impl Dialect for MysqlDialect with fn escape_ident(_, id : String) {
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
/// Statement-level transform: MySQL has no `INSERT OVERWRITE TABLE`
/// equivalent — statements pass through unchanged (identity), per the
/// pass-through principle. Kept as an explicit impl site so future MySQL
/// rewrites (e.g. `REPLACE INTO`) have a single home.
pub impl Dialect for MysqlDialect with fn transform_statement(_, stmt : String) -> String {
  stmt
}

///|
/// Spark SQL -> MySQL type mapping (logical names, lowercase).
/// Unmapped types are returned unchanged (pass-through principle).
pub fn mysql_type(spark_type : String) -> String {
  match spark_type.to_lower() {
    "string" => "text"
    "varchar" => "varchar"
    "char" => "char"
    "boolean" => "tinyint"
    "int" => "int"
    "integer" => "int"
    "bigint" => "bigint"
    "smallint" => "smallint"
    "tinyint" => "tinyint"
    "double" => "double"
    "float" => "float"
    "decimal" => "decimal"
    "timestamp" => "datetime"
    "date" => "date"
    "binary" => "blob"
    x => x
  }
}

///|
/// Native parameterized-query placeholder convention per dialect (note
/// field of the dialect diff report).
pub fn mysql_param_note() -> String {
  "MySQL: ? / %s positional placeholders (no named parameters)"
}
