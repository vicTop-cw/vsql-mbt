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
/// Identity in W3: the pass-through principle (no statement-level rewriting
/// until statement splitting lands). See the file header for the difference
/// points that a future transform pass must handle.
pub impl Dialect for PostgresDialect with fn transform_statement(
  _,
  stmt : String,
) {
  stmt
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
