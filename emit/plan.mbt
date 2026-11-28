// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: plan.json schema v1 builder and JSON serialization.
//
// `build_plan` walks a scanned document + its rendered SQL and produces the
// structured `@core.Plan`. `emit_plan` serializes it to `plan.json` using
// only the core `json` package — emit stays free of third-party dependencies.
//
// Pipeline: `@core.scan` -> `@core.render` (via resolve_fragment) ->
// `@analyze.extract_deps` / `@analyze.lint` -> `build_plan` -> `Json`.
// The document, rendered SQL and fragment resolver are supplied by the
// adapter; this module does no IO.

///|
/// Builds the plan IR for a scanned document.
///
/// `rendered` is the full rendered SQL (variable-substituted, fragments
/// inlined). The document supplies annotations; the rendered SQL supplies
/// statement structure, dependencies and partition predicates.
pub fn build_plan(
  doc : @core.Document,
  rendered : String,
  template : String,
) -> @core.Plan {
  let deps = @analyze.extract_deps(rendered)
  let checks = check_plans(doc)
  let var_defs = var_defs_of(doc)
  let lines = @analyze.split_sql_lines(rendered)

  let stmts : Array[@core.Stmt] = []
  for ds in deps.statements {
    let text = stmt_text(lines, ds.start_line)
    stmts.push(
      @core.Stmt(
        text,
        ds.start_line,
        block_deps_to_plan(ds),
        ds.partitions,
        ds.full_table_scan,
      ),
    )
  }

  @core.Plan(
    @core.PLAN_VERSION,
    template,
    var_defs,
    doc.loops,
    checks,
    stmts,
    doc.saves,
  )
}

///|
/// Emits the plan as a JSON string (2-space indent, trailing newline).
pub fn emit_plan(plan : @core.Plan) -> String {
  let json = plan_to_json(plan)
  json.stringify(indent=2) + "\n"
}

///|
/// Serializes the plan to a `Json` value following schema v1.
pub fn plan_to_json(plan : @core.Plan) -> @json.Json {
  let vars : Array[@json.Json] = []
  for v in plan.vars {
    let p : Array[(String, @json.Json)] = []
    p.push(("name", @json.Json::string(v.name)))
    p.push(("value", @json.Json::string(v.value)))
    p.push(("line", @json.Json::number(v.line.to_double())))
    vars.push(obj(p))
  }
  let loops : Array[@json.Json] = []
  for l in plan.loops {
    let p : Array[(String, @json.Json)] = []
    p.push(("name", @json.Json::string(l.name)))
    p.push(("start", @json.Json::string(l.start)))
    p.push(("end", @json.Json::string(l.end)))
    p.push(("line", @json.Json::number(l.line.to_double())))
    p.push(("end_line", @json.Json::number(l.end_line.to_double())))
    loops.push(obj(p))
  }
  let checks : Array[@json.Json] = []
  for c in plan.checks {
    let p : Array[(String, @json.Json)] = []
    p.push(("rule", @json.Json::string(c.rule)))
    p.push(("target", @json.Json::string(c.target)))
    p.push(("op", @json.Json::string(c.op)))
    p.push(("expected", @json.Json::string(c.expected)))
    p.push(("spec", @json.Json::string(c.spec)))
    p.push(("line", @json.Json::number(c.line.to_double())))
    checks.push(obj(p))
  }
  let stmts : Array[@json.Json] = []
  for s in plan.statements {
    let dep_objs : Array[@json.Json] = []
    for d in s.deps {
      let p : Array[(String, @json.Json)] = []
      p.push(("kind", @json.Json::string(@analyze.kind_name(d.kind))))
      p.push(("table", @json.Json::string(d.table)))
      p.push(("line", @json.Json::number(d.line.to_double())))
      dep_objs.push(obj(p))
    }
    let part_objs : Array[@json.Json] = []
    for pt in s.partitions {
      let p : Array[(String, @json.Json)] = []
      p.push(("column", @json.Json::string(pt.column)))
      p.push(("value", @json.Json::string(pt.value)))
      part_objs.push(obj(p))
    }
    let p : Array[(String, @json.Json)] = []
    p.push(("line", @json.Json::number(s.line.to_double())))
    p.push(("deps", @json.Json::array(dep_objs)))
    p.push(("partitions", @json.Json::array(part_objs)))
    p.push(("full_table_scan", @json.Json::boolean(s.full_table_scan)))
    p.push(("text", @json.Json::string(s.text)))
    stmts.push(obj(p))
  }
  let saves : Array[@json.Json] = []
  for sv in plan.saves {
    let p : Array[(String, @json.Json)] = []
    p.push(("path", @json.Json::string(sv.path)))
    p.push(("line", @json.Json::number(sv.line.to_double())))
    saves.push(obj(p))
  }
  let p : Array[(String, @json.Json)] = []
  p.push(("version", @json.Json::number(plan.version.to_double())))
  p.push(("template", @json.Json::string(plan.template)))
  p.push(("vars", @json.Json::array(vars)))
  p.push(("loops", @json.Json::array(loops)))
  p.push(("checks", @json.Json::array(checks)))
  p.push(("statements", @json.Json::array(stmts)))
  p.push(("saves", @json.Json::array(saves)))
  obj(p)
}

///|
/// Parses a `@check` spec `rule target <op> <expected>` into a structured
/// `CheckPlan`. Specs that do not parse keep the whole spec in `spec` with
/// the structured fields empty (pass-through principle).
pub fn check_plans(doc : @core.Document) -> Array[@core.CheckPlan] {
  let out : Array[@core.CheckPlan] = []
  for c in doc.checks {
    out.push(parse_check(c.spec, c.line))
  }
  out
}

///|
/// Parses one check spec into a `CheckPlan`.
///
/// Grammar (v0): `<target> <op> <expected>`. The operator is the first token
/// (scanned left-to-right, skipping the leading target tokens) that is a
/// recognized check operator. Tokens before it form the target, tokens after
/// it form the expected. Specs with no operator keep the whole spec in `spec`
/// with the structured fields empty (pass-through principle). The `rule` field
/// is reserved for a future check-kind prefix and is always "" in v0.
fn parse_check(spec : String, line : Int32) -> @core.CheckPlan {
  let parts = split_words(spec)
  let n = parts.length()
  let mut op_pos : Int32 = -1
  let mut i : Int32 = 1
  while i < n {
    if is_check_op(parts[i]) {
      op_pos = i
      i = n
    } else {
      i = i + 1
    }
  }
  if op_pos < 1 {
    return @core.CheckPlan("", "", "", "", spec, line)
  }
  let target_parts : Array[String] = []
  let mut j : Int32 = 0
  while j < op_pos {
    target_parts.push(parts[j])
    j = j + 1
  }
  let target = join_words(target_parts, " ")
  let op = parts[op_pos]
  let expected_parts : Array[String] = []
  let mut k : Int32 = op_pos + 1
  while k < n {
    expected_parts.push(parts[k])
    k = k + 1
  }
  let expected = join_words(expected_parts, " ")
  @core.CheckPlan("", target, op, expected, spec, line)
}

///|
/// True for recognized check operators.
fn is_check_op(op : String) -> Bool {
  let a : Bool = op == ">" || op == "<" || op == ">=" || op == "<="
  let b : Bool = op == "==" || op == "!=" || op == "="
  let c : Bool = op == "in" || op == "exists" || op == "contains"
  a || b || c
}

///|
/// Splits a check spec into whitespace-separated tokens.
fn split_words(s : String) -> Array[String] {
  let out : Array[String] = []
  let mut cur = StringBuilder()
  let n = s.length()
  let mut i : Int32 = 0
  while i < n {
    let c = s[i]
    if c == 0x20 || c == 0x09 {
      let t = cur.to_string()
      if !t.is_empty() {
        out.push(t)
      }
      cur = StringBuilder()
    } else {
      cur.write_stringview(s[i:i + 1])
    }
    i = i + 1
  }
  let t = cur.to_string()
  if !t.is_empty() {
    out.push(t)
  }
  out
}

///|
/// Joins an array of strings with a separator.
fn join_words(parts : Array[String], sep : String) -> String {
  let sb = StringBuilder()
  let mut first = true
  for p in parts {
    if !first {
      sb.write_stringview(sep)
    }
    sb.write_stringview(p)
    first = false
  }
  sb.to_string()
}

///|
/// Extracts the statement text starting at 1-based line `n`: non-blank lines
/// up to the next blank line (or end of document). Line numbers are
/// contiguous, so the scan starts at index `n - 1` (O(k), not O(n)).
fn stmt_text(lines : Array[@analyze.SqlLine], n : Int32) -> String {
  let parts : Array[String] = []
  let mut i : Int32 = n - 1
  while i < lines.length() {
    let t = lines[i].text
    if t.trim().is_empty() {
      if parts.length() > 0 {
        break
      }
    } else {
      parts.push(t)
    }
    i = i + 1
  }
  join_words(parts, "\n")
}

///|
/// Converts a dependency statement's edges into `@core.TableDep` values.
fn block_deps_to_plan(ds : @analyze.DepStmt) -> Array[@core.TableDep] {
  let out : Array[@core.TableDep] = []
  for e in ds.reads {
    out.push(@core.TableDep(e.kind, e.table, e.line))
  }
  for e in ds.writes {
    out.push(@core.TableDep(e.kind, e.table, e.line))
  }
  out
}

///|
/// Unwraps `doc.vars` (an array of `(name, VarDef)` pairs) to `Array[VarDef]`.
fn var_defs_of(doc : @core.Document) -> Array[@core.VarDef] {
  let out : Array[@core.VarDef] = []
  for (_n, v) in doc.vars {
    out.push(v)
  }
  out
}

///|
/// Builds a JSON object from an ordered pair list.
fn obj(pairs : Array[(String, @json.Json)]) -> @json.Json {
  @json.Json::object(Map(pairs))
}
