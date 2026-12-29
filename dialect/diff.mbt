// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: dialect diff report (W3).
//
// `render_diff_report` renders one annotated template under the Spark and
// PostgreSQL dialects and documents the emit differences:
//
// - identifier quoting via each dialect's `Dialect.escape_ident`
//   (Spark: backticks; PostgreSQL: double quotes, embedded doubled)
// - parameter placeholder conventions (vsql named `${name}` is consumed at
//   render time in both; native conventions differ)
// - Spark SQL -> PostgreSQL type mapping rows (via `@dialect.postgres`)
// - the same template emitted under both dialects (postgres rewrites
//   `INSERT OVERWRITE TABLE` via `rewrite_insert_overwrite`; the report locks
//   the divergent output in)
//
// Pure rendering: no IO, no execution.

///|
/// The default sample template for the dialect diff report: it exercises
/// identifier escaping, a partitioned write, and a read with a variable.
pub fn diff_sample_template() -> String {
  "--@var dt 2026-11-28\n" +
  "INSERT OVERWRITE TABLE dwh.t1 PARTITION (dt='${dt}')\n" +
  "SELECT * FROM dwh.t0 WHERE dt = '${dt}';\n"
}

///|
/// Identifier escaping demonstration rows (template, Spark, PostgreSQL).
fn ident_rows() -> Array[(String, String, String)] {
  let spark = SparkDialect() as &Dialect
  let pg = PostgresDialect() as &Dialect
  let rows : Array[(String, String, String)] = []
  for id in ["my_table", "order", "we`ird", "we\"ird"] {
    rows.push((id, spark.escape_ident(id), pg.escape_ident(id)))
  }
  rows
}

///|
/// Type mapping rows (Spark SQL, PostgreSQL).
fn type_rows() -> Array[(String, String)] {
  let src = [
    "string", "int", "bigint", "double", "boolean", "decimal", "timestamp", "date",
    "binary",
  ]
  let out : Array[(String, String)] = []
  for t in src {
    out.push((t, pg_type(t)))
  }
  out
}

///|
/// Renders the dialect diff report (markdown).
pub fn render_diff_report(template : String) -> String {
  // R263: the report embeds the template verbatim inside a fenced block, while
  // both emits below come out of `@core.scan` (which strips a leading BOM and
  // folds CRLF). Without this normalization a BOM-authored template printed
  // U+FEFF right after ```vsql and CRLF files produced a report with mixed
  // line endings — same prerequisite contamination R262 closed for the scan
  // boundary, missed on this raw-text path.
  let template = @core.normalize_source(template)
  let spark = SparkDialect() as &Dialect
  let pg = PostgresDialect() as &Dialect
  let resolve = fn(_ : String) {
    Err("diff report takes self-contained templates")
  }
  let s_sql = render_under(template, spark, resolve)
  let p_sql = render_under(template, pg, resolve)
  let sb = StringBuilder()
  sb.write_stringview("# vsql dialect diff: spark vs postgres\n\n")
  sb.write_stringview(
    "Scope (W3): prove the Dialect trait is pluggable; syntax full-coverage out of scope.\n\n",
  )
  sb.write_stringview("## 1. Identifier escaping\n\n")
  sb.write_stringview("| identifier | spark | postgres |\n")
  sb.write_stringview("|---|---|---|\n")
  for (id, s, p) in ident_rows() {
    sb.write_stringview("| " + id + " | " + s + " | " + p + " |\n")
  }
  sb.write_stringview("\n")
  sb.write_stringview("## 2. Parameter placeholders\n\n")
  sb.write_stringview(
    "vsql template placeholders are named `${name}` and are consumed at render time in **both** dialects (substitution happens before the dialect transform). Native parameterized-query conventions differ:\n\n",
  )
  sb.write_stringview("- " + pg_param_note() + "\n\n")
  sb.write_stringview("## 3. Type mapping (spark -> postgres)\n\n")
  sb.write_stringview("| spark | postgres |\n")
  sb.write_stringview("|---|---|\n")
  for (s, p) in type_rows() {
    sb.write_stringview("| " + s + " | " + p + " |\n")
  }
  sb.write_stringview("\n")
  sb.write_stringview("## 4. Same template, both dialects\n\n")
  sb.write_stringview(
    "The PostgreSQL transform rewrites every Spark `INSERT OVERWRITE TABLE` statement in the document (DELETE + INSERT overwrite semantics, applied per statement via `transform_document`), so the postgres emit below differs from spark accordingly. Escaping / placeholders / type mapping differences live above.\n\n",
  )
  sb.write_stringview("Template:\n\n```vsql\n")
  sb.write_stringview(template)
  sb.write_stringview("\n```\n\n")
  sb.write_stringview("Emit under `spark`:\n\n```sql\n")
  sb.write_stringview(s_sql)
  sb.write_stringview("\n```\n\n")
  sb.write_stringview("Emit under `postgres`:\n\n```sql\n")
  sb.write_stringview(p_sql)
  sb.write_stringview("\n```\n")
  sb.to_string()
}

///|
/// Scans + renders a template under one dialect (self-contained only).
fn render_under(
  template : String,
  dialect : &Dialect,
  resolve : (String) -> Result[String, String],
) -> String {
  match @core.scan(template) {
    Err(e) => "scan error: [" + e.code + "] line " + e.line.to_string()
    Ok(doc) =>
      match @core.render(doc, resolve) {
        Err(e) => "render error: [" + e.code + "] line " + e.line.to_string()
        // R284: fail closed on dynamic partition like every other dialect
        // entry point instead of silently printing Spark syntax under
        // "Emit under postgres".
        Ok(text) =>
          match transform_document_checked(dialect, text) {
            Ok(sql) => sql
            Err(message) => "dialect error: [E_DIALECT_PARTITION] " + message
          }
      }
  }
}
