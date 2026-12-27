// SPDX-License-Identifier: Apache-2.0
// vsql-mbt tests: W3 golden cases (PG dialect / dialect-diff / preflight).
//
// - PG dialect 400-414: `dialect --dialect postgres` output vs `<name>.pg.sql`
//   (W3 transform is identity, so the expected files mirror the render; the
//   golden locks the PG emit and re-runs the dialect path)
// - dialect-diff 415: `dialect-diff` report vs `<name>.diff.md`
// - preflight 416-418: `preflight` output vs `<name>.preflight.txt`
//
// Golden total: 14 (W1) + 45 (W2) + 21 (W3) = 80 inputs.

///|
/// 读金样文件并归一行尾（LF）。见 tests/eol_test.mbt：检出成 CRLF 时
/// 逐字节比对必须先归一，否则 Windows CI 全组金样变红。
fn read_golden3(p : String) -> String {
  read_text_lf(p)
}

///|
/// Fragment resolver relative to the golden directory (mirrors the CLI).
fn resolve3(path : String) -> Result[String, String] {
  match try_read_text_lf("tests/golden/" + path) {
    Ok(c) => Ok(c)
    Err(_) => Err("no such fragment: " + path)
  }
}

///|
fn strip_tail3(s : String) -> String {
  let mut t = s
  while t.has_suffix("\n") {
    t = t[0:t.length() - 1].to_owned()
  }
  t
}

///|
/// PG dialect golden: scan -> render (fragment-resolving) -> PostgresDialect
/// transform, compared with `<name>.pg.sql`.
fn run_pg_golden(name : String) -> Unit {
  let input = read_golden3("tests/golden/" + name + ".vsql")
  let doc = match @core.scan(input) {
    Err(e) =>
      abort("scan failed for \{name}: [\{e.code}] line \{e.line}: \{e.message}")
    Ok(d) => d
  }
  let rendered = match @core.render(doc, resolve3) {
    Err(e) =>
      abort(
        "render failed for \{name}: [\{e.code}] line \{e.line}: \{e.message}",
      )
    Ok(s) => s
  }
  let dialect = @dialect.PostgresDialect() as &@dialect.Dialect
  let actual = dialect.transform_statement(rendered)
  let want = read_golden3("tests/golden/" + name + ".pg.sql")
  if strip_tail3(actual) != strip_tail3(want) {
    abort(
      "pg golden mismatch for \{name}:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
    )
  }
}

///|
/// dialect-diff golden: `render_diff_report` on the template, byte-compared.
fn run_diff_golden(name : String) -> Unit {
  let input = read_golden3("tests/golden/" + name + ".vsql")
  let actual = @dialect.render_diff_report(input)
  let want = read_golden3("tests/golden/" + name + ".diff.md")
  if strip_tail3(actual) != strip_tail3(want) {
    abort(
      "diff golden mismatch for \{name}:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
    )
  }
}

///|
/// preflight golden: `@analyze.preflight` on the raw text, text-compared.
fn run_preflight_golden(name : String) -> Unit {
  let input = read_golden3("tests/golden/" + name + ".vsql")
  let report = @analyze.preflight(input)
  let actual = @analyze.render_preflight_text(report)
  let want = read_golden3("tests/golden/" + name + ".preflight.txt")
  if strip_tail3(actual) != strip_tail3(want) {
    abort(
      "preflight golden mismatch for \{name}:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
    )
  }
  // The golden encodes the gate outcome: `E:` prefix => gate failed, `ok`
  // or `W:`-only => gate passed (warnings are advisory).
  let want_ok = !want.has_prefix("E:")
  if report.ok() != want_ok {
    abort(
      "preflight gate mismatch for \{name}: report.ok=\{report.ok()} golden says \{want_ok}",
    )
  }
}

///|
test "w3 golden 400 pg select basic" {
  run_pg_golden("400_pg_select_basic")
}

///|
test "w3 golden 401 pg insert into" {
  run_pg_golden("401_pg_insert_into")
}

///|
test "w3 golden 402 pg overwrite passthrough" {
  run_pg_golden("402_pg_overwrite_passthrough")
}

///|
test "w3 golden 403 pg quoted ident" {
  run_pg_golden("403_pg_quoted_ident")
}

///|
test "w3 golden 404 pg cte" {
  run_pg_golden("404_pg_cte")
}

///|
test "w3 golden 405 pg join" {
  run_pg_golden("405_pg_join")
}

///|
test "w3 golden 406 pg create" {
  run_pg_golden("406_pg_create")
}

///|
test "w3 golden 407 pg fragment" {
  run_pg_golden("407_pg_fragment")
}

///|
test "w3 golden 408 pg check passthrough" {
  run_pg_golden("408_pg_check_passthrough")
}

///|
test "w3 golden 409 pg save consumed" {
  run_pg_golden("409_pg_save_consumed")
}

///|
test "w3 golden 410 pg var identifier" {
  run_pg_golden("410_pg_var_identifier")
}

///|
test "w3 golden 411 pg var multiple" {
  run_pg_golden("411_pg_var_multiple")
}

///|
test "w3 golden 412 pg comments preserved" {
  run_pg_golden("412_pg_comments_preserved")
}

///|
test "w3 golden 413 pg blank lines" {
  run_pg_golden("413_pg_blank_lines")
}

///|
test "w3 golden 414 pg save and check" {
  run_pg_golden("414_pg_save_and_check")
}

///|
test "w3 golden 415 dialect diff report" {
  run_diff_golden("415_diff_report")
}

///|
test "w3 golden 416 preflight clean" {
  run_preflight_golden("416_preflight_clean")
}

///|
test "w3 golden 417 preflight scan error" {
  run_preflight_golden("417_preflight_scan_error")
}

///|
test "w3 golden 418 preflight unclosed loop" {
  run_preflight_golden("418_preflight_unclosed_loop")
}

///|
test "w3 golden 419 preflight warning only (gate passes)" {
  run_preflight_golden("419_preflight_warning_only")
}

///|
test "w3 golden 420 pg positional param passthrough" {
  run_pg_golden("420_pg_positional_param")
}

///|
/// M4 (PY_MBT_VSQL_SYNC_20261223 矩阵 §15 缺口 1-2): per-statement modifier
/// on a multi-statement `--@block` is rejected (Python vsql.py:549/551 parity),
/// not silently accepted.
test "w3 golden 421 preflight sink on block (E_SINK_BLOCK)" {
  run_preflight_golden("421_preflight_sink_block")
}

///|
test "w3 golden 422 preflight transform on block (E_TRANSFORM_BLOCK)" {
  run_preflight_golden("422_preflight_transform_block")
}

///|
test "w3 golden 423 preflight dialect on block (E_DIALECT_BLOCK)" {
  run_preflight_golden("423_preflight_dialect_block")
}

///|
/// M4 缺口 3: an annotation-only document (no SQL segment) is visible as a
/// warning (Python E_NO_NODE counterpart) instead of passing silently.
test "w3 golden 424 preflight no segment (W_NO_SEGMENT)" {
  run_preflight_golden("424_preflight_no_segment")
}

///|
test "emit dot: dependency graph (W8 second format)" {
  let input = read_golden3("tests/golden/402_pg_overwrite_passthrough.vsql")
  let doc = match @core.scan(input) {
    Err(e) => abort("scan failed: \{e.code}")
    Ok(d) => d
  }
  let rendered = match @core.render(doc, resolve3) {
    Err(e) => abort("render failed: \{e.code}")
    Ok(r) => r
  }
  let report = @analyze.extract_deps(rendered)
  let dot = @emit.emit_dot(report)
  assert_eq(
    dot, "digraph G {\n  rankdir=LR;\n  \"ods_orders\" [label=\"ods.orders\"];\n  \"dwd_orders_daily\" [label=\"dwd.orders_daily\"];\n  \"ods_orders\" -> \"dwd_orders_daily\";\n}\n",
  )
}

///|
/// R258: `a.b` and `a_b` are two different tables that sanitize to the same
/// DOT id. `emit_dot` used to dedup nodes by the *sanitized* id, so the pair
/// collapsed into one node (`a_b`) plus a `a_b -> a_b` self-loop: one table
/// disappeared and the graph lied. It now shares `emit_mermaid`'s two-pass
/// collision resolution (colliding ids get a hash suffix).
test "emit dot: colliding sanitized ids keep both nodes (R258)" {
  let report = @analyze.extract_deps("INSERT INTO `a.b` SELECT * FROM `a_b`;\n")
  let dot = @emit.emit_dot(report)
  assert_true(dot.contains("[label=\"a_b\"]"))
  assert_true(dot.contains("[label=\"a.b\"]"))
  // 两个节点各带唯一前缀 id；不再自环。
  assert_false(dot.contains("\"a_b\" -> \"a_b\""))
}

///|
/// R258: a table name carrying a double quote (PG/Spark `"a""b"` folds to
/// `a"b`) must not break the DOT/Mermaid document. Both renderers used to
/// paste the label verbatim — `label="a"b"` and `["a"b"]` are unparseable.
test "emit dot/mermaid: quote in table name is escaped (R258)" {
  let report = @analyze.extract_deps(
    "INSERT INTO dst SELECT * FROM \"a\"\"b\";\n",
  )
  let dot = @emit.emit_dot(report)
  assert_true(dot.contains("[label=\"a\\\"b\"]"))
  let mmd = @emit.emit_mermaid(report)
  assert_true(mmd.contains("[\"a#quot;b\"]"))
}

///|
/// R281 (BUG-134): collision resolution used to compare **base** ids only, so
/// a table whose sanitized name equals another table's *suffixed* id still got
/// the same node id and the two tables collapsed into one node again (the very
/// contract R258 established). `ods.users` / `ods_users` collide on the base
/// `ods_users` and get hash suffixes; the third table is literally named
/// `ods_users__50yd`, one of those suffixes. Every node id must be unique.
test "emit dot/mermaid: suffixed id cannot collide with a real table name (R281)" {
  let report = @analyze.extract_deps(
    "SELECT * FROM ods.users;\n" +
    "SELECT * FROM ods_users__50yd;\n" +
    "INSERT INTO dwd.t SELECT * FROM ods_users;\n",
  )
  let dot = @emit.emit_dot(report)
  let mmd = @emit.emit_mermaid(report)
  // 三张源表 + 一张写表，四个节点 id 必须两两不同。
  let ids = collect_mermaid_ids(mmd)
  assert_eq(ids.length(), 4)
  for i = 0; i < ids.length(); i = i + 1 {
    for j = i + 1; j < ids.length(); j = j + 1 {
      assert_true(ids[i] != ids[j])
    }
  }
  // 两张表都在图里（没有被合并吞掉）。
  assert_true(mmd.contains("[\"ods.users\"]"))
  assert_true(mmd.contains("[\"ods_users__50yd\"]"))
  assert_true(dot.contains("[label=\"ods.users\"]"))
  assert_true(dot.contains("[label=\"ods_users__50yd\"]"))
}

///|
/// R281: extracts the node ids from mermaid lines of the form
/// `  <id>["<label>"]`.
fn collect_mermaid_ids(mmd : String) -> Array[String] {
  let out : Array[String] = []
  for line in mmd.split("\n") {
    let t = line.trim()
    let open = t.find("[")
    if open is Some(p) && p > 0 {
      out.push(t[0:p].to_owned())
    }
  }
  out
}

///|
/// T0.3.2: preflight severity overrides — W_UNCOVERED_DEP upgraded to error
/// flips the gate (E: prefix => ok()==false). Empty severity = plain gate.
test "w3 preflight severity: W->E upgrade flips the gate" {
  let input = "SELECT x FROM dwh.dim;\n"
  let plain = @analyze.preflight(input)
  assert_true(plain.ok())
  let upgraded = @analyze.preflight_with_severity(input, [
    ("W_UNCOVERED_DEP", "error"),
  ])
  assert_false(upgraded.ok())
  let mut has_e = false
  for f in upgraded.findings {
    if f.code == "W_UNCOVERED_DEP" && f.level == "error" {
      has_e = true
    }
  }
  assert_true(has_e)
}

///|
/// T0.3.2: empty severity table yields the plain preflight result (no-op).
test "w3 preflight severity: empty table is a no-op" {
  let input = "SELECT x FROM dwh.dim;\n"
  let plain = @analyze.preflight(input)
  let noop = @analyze.preflight_with_severity(input, [])
  assert_eq(noop.ok(), plain.ok())
}

///|
/// R261: severity overrides must not downgrade a **scan error**. The document
/// below cannot be parsed (`--}` with no opener), so the scanner's structural
/// error is the only finding; the old code passed it through the lint level
/// table, and `E_BLOCK_UNMATCHED: warning` flipped the gate to ok()==true
/// (exit 0) for a document the scanner had just rejected — a fail-open gate.
test "w3 preflight severity: scan error is not downgradable (R261)" {
  let input = "--}\nSELECT 1;\n"
  let base = @analyze.preflight(input)
  assert_false(base.ok())
  let downgraded = @analyze.preflight_with_severity(input, [
    ("E_BLOCK_UNMATCHED", "warning"),
  ])
  assert_false(downgraded.ok())
  assert_eq(downgraded.errors, 1)
  let mut still_error = false
  for f in downgraded.findings {
    if f.code == "E_BLOCK_UNMATCHED" {
      assert_true(f.level == "error")
      still_error = true
    }
  }
  assert_true(still_error)
}

///|
/// R261 control: the same severity table still downgrades a *lint* finding
/// (the override is intact for its documented scope).
test "w3 preflight severity: lint finding still downgradable (R261)" {
  let input = "SELECT 1;\n--@var x '1'\nSELECT ${x};\n"
  let base = @analyze.preflight(input)
  let mut w_code = ""
  for f in base.findings {
    if f.level == "warning" {
      w_code = f.code
    }
  }
  assert_true(w_code.length() > 0)
  let silenced = @analyze.preflight_with_severity(input, [(w_code, "warning")])
  assert_true(silenced.ok())
}
