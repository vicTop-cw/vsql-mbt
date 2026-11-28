// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: line-level annotated-SQL AST types.

///|
/// Structured error with a stable code and 1-based line position.
pub struct VsqlError {
  code : String
  line : Int32
  message : String
}

///|
pub fn VsqlError::VsqlError(
  code : String,
  line : Int32,
  message : String,
) -> VsqlError {
  { code, line, message, }
}

///|
/// A `--@var <name> <value>` definition.
pub struct VarDef {
  name : String
  value : String
  line : Int32
}

///|
pub fn VarDef::VarDef(name : String, value : String, line : Int32) -> VarDef {
  { name, value, line, }
}

///|
/// A `--@check <spec>` check specification (pass-through rendered).
pub struct CheckSpec {
  spec : String
  line : Int32
}

///|
pub fn CheckSpec::CheckSpec(spec : String, line : Int32) -> CheckSpec {
  { spec, line, }
}

///|
/// A `--@sql <path>` fragment include.
pub struct SqlInclude {
  path : String
  line : Int32
}

///|
pub fn SqlInclude::SqlInclude(path : String, line : Int32) -> SqlInclude {
  { path, line, }
}

///|
/// A `--@save <path>` save target.
pub struct SaveSpec {
  path : String
  line : Int32
}

///|
pub fn SaveSpec::SaveSpec(path : String, line : Int32) -> SaveSpec {
  { path, line, }
}

///|
/// One line of an annotated document.
///
/// Variant payload order (positional):
/// - `Var`:       name, value, line, raw
/// - `Check`:     spec, line, raw
/// - `Sql`:       path, line, raw
/// - `Save`:      path, line, raw
/// - `LoopStart`: name, start, end, line, raw
/// - `LoopEnd`:   raw, line
/// - `Raw`:       text, line
///
/// `Raw` is the pass-through case: SQL text, comments, blank lines and
/// any unrecognized `--@x` annotation. Raw lines are emitted
/// byte-for-byte (after `${name}` substitution). `LoopStart` / `LoopEnd`
/// are recognized annotations in W2: recorded in `Document.loops` for the
/// plan IR, but still rendered as pass-through (single-layer loop
/// expansion lands with the render pass; W2 keeps emit-sql byte-identical
/// to W1).
pub enum Segment {
  Var(String, String, Int32, String)
  Check(String, Int32, String)
  Sql(String, Int32, String)
  Save(String, Int32, String)
  LoopStart(String, String, String, Int32, String)
  LoopEnd(String, Int32)
  Raw(String, Int32)
}

///|
/// A scanned annotated-SQL document (line-level AST).
///
/// `segments` holds every input line in order; `vars` / `checks` /
/// `includes` / `saves` / `loops` are indexed views over the annotation
/// segments.
pub struct Document {
  segments : Array[Segment]
  vars : Array[(String, VarDef)]
  checks : Array[CheckSpec]
  includes : Array[SqlInclude]
  saves : Array[SaveSpec]
  loops : Array[LoopSpec]
  ends_with_newline : Bool
}

///|
pub fn Document::Document(
  segments : Array[Segment],
  vars : Array[(String, VarDef)],
  checks : Array[CheckSpec],
  includes : Array[SqlInclude],
  saves : Array[SaveSpec],
  loops : Array[LoopSpec],
  ends_with_newline : Bool,
) -> Document {
  { segments, vars, checks, includes, saves, loops, ends_with_newline, }
}
