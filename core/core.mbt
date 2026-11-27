// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: line-level annotated-SQL AST types.

///|
/// Structured error with a stable code and 1-based line position.
pub struct VsqlError {
  code: String
  line: Int
  message: String
}

///|
pub fn VsqlError::VsqlError(code: String, line: Int, message: String) -> VsqlError {
  { code, line, message }
}

///|
/// A `--@var <name> <value>` definition.
pub struct VarDef {
  name: String
  value: String
  line: Int
}

///|
pub fn VarDef::VarDef(name: String, value: String, line: Int) -> VarDef {
  { name, value, line }
}

///|
/// A `--@check <spec>` check specification (pass-through rendered).
pub struct CheckSpec {
  spec: String
  line: Int
}

///|
pub fn CheckSpec::CheckSpec(spec: String, line: Int) -> CheckSpec {
  { spec, line }
}

///|
/// A `--@sql <path>` fragment include.
pub struct SqlInclude {
  path: String
  line: Int
}

///|
pub fn SqlInclude::SqlInclude(path: String, line: Int) -> SqlInclude {
  { path, line }
}

///|
/// A `--@save <path>` save target.
pub struct SaveSpec {
  path: String
  line: Int
}

///|
pub fn SaveSpec::SaveSpec(path: String, line: Int) -> SaveSpec {
  { path, line }
}

///|
/// One line of an annotated document.
///
/// Variant payload order (positional):
/// - `Var`:    name, value, line, raw
/// - `Check`:  spec, line, raw
/// - `Sql`:    path, line, raw
/// - `Save`:   path, line, raw
/// - `Raw`:    text, line
///
/// `Raw` is the pass-through case: SQL text, comments, blank lines and
/// any unrecognized `--@x` annotation. Raw lines are emitted
/// byte-for-byte (after `${name}` substitution).
pub enum Segment {
  Var(String, String, Int, String)
  Check(String, Int, String)
  Sql(String, Int, String)
  Save(String, Int, String)
  Raw(String, Int)
}

///|
/// A scanned annotated-SQL document (line-level AST).
///
/// `segments` holds every input line in order; `vars` / `checks` /
/// `includes` / `saves` are indexed views over the annotation segments.
pub struct Document {
  segments: Array[Segment]
  vars: Array[(String, VarDef)]
  checks: Array[CheckSpec]
  includes: Array[SqlInclude]
  saves: Array[SaveSpec]
  ends_with_newline: Bool
}

///|
pub fn Document::Document(
  segments: Array[Segment],
  vars: Array[(String, VarDef)],
  checks: Array[CheckSpec],
  includes: Array[SqlInclude],
  saves: Array[SaveSpec],
  ends_with_newline: Bool
) -> Document {
  { segments, vars, checks, includes, saves, ends_with_newline }
}
