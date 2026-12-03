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
/// - `checks(rule, target, op, expected, line, mode)`.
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
    "CREATE TABLE checks (rule TEXT, target TEXT, op TEXT, expected TEXT, line INTEGER, mode TEXT);",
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
      "', " +
      c.line.to_string() +
      ", '" +
      sql_quote(c.mode) +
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
  out.push("CREATE TABLE saves (path TEXT, line INTEGER);")
  for sv in plan.saves {
    out.push(
      "INSERT INTO saves VALUES ('" +
      sql_quote(sv.path) +
      "', " +
      sv.line.to_string() +
      ");",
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
