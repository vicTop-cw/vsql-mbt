// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: plan.json schema v1 — the structured IR over a scanned document.
//
// The plan IR is pure data: no IO, no dialect, no execution. It is built by
// `@analyze.build_plan` (which walks the `Document`) and serialized to JSON by
// `@emit.emit_plan` using only the core `json` package, keeping core and emit
// free of third-party dependencies.

///|
/// A partition column with an optional literal predicate, e.g. `PARTITION (dt='2026-11-28')`
/// or a partition filter such as `WHERE dt = '2026-11-28'`.
pub struct PartitionSpec {
  column : String
  value : String
}

///|
pub fn PartitionSpec::PartitionSpec(
  column : String,
  value : String,
) -> PartitionSpec {
  { column, value, }
}

///|
/// A table-level dependency extracted from a rendered statement.
///
/// - `From` / `Join`: read sources.
/// - `Insert`: write target (`INSERT INTO` / `INSERT OVERWRITE`).
/// - `Create`: write target (`CREATE TABLE [IF NOT EXISTS]`).
/// - `Update` / `Delete` / `Merge`: write targets of the DML statements
///   (`UPDATE t SET ...`, `DELETE FROM t`, `MERGE INTO t USING s ...`).
///   R256: these used to be invisible or misread as reads; `kind_name` still
///   renders every write kind as `"write"`, so the plan JSON contract is
///   unchanged (additive only).
#derive(Eq)
pub enum DepKind {
  From
  Join
  Insert
  Create
  Update
  Delete
  Merge
}

///|
/// One extracted table dependency.
pub struct TableDep {
  kind : DepKind
  table : String
  line : Int32
}

///|
pub fn TableDep::TableDep(
  kind : DepKind,
  table : String,
  line : Int32,
) -> TableDep {
  { kind, table, line, }
}

///|
/// A structured `@check` plan entry.
///
/// `mode` / `opts` are the Clip-aligned (2026-11-28) structured fields
/// (`dep` / `assert` / `tb` / `result` / `legacy`). `rule` / `target` /
/// `op` / `expected` are the v0 fields (the `target <op> <expected>`
/// grammar); `target` / `op` / `expected` are populated for `legacy` mode
/// and empty otherwise. `spec` keeps the normalized spec string for
/// pass-through. `PLAN_VERSION` stays 1 — new fields are additive and
/// consumers ignore unknown keys.
pub struct CheckPlan {
  rule : String
  target : String
  op : String
  expected : String
  spec : String
  line : Int32
  mode : String
  opts : Array[(String, String)]
}

///|
pub fn CheckPlan::CheckPlan(
  rule : String,
  target : String,
  op : String,
  expected : String,
  spec : String,
  line : Int32,
) -> CheckPlan {
  { rule, target, op, expected, spec, line, mode: "", opts: [], }
}

///|
/// Constructor carrying the Clip-aligned `mode` / `opts` fields.
pub fn CheckPlan::with_mode(
  rule : String,
  target : String,
  op : String,
  expected : String,
  spec : String,
  line : Int32,
  mode : String,
  opts : Array[(String, String)],
) -> CheckPlan {
  { rule, target, op, expected, spec, line, mode, opts, }
}

///|
/// One rendered statement in the plan, with its extracted dependencies.
pub struct Stmt {
  text : String
  line : Int32
  deps : Array[TableDep]
  partitions : Array[PartitionSpec]
  full_table_scan : Bool
}

///|
pub fn Stmt::Stmt(
  text : String,
  line : Int32,
  deps : Array[TableDep],
  partitions : Array[PartitionSpec],
  full_table_scan : Bool,
) -> Stmt {
  { text, line, deps, partitions, full_table_scan, }
}

///|
/// A loop block: `--@loop <name> in <start>..<end>` ... `--@endloop`.
pub struct LoopSpec {
  name : String
  start : String
  end : String
  line : Int32
  end_line : Int32
  /// `parallel_work_id` header param, verbatim ("${var}" refs included;
  /// empty = unset = 并行,调度属性).
  parallel_work_id : String
  /// Expansion strategy (§2.2): "static" for a literal range of ≤100
  /// instances, "dynamic" otherwise (>100 auto-downgrades, non-literal
  /// ranges are dynamic by definition).
  mode : String
  /// paren canonical 形态(§F5)的循环变量名;range 形态(mbt 私有扩展)为空串。
  /// (JSON 键仍为 "var"——`var` 是 MoonBit 保留字,字段名用 loop_var。)
  loop_var : String
  /// paren canonical 形态的列表分隔符(缺省 `,`);range 形态为空串。
  sep : String
}

///|
pub fn LoopSpec::LoopSpec(
  name : String,
  start : String,
  end : String,
  line : Int32,
  end_line : Int32,
  parallel_work_id : String,
  mode : String,
  loop_var : String,
  sep : String,
) -> LoopSpec {
  { name, start, end, line, end_line, parallel_work_id, mode, loop_var, sep, }
}

///|
/// Segment-level annotations in the plan (transform/sink/dialect 对齐 S6):
/// `key` is the stable `<file>#<idx>` node key; `transforms` / `sinks`
/// hold the specs attached to the segment in declaration order and
/// `dialect` the normalized `--@dialect` name ("" = unset). PLAN_VERSION
/// stays 1 — additive field, consumers ignore unknown keys.
pub struct SegmentPlan {
  key : String
  transforms : Array[String]
  sinks : Array[String]
  dialect : String
}

///|
pub fn SegmentPlan::SegmentPlan(
  key : String,
  transforms : Array[String],
  sinks : Array[String],
  dialect : String,
) -> SegmentPlan {
  { key, transforms, sinks, dialect, }
}

///|
/// The full plan IR (schema v1) for a scanned document.
pub struct Plan {
  version : Int32
  template : String
  vars : Array[VarDef]
  loops : Array[LoopSpec]
  checks : Array[CheckPlan]
  statements : Array[Stmt]
  saves : Array[SaveSpec]
  /// Per-segment annotations (transform/sink/dialect), declaration order.
  segments : Array[SegmentPlan]
}

///|
pub fn Plan::Plan(
  version : Int32,
  template : String,
  vars : Array[VarDef],
  loops : Array[LoopSpec],
  checks : Array[CheckPlan],
  statements : Array[Stmt],
  saves : Array[SaveSpec],
  segments : Array[SegmentPlan],
) -> Plan {
  { version, template, vars, loops, checks, statements, saves, segments, }
}

///|
/// Plan schema version constant.
pub const PLAN_VERSION : Int32 = 1

///|
/// Reads-side dependency kind (FROM / JOIN).
pub fn DepKind::read() -> DepKind {
  From
}

///|
/// Join-side dependency kind (JOIN).
pub fn DepKind::join() -> DepKind {
  Join
}

///|
/// Insert-side dependency kind (INSERT INTO / INSERT OVERWRITE).
pub fn DepKind::insert() -> DepKind {
  Insert
}

///|
/// Create-side dependency kind (CREATE TABLE).
pub fn DepKind::create() -> DepKind {
  Create
}

///|
/// Update-side dependency kind (`UPDATE <t>` write target).
pub fn DepKind::update() -> DepKind {
  Update
}

///|
/// Delete-side dependency kind (`DELETE FROM <t>` write target).
pub fn DepKind::delete() -> DepKind {
  Delete
}

///|
/// Merge-side dependency kind (`MERGE INTO <t>` write target).
pub fn DepKind::merge() -> DepKind {
  Merge
}
