// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: plan_to_sql tests.

///|
test "plan_to_sql: empty plan yields meta-only script (byte-exact)" {
  let doc = match @core.scan("") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  let plan = @emit.build_plan(doc, "", "x.vsql")
  assert_eq(
    @emit.plan_to_sql(plan),
    "CREATE TABLE __plan_meta (key TEXT, value TEXT);\nINSERT INTO __plan_meta VALUES ('version', '1');\nINSERT INTO __plan_meta VALUES ('template', 'x.vsql');\nCREATE TABLE vars (name TEXT, value TEXT, line INTEGER, kind TEXT, dialect TEXT, run_form TEXT);\nCREATE TABLE loops (name TEXT, start TEXT, end TEXT, line INTEGER, end_line INTEGER, parallel_work_id TEXT, mode TEXT, var TEXT, sep TEXT);\nCREATE TABLE checks (rule TEXT, target TEXT, op TEXT, expected TEXT, line INTEGER, mode TEXT);\nCREATE TABLE statements (line INTEGER, full_table_scan INTEGER, text TEXT);\nCREATE TABLE saves (path TEXT, line INTEGER);\nCREATE TABLE segments (key TEXT, transforms TEXT, sinks TEXT, dialect TEXT);\n",
  )
}

///|
test "plan_to_sql: deterministic double build" {
  let text = "--@var dt 2026-11-28\nSELECT '${dt}' FROM dwh.t1;\n"
  let doc = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  let p1 = @emit.build_plan(doc, "SELECT '2026-11-28' FROM dwh.t1;\n", "x.vsql")
  let p2 = @emit.build_plan(doc, "SELECT '2026-11-28' FROM dwh.t1;\n", "x.vsql")
  assert_eq(@emit.plan_to_sql(p1), @emit.plan_to_sql(p2))
}

///|
test "plan_to_sql: single quotes escaped by doubling" {
  let doc = match @core.scan("--@var msg 'it''s'\nSELECT 1;\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  let plan = @emit.build_plan(doc, "SELECT 1;\n", "x.vsql")
  let json = @emit.plan_to_sql(plan)
  // 模板原始值经 scan 剥外层引号后为 it''s,落库时单引号再翻倍。
  assert_true(json.contains("'it''''s'"))
}

///|
/// T0.3.3: severity 空表 no-op 对账（W7 边界审视——severity 覆盖是 opt-in，
/// 空表 = plain preflight/lint 直通，不引入任何 level 变化）。
test "plan severity: empty table is a no-op (W7 boundary)" {
  let doc = @core.scan("SELECT x FROM dwh.dim;\n")
  match doc {
    Ok(d) => {
      let rendered = @core.pass_through_text(d)
      let plain = @analyze.lint(d, rendered)
      let noop = @analyze.lint_with_severity(d, rendered, [])
      assert_eq(noop.errors, plain.errors)
      assert_eq(noop.warnings, plain.warnings)
      assert_eq(noop.findings.length(), plain.findings.length())
    }
    Err(e) => abort("scan: \{e.code}")
  }
}
