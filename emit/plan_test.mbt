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
  let want = "{\"version\":1,\"template\":\"tests/golden/02_var_basic.vsql\",\"vars\":[{\"name\":\"dt\",\"value\":\"2026-11-28\",\"line\":1},{\"name\":\"schema\",\"value\":\"dwh\",\"line\":2}],\"loops\":[],\"checks\":[],\"statements\":[{\"line\":1,\"deps\":[],\"partitions\":[],\"full_table_scan\":false,\"text\":\"SELECT '2026-11-28' AS dt;\"}],\"saves\":[],\"segments\":[{\"key\":\"tests/golden/02_var_basic.vsql#1\",\"transforms\":[],\"sinks\":[],\"dialect\":\"\"}]}"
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
