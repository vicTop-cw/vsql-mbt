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
  // R253: plan-side paths stay POSIX-shaped (AGENTS §7.2). The CLI used to
  // copy the raw argv here, so `emit-plan temp\p.vsql` wrote
  // `"template": "temp\\p.vsql"` on Windows — the same invocation then hashed
  // and compared differently from Linux, breaking the byte-identical plan
  // contract (`segments[].key` inherits the same string).
  let template = posix_path(template)

  let stmts : Array[@core.Stmt] = []
  for ds in deps.statements {
    let text = stmt_text(lines, ds.start_line, ds.end_line)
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

  // 段级注解(transform/sink/dialect,S6):key = <file>#<idx>。
  let seg_plans : Array[@core.SegmentPlan] = []
  for seg in doc.doc_segs {
    seg_plans.push(
      @core.SegmentPlan(
        template + "#" + seg.idx.to_string(),
        seg.transforms,
        seg.sinks,
        seg.dialect,
      ),
    )
  }

  // R260: `--@save` targets are plan-side paths too, so they follow the same
  // POSIX contract as `template` / `segments[].key` (AGENTS §7.2). R253 fixed
  // only the template, so `--@save out\daily.sql` still wrote
  // `"path": "out\\daily.sql"` into plan.json / plan.db — the same template
  // then produced different plan bytes on Windows than on Linux. The CLI's own
  // write path keeps `doc.saves` untouched, so Windows still writes to the
  // literal path; only the exchanged plan is normalized.
  let saves : Array[@core.SaveSpec] = []
  for sv in doc.saves {
    saves.push(@core.SaveSpec(posix_path(sv.path), sv.line, sv.mode, sv.kind))
  }

  @core.Plan(
    @core.PLAN_VERSION,
    template,
    var_defs,
    doc.loops,
    checks,
    stmts,
    saves,
    seg_plans,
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
    // R264: SYNTAX §7 spells `vars[]` as `{name, value, line}` **plus**
    // `kind` / `dialect` / `run_form`, and plan.db has carried those three
    // columns all along (`INSERT INTO vars VALUES (…, kind, dialect,
    // run_form)`). The JSON view dropped them, so `plan.json` — the sole
    // exchange contract — could not tell `ids <- @run_pg 'select …'` (value =
    // SQL to run) from the literal `ids <- 'select …'`; a runtime reading the
    // plan bound the raw SQL text as the variable value. Both views are now
    // the same content again (AGENTS §1).
    p.push(("kind", @json.Json::string(v.kind)))
    p.push(("dialect", @json.Json::string(v.dialect)))
    p.push(("run_form", @json.Json::string(v.run_form)))
    vars.push(obj(p))
  }
  let loops : Array[@json.Json] = []
  for l in plan.loops {
    let p : Array[(String, @json.Json)] = []
    if l.loop_var != "" {
      // paren canonical 款(§F5):对齐 vools job_to_plan.loops[] 逐字段。
      p.push(("name", @json.Json::string(l.name)))
      p.push(("var", @json.Json::string(l.loop_var)))
      p.push(("sep", @json.Json::string(l.sep)))
      p.push(("line", @json.Json::number(l.line.to_double())))
      p.push(("end_line", @json.Json::number(l.end_line.to_double())))
      // R264: `parallel_work_id` 是纯调度属性(不建边、不改图),它只在 plan
      // 里存在才可能被执行器读到。plan.db 的 loops 表一直有这一列,JSON 却
      // 丢了 → canonical paren 款的串行钉定在唯一交换契约里不可见。
      p.push(("parallel_work_id", @json.Json::string(l.parallel_work_id)))
      p.push(("mode", @json.Json::string(l.mode)))
    } else {
      // range 形态(mbt 私有扩展):保持既有六字段契约(as-was,金样为准),
      // 并按 §7 的 range 款追加 `parallel_work_id`(R264)。
      p.push(("name", @json.Json::string(l.name)))
      p.push(("start", @json.Json::string(l.start)))
      p.push(("end", @json.Json::string(l.end)))
      p.push(("line", @json.Json::number(l.line.to_double())))
      p.push(("end_line", @json.Json::number(l.end_line.to_double())))
      p.push(("parallel_work_id", @json.Json::string(l.parallel_work_id)))
      p.push(("mode", @json.Json::string(l.mode)))
    }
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
    p.push(("mode", @json.Json::string(c.mode)))
    p.push(("opts", opts_to_json(c.opts)))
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
    // G3：mode 写模式进 plan.json（SaveMode 4 态，下游 runtime 按此渲染写语义）
    p.push(("mode", @json.Json::string(sv.mode)))
    // R278：kind 区分落盘语义（file=整段写该路径 / dir=每段一个文件）。
    // 只落在一个视图里会让下游把目录当文件名写——两视图同内容（AGENTS §1）。
    p.push(("kind", @json.Json::string(sv.kind)))
    saves.push(obj(p))
  }
  let segs : Array[@json.Json] = []
  for sp in plan.segments {
    let tr : Array[@json.Json] = []
    for t in sp.transforms {
      tr.push(@json.Json::string(t))
    }
    let sk : Array[@json.Json] = []
    for s in sp.sinks {
      sk.push(@json.Json::string(s))
    }
    segs.push(
      obj([
        ("key", @json.Json::string(sp.key)),
        ("transforms", @json.Json::array(tr)),
        ("sinks", @json.Json::array(sk)),
        ("dialect", @json.Json::string(sp.dialect)),
      ]),
    )
  }
  let p : Array[(String, @json.Json)] = []
  p.push(("version", @json.Json::number(plan.version.to_double())))
  p.push(("template", @json.Json::string(plan.template)))
  p.push(("vars", @json.Json::array(vars)))
  p.push(("loops", @json.Json::array(loops)))
  p.push(("checks", @json.Json::array(checks)))
  p.push(("statements", @json.Json::array(stmts)))
  p.push(("saves", @json.Json::array(saves)))
  p.push(("segments", @json.Json::array(segs)))
  obj(p)
}

///|
/// Parses a `@check` spec into a structured `CheckPlan`.
///
/// `parse_check_spec` (Clip `_parse_check` alignment, 2026-11-28) handles
/// all four modes (`dep` / `assert` / `tb` / `result`) plus the `legacy`
/// v0 `<target> <op> <expected>` grammar. The legacy fields `target` /
/// `op` / `expected` are populated only when the spec matches the v0
/// grammar and the mode head is not a known mode token; otherwise they
/// stay empty (the spec is kept whole in `spec` for pass-through).
pub fn check_plans(doc : @core.Document) -> Array[@core.CheckPlan] {
  let out : Array[@core.CheckPlan] = []
  for c in doc.checks {
    out.push(check_plan_of(c))
  }
  out
}

///|
/// Builds one `CheckPlan` from a scanned `CheckSpec`.
///
/// `CheckSpec` already carries `mode` / `opts` (set by
/// `@core.parse_check_spec` during scanning). For `legacy` mode we
/// recover the v0 `target` / `op` / `expected` fields by re-running the
/// v0 token scan over the spec; for other modes those fields stay empty.
fn check_plan_of(c : @core.CheckSpec) -> @core.CheckPlan {
  let (target, op, expected) = legacy_triplet(c)
  @core.CheckPlan::with_mode(
    "",
    target,
    op,
    expected,
    c.spec,
    c.line,
    c.mode,
    c.opts,
  )
}

///|
/// Extracts the v0 `target <op> <expected>` triplet from a spec. Only
/// populated for `legacy` mode (mode head is not `dep` / `assert` /
/// `result` / `tb`); returns empty fields for the structured modes.
fn legacy_triplet(c : @core.CheckSpec) -> (String, String, String) {
  if c.mode != "legacy" {
    return ("", "", "")
  }
  // Re-run the v0 scan over the spec (the spec is the normalized form,
  // which is identical to the raw annotation text for `--@check <rest>`).
  let parts = split_words(c.spec)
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
    return ("", "", "")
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
  (target, op, expected)
}

///|
/// True for recognized check operators (v0 grammar).
fn is_check_op(op : String) -> Bool {
  let a : Bool = op == ">" || op == "<" || op == ">=" || op == "<="
  let b : Bool = op == "==" || op == "!=" || op == "="
  let c : Bool = op == "in" || op == "exists" || op == "contains"
  a || b || c
}

///|
/// Splits a check spec into whitespace-separated tokens.
///
/// R242: tokens are cut as whole substrings — the old per-character rebuild
/// split surrogate pairs, so a legacy check target holding an emoji
/// (`--@check 表😀 > 0`) lost its non-BMP characters in `plan.json`.
fn split_words(s : String) -> Array[String] {
  let out : Array[String] = []
  let n = s.length()
  let mut start = 0
  let mut i : Int32 = 0
  while i < n {
    let c = s[i]
    if c == 0x20 || c == 0x09 {
      if i > start {
        out.push(s[start:i].to_owned())
      }
      start = i + 1
    }
    i = i + 1
  }
  if n > start {
    out.push(s[start:].to_owned())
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
/// Extracts the statement text in the 1-based line range `[n, end]`: every
/// non-blank line inside the block, blank separators dropped. Bounding by the
/// block's own end line (instead of "until the next blank line") keeps a
/// v2 block/loop node whose body contains a blank line from being truncated
/// and from duplicating the following statement's text.
fn stmt_text(lines : Array[@analyze.SqlLine], n : Int32, end : Int32) -> String {
  let parts : Array[String] = []
  let mut i : Int32 = n - 1
  while i < lines.length() {
    let t = lines[i].text
    if lines[i].line > end {
      break
    }
    if !t.trim().is_empty() {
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
/// Serializes the ordered `opts` pairs into a JSON object, preserving the
/// parser's canonical insertion order (stable goldens).
fn opts_to_json(opts : Array[(String, String)]) -> @json.Json {
  let pairs : Array[(String, @json.Json)] = []
  for (k, v) in opts {
    pairs.push((k, @json.Json::string(v)))
  }
  obj(pairs)
}

///|
/// Builds a JSON object from an ordered pair list.
fn obj(pairs : Array[(String, @json.Json)]) -> @json.Json {
  @json.Json::object(Map(pairs))
}

///|
/// Rewrites Windows path separators to `/` (R253).
///
/// Plan paths are POSIX-shaped by contract (AGENTS §7.2): the same template
/// must produce the same `plan.json` bytes on every OS, so `\` is not carried
/// into `template` / `segments[].key`. Everything else is left untouched.
fn posix_path(p : String) -> String {
  if !p.contains("\\") {
    return p
  }
  let sb = StringBuilder()
  let n = p.length()
  let mut start = 0
  let mut i = 0
  while i < n {
    if p[i] == 0x5C {
      if i > start {
        sb.write_stringview(p[start:i])
      }
      sb.write_string("/")
      start = i + 1
    }
    i = i + 1
  }
  if n > start {
    sb.write_stringview(p[start:])
  }
  sb.to_string()
}
