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
#derive(Eq)
pub enum DepKind {
  From
  Join
  Insert
  Create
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
/// `@check` specs are `rule target <op> <expected>`, e.g.
/// `rows_loaded > 0` (target `rows_loaded`, op `>`, expected `0`).
/// Specs that do not parse are kept whole in `spec` with `rule`/`op`/
/// `expected` empty (pass-through principle).
pub struct CheckPlan {
  rule : String
  target : String
  op : String
  expected : String
  spec : String
  line : Int32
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
  { rule, target, op, expected, spec, line, }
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
}

///|
pub fn LoopSpec::LoopSpec(
  name : String,
  start : String,
  end : String,
  line : Int32,
  end_line : Int32,
) -> LoopSpec {
  { name, start, end, line, end_line, }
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
) -> Plan {
  { version, template, vars, loops, checks, statements, saves, }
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
