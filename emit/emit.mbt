// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: the emit-sql pipeline.

///|
/// Result of emitting a scanned document to a target dialect.
pub struct EmitResult {
  sql : String
  saves : Array[@core.SaveSpec]
}

///|
pub fn EmitResult::EmitResult(
  sql : String,
  saves : Array[@core.SaveSpec],
) -> EmitResult {
  { sql, saves, }
}

///|
/// Emits a scanned document to target-dialect SQL.
///
/// Pipeline: `render` (variable substitution, fragment inlining,
/// pass-through) -> `@dialect.transform_document` (R257: document-level, so
/// every statement in the rendered text is transformed -- never only the
/// first one).
/// `resolve_fragment` loads `--@sql` fragment content; core stays
/// IO-free, the adapter supplies the loader.
pub fn emit_sql(
  doc : @core.Document,
  dialect : &@dialect.Dialect,
  resolve_fragment : (String) -> Result[String, String],
) -> Result[EmitResult, @core.VsqlError] {
  match @core.render(doc, resolve_fragment) {
    Err(e) => Err(e)
    Ok(text) =>
      match @dialect.transform_document_checked(dialect, text) {
        Ok(sql) => Ok(EmitResult(sql, doc.saves))
        Err(message) => Err(@core.VsqlError("E_DIALECT_PARTITION", 1, message))
      }
  }
}
