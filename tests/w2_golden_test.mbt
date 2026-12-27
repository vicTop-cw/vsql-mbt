// SPDX-License-Identifier: Apache-2.0
// vsql-mbt tests: W2 golden cases (plan.json / deps / lint / mermaid).
//
// Each case reads `tests/golden/<name>.vsql`, runs the same pipeline as the
// CLI (scan -> fragment-resolving render -> build), and compares the output
// with the expected golden file byte-for-byte.
//
// - plan  100-121: `emit-plan` output vs `<name>.plan.json`
// - deps  200-207: `deps` output vs `<name>.deps.txt`
// - graph 200/203: `graph` (mermaid) output vs `<name>.graph.mmd`
// - lint  300-314: `lint` output vs `<name>.lint.txt`

///|
/// 读金样文件并归一行尾（LF）。见 tests/eol_test.mbt：检出成 CRLF 时
/// 逐字节比对必须先归一，否则 Windows CI 全组金样变红。
fn read_golden2(p : String) -> String {
  read_text_lf(p)
}

///|
/// Fragment resolver relative to the golden directory (mirrors the CLI).
fn resolve2(path : String) -> Result[String, String] {
  match try_read_text_lf("tests/golden/" + path) {
    Ok(c) => Ok(c)
    Err(_) => Err("no such fragment: " + path)
  }
}

///|
fn scan2(name : String) -> @core.Document {
  let text = read_golden2("tests/golden/" + name + ".vsql")
  match @core.scan(text) {
    Ok(d) => d
    Err(e) =>
      abort("scan failed for \{name}: [\{e.code}] line \{e.line}: \{e.message}")
  }
}

///|
fn strip_tail(s : String) -> String {
  let mut t = s
  while t.has_suffix("\n") {
    t = t[0:t.length() - 1].to_owned()
  }
  t
}

///|
/// `emit-plan` golden: full render (die on render errors) + build_plan.
fn run_plan_golden(name : String) -> Unit {
  let doc = scan2(name)
  match @core.render(doc, resolve2) {
    Err(e) =>
      abort(
        "render failed for \{name}: [\{e.code}] line \{e.line}: \{e.message}",
      )
    Ok(rendered) => {
      let plan = @emit.build_plan(
        doc,
        rendered,
        "tests/golden/" + name + ".vsql",
      )
      let actual = @emit.emit_plan(plan)
      let want = read_golden2("tests/golden/" + name + ".plan.json")
      if strip_tail(actual) != strip_tail(want) {
        abort(
          "plan golden mismatch for \{name}:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
        )
      }
    }
  }
}

///|
/// `deps` golden: full render + extract_deps + text report.
fn run_deps_golden(name : String) -> Unit {
  let doc = scan2(name)
  match @core.render(doc, resolve2) {
    Err(e) =>
      abort(
        "render failed for \{name}: [\{e.code}] line \{e.line}: \{e.message}",
      )
    Ok(rendered) => {
      let deps = @analyze.extract_deps(rendered)
      let actual = @analyze.render_deps_text(deps)
      let want = read_golden2("tests/golden/" + name + ".deps.txt")
      if strip_tail(actual) != strip_tail(want) {
        abort(
          "deps golden mismatch for \{name}:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
        )
      }
    }
  }
}

///|
/// `graph` golden: full render + extract_deps + mermaid.
fn run_graph_golden(name : String) -> Unit {
  let doc = scan2(name)
  match @core.render(doc, resolve2) {
    Err(e) =>
      abort(
        "render failed for \{name}: [\{e.code}] line \{e.line}: \{e.message}",
      )
    Ok(rendered) => {
      let deps = @analyze.extract_deps(rendered)
      let actual = @emit.emit_mermaid(deps)
      let want = read_golden2("tests/golden/" + name + ".graph.mmd")
      if strip_tail(actual) != strip_tail(want) {
        abort(
          "graph golden mismatch for \{name}:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
        )
      }
    }
  }
}

///|
/// `lint` golden: best-effort render (pass-through on render errors, same as
/// the CLI) + lint + text report.
fn run_lint_golden(name : String) -> Unit {
  let doc = scan2(name)
  let rendered = match @core.render(doc, resolve2) {
    Ok(s) => s
    Err(_) => @core.pass_through_text(doc)
  }
  let report = @analyze.lint(doc, rendered)
  let actual = @analyze.render_lint_text(report)
  let want = read_golden2("tests/golden/" + name + ".lint.txt")
  if strip_tail(actual) != strip_tail(want) {
    abort(
      "lint golden mismatch for \{name}:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
    )
  }
}

///|
test "w2 golden 100 plan basic" {
  run_plan_golden("100_plan_basic")
}

///|
test "w2 golden 101 plan multi stmt" {
  run_plan_golden("101_plan_multi_stmt")
}

///|
test "w2 golden 102 plan partitions" {
  run_plan_golden("102_plan_partitions")
}

///|
test "w2 golden 103 plan create" {
  run_plan_golden("103_plan_create")
}

///|
test "w2 golden 104 plan check" {
  run_plan_golden("104_plan_check")
}

///|
test "w2 golden 105 plan loops" {
  run_plan_golden("105_plan_loops")
}

///|
test "w2 golden 105b plan loops paren" {
  run_plan_golden("105b_plan_loops_paren")
}

///|
test "w2 golden 106 plan saves" {
  run_plan_golden("106_plan_saves")
}

///|
test "w2 golden 107 plan join" {
  run_plan_golden("107_plan_join")
}

///|
test "w2 golden 108 plan empty" {
  run_plan_golden("108_plan_empty")
}

///|
test "w2 golden 109 plan dollar passthrough" {
  run_plan_golden("109_plan_dollar_passthrough")
}

///|
test "w2 golden 110 plan unknown annotation" {
  run_plan_golden("110_plan_unknown_annotation")
}

///|
test "w2 golden 111 plan comment" {
  run_plan_golden("111_plan_comment")
}

///|
test "w2 golden 112 plan var multiword" {
  run_plan_golden("112_plan_var_multiword")
}

///|
test "w2 golden 113 plan full scan" {
  run_plan_golden("113_plan_full_scan")
}

///|
test "w2 golden 114 plan dedup deps" {
  run_plan_golden("114_plan_dedup_deps")
}

///|
test "w2 golden 115 plan insert overwrite" {
  run_plan_golden("115_plan_insert_overwrite")
}

///|
test "w2 golden 116 plan insert into" {
  run_plan_golden("116_plan_insert_into")
}

///|
test "w2 golden 117 plan cte" {
  run_plan_golden("117_plan_cte")
}

///|
test "w2 golden 118 plan multiline where" {
  run_plan_golden("118_plan_multiline_where")
}

///|
test "w2 golden 119 plan quoted ident" {
  run_plan_golden("119_plan_quoted_ident")
}

///|
test "w2 golden 120 plan check opaque" {
  run_plan_golden("120_plan_check_opaque")
}

///|
test "w2 golden 121 plan mixed" {
  run_plan_golden("121_plan_mixed")
}

///|
test "w2 golden 122 plan sink transform" {
  run_plan_golden("122_plan_sink_transform")
}

///|
test "w2 golden 200 deps 20 tables" {
  run_deps_golden("200_deps_20tables")
}

///|
test "w2 golden 201 deps single" {
  run_deps_golden("201_deps_single")
}

///|
test "w2 golden 202 deps chain" {
  run_deps_golden("202_deps_chain")
}

///|
test "w2 golden 203 deps join" {
  run_deps_golden("203_deps_join")
}

///|
test "w2 golden 204 deps create" {
  run_deps_golden("204_deps_create")
}

///|
test "w2 golden 205 deps partitions" {
  run_deps_golden("205_deps_partitions")
}

///|
test "w2 golden 206 deps full scan" {
  run_deps_golden("206_deps_full_scan")
}

///|
test "w2 golden 207 deps semicolons" {
  run_deps_golden("207_deps_semicolons")
}

///|
test "w2 golden graph 200 mermaid 20 tables" {
  run_graph_golden("200_deps_20tables")
}

///|
test "w2 golden graph 203 mermaid join" {
  run_graph_golden("203_deps_join")
}

///|
test "w2 golden 300 lint clean" {
  run_lint_golden("300_lint_clean")
}

///|
test "w2 golden 301 lint unclosed loop" {
  run_lint_golden("301_lint_unclosed_loop")
}

///|
test "w2 golden 302 lint dangling endloop" {
  run_lint_golden("302_lint_dangling_endloop")
}

///|
test "w2 golden 303 lint undefined var" {
  run_lint_golden("303_lint_undefined_var")
}

///|
test "w2 golden 304 lint dangerous drop" {
  run_lint_golden("304_lint_dangerous_drop")
}

///|
test "w2 golden 305 lint dangerous truncate" {
  run_lint_golden("305_lint_dangerous_truncate")
}

///|
test "w2 golden 306 lint dangerous delete" {
  run_lint_golden("306_lint_dangerous_delete")
}

///|
test "w2 golden 307 lint dangerous alter" {
  run_lint_golden("307_lint_dangerous_alter")
}

///|
test "w2 golden 308 lint full scan" {
  run_lint_golden("308_lint_full_scan")
}

///|
test "w2 golden 309 lint missing annotation" {
  run_lint_golden("309_lint_missing_annotation")
}

///|
test "w2 golden 310 lint multi errors" {
  run_lint_golden("310_lint_multi_errors")
}

///|
test "w2 golden 311 lint loop ok" {
  run_lint_golden("311_lint_loop_ok")
}

///|
test "w2 golden 312 lint dangerous multi" {
  run_lint_golden("312_lint_dangerous_multi")
}

///|
test "w2 golden 313 lint full scan multi" {
  run_lint_golden("313_lint_full_scan_multi")
}

///|
test "w2 golden 314 lint var defined ok" {
  run_lint_golden("314_lint_var_defined_ok")
}

///|
/// 331-336 check 语料归位（PLAN_ALIGN_CLIP S9 → PLAN_DAG D6）：
/// 201-206 旧编号停用，六例金样落 tests/golden/（mode/opts 由 CLI emit-plan 生成）。
test "w2 golden 331 check depgate" {
  run_plan_golden("331_check_depgate")
}

///|
test "w2 golden 332 check resgate" {
  run_plan_golden("332_check_resgate")
}

///|
test "w2 golden 333 check result off" {
  run_plan_golden("333_check_result_off")
}

///|
test "w2 golden 334 check assert meta" {
  run_plan_golden("334_check_assert_meta")
}

///|
test "w2 golden 335 check wait" {
  run_plan_golden("335_check_wait")
}

///|
test "w2 golden 336 check legacy" {
  run_plan_golden("336_check_legacy")
}

///|
/// T0.4.1: 再渲染幂等——同一 doc 两次 render 逐字节一致（W8 验收「两次渲染
/// 逐字节一致」的对账片；render 是纯函数，确定性由 core.render 保证）。
test "w8 rerender: two renders byte-identical" {
  let doc = scan2("100_plan_basic")
  let r1 = match @core.render(doc, resolve2) {
    Ok(s) => s
    Err(e) => abort("render 1: \{e.code}")
  }
  let r2 = match @core.render(doc, resolve2) {
    Ok(s) => s
    Err(e) => abort("render 2: \{e.code}")
  }
  assert_eq(r1, r2)
}

///|
/// T0.4.1: emit-plan 双跑逐字节一致（plan.json 幂等——CLI emit-plan 的
/// 确定性对账片，W8 验收「plan.json 幂等」）。
test "w8 plan-idempotent: emit_plan byte-identical across builds" {
  let doc = scan2("100_plan_basic")
  let rendered = match @core.render(doc, resolve2) {
    Ok(s) => s
    Err(e) => abort("render: \{e.code}")
  }
  let p1 = @emit.emit_plan(@emit.build_plan(doc, rendered, "t.vsql"))
  let p2 = @emit.emit_plan(@emit.build_plan(doc, rendered, "t.vsql"))
  assert_eq(p1, p2)
}

///|
/// T0.4.1: plan_to_sql 与 plan.json 同内容对账（§2 输出契约——plan.db 脚本
/// 由同一 plan 派生，两视图一致；空 plan 的 meta-only 脚本已由 plan_db_test 覆盖）。
test "w8 plan-sql: plan_to_sql derived from same plan as emit_plan" {
  let doc = scan2("100_plan_basic")
  let rendered = match @core.render(doc, resolve2) {
    Ok(s) => s
    Err(e) => abort("render: \{e.code}")
  }
  // R258: build_plan 的 template 参数必须就是被测的黄金模板路径——旧用例
  // 传的是 "t.vsql" 却断言脚本里含 "tests/golden/100_plan_basic.vsql"，
  // 任何实现都不可能满足（该用例此前从未被编进测试二进制，故长期假绿）。
  let plan = @emit.build_plan(doc, rendered, "tests/golden/100_plan_basic.vsql")
  let sql = @emit.plan_to_sql(plan)
  // 两视图同源：plan.db 脚本必含 plan.json 的 template 与首个 vars 值。
  assert_true(sql.contains("tests/golden/100_plan_basic.vsql"))
  assert_true(sql.contains("INSERT INTO vars"))
}
