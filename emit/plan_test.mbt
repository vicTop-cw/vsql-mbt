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
  let want = "{\"version\":1,\"template\":\"tests/golden/02_var_basic.vsql\",\"vars\":[{\"name\":\"dt\",\"value\":\"2026-11-28\",\"line\":1},{\"name\":\"schema\",\"value\":\"dwh\",\"line\":2}],\"loops\":[],\"checks\":[],\"statements\":[{\"line\":1,\"deps\":[],\"partitions\":[],\"full_table_scan\":false,\"text\":\"SELECT '2026-11-28' AS dt;\"}],\"saves\":[]}"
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
test "check_plans keeps opaque specs whole" {
  let doc = doc_of("--@check something weird\n")
  let checks = @emit.check_plans(doc)
  assert_eq(checks[0].rule, "")
  assert_eq(checks[0].op, "")
  assert_eq(checks[0].spec, "something weird")
}
