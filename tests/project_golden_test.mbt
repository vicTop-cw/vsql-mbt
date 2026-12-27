// SPDX-License-Identifier: Apache-2.0
// vsql-mbt tests: project-level DAG golden cases (W6, PLAN_DAG_MODES §8).
//
// Each case lives in `tests/golden/project/<case>/` (one or more .vsql
// files); the expected DAG text is `<case>.dag.txt` — deterministic node
// lines `key deps: ...` plus `W <code> <key> <message>` warning lines,
// compared byte-for-byte (modulo trailing newlines).

///|
/// 读金样文件并归一行尾（LF）。见 tests/eol_test.mbt：检出成 CRLF 时
/// 逐字节比对必须先归一，否则 Windows CI 全组金样变红。
fn read_pg(p : String) -> String {
  read_text_lf(p)
}

///|
fn scan_pg(name : String, file : String) -> @core.Document {
  let text = read_pg("tests/golden/project/" + name + "/" + file)
  match @core.scan(text) {
    Ok(d) => d
    Err(e) =>
      abort(
        "scan failed for \{name}/\{file}: [\{e.code}] line \{e.line}: \{e.message}",
      )
  }
}

///|
/// Runs the project DAG golden for one case: scan every listed file,
/// build the DAG, render the text form and compare byte-for-byte.
fn run_dag_golden(name : String, files : Array[String]) -> Unit {
  let docs : Array[(String, @core.Document)] = []
  for f in files {
    docs.push((f, scan_pg(name, f)))
  }
  let g = match @emit.build_dag(docs) {
    Ok(g) => g
    Err(m) => abort("build_dag failed for \{name}: \{m}")
  }
  let actual = @emit.render_dag_text(g)
  let want = read_pg("tests/golden/project/" + name + ".dag.txt")
  if strip_tail(actual) != strip_tail(want) {
    abort(
      "dag golden mismatch for \{name}:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
    )
  }
}

///|
test "project golden 301: three-file linear chain via --@after" {
  run_dag_golden("301_linear_chain", ["a.vsql", "b.vsql", "c.vsql"])
}

///|
test "project golden 303: bare-file --@after converges to the sink node" {
  run_dag_golden("303_bare_file", ["a.vsql", "b.vsql"])
}

///|
test "project golden 305: --@after file#[1,3,5] raw fan-in minimizes to the sink" {
  run_dag_golden("305_seg_list", ["a.vsql", "b.vsql"])
}

///|
test "project golden 306: loop segment as --@after target (name addressing)" {
  run_dag_golden("306_loop_target", ["a.vsql", "b.vsql"])
}

///|
test "project golden 307: chained + redundant explicit edge -> 3:[2] + W_AFTER_REDUNDANT" {
  run_dag_golden("307_redundant", ["a.vsql"])
}

///|
test "project golden 308: --only subset lifts to the nearest surviving ancestor" {
  let d = scan_pg("308_only", "a.vsql")
  let g = match @emit.build_dag([("a.vsql", d)]) {
    Ok(g) => g
    Err(m) => abort("build_dag 308: \{m}")
  }
  // 全图先与金样对齐(节点集一致)。
  let actual = @emit.render_dag_text(g)
  let want = read_pg("tests/golden/project/308_only.dag.txt")
  if strip_tail(actual) != strip_tail(want) {
    abort(
      "dag golden mismatch for 308_only:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
    )
  }
  // --only [1,4]:a#4 的直接前驱 a#3 不在子集 → 沿链上溯到 a#1。
  let lifted = @emit.lift_dag(g, ["a.vsql#1", "a.vsql#4"])
  assert_eq(lifted.nodes.length(), 2)
  assert_eq(lifted.nodes[1].deps[0], "a.vsql#1")
  assert_eq(lifted.warnings.length(), 0)
}

///|
test "project golden 315: --@block merges SET/USE into one node" {
  run_dag_golden("315_block", ["a.vsql"])
}

///|
/// lint golden for the transform/sink/dialect suite: `@analyze.lint` on
/// the fixture, text-compared against `<case>.lint.txt`.
fn run_ann_lint_golden(name : String) -> Unit {
  let text = read_pg("tests/golden/project/" + name + ".vsql")
  let doc = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("scan failed for \{name}: [\{e.code}] \{e.message}")
  }
  let rendered = @core.pass_through_text(doc)
  let report = @analyze.lint(doc, rendered)
  let actual = @analyze.render_lint_text(report)
  let want = read_pg("tests/golden/project/" + name + ".lint.txt")
  if strip_tail(actual) != strip_tail(want) {
    abort(
      "lint golden mismatch for \{name}:\n--- actual ---\n\{actual}\n--- expected ---\n\{want}",
    )
  }
}

///|
test "project golden 337-341: transform/sink/dialect lint (valid)" {
  run_ann_lint_golden("337_transform_py")
  run_ann_lint_golden("338_transform_col_type")
  run_ann_lint_golden("339_sink_multi")
  run_ann_lint_golden("340_dialect_pg")
  run_ann_lint_golden("341_ann_chain")
}

///|
test "project golden 342-345: stable error codes via lint" {
  run_ann_lint_golden("342_sink_unknown")
  run_ann_lint_golden("343_sink_mode")
  run_ann_lint_golden("344_transform_param")
  run_ann_lint_golden("345_dialect_unknown")
}

///|
test "project golden 319: parallel_work_id 缺省≡''、显式 w1 落库,图不变" {
  let d = match
    @core.scan(read_pg("tests/golden/project/319_parallel_id.vsql")) {
    Ok(d) => d
    Err(e) => abort("319 scan: \{e.code}")
  }
  assert_eq(d.loops.length(), 2)
  assert_eq(d.loops[0].parallel_work_id, "")
  assert_eq(d.loops[1].parallel_work_id, "w1")
  // 调度属性不改图:两 loop 段的 DAG 与普通段序一致。
  let g = match @emit.build_dag([("319_parallel_id.vsql", d)]) {
    Ok(g) => g
    Err(m) => abort("319 build_dag: \{m}")
  }
  assert_eq(g.nodes.length(), 2)
}

///|
test "project golden 320: parallel_work_id 引用未定义变量 → E_PARALLEL_VAR" {
  run_ann_lint_golden("320_parallel_var")
}

///|
test "project golden 321: --@after 多行堆叠合并去重" {
  let d = match
    @core.scan(read_pg("tests/golden/project/321_after_stack.vsql")) {
    Ok(d) => d
    Err(e) => abort("321 scan: \{e.code}")
  }
  assert_eq(d.doc_segs[0].afters.length(), 1)
}

///|
test "project golden 324: loop 内 @save 固定名 → E_SAVE_LOOP_FIXED" {
  run_ann_lint_golden("324_save_loop_fixed")
}

///|
test "project golden 326: @sql 重名 + loop 上限 → E_SQL_DUP + E_LOOP_LIMIT" {
  run_ann_lint_golden("326_sql_dup_limit")
}

///|
test "project golden 327: 占位符转义渲染逐字节" {
  let text = read_pg("tests/golden/project/327_escape.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("327 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(d, resolve) {
    Ok(r) => r
    Err(e) => abort("327 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/327_escape.sql"))
}

///|
test "project golden 309: after error trio (unknown / seg / cycle)" {
  // 未知目标文件
  let b1 = scan_pg("309_errors", "b_unknown.vsql")
  assert_true(@emit.build_dag([("b.vsql", b1)]) is Err(_))
  // 段号越界 → E_AFTER_SEG(列出全部段)
  let a = scan_pg("309_errors", "a.vsql")
  match
    @emit.build_dag([
      ("a.vsql", a),
      ("b.vsql", scan_pg("309_errors", "b_seg.vsql")),
    ]) {
    Err(m) => assert_true(m.contains("E_AFTER_SEG"))
    Ok(_) => abort("expected E_AFTER_SEG")
  }
  // 跨文件环 → E_CYCLE(a 依赖 b,b 又依赖 a)
  let ca = match @core.scan("--@after b.vsql#1\nSELECT 1;\n") {
    Ok(d) => d
    Err(e) => abort("309 cycle scan a: \{e.code}")
  }
  let cb = match @core.scan("--@after a.vsql#1\nSELECT 2;\n") {
    Ok(d) => d
    Err(e) => abort("309 cycle scan b: \{e.code}")
  }
  match @emit.build_dag([("a.vsql", ca), ("b.vsql", cb)]) {
    Err(m) => assert_true(m.contains("E_CYCLE"))
    Ok(_) => abort("expected E_CYCLE")
  }
}

///|
test "project golden 316: duplicate @var / @var not at top are rejected" {
  assert_true(
    @core.scan("--@var {\nDT <- 'a'\nDT <- 'b'\n--}\nSELECT 1;\n") is Err(_),
  )
  assert_true(@core.scan("SELECT 1;\n--@var {\nDT <- 'x'\n--}\n") is Err(_))
}

///|
test "project golden 317: nested loop / nested block are rejected" {
  assert_true(
    @core.scan(
      "--@loop i in 1..2\n--@loop j in 1..2\nSELECT 1;\n--@endloop\n--@endloop\n",
    )
    is Err(_),
  )
  assert_true(
    @core.scan(
      "--@block b1 {\n--@block b2 {\nSET x = 1;\n--}\n--}\nSELECT 1;\n",
    )
    is Err(_),
  )
}

///|
test "project golden 318: --} terminator, three block/loop forms + inline" {
  // block 块 + 内联终结符:块体单段,语句数 1。
  match @core.scan("--@block b1 { SET x = 1; --}\nSELECT 1;\n") {
    Err(e) => abort("318 inline block scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 2)
      assert_eq(doc.doc_segs[0].name, "b1")
      assert_eq(doc.doc_segs[0].stmts, 1)
      assert_eq(doc.doc_segs[1].idx, 2)
    }
  }
  // loop 块用 --@endloop 与 --} 等价收口(既有用例已锁,这里锁块体计段)。
  match
    @core.scan("SELECT 0;\n--@loop i in 1..2\nSELECT 1;\n--}\nSELECT 9;\n") {
    Err(e) => abort("318 loop terminator scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 3)
      assert_eq(doc.doc_segs[1].kind, "loop")
      assert_eq(doc.doc_segs[1].name, "i")
    }
  }
}

///|
test "project golden 322/328: @var full forms + @run family structured, no execution" {
  let d = scan_pg("322_var_full", "a.vsql")
  // 328:六形态全部结构化;vars.dialect / run_form 正确;SQL 原文保真。
  assert_eq(d.vars.length(), 6)
  assert_eq(d.vars[0].1.kind, "str")
  assert_eq(d.vars[1].1.kind, "expr")
  assert_eq(d.vars[2].1.kind, "file")
  // 322:plain @run 走配置缺省方言(dialect 空 = 未绑定);build 期零执行。
  assert_eq(d.vars[3].1.kind, "run")
  assert_eq(d.vars[3].1.dialect, "")
  assert_eq(d.vars[3].1.run_form, "sql")
  assert_eq(d.vars[3].1.value, "select max(ds) from db.cal")
  assert_eq(d.vars[4].1.kind, "run")
  assert_eq(d.vars[4].1.dialect, "pg")
  assert_eq(d.vars[4].1.run_form, "file")
  assert_eq(d.vars[5].1.kind, "run")
  assert_eq(d.vars[5].1.dialect, "spark")
  // 段骨架保留:仅一个 SQL 段(含 ${DT} 原文)+ 一个 loop 段。
  assert_eq(d.doc_segs.length(), 2)
  assert_eq(d.doc_segs[0].kind, "sql")
  assert_true(d.doc_segs[0].stmts >= 1)
  assert_eq(d.doc_segs[1].kind, "loop")
}

///|
test "project golden 323: loop segment name + order locked at scan layer" {
  let d = scan_pg("322_var_full", "a.vsql")
  // 扫描层锁定 loop 段名与顺序;实例名 {name}__N 的展开属 render 期(W8),
  // 静态层只保证段名与段序确定。
  assert_eq(d.doc_segs[1].kind, "loop")
  assert_eq(d.doc_segs[1].name, "i")
  assert_eq(d.doc_segs[1].idx, 2)
}

///|
test "project golden 329: unknown @run dialect suffix is E_RUN_DIALECT" {
  assert_true(
    @core.scan("--@var {\n--@run_sqlserver X <- 'q'\n--}\nSELECT 1;\n")
    is Err(_),
  )
}

///|
test "project golden 330: unregistered dialect is E_RUN_CONFIG (config layer)" {
  match @core.parse_config("") {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) =>
      match @core.resolve_run_dialect(cfg, "mysql") {
        Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
        Ok(d) => abort("expected E_RUN_CONFIG, got " + d)
      }
  }
}

///|
test "project golden 346: 两阶段渲染 lenient + --date(日期表达式编译期算掉)" {
  let text = read_pg("tests/golden/project/346_two_phase_date.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("346 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(d, resolve, base=Some("20261203")) {
    Ok(r) => r
    Err(e) => abort("346 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/346_two_phase_date.sql"))
}

///|
test "project golden 347: lenient 无 --date 日期表达式原样透传" {
  let text = read_pg("tests/golden/project/347_two_phase_passthrough.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("347 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(d, resolve) {
    Ok(r) => r
    Err(e) => abort("347 render: \{e.code}")
  }
  assert_eq(
    rendered,
    read_pg("tests/golden/project/347_two_phase_passthrough.sql"),
  )
}

///|
test "project golden 348: strict 拦截未绑定变量与未绑定 run_date*" {
  let text = read_pg("tests/golden/project/347_two_phase_passthrough.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("348 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  // strict 下第一个未绑定占位符(MONS)即报错
  match @core.render(d, resolve, mode=@core.strict_mode()) {
    Err(e) => assert_eq(e.code, "E_VAR_UNDEFINED")
    Ok(_) => abort("348: expected E_VAR_UNDEFINED")
  }
  // run_date* 未显式绑定 -> E_DATE_UNBOUND(即使给了 --date)
  let text2 = read_pg("tests/golden/project/346_two_phase_date.vsql")
  let d2 = match @core.scan(text2) {
    Ok(d) => d
    Err(e) => abort("348 scan2: \{e.code}")
  }
  match
    @core.render(d2, resolve, mode=@core.strict_mode(), base=Some("20261203")) {
    Err(e) => assert_eq(e.code, "E_DATE_UNBOUND")
    Ok(_) => abort("348: expected E_DATE_UNBOUND")
  }
}

///|
test "project golden 349: 两阶段渲染——上层预渲染后二次渲染无残留" {
  let text = read_pg("tests/golden/project/349_two_phase_rerender.vsql")
  let d1 = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("349 scan1: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  // 第一次:上层 lenient(无 --date),只替换 flow_ctx 已定变量
  let pass1 = match @core.render(d1, resolve) {
    Ok(r) => r
    Err(e) => abort("349 render1: \{e.code}")
  }
  assert_eq(pass1, "SELECT m1, ${run_date-1};\n")
  // 第二次:执行层补充 base 后再次渲染,日期全部算掉、无占位符残留
  let d2 = match @core.scan(pass1) {
    Ok(d) => d
    Err(e) => abort("349 scan2: \{e.code}")
  }
  let pass2 = match @core.render(d2, resolve, base=Some("20261203")) {
    Ok(r) => r
    Err(e) => abort("349 render2: \{e.code}")
  }
  assert_eq(pass2, "SELECT m1, 20261202;\n")
}

///|
test "project golden 350: strict 列表日期表达式(week 对齐含基准日)" {
  let text = read_pg("tests/golden/project/350_strict_list.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("350 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match
    @core.render(d, resolve, mode=@core.strict_mode(), base=Some("20261203")) {
    Ok(r) => r
    Err(e) => abort("350 render: \{e.code} \{e.message}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/350_strict_list.sql"))
}

///|
test "project golden 351: _std 列表(standard 格式)" {
  let text = read_pg("tests/golden/project/351_std_list.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("351 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(d, resolve, base=Some("20261203")) {
    Ok(r) => r
    Err(e) => abort("351 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/351_std_list.sql"))
}

///|
test "project golden 352: 转义与日期表达式交互(escape-wins)" {
  let text = read_pg("tests/golden/project/352_escape_date.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("352 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(d, resolve, base=Some("20261203")) {
    Ok(r) => r
    Err(e) => abort("352 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/352_escape_date.sql"))
}

///|
test "project golden 353: 闰年与月末截断" {
  let text = read_pg("tests/golden/project/353_leap_year.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("353 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(d, resolve, base=Some("20240229")) {
    Ok(r) => r
    Err(e) => abort("353 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/353_leap_year.sql"))
}

///|
test "project golden 354: strict 非法日期表达式 → E_DATE_EXPR" {
  let text = read_pg("tests/golden/project/354_invalid_date.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("354 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match
    @core.render(d, resolve, mode=@core.strict_mode(), base=Some("20261203")) {
    Err(e) => assert_eq(e.code, "E_DATE_EXPR")
    Ok(_) => abort("354: expected E_DATE_EXPR")
  }
}

///|
test "project golden 355: strict 转义优先 + 日期表达式组合" {
  let text = read_pg("tests/golden/project/355_strict_escape.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("355 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match
    @core.render(d, resolve, mode=@core.strict_mode(), base=Some("20261203")) {
    Ok(r) => r
    Err(e) => abort("355 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/355_strict_escape.sql"))
}

///|
test "project golden 356: strict 引用绑定基准日 + 表达式 + 转义组合" {
  let text = read_pg("tests/golden/project/356_strict_refbind.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("356 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match
    @core.render(d, resolve, mode=@core.strict_mode(), base=Some("20261203")) {
    Ok(r) => r
    Err(e) => abort("356 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/356_strict_refbind.sql"))
}

///|
test "project golden 357: --@render auto 缺省(变量照常渲染)" {
  let text = read_pg("tests/golden/project/357_render_auto.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("357 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(d, resolve) {
    Ok(r) => r
    Err(e) => abort("357 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/357_render_auto.sql"))
}

///|
test "project golden 358: --@render none 无引用(通过)" {
  let text = read_pg("tests/golden/project/358_render_none_ok.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("358 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(d, resolve) {
    Ok(r) => r
    Err(e) => abort("358 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/358_render_none_ok.sql"))
}

///|
test "project golden 359: --@render none + 有引用(E_RENDER_GUARD)" {
  let text = read_pg("tests/golden/project/359_render_none_violation.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("359 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match @core.render(d, resolve) {
    Err(e) => assert_eq(e.code, "E_RENDER_GUARD")
    Ok(_) => abort("359: expected E_RENDER_GUARD")
  }
}

///|
test "project golden 360: --@render vars 一致(通过)" {
  let text = read_pg("tests/golden/project/360_render_vars_ok.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("360 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(d, resolve) {
    Ok(r) => r
    Err(e) => abort("360 render: \{e.code}")
  }
  assert_eq(rendered, read_pg("tests/golden/project/360_render_vars_ok.sql"))
}

///|
test "project golden 361: --@render vars 双向不一致(E_RENDER_GUARD)" {
  let text = read_pg("tests/golden/project/361_render_vars_mismatch.vsql")
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("361 scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match @core.render(d, resolve) {
    Err(e) => {
      assert_eq(e.code, "E_RENDER_GUARD")
      assert_true(e.message.contains("b"))
      assert_true(e.message.contains("c"))
    }
    Ok(_) => abort("361: expected E_RENDER_GUARD")
  }
}

///|
test "project golden 362: 同段重复 --@render(E_RENDER_SYNTAX)" {
  let text = read_pg("tests/golden/project/362_render_dup.vsql")
  match @core.scan(text) {
    Err(e) => assert_eq(e.code, "E_RENDER_SYNTAX")
    Ok(_) => abort("362: expected E_RENDER_SYNTAX")
  }
}

///|
/// M3 (PY_MBT_VSQL_SYNC_20261223): 合成脱敏真实形态样本——月份串 / ${DSS} /
/// 未知变量保留 / 动态表分区 / INSERT 列顺序 / sink+transform+depgate 元数据 /
/// parallel_work_id，全部诊断面一次性锁死（0 error，warning 全为已知形态）。
test "project golden 366: M3 realworld-shaped fixture diagnostic surface" {
  run_ann_lint_golden("366_m3_realworld_synth")
}

///|
/// M3 (PY_MBT_VSQL_SYNC_20261223)：跨文件 after 目标解析（`file#<name>` 命名段
/// 寻址 + `file#N` 序号寻址）——矩阵 §6/§10 的 needs-fixture 项
/// （`_after_targets` / `_file_nodes`），锁成真实 DAG 边。
test "project golden 367: M3 cross-file after target resolution" {
  run_dag_golden("367_m3_cross_file", ["a.vsql", "b.vsql", "c.vsql"])
}
