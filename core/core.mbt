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
  kind : String
  dialect : String
  run_form : String
}

///|
/// Legacy constructor (kept): a plain `str` variable, no run dialect.
pub fn VarDef::VarDef(name : String, value : String, line : Int32) -> VarDef {
  { name, value, line, kind: "str", dialect: "", run_form: "", }
}

///|
/// Full constructor (W6 T0r2.2): carries the v2 `kind` (`str` / `expr` /
/// `file` / `run`), the run `dialect` (`sqlite` / `pg` / `mysql` /
/// `oracle` / `spark`; empty = the configured default) and `run_form`
/// (`sql` for `<-`, `file` for `<~`).
pub fn VarDef::with_kind(
  name : String,
  value : String,
  line : Int32,
  kind : String,
  dialect : String,
  run_form : String,
) -> VarDef {
  { name, value, line, kind, dialect, run_form, }
}

///|
/// A `--@check <spec>` check specification (pass-through rendered).
///
/// `mode` / `opts` / `codes` are the Clip-aligned (2026-11-28) structured
/// fields. `mode` is `dep` / `assert` / `tb` / `result` / `legacy` (empty
/// `""` for unparsed). `opts` holds the parsed options in canonical order
/// (stringified; bools as `"1"` / `"0"`). `codes` records stable lint error
/// codes detected while parsing (`E_CHECK_PARAM` / `E_CHECK_INT` /
/// `E_CHECK_CONFLICT`) — scanning itself never fails on check spec content,
/// it only records the codes for `@analyze.lint`.
pub struct CheckSpec {
  spec : String
  line : Int32
  mode : String
  opts : Array[(String, String)]
  codes : Array[String]
}

///|
/// Old-API constructor (kept for compatibility): unparsed check spec with
/// empty `mode` / `opts` / `codes`. New callers should use
/// `CheckSpec::with_mode` after `parse_check_spec`.
pub fn CheckSpec::CheckSpec(spec : String, line : Int32) -> CheckSpec {
  { spec, line, mode: "", opts: [], codes: [], }
}

///|
/// Constructor that carries the Clip-aligned structured fields.
pub fn CheckSpec::with_mode(
  spec : String,
  line : Int32,
  mode : String,
  opts : Array[(String, String)],
  codes : Array[String],
) -> CheckSpec {
  { spec, line, mode, opts, codes, }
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
///
/// G3（PLAN_CLIP_FEATURE_GAP_20261223）：`mode` 是写模式（SaveMode 4 态，
/// clip vkit DataFrameApi.saveMode 对账）——`overwrite`（默认，存量兼容）/
/// `append` / `ignore` / `error`。plan 期声明，目标方言 SQL 按 mode 渲染
/// （overwrite→INSERT OVERWRITE、append→INSERT INTO）；非法 mode 在 scan 层
/// fail-closed（E_SAVE_MODE）。真写表由下游 runtime 做（vsql-mbt 不连库）。
pub struct SaveSpec {
  path : String
  line : Int32
  mode : String
  /// R278: `--@save dir:'<dir>'` 与 `--@save '<file>.sql'` 是两种**不同的
  /// 落盘语义**：`file` = 直接把整段渲染结果写到该路径；`dir` = 每段出一个
  /// 文件、名由段名（循环内再加 `_<循环变量>=<值>`）生成。旧实现把
  /// `dir:'…'` 原样当路径存下来，于是 plan.json 携带 `dir:'out'` 这种
  /// 根本不是路径的字符串、CLI 直接写盘失败（rc=3）。
  kind : String
}

///|
pub fn SaveSpec::SaveSpec(
  path : String,
  line : Int32,
  mode : String,
  kind : String,
) -> SaveSpec {
  { path, line, mode, kind, }
}

///|
/// G3：SaveMode 4 态校验（clip vkit DataFrameApi.saveMode 对账）——
/// 合法集 overwrite/append/ignore/error；非法 mode 返回 false（scan 层据此
/// fail-closed E_SAVE_MODE）。空串视为非法（必须显式声明或走默认构造路径）。
pub fn is_valid_save_mode(m : String) -> Bool {
  m == "overwrite" || m == "append" || m == "ignore" || m == "error"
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
  /// `--@include <path>`(A2,PLAN_ALIGN_GRAMMAR):片段内联,仅负责
  /// includes,不兼任段名;render 期 resolve_fragment 内联。
  Include(String, Int32, String)
  Save(String, Int32, String)
  LoopStart(String, String, String, Int32, String)
  LoopEnd(String, Int32)
  Raw(String, Int32)
  /// `--@after <spec>` (W6): file-level dependency annotation.
  After(String, Int32, String)
  /// `--@block <name> {` (W6): start of an atomic multi-statement block.
  BlockStart(String, Int32, String)
  /// `--}` (W6): the unified block terminator (closes `@block` / `@loop`).
  BlockEnd(String, Int32)
  /// `--@transform <spec>` (transform/sink/dialect alignment): raw spec.
  Transform(String, Int32, String)
  /// `--@sink <spec>`: raw spec, endpoint validation at the parse layer.
  Sink(String, Int32, String)
  /// `--@dialect <name>`: dialect name (normalized at the parse layer).
  Dialect(String, Int32, String)
  /// `--@render <auto|none|vars=...>`: render guard declaration (Clip parity).
  Render(String, Int32, String)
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
  afters : Array[AfterDep]
  doc_segs : Array[DocSeg]
  /// Lines that used the deprecated line form `--@var name value`
  /// (W6 T0r2.2: block form `--@var { ... --}` is the v2 grammar).
  var_line_deprecated : Array[Int32]
  /// `--@transform` entries in declaration order (raw spec, verbatim).
  transforms : Array[TransformSpec]
  /// `--@sink` entries in declaration order (raw spec, verbatim).
  sinks : Array[SinkSpec]
  /// `--@dialect` names in declaration order (normalized at parse layer).
  dialects : Array[String]
  /// `--@render` declarations in document order (render guard, Clip parity).
  render_decls : Array[String]
}

///|
/// One `--@after` entry (`W6`): the file-level dependency target.
///
/// `segs` holds the segment refs of that file: empty = the whole file
/// (`--@after a.vsql`), otherwise each entry is either a 1-based segment
/// number (`#2`, `#[1,3,5]` -> `["1","3","5"]`) or a segment name
/// (`#agg_month`). Resolution against the target file belongs to the
/// project-level builder (later W6 slice); this layer only parses.
pub struct AfterDep {
  file : String
  segs : Array[String]
  line : Int32
  raw : String
}

///|
pub fn AfterDep::AfterDep(
  file : String,
  segs : Array[String],
  line : Int32,
  raw : String,
) -> AfterDep {
  { file, segs, line, raw, }
}

///|
/// One segment of the v2 node model: a modifier-bound SQL region
/// (`kind = "sql"`) or a whole `@loop` block (`kind = "loop"`).
///
/// `idx` is 1-based and is what `--@after file#N` addresses. `name` is the
/// segment name (`@loop` name; empty for unnamed SQL regions — display name
/// then falls back to `file#idx`). `stmts` counts top-level `;` occurrences
/// in the region body (raw count; string/comment awareness is a later slice).
pub struct DocSeg {
  idx : Int32
  kind : String
  name : String
  line : Int32
  end_line : Int32
  stmts : Int32
  afters : Array[AfterDep]
  /// `--@transform` specs attached to this segment (declaration order).
  transforms : Array[String]
  /// `--@sink` specs attached to this segment (declaration order).
  sinks : Array[String]
  /// `--@dialect` name attached to this segment ("" = unset).
  dialect : String
  /// `--@render` guard attached to this segment ("" = unset, Clip parity).
  render_decl : String
}

///|
pub fn DocSeg::DocSeg(
  idx : Int32,
  kind : String,
  name : String,
  line : Int32,
  end_line : Int32,
  stmts : Int32,
  afters : Array[AfterDep],
  transforms : Array[String],
  sinks : Array[String],
  dialect : String,
  render_decl : String,
) -> DocSeg {
  {
    idx,
    kind,
    name,
    line,
    end_line,
    stmts,
    afters,
    transforms,
    sinks,
    dialect,
    render_decl,
  }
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
  afters : Array[AfterDep],
  doc_segs : Array[DocSeg],
  var_line_deprecated : Array[Int32],
  transforms : Array[TransformSpec],
  sinks : Array[SinkSpec],
  dialects : Array[String],
  render_decls : Array[String],
) -> Document {
  {
    segments,
    vars,
    checks,
    includes,
    saves,
    loops,
    ends_with_newline,
    afters,
    doc_segs,
    var_line_deprecated,
    transforms,
    sinks,
    dialects,
    render_decls,
  }
}

///|
/// One `--@transform <spec>` entry: the raw spec is kept verbatim
/// (pass-through principle); structured validation happens in
/// `transform_parse` (P1 slice).
pub struct TransformSpec {
  spec : String
  line : Int32
}

///|
pub fn TransformSpec::TransformSpec(
  spec : String,
  line : Int32,
) -> TransformSpec {
  { spec, line, }
}

///|
/// One `--@sink <spec>` entry: raw spec kept verbatim; endpoint/param
/// validation happens in `sink_parse` (P1 slice).
pub struct SinkSpec {
  spec : String
  line : Int32
}

///|
pub fn SinkSpec::SinkSpec(spec : String, line : Int32) -> SinkSpec {
  { spec, line, }
}
