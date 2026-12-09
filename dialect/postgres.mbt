// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: PostgreSQL implementation (W3 second dialect).
//
// Scope (per PLAN.md W3): prove the Dialect trait is pluggable — adding a
// dialect is one struct + one impl, no core changes. Syntax full-coverage is
// explicitly out of scope; the known difference points are documented here
// and exercised by the dialect diff report (`@dialect_diff`):
//
// - Identifier quoting: PostgreSQL double-quotes identifiers; an embedded
//   `"` is escaped by doubling it (Spark: backticks, embedded `` ` `` doubled).
// - Parameter placeholders: this template language uses named `${name}`
//   placeholders, which vsql consumes during render in every dialect. The
//   native parameterized-query convention still differs — PostgreSQL uses
//   positional `$1`/`$2`/… placeholders (no named parameters); Spark SQL has
//   no positional placeholders at all (literals only, or bind variables in
//   the catalog API).
// - Type mapping: Spark SQL -> PostgreSQL logical type mapping via
//   `pg_type`; unmapped types pass through unchanged.
// - Spark-specific statements (e.g. `INSERT OVERWRITE`) pass through
//   unchanged: PostgresDialect.transform_statement is identity. Full
//   statement-level transforms land with statement splitting, not in W3.

///|
/// PostgreSQL dialect.
pub struct PostgresDialect {}

///|
pub fn PostgresDialect::PostgresDialect() -> PostgresDialect {
  PostgresDialect::{ }
}

///|
pub impl Dialect for PostgresDialect with fn name(_) {
  "postgres"
}

///|
/// Quotes an identifier with double quotes; embedded double quotes are
/// doubled (PostgreSQL escape rule).
pub impl Dialect for PostgresDialect with fn escape_ident(_, id : String) {
  let sb = StringBuilder()
  sb.write_stringview("\"")
  let mut rest : StringView = id
  while rest.length() > 0 {
    match rest.find("\"") {
      None => {
        sb.write_stringview(rest)
        break
      }
      Some(p) => {
        sb.write_stringview(rest[0:p])
        sb.write_stringview("\"\"")
        rest = rest[p + 1:]
      }
    }
  }
  sb.write_stringview("\"")
  sb.to_string()
}

///|
/// Statement-level rewrite (W8): Spark `INSERT OVERWRITE TABLE` -> the
/// PostgreSQL equivalent (DELETE + INSERT overwrite semantics). See
/// `rewrite_insert_overwrite` below. Everything else passes through.
pub impl Dialect for PostgresDialect with fn transform_statement(
  _,
  stmt : String,
) -> String {
  rewrite_insert_overwrite(stmt)
}

///|
/// Case-insensitive ASCII lowercase (statement-keyword scanning only).
fn ascii_lower_pg(s : String) -> String {
  let sb = StringBuilder()
  for i in 0..<s.length() {
    let code = s[i].to_int()
    if code >= 65 && code <= 90 {
      sb.write_char((code + 32).to_char().unwrap())
    } else {
      sb.write_char(code.to_char().unwrap())
    }
  }
  sb.to_string()
}

///|
/// Rewrites Spark `INSERT OVERWRITE TABLE <table> [PARTITION (col = val)]`
/// into the PostgreSQL equivalent: `DELETE FROM <table> [WHERE col = val]`
/// followed by `INSERT INTO <table> ...` (the remainder, verbatim).
///
/// - Matching is case-insensitive on the keywords; the SELECT body is kept
///   verbatim (render placeholders already resolved upstream).
/// - `INSERT OVERWRITE DIRECTORY ...` (filesystem target) and every other
///   statement pass through unchanged (identity) — PostgreSQL has no
///   equivalent for a filesystem write.
pub fn rewrite_insert_overwrite(stmt : String) -> String {
  let low = ascii_lower_pg(stmt)
  let prefix = "insert overwrite table "
  if !(low.has_prefix(prefix)) {
    return stmt
  }
  let body_start = prefix.length()
  // table name: up to the first ASCII space
  let n = stmt.length()
  let mut i = body_start
  while i < n && stmt[i].to_int() != 32 {
    i += 1
  }
  let table = stmt[body_start:i].to_owned()
  let mut where_clause = ""
  // optional PARTITION (col = val) — single-column Spark style
  // (i points at the space right after the table name)
  let low_after_table = low[i:]
  if low_after_table.has_prefix(" partition ") {
    match (low_after_table.find("("), low_after_table.find(")")) {
      (Some(o), Some(c)) if c > o => {
        let part = low_after_table[o + 1:c].to_owned().trim().to_owned()
        where_clause = " WHERE " + part
        i = i + c + 1
      }
      _ => return stmt
    }
  }
  let select_body = stmt[i:].to_owned()
  // 规范形式: 去掉 SELECT 段开头的行首空白(fixture 的 SELECT 常在新行)
  let sb = StringBuilder()
  sb.write_string("DELETE FROM ")
  sb.write_string(table)
  sb.write_string(where_clause)
  sb.write_string(";\nINSERT INTO ")
  sb.write_string(table)
  sb.write_string(" ")
  sb.write_string(select_body.trim().to_owned())
  sb.to_string()
}

///|
/// Spark SQL -> PostgreSQL type mapping (logical names, lowercase).
/// Unmapped types are returned unchanged (pass-through principle).
pub fn pg_type(spark_type : String) -> String {
  match spark_type.to_lower() {
    "string" => "text"
    "varchar" => "text"
    "char" => "character"
    "boolean" => "boolean"
    "int" => "int4"
    "integer" => "int4"
    "bigint" => "int8"
    "smallint" => "int2"
    "tinyint" => "int2"
    "double" => "float8"
    "float" => "float4"
    "decimal" => "numeric"
    "timestamp" => "timestamp"
    "date" => "date"
    "binary" => "bytea"
    x => x
  }
}

///|
/// Native parameterized-query placeholder convention per dialect (note
/// field of the dialect diff report). vsql's own template placeholders are
/// named `${name}` and are consumed at render time in every dialect.
pub fn pg_param_note() -> String {
  "PostgreSQL: positional $1, $2, … (no named parameters)  |  " +
  "Spark SQL: no positional placeholders (literals or catalog bind variables)"
}
