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
    "CREATE TABLE __plan_meta (key TEXT, value TEXT);\nINSERT INTO __plan_meta VALUES ('version', '1');\nINSERT INTO __plan_meta VALUES ('template', 'x.vsql');\nCREATE TABLE vars (name TEXT, value TEXT, line INTEGER, kind TEXT, dialect TEXT, run_form TEXT);\nCREATE TABLE loops (name TEXT, start TEXT, end TEXT, line INTEGER, end_line INTEGER, parallel_work_id TEXT, mode TEXT, var TEXT, sep TEXT);\nCREATE TABLE checks (rule TEXT, target TEXT, op TEXT, expected TEXT, spec TEXT, line INTEGER, mode TEXT, opts TEXT);\nCREATE TABLE statements (line INTEGER, full_table_scan INTEGER, text TEXT);\nCREATE TABLE saves (path TEXT, line INTEGER, mode TEXT, kind TEXT);\nCREATE TABLE segments (key TEXT, transforms TEXT, sinks TEXT, dialect TEXT);\n",
  )
}

///|
/// R265: `checks` must carry `spec` + `opts` like plan.json does. The
/// structured gate modes (`dep` / `assert` / `tb` / `result`) put their whole
/// rule into those two fields — `target` / `op` / `expected` stay empty
/// (they only ever carry the v0 legacy triplet), so dropping spec/opts from
/// the sqlite view left `('','','','',2,'dep')`, i.e. a gate with no rule.
test "R265: plan db checks carry spec and opts (structured gate survives)" {
  // depgate (331 shape): rule lives in spec + opts.need
  let dep_src = "SELECT 1;\n--@depgate need=20261112\nSELECT count(*) FROM t1;\n"
  let dep_doc = match @core.scan(dep_src) {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let dep_plan = @emit.build_plan(dep_doc, dep_src, "x.vsql")
  let dep_db = @emit.plan_to_sql(dep_plan)
  assert_true(dep_db.contains("spec TEXT"))
  assert_true(dep_db.contains("opts TEXT"))
  assert_true(dep_db.contains("'dep need=20261112'"))
  assert_true(dep_db.contains("'{\"need\":\"20261112\"}'"))
  // assert (334 shape): expect=>0 rides opts; `meta=1` is documented
  // pass-through (§C `assert expect=>0 [meta=1]`) — it stays in `spec`, not
  // in the canonical opts list, and both views must agree on that.
  let as_src = "SELECT 1;\n--@check assert expect=>0 meta=1\nSELECT count(*) FROM t1;\n"
  let as_doc = match @core.scan(as_src) {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let as_plan = @emit.build_plan(as_doc, as_src, "x.vsql")
  let as_db = @emit.plan_to_sql(as_plan)
  assert_true(as_db.contains("'assert expect=>0 meta=1'"))
  assert_true(as_db.contains("'{\"expect\":\">0\"}'"))
  // plan.json carries the same spec/opts pair (never one view alone)
  let as_json = @emit.plan_to_json(as_plan).stringify()
  assert_true(as_json.contains("\"spec\":\"assert expect=>0 meta=1\""))
  assert_true(as_json.contains("\"expect\":\">0\""))
  // empty opts still renders as an empty object (never dropped, never null)
  let legacy_src = "SELECT 1;\n--@check rows > 0\nSELECT 2;\n"
  let legacy_doc = match @core.scan(legacy_src) {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let legacy_plan = @emit.build_plan(legacy_doc, legacy_src, "x.vsql")
  let legacy_db = @emit.plan_to_sql(legacy_plan)
  assert_true(
    legacy_db.contains("'rows', '>', '0', 'rows > 0', 2, 'legacy', '{}'"),
  )
}

///|
/// R265 boundary: an opts value holding a double quote / backslash must not
/// break the JSON object's quoting (the value is pass-through text).
test "R265: plan db opts JSON escapes quotes and backslashes" {
  let src = "SELECT 1;\n--@check dep metric=a\"b\\c\nSELECT 2;\n"
  let doc = match @core.scan(src) {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let plan = @emit.build_plan(doc, src, "x.vsql")
  let db = @emit.plan_to_sql(plan)
  assert_true(db.contains("'{\"metric\":\"a\\\"b\\\\c\"}'"))
}

///|
/// R278: `saves` 表必须与 plan.json 的 `saves[]` 同列。G3 把 `mode` 只加进
/// 了 JSON 一侧，sqlite 侧停在 `(path, line)`——同一个 plan 在两个视图里
/// 对「覆盖还是追加」给出不同答案，读 plan.db 的执行器拿到的是空 mode。
/// 回归锁同时钉住 `kind`（file/dir 落盘语义）与 dir 路径不再带 `dir:'…'`。
test "R278: plan db saves carry mode and kind (two views agree)" {
  let src = "--@save 'out/a.sql'\nSELECT 1;\n--@save dir:'out/d' mode=append\nSELECT 2;\n"
  let doc = match @core.scan(src) {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let plan = @emit.build_plan(doc, src, "x.vsql")
  let db = @emit.plan_to_sql(plan)
  assert_true(
    db.contains(
      "CREATE TABLE saves (path TEXT, line INTEGER, mode TEXT, kind TEXT);",
    ),
  )
  assert_true(
    db.contains(
      "INSERT INTO saves VALUES ('out/a.sql', 1, 'overwrite', 'file');",
    ),
  )
  assert_true(
    db.contains("INSERT INTO saves VALUES ('out/d', 3, 'append', 'dir');"),
  )
  // 同一份 plan 的 JSON 视图必须逐字段对齐（path 已剥掉 dir: 前缀与引号）
  let json = @emit.plan_to_json(plan).stringify()
  assert_true(json.contains("\"mode\":\"append\""))
  assert_true(json.contains("\"kind\":\"dir\""))
  assert_true(json.contains("\"path\":\"out/d\""))
  // saves[] 里不再出现 `dir:'…'` 这种不是路径的字符串（statements[].text 仍
  // 保留源码原文，那是逐字正文，不在此判据内）
  assert_false(json.contains("\"path\":\"dir:'out/d'\""))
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
