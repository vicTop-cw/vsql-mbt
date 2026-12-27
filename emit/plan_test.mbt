// SPDX-License-Identifier: Apache-2.0
// vsql-mbt emit: plan.json builder / serializer tests.

///|
fn doc_of(text : String) -> @core.Document {
  match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("scan failed: \{e.code}")
  }
}

///|
test "plan_to_json has schema version, vars and statements" {
  let doc = doc_of(
    "--@var dt 2026-11-28\n--@var schema dwh\nSELECT '${dt}' AS dt;\n",
  )
  let plan = @emit.build_plan(
    doc, "SELECT '2026-11-28' AS dt;\n", "tests/golden/02_var_basic.vsql",
  )
  let json = @emit.plan_to_json(plan).stringify()
  // R264: `vars[]` carries `kind` / `dialect` / `run_form` as well (SYNTAX §7 +
  // the plan.db `vars` table) — the JSON view used to drop all three.
  let want = "{\"version\":1,\"template\":\"tests/golden/02_var_basic.vsql\",\"vars\":[{\"name\":\"dt\",\"value\":\"2026-11-28\",\"line\":1,\"kind\":\"str\",\"dialect\":\"\",\"run_form\":\"\"},{\"name\":\"schema\",\"value\":\"dwh\",\"line\":2,\"kind\":\"str\",\"dialect\":\"\",\"run_form\":\"\"}],\"loops\":[],\"checks\":[],\"statements\":[{\"line\":1,\"deps\":[],\"partitions\":[],\"full_table_scan\":false,\"text\":\"SELECT '2026-11-28' AS dt;\"}],\"saves\":[],\"segments\":[{\"key\":\"tests/golden/02_var_basic.vsql#1\",\"transforms\":[],\"sinks\":[],\"dialect\":\"\"}]}"
  assert_eq(json, want)
}

///|
test "plan_to_json carries deps partitions and saves" {
  let doc = doc_of(
    "--@var dt 2026-11-28\n--@var schema dwh\n--@save out/a.sql\n",
  )
  let rendered = "INSERT OVERWRITE TABLE dwh.t1 PARTITION (dt='2026-11-28')\nSELECT x FROM dwh.t1_stg WHERE dt = '2026-11-28';\n"
  let plan = @emit.build_plan(doc, rendered, "examples/daily_etl.vsql")
  let json = @emit.plan_to_json(plan).stringify()
  assert_true(json.contains("\"table\":\"dwh.t1\""))
  assert_true(json.contains("\"kind\":\"write\""))
  assert_true(json.contains("\"table\":\"dwh.t1_stg\""))
  assert_true(json.contains("\"kind\":\"read\""))
  assert_true(json.contains("\"column\":\"dt\""))
  assert_true(json.contains("\"path\":\"out/a.sql\""))
}

///|
test "emit_plan is parseable json with indent" {
  let doc = doc_of("--@var dt 2026-11-28\nSELECT 1;\n")
  let plan = @emit.build_plan(doc, "SELECT 1;\n", "x.vsql")
  let text = @emit.emit_plan(plan)
  let parsed = @json.parse(text) catch { e => abort("plan json invalid: \{e}") }
  match parsed {
    @json.Object(_) => ()
    _ => abort("plan json is not an object")
  }
}

///|
test "check_plans parses target op expected" {
  let doc = doc_of(
    "--@check rows_loaded > 0\n--@check t1 exists\n--@check max_dt >= 2026-01-01\n",
  )
  let checks = @emit.check_plans(doc)
  assert_eq(checks.length(), 3)
  assert_eq(checks[0].target, "rows_loaded")
  assert_eq(checks[0].op, ">")
  assert_eq(checks[0].expected, "0")
  assert_eq(checks[1].target, "t1")
  assert_eq(checks[1].op, "exists")
  assert_eq(checks[1].expected, "")
  assert_eq(checks[2].target, "max_dt")
  assert_eq(checks[2].op, ">=")
  assert_eq(checks[2].expected, "2026-01-01")
}

///|
test "R242: legacy check target keeps non-BMP characters" {
  let doc = doc_of("--@check 表😀 > 0\n")
  let checks = @emit.check_plans(doc)
  assert_eq(checks[0].target, "表😀")
  assert_eq(checks[0].op, ">")
  assert_eq(checks[0].expected, "0")
}

///|
test "check_plans keeps opaque specs whole" {
  let doc = doc_of("--@check something weird\n")
  let checks = @emit.check_plans(doc)
  assert_eq(checks[0].rule, "")
  assert_eq(checks[0].op, "")
  assert_eq(checks[0].spec, "something weird")
}

///|
test "plan_to_json carries segment transforms/sinks/dialect (20261202 S6)" {
  let doc = doc_of(
    "--@transform py:etl.clean\n--@sink pg:res mode=overwrite\n--@dialect pg\nSELECT 1;\nSELECT 2;\n",
  )
  let plan = @emit.build_plan(doc, "SELECT 1;\nSELECT 2;\n", "x.vsql")
  let json = @emit.plan_to_json(plan).stringify()
  // 段级字段端到端:三修饰吸附到紧随段,归一值 pg。
  assert_true(json.contains("\"transforms\":[\"py:etl.clean\"]"))
  assert_true(json.contains("\"sinks\":[\"pg:res mode=overwrite\"]"))
  assert_true(json.contains("\"dialect\":\"pg\""))
  // 用完即清空:第二段无修饰——连续 SQL 行是同一段,仅 #1 存在。
  assert_true(json.contains("\"key\":\"x.vsql#1\""))
  // 双构建确定性。
  let plan2 = @emit.build_plan(
    doc_of(
      "--@transform py:etl.clean\n--@sink pg:res mode=overwrite\n--@dialect pg\nSELECT 1;\nSELECT 2;\n",
    ),
    "SELECT 1;\nSELECT 2;\n",
    "x.vsql",
  )
  assert_eq(json, @emit.plan_to_json(plan2).stringify())
}

///|
test "plan_to_json: 纯 @var 无语句模板 -> statements=[] (bugfind 第四批)" {
  let doc = doc_of("--@var dt 2026-11-28\n")
  let plan = @emit.build_plan(doc, "", "tests/golden/empty_body.vsql")
  let json = @emit.plan_to_json(plan).stringify()
  assert_true(json.contains("\"statements\":[]"))
  assert_true(json.contains("\"name\":\"dt\""))
  // 无 statement 的 plan 仍合法(消费方按空计划处理, 不得崩)
  assert_false(json.contains("\"text\""))
}

///|
/// R260: `saves[].path` is a plan-side path and follows the same POSIX
/// contract as `template` / `segments[].key` (AGENTS §7.2). R253 normalized
/// only the template, so a Windows-shaped `--@save` still leaked `\` into
/// plan.json / plan.db and the same template produced different plan bytes
/// per OS.
test "plan saves paths are POSIX-shaped (R260)" {
  let doc = doc_of("--@save out\\daily\\a.sql\nSELECT 1;\n")
  let plan = @emit.build_plan(doc, "SELECT 1;\n", "t.vsql")
  assert_eq(plan.saves.length(), 1)
  assert_eq(plan.saves[0].path, "out/daily/a.sql")
  let json = @emit.plan_to_json(plan).stringify()
  assert_true(json.contains("\"path\":\"out/daily/a.sql\""))
  assert_false(json.contains("out\\\\daily"))
  // Linux-shaped inputs pass through unchanged, and the scan record itself
  // stays verbatim (the CLI writes to the literal path).
  let doc2 = doc_of("--@save out/daily/a.sql\nSELECT 1;\n")
  let plan2 = @emit.build_plan(doc2, "SELECT 1;\n", "t.vsql")
  assert_eq(plan2.saves[0].path, "out/daily/a.sql")
  assert_eq(doc2.saves[0].path, "out/daily/a.sql")
}

///|
/// R253: Windows separators in the template path are normalized to `/` so the
/// plan bytes are the same on every OS (AGENTS §7.2). `segments[].key`
/// inherits the same normalized template string.
test "plan paths are POSIX-shaped (R253)" {
  let doc = doc_of("SELECT 1;\n")
  let plan = @emit.build_plan(doc, "SELECT 1;\n", "tests\\golden\\x.vsql")
  let json = @emit.plan_to_json(plan).stringify()
  assert_eq(plan.template, "tests/golden/x.vsql")
  assert_true(json.contains("\"template\":\"tests/golden/x.vsql\""))
  assert_true(json.contains("\"key\":\"tests/golden/x.vsql#1\""))
  // Linux-shaped input is passed through unchanged.
  let plan2 = @emit.build_plan(doc, "SELECT 1;\n", "tests/golden/x.vsql")
  assert_eq(plan2.template, "tests/golden/x.vsql")
}

///|
/// R262: a BOM-authored template must produce the same plan text as the
/// BOM-free one — the plan is the exchange contract (AGENTS §7.3 byte
/// identity), and U+FEFF used to be embedded in `statements[].text`.
test "R262: BOM-prefixed template yields BOM-free plan text" {
  let bom : String = "\u{FEFF}"
  let plain = doc_of("SELECT 1;\n")
  let bommed = doc_of(bom + "SELECT 1;\n")
  let plain_plan = @emit.build_plan(
    plain,
    @core.pass_through_text(plain),
    "t.vsql",
  )
  let bommed_plan = @emit.build_plan(
    bommed,
    @core.pass_through_text(bommed),
    "t.vsql",
  )
  let a = @emit.emit_plan(plain_plan)
  let b = @emit.emit_plan(bommed_plan)
  assert_false(b.contains(bom))
  assert_eq(a, b)
}

///|
/// R264: `vars[]` must carry `kind` / `dialect` / `run_form` (SYNTAX §7) so
/// plan.json and plan.db are the same content (AGENTS §1). Both views are the
/// exchange contract: without those three keys a runtime cannot tell
/// `ids <- @run_pg 'select id from t'` (value = SQL to execute on the pg
/// runtime) from the plain literal `ids <- 'select id from t'`, and bound the
/// raw SQL text as the variable value.
test "R264: plan vars carry kind, dialect and run_form" {
  let doc = doc_of(
    "--@var {\n  dt <- '2026-11-28' ;\n  ids <- @run_pg 'select id from t' ;\n--}\nSELECT '${dt}';\n",
  )
  let plan = @emit.build_plan(doc, "SELECT '2026-11-28';\n", "t.vsql")
  assert_eq(plan.vars.length(), 2)
  assert_eq(plan.vars[1].kind, "run")
  assert_eq(plan.vars[1].dialect, "pg")
  assert_eq(plan.vars[1].run_form, "sql")
  let json = @emit.plan_to_json(plan).stringify()
  assert_true(json.contains("\"kind\":\"str\""))
  assert_true(json.contains("\"kind\":\"run\""))
  assert_true(json.contains("\"dialect\":\"pg\""))
  assert_true(json.contains("\"run_form\":\"sql\""))
  // the sqlite view already carried the three columns — the two views must not
  // drift apart again
  let db = @emit.plan_to_sql(plan)
  assert_true(db.contains("kind TEXT, dialect TEXT, run_form TEXT"))
  assert_true(db.contains("'run'"))
}

///|
/// R264: `loops[]` must carry `parallel_work_id` (§7 lists it for the range
/// form, and plan.db's loops table always had the column). It is a pure
/// scheduling attribute — a serial-pinned loop that loses it runs in parallel,
/// so its absence from the JSON contract is a silent semantic change.
test "R264: plan loops carry parallel_work_id" {
  let range_src = "--@loop r1 in 1..2 parallel_work_id=\"w2\" {\n  SELECT 2;\n--}\n"
  let range_doc = doc_of(range_src)
  let range_plan = @emit.build_plan(range_doc, "  SELECT 2;\n", "t.vsql")
  assert_eq(range_plan.loops[0].parallel_work_id, "w2")
  let range_json = @emit.plan_to_json(range_plan).stringify()
  assert_true(range_json.contains("\"parallel_work_id\":\"w2\""))
  // the paren form (SYNTAX §4.2 canonical) carries it the same way
  let paren_src = "--@loop lp1(i) parallel_work_id=\"w1\" {\n  SELECT 1;\n--}\n"
  let paren_doc = doc_of(paren_src)
  let paren_plan = @emit.build_plan(paren_doc, "  SELECT 1;\n", "t.vsql")
  let paren_json = @emit.plan_to_json(paren_plan).stringify()
  assert_true(paren_json.contains("\"parallel_work_id\":\"w1\""))
  // an unset id stays an empty string (never dropped from the object)
  let plain_doc = doc_of("--@loop r2 in 1..1 {\n  SELECT 3;\n--}\n")
  let plain_plan = @emit.build_plan(plain_doc, "  SELECT 3;\n", "t.vsql")
  let plain_json = @emit.plan_to_json(plain_plan).stringify()
  assert_true(plain_json.contains("\"parallel_work_id\":\"\""))
}

///|
/// R282: a directive-only / comment-only block must not reach
/// `plan.statements[]`. With a blank line before the SQL the old splitter kept
/// the header block as its own statement, so plan.json (and plan.db, and the
/// DAG built from statements) carried a ghost node whose `text` held nothing but
/// comments — an executor iterating statements would dispatch a no-op task.
test "R282: no ghost statement for a directive-only block" {
  let src = "--@check rowcount >= 1\n--@depgate need=ods.dim\n\nSELECT * FROM ods.a;\n"
  let doc = doc_of(src)
  let plan = @emit.build_plan(
    doc, "--@check rowcount >= 1\n--@depgate need=ods.dim\n\nSELECT * FROM ods.a;\n",
    "t.vsql",
  )
  assert_eq(plan.statements.length(), 1)
  assert_true(plan.statements[0].text.contains("SELECT * FROM ods.a"))
  // the check/depgate rules themselves are still carried by plan.checks
  assert_eq(plan.checks.length(), 2)
  let sql = @emit.plan_to_sql(plan)
  assert_false(sql.contains("--@depgate"))
}
