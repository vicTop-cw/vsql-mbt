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
