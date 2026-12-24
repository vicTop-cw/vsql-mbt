// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: plan.db same-content SQL view (W7, §2 输出契约).

///|
/// Emits a deterministic SQL script that materializes the plan as a
/// sqlite view (§2 输出契约: plan.json + 可选 plan.db 同内容). Any
/// sqlite runner applied to this text yields plan.db. Pure function:
/// no IO, no execution (R1). Table order and column order are fixed;
/// string values escape single quotes by doubling.
///
/// Tables:
/// - `__plan_meta(key, value)` — version + template.
/// - `vars(name, value, line, kind, dialect, run_form)`.
/// - `loops(name, start, end, line, end_line, parallel_work_id, mode)`.
/// - `checks(rule, target, op, expected, spec, line, mode, opts)` — same
///   columns as `plan.json` (`spec` whole text + `opts` JSON object). R265:
///   the table used to stop at `mode`, so a structured gate
///   (`--@depgate need=…` / `--@check assert expect=>0`) landed as
///   `('','','','',2,'dep')` — `spec`/`opts` are the ONLY carriers of its
///   content (the legacy `target/op/expected` trio stays empty for the
///   structured modes), so the sqlite view lost every gate rule the JSON
///   contract still held.
/// - `statements(line, full_table_scan, text)` — deps/partitions live in
///   lineage_json (§6), not here.
/// - `saves(path, line)`.
/// - `segments(key, transforms, sinks, dialect)` — arrays newline-joined.
pub fn plan_to_sql(plan : @core.Plan) -> String {
  let out : Array[String] = []
  // __plan_meta:版本与模板。
  out.push("CREATE TABLE __plan_meta (key TEXT, value TEXT);")
  out.push(
    "INSERT INTO __plan_meta VALUES ('version', '" +
    sql_quote(plan.version.to_string()) +
    "');",
  )
  out.push(
    "INSERT INTO __plan_meta VALUES ('template', '" +
    sql_quote(plan.template) +
    "');",
  )
  // vars。
  out.push(
    "CREATE TABLE vars (name TEXT, value TEXT, line INTEGER, kind TEXT, dialect TEXT, run_form TEXT);",
  )
  for v in plan.vars {
    out.push(
      "INSERT INTO vars VALUES ('" +
      sql_quote(v.name) +
      "', '" +
      sql_quote(v.value) +
      "', " +
      v.line.to_string() +
      ", '" +
      sql_quote(v.kind) +
      "', '" +
      sql_quote(v.dialect) +
      "', '" +
      sql_quote(v.run_form) +
      "');",
    )
  }
  // loops(paren canonical 款 var/sep 落库;range 款两列为空)。
  out.push(
    "CREATE TABLE loops (name TEXT, start TEXT, end TEXT, line INTEGER, end_line INTEGER, parallel_work_id TEXT, mode TEXT, var TEXT, sep TEXT);",
  )
  for lp in plan.loops {
    out.push(
      "INSERT INTO loops VALUES ('" +
      sql_quote(lp.name) +
      "', '" +
      sql_quote(lp.start) +
      "', '" +
      sql_quote(lp.end) +
      "', " +
      lp.line.to_string() +
      ", " +
      lp.end_line.to_string() +
      ", '" +
      sql_quote(lp.parallel_work_id) +
      "', '" +
      sql_quote(lp.mode) +
      "', '" +
      sql_quote(lp.loop_var) +
      "', '" +
      sql_quote(lp.sep) +
      "');",
    )
  }
  // checks。
  out.push(
    "CREATE TABLE checks (rule TEXT, target TEXT, op TEXT, expected TEXT, spec TEXT, line INTEGER, mode TEXT, opts TEXT);",
  )
  for c in plan.checks {
    out.push(
      "INSERT INTO checks VALUES ('" +
      sql_quote(c.rule) +
      "', '" +
      sql_quote(c.target) +
      "', '" +
      sql_quote(c.op) +
      "', '" +
      sql_quote(c.expected) +
      "', '" +
      sql_quote(c.spec) +
      "', " +
      c.line.to_string() +
      ", '" +
      sql_quote(c.mode) +
      "', '" +
      sql_quote(opts_json(c.opts)) +
      "');",
    )
  }
  // statements。
  out.push(
    "CREATE TABLE statements (line INTEGER, full_table_scan INTEGER, text TEXT);",
  )
  for st in plan.statements {
    out.push(
      "INSERT INTO statements VALUES (" +
      st.line.to_string() +
      ", " +
      (if st.full_table_scan { "1" } else { "0" }) +
      ", '" +
      sql_quote(st.text) +
      "');",
    )
  }
  // saves。
  // R278：plan.json 的 saves[] 一直是 `{path, line, mode}`，plan.db 却停在
  // `(path, line)`——G3 加 mode 时只落了 JSON 一侧。两个视图同内容（AGENTS §1），
  // 缺列即缺陷：读 sqlite 的执行器拿到 append/overwrite 全是空，写语义退回
  // 「不知道该覆盖还是追加」。同时补 R278 的 `kind`（file/dir 落盘语义）。
  out.push(
    "CREATE TABLE saves (path TEXT, line INTEGER, mode TEXT, kind TEXT);",
  )
  for sv in plan.saves {
    out.push(
      "INSERT INTO saves VALUES ('" +
      sql_quote(sv.path) +
      "', " +
      sv.line.to_string() +
      ", '" +
      sql_quote(sv.mode) +
      "', '" +
      sql_quote(sv.kind) +
      "');",
    )
  }
  // segments。
  out.push(
    "CREATE TABLE segments (key TEXT, transforms TEXT, sinks TEXT, dialect TEXT);",
  )
  for sp in plan.segments {
    out.push(
      "INSERT INTO segments VALUES ('" +
      sql_quote(sp.key) +
      "', '" +
      sql_quote(join_nl(sp.transforms)) +
      "', '" +
      sql_quote(join_nl(sp.sinks)) +
      "', '" +
      sql_quote(sp.dialect) +
      "');",
    )
  }
  join_nl(out) + "\n"
}

///|
/// SQL string literal escaping: single quotes doubled. Numeric/keyword
/// contexts call sites handle themselves.
fn sql_quote(s : String) -> String {
  let sb = StringBuilder()
  for ch in s {
    if ch == '\'' {
      sb.write_string("''")
    } else {
      sb.write_char(ch)
    }
  }
  sb.to_string()
}

///|
/// Renders the ordered `opts` pairs of one check as a deterministic JSON
/// object (`{}` when empty, insertion order preserved). plan.json carries
/// the same object, so the sqlite view must keep it too (R265).
fn opts_json(opts : Array[(String, String)]) -> String {
  let sb = StringBuilder()
  sb.write_string("{")
  let mut first = true
  for (k, v) in opts {
    if !first {
      sb.write_string(",")
    }
    sb.write_string("\"")
    sb.write_string(json_escape(k))
    sb.write_string("\":\"")
    sb.write_string(json_escape(v))
    sb.write_string("\"")
    first = false
  }
  sb.write_string("}")
  sb.to_string()
}

///|
/// Minimal JSON string escaping (`"` `\` and the C0 controls); the check
/// opts grammar never yields anything else, but a raw pass-through value
/// must not be able to break the object's quoting.
fn json_escape(s : String) -> String {
  let sb = StringBuilder()
  for ch in s {
    if ch == '"' {
      sb.write_string("\\\"")
    } else if ch == '\\' {
      sb.write_string("\\\\")
    } else if ch == '\n' {
      sb.write_string("\\n")
    } else if ch == '\r' {
      sb.write_string("\\r")
    } else if ch == '\t' {
      sb.write_string("\\t")
    } else {
      sb.write_char(ch)
    }
  }
  sb.to_string()
}

///|
/// Joins strings with newlines (本地辅助,与 dialect/render.mbt 同型).
fn join_nl(parts : Array[String]) -> String {
  let sb = StringBuilder()
  let mut first = true
  for p in parts {
    if first {
      first = false
    } else {
      sb.write_string("\n")
    }
    sb.write_string(p)
  }
  sb.to_string()
}
