// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: black-box tests for scanner, substitution and render.

///|
test "scan recognizes all four annotations" {
  match
    @core.scan(
      "--@var a 1\n--@check c > 0\n--@include f.sql\n--@save out.sql\nSELECT 1;\n",
    ) {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 1)
      assert_eq(doc.checks.length(), 1)
      assert_eq(doc.includes.length(), 1)
      assert_eq(doc.saves.length(), 1)
      assert_eq(doc.segments.length(), 5)
    }
  }
}

///|
test "scan line numbers are 1-based" {
  match @core.scan("SELECT 1;\n--@var a 1\nSELECT 2;\n") {
    Err(_) => abort("unexpected scan error")
    Ok(doc) =>
      match @core.find_var(doc.vars, "a") {
        Some(def) => assert_eq(def.line, 2)
        None => abort("var a not found")
      }
  }
}

///|
test "scan keeps unknown annotations as pass-through" {
  match @core.scan("--@loop i in 1..3\nSELECT 1;\n") {
    Err(_) => abort("unexpected scan error")
    Ok(doc) => {
      assert_eq(doc.segments.length(), 2)
      assert_eq(doc.vars.length(), 0)
    }
  }
}

///|
test "scan var missing value" {
  match @core.scan("--@var dt\nSELECT 1;\n") {
    Err(e) => {
      assert_eq(e.code, "E_VAR_MISSING")
      assert_eq(e.line, 1)
    }
    Ok(_) => abort("expected E_VAR_MISSING")
  }
}

///|
test "scan var invalid name" {
  match @core.scan("--@var 9bad x\n") {
    Err(e) => assert_eq(e.code, "E_VAR_NAME")
    Ok(_) => abort("expected E_VAR_NAME")
  }
}

///|
test "scan var redefined" {
  match @core.scan("--@var dt 1\n--@var dt 2\n") {
    Err(e) => {
      assert_eq(e.code, "E_VAR_REDEFINE")
      assert_eq(e.line, 2)
    }
    Ok(_) => abort("expected E_VAR_REDEFINE")
  }
}

///|
test "bare --@check is the default depgate (Clip semantics)" {
  match @core.scan("SELECT 1;\n--@check\n") {
    Err(e) => abort("bare --@check must be valid: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.checks.length(), 1)
      assert_eq(doc.checks[0].mode, "dep")
      assert_eq(doc.checks[0].opts.length(), 0)
    }
  }
}

///|
test "--@depgate / --@resgate enter checks (Clip 2026-11-28)" {
  match
    @core.scan(
      "--@depgate need=20261112\nSELECT 1;\n--@resgate min=1\nSELECT 2;\n",
    ) {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.checks.length(), 2)
      assert_eq(doc.checks[0].mode, "dep")
      assert_eq(doc.checks[0].spec, "dep need=20261112")
      assert_eq(doc.checks[1].mode, "result")
      assert_eq(doc.checks[1].spec, "result min=1")
      // raw line is kept verbatim for byte-for-byte pass-through
      // (T0.2 修复：原用例把同一批 raw 同时推进 seg1/seg2，导致 seg2[0] 永远
      //  等于第一条；改为按顺序收集 Check 段 raw 再按下标断言。)
      let raws : Array[String] = []
      for seg in doc.segments {
        match seg {
          @core.Check(_spec, _l, raw) => raws.push(raw)
          _ => ()
        }
      }
      assert_eq(raws.length(), 2)
      assert_eq(raws[0], "--@depgate need=20261112")
      assert_eq(raws[1], "--@resgate min=1")
    }
  }
}

///|
test "scan empty sql path" {
  match @core.scan("--@sql\n") {
    Err(e) => assert_eq(e.code, "E_SQL_EMPTY")
    Ok(_) => abort("expected E_SQL_EMPTY")
  }
}

///|
test "scan empty save path" {
  match @core.scan("--@save\n") {
    Err(e) => assert_eq(e.code, "E_SAVE_EMPTY")
    Ok(_) => abort("expected E_SAVE_EMPTY")
  }
}

///|
test "substitute vars basic" {
  let vars : Array[(String, @core.VarDef)] = [
    ("dt", @core.VarDef("dt", "2026-11-28", 1)),
  ]
  match @core.substitute_vars("WHERE dt = '${dt}' AND x = '${dt}'", vars, 2) {
    Ok(s) => assert_eq(s, "WHERE dt = '2026-11-28' AND x = '2026-11-28'")
    Err(e) => abort("unexpected: \{e.code}")
  }
}

///|
test "substitute undefined var passes through (双 ctx)" {
  let vars : Array[(String, @core.VarDef)] = []
  match @core.substitute_vars("SELECT ${nope}", vars, 1) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(s) => assert_eq(s, "SELECT ${nope}")
  }
}

///|
test "substitute bad name" {
  let vars : Array[(String, @core.VarDef)] = []
  match @core.substitute_vars("SELECT ${1bad}", vars, 1) {
    Err(e) => assert_eq(e.code, "E_VAR_BAD_NAME")
    Ok(_) => abort("expected E_VAR_BAD_NAME")
  }
}

///|
test "substitute keeps dollar and unterminated literals" {
  let vars : Array[(String, @core.VarDef)] = [("x", @core.VarDef("x", "V", 1))]
  match @core.substitute_vars("a $5 b ${x c", vars, 1) {
    Ok(s) => assert_eq(s, "a $5 b ${x c")
    Err(e) => abort("unexpected: \{e.code}")
  }
}

///|
test "render consumes var and save, passes check through" {
  match
    @core.scan("--@var dt 1\n--@check ok > 0\n--@save o.sql\nSELECT '${dt}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("should not resolve") }
      match @core.render(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "--@check ok > 0\nSELECT '1';\n")
      }
    }
  }
}

///|
test "render fragment inlined with substitution" {
  match @core.scan("--@var s dwh\n--@include f.sql\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Ok("INSERT INTO ${s}.t1 VALUES (1);\n") }
      match @core.render(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "INSERT INTO dwh.t1 VALUES (1);\nSELECT 1;\n")
      }
    }
  }
}

///|
test "render missing fragment error carries line" {
  match @core.scan("SELECT 1;\n--@include missing.sql\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no such fragment") }
      match @core.render(doc, resolve) {
        Err(e) => {
          assert_eq(e.code, "E_SQL_NO_FILE")
          assert_eq(e.line, 2)
        }
        Ok(_) => abort("expected E_SQL_NO_FILE")
      }
    }
  }
}

// ── W6：`--@after` 解析 + 段模型（节点 = 段） ──

///|
test "--@after parses the four forms (W6)" {
  match
    @core.scan(
      "--@after a.vsql\n--@after b.vsql#2, c.vsql#[1,3,5]\n--@after d.vsql#agg_month\nSELECT 1;\n",
    ) {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.afters.length(), 4)
      assert_eq(doc.afters[0].file, "a.vsql")
      assert_eq(doc.afters[0].segs.length(), 0)
      assert_eq(doc.afters[1].file, "b.vsql")
      assert_eq(doc.afters[1].segs[0], "2")
      assert_eq(doc.afters[2].file, "c.vsql")
      assert_eq(doc.afters[2].segs.length(), 3)
      assert_eq(doc.afters[2].segs[2], "5")
      assert_eq(doc.afters[3].file, "d.vsql")
      assert_eq(doc.afters[3].segs[0], "agg_month")
    }
  }
}

///|
/// R248: `--@after` targets must keep non-BMP characters. `split_comma` used
/// to rebuild each run one UTF-16 unit at a time, so `表😀.vsql` degraded to
/// `表.vsql` — a dependency on a file that does not exist.
test "--@after keeps non-BMP characters in targets and segment lists (R248)" {
  match
    @core.scan(
      "--@after 表😀.vsql#[1,3]\n--@after 库😀/a.vsql, b😀.vsql#2\nSELECT 1;\n",
    ) {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.afters.length(), 3)
      assert_eq(doc.afters[0].file, "表😀.vsql")
      assert_eq(doc.afters[0].segs.length(), 2)
      assert_eq(doc.afters[0].segs[1], "3")
      assert_eq(doc.afters[1].file, "库😀/a.vsql")
      assert_eq(doc.afters[2].file, "b😀.vsql")
      assert_eq(doc.afters[2].segs[0], "2")
    }
  }
}

///|
test "--@after rejects malformed targets (W6)" {
  assert_true(@core.scan("--@after\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@after a.vsql#\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@after #2\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@after a.vsql#[1,]\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@after a.vsql > b\nSELECT 1;\n") is Err(_))
}

///|
test "--@after rejects outside-project targets (W6)" {
  assert_true(@core.scan("--@after /abs/x.vsql\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@after C:\\\\abs\\\\x.vsql\nSELECT 1;\n") is Err(_))
}

///|
test "segment model: consecutive body lines form one segment (W6)" {
  match @core.scan("SELECT 1;\nSELECT 2;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 1)
      assert_eq(doc.doc_segs[0].idx, 1)
      assert_eq(doc.doc_segs[0].kind, "sql")
      assert_eq(doc.doc_segs[0].stmts, 2)
      assert_eq(doc.doc_segs[0].line, 1)
      assert_eq(doc.doc_segs[0].end_line, 2)
    }
  }
}

///|
test "segment model: loop block is one atomic segment (W6)" {
  match
    @core.scan(
      "SELECT 0;\n--@loop i in 1..2\nSELECT 1;\n--@endloop\nSELECT 9;\n",
    ) {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 3)
      assert_eq(doc.doc_segs[1].kind, "loop")
      assert_eq(doc.doc_segs[1].name, "i")
      assert_eq(doc.doc_segs[1].stmts, 1)
      assert_eq(doc.doc_segs[2].idx, 3)
      match doc.seg_idx_of_name("i") {
        Some(n) => assert_eq(n, 2)
        None => abort("expected segment 2 to carry the loop name")
      }
      assert_true(doc.seg_idx_of_name("nope") is None)
    }
  }
}

///|
test "segment model: --@after attaches to the next segment and stacks (W6)" {
  match @core.scan("--@after a.vsql\n--@after b.vsql#2\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 1)
      assert_eq(doc.doc_segs[0].afters.length(), 2)
      assert_eq(doc.doc_segs[0].afters[0].file, "a.vsql")
      assert_eq(doc.doc_segs[0].afters[1].file, "b.vsql")
    }
  }
}

///|
test "segment model: stacked duplicate --@after targets dedup (W6 §3.2)" {
  // 多行堆叠重复：同一目标只保留一份。
  match
    @core.scan("--@after a.vsql\n--@after a.vsql\n--@after b.vsql\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs[0].afters.length(), 2)
      assert_eq(doc.doc_segs[0].afters[0].file, "a.vsql")
      assert_eq(doc.doc_segs[0].afters[1].file, "b.vsql")
    }
  }
  // 单行内重复：逗号列表重复目标同样去重。
  match @core.scan("--@after a.vsql, a.vsql, b.vsql#2\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs[0].afters.length(), 2)
      assert_eq(doc.doc_segs[0].afters[1].file, "b.vsql")
    }
  }
}

// ── 边界审视叶（T0.2.3）：解析层输入域四问 ──
//
//   空输入   -> 用例 1/2（空文件；空段表与无名段查询）
//   极值     -> 用例 3/4（50 项段号列表；超长段名）
//   非法输入 -> 用例 5/6（`#0`/`#01` -> E_AFTER_SEG；`#a b`/`#[]` -> E_AFTER_SYNTAX）
//   资源极限 -> 声明不适用（线性扫描，无递归/无分配放大；段表与输入行数同阶）

///|
test "boundary: empty document has no segments (W6)" {
  match @core.scan("") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 0)
      assert_eq(doc.afters.length(), 0)
      assert_true(doc.seg_idx_of_name("") is None)
    }
  }
}

///|
/// 悬挂 `--@after`（其后没有段可吸附）：当前行为 = 保留在 `doc.afters`、
/// 不产生段。**登记为待裁定**：是否要补 `W_DANGLING_AFTER` 告警。
test "boundary: dangling --@after keeps the entry, creates no segment (W6)" {
  match @core.scan("--@after a.vsql\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.afters.length(), 1)
      assert_eq(doc.doc_segs.length(), 0)
    }
  }
}

///|
test "boundary: 50-element segment list (W6)" {
  let mut list = ""
  let mut i = 1
  while i <= 50 {
    if i > 1 {
      list = list + ","
    }
    list = list + i.to_string()
    i = i + 1
  }
  match @core.scan("--@after big.vsql#[" + list + "]\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.afters[0].segs.length(), 50)
      assert_eq(doc.afters[0].segs[49], "50")
    }
  }
}

///|
test "boundary: long segment name (W6)" {
  let mut name = ""
  let mut i = 0
  while i < 100 {
    name = name + "a"
    i = i + 1
  }
  match @core.scan("--@after d.vsql#" + name + "\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => assert_eq(doc.afters[0].segs[0].length(), 100)
  }
}

///|
test "boundary: segment number must be >= 1 without leading zero (W6)" {
  assert_true(@core.scan("--@after a.vsql#0\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@after a.vsql#01\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@after a.vsql#[-1]\nSELECT 1;\n") is Err(_))
}

///|
test "boundary: malformed segment refs are rejected (W6)" {
  assert_true(@core.scan("--@after a.vsql#a b\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@after a.vsql#[]\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@after a.vsql#[1,#2]\nSELECT 1;\n") is Err(_))
}

// ── W6 裁定落地（T0r2.6）：@sql 兼任段命名 · stmts 顶层 `;` 切分 ──

///|
/// 裁定①：`--@sql <path>` 兼任段命名（include 语义不变）。
test "ruling: @sql is segment naming only, include is separate (A2)" {
  match @core.scan("--@sql frag_name\nSELECT 1;\nSELECT 2;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 1)
      assert_eq(doc.doc_segs[0].name, "frag_name")
      match doc.seg_idx_of_name("frag_name") {
        Some(n) => assert_eq(n, 1)
        None => abort("expected the @sql name to address segment 1")
      }
    }
  }
  // 路径形态不再被 --@sql 接受(E_SQL_NAME)。
  assert_true(
    match @core.scan("--@sql frag.sql\nSELECT 1;\n") {
      Err(e) => e.code == "E_SQL_NAME"
      Ok(_) => false
    },
  )
  // 片段内联走 --@include。
  match @core.scan("--@include frag.sql\nSELECT 1;\nSELECT 2;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => assert_eq(doc.includes.length(), 1)
  }
}

///|
/// 裁定③：`;` 计数须剥字符串与注释（字符串/行注释/块注释里的 `;` 不计）。
test "ruling: stmts counts only top-level semicolons (W6)" {
  match
    @core.scan(
      "SELECT ';' AS a;\nSELECT 1; -- trailing ; not counted\n/* ; */ SELECT 2;\n",
    ) {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => assert_eq(doc.doc_segs[0].stmts, 3)
  }
}

// ── T0r2.2：`@var` 块式与 `@run` 家族 ──

///|
test "var block: entries carry kind / dialect / run_form (W6 T0r2.2)" {
  match
    @core.scan(
      "--@var {\nDT <- '2026-11-28'\nMONS <- get_months(run_date, 3)\nF <~ 'frag/x.sql'\nCHK <- @run 'select max(ds) from db.cal'\nRATE <~ @run_pg 'f/pg.sql'\nSP <- @run_spark 'select 1'\n--}\nSELECT 1;\n",
    ) {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 6)
      assert_eq(doc.vars[0].1.kind, "str")
      assert_eq(doc.vars[1].1.kind, "expr")
      assert_eq(doc.vars[2].1.kind, "file")
      assert_eq(doc.vars[3].1.kind, "run")
      assert_eq(doc.vars[3].1.dialect, "")
      assert_eq(doc.vars[3].1.run_form, "sql")
      assert_eq(doc.vars[4].1.dialect, "pg")
      assert_eq(doc.vars[4].1.run_form, "file")
      assert_eq(doc.vars[5].1.dialect, "spark")
      // block entries are not rendered: only the SELECT segment remains
      assert_eq(doc.doc_segs.length(), 1)
      assert_eq(doc.doc_segs[0].kind, "sql")
    }
  }
}

///|
test "var block: inline form with several entries (W6 T0r2.2)" {
  match @core.scan("--@var { DT <- '2026-11-28'; N <- 3 --}\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 2)
      assert_eq(doc.vars[0].1.value, "2026-11-28")
      assert_eq(doc.vars[1].1.kind, "expr")
    }
  }
}

///|
test "var block: malformed / misplaced / duplicate are rejected (W6 T0r2.2)" {
  assert_true(@core.scan("--@var {\nDT <- 'x'\n") is Err(_)) // unclosed
  assert_true(@core.scan("--@var {\nDT 'x'\n--}\n") is Err(_)) // no arrow
  assert_true(@core.scan("--@var {\nX <- @run_sqlserver 'q'\n--}\n") is Err(_)) // bad dialect
  assert_true(@core.scan("--@var {\nDT <- 'a'\nDT <- 'b'\n--}\n") is Err(_)) // duplicate
  assert_true(@core.scan("SELECT 1;\n--@var {\nDT <- 'x'\n--}\n") is Err(_)) // not at top
  assert_true(
    @core.scan("--@var {\nA <- 'x'\n--}\n--@var {\nB <- 'y'\n--}\n") is Err(_), // two blocks
  )
}

///|
/// 行式在 v2 仍可解析（兼容），但会被标注为弃用，供 lint 提示迁移。
test "var line form stays parseable and is marked deprecated (W6 T0r2.2)" {
  match @core.scan("--@var dt 2026-11-28\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 1)
      assert_eq(doc.vars[0].1.kind, "str")
      assert_eq(doc.var_line_deprecated.length(), 1)
      assert_eq(doc.var_line_deprecated[0], 1)
    }
  }
}

///|
test "block: @block is one atomic segment with its own name (W6)" {
  match @core.scan("--@block prep {\nSET a=1;\nSET b=2;\n--}\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 2)
      assert_eq(doc.doc_segs[0].kind, "block")
      assert_eq(doc.doc_segs[0].name, "prep")
      assert_eq(doc.doc_segs[0].stmts, 2)
      assert_eq(doc.doc_segs[0].line, 1)
      assert_eq(doc.doc_segs[0].end_line, 4)
      assert_eq(doc.doc_segs[1].kind, "sql")
      assert_eq(doc.doc_segs[1].idx, 2)
      match doc.seg_idx_of_name("prep") {
        Some(n) => assert_eq(n, 1)
        None => abort("expected block name to address segment 1")
      }
    }
  }
}

///|
test "block: inline form on one line (W6)" {
  match @core.scan("--@block prep { SET a=1; SET b=2; --}\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 2)
      assert_eq(doc.doc_segs[0].kind, "block")
      assert_eq(doc.doc_segs[0].name, "prep")
      assert_eq(doc.doc_segs[0].stmts, 2)
      assert_eq(doc.doc_segs[0].line, 1)
      assert_eq(doc.doc_segs[0].end_line, 1)
    }
  }
}

///|
/// R254: the inline form must render its body, not garbage. `brace` indexed
/// `rest` (= `trimmed[8:]`) but the body was sliced from `trimmed`, so the
/// 8-char `--@block` prefix was dropped and `lock prep { …` leaked into the
/// rendered SQL (plan got ghost statements); the header line was also emitted
/// three times (header + body + terminator all on one source line).
test "block: inline form renders the body once (R254)" {
  match @core.scan("--@block prep { SET a=1; SET b=2; --}\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) =>
      match @core.render(doc, fn(_ : String) { Err("no fragments") }) {
        Err(e) => abort("render: \{e.code}")
        Ok(text) =>
          assert_eq(
            text, "--@block prep {\nSET a=1; SET b=2;\n--}\nSELECT 1;\n",
          )
      }
  }
}

///|
/// R254: the inline loop form (`--@loop … { body --}`) must be one loop node
/// with a literal range. Before the fix the body was folded into `end`
/// (`2 { SELECT … --}`), so a literal range was misread as `mode=dynamic`,
/// `end_line` stayed -1, and no loop segment was produced at all.
test "block loop: inline body keeps a literal range and one loop node (R254)" {
  match @core.scan("--@loop i in 1..2 { SELECT '${i}'; --}\nSELECT 9;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops.length(), 1)
      assert_eq(doc.loops[0].end, "2")
      assert_eq(doc.loops[0].mode, "static")
      assert_eq(doc.loops[0].end_line, 1)
      assert_eq(doc.doc_segs.length(), 2)
      assert_eq(doc.doc_segs[0].kind, "loop")
      match @core.render(doc, fn(_ : String) { Err("no fragments") }) {
        Err(e) => abort("render: \{e.code}")
        Ok(text) =>
          assert_eq(
            text, "--@loop i in 1..2 {\nSELECT '${i}';\n--}\nSELECT 9;\n",
          )
      }
    }
  }
}

///|
test "block: a loop may be closed by the unified --} (W6)" {
  match @core.scan("--@loop i in 1..2 {\nSELECT 1;\n--}\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 1)
      assert_eq(doc.doc_segs[0].kind, "loop")
      assert_eq(doc.doc_segs[0].name, "i")
      assert_eq(doc.loops.length(), 1)
      assert_eq(doc.loops[0].end_line, 3)
    }
  }
}

///|
/// 回归：块式头部的 `{` 不得混入范围文本，否则 end 变成 `2 {`、mode 被
/// 误降级成 dynamic，`--expand-loops` 静默失效（scan.mbt loop 分支）。
test "block loop: trailing brace does not leak into range or mode" {
  match @core.scan("--@loop i in 1..2 {\nSELECT '${i}';\n--}\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops[0].start, "1")
      assert_eq(doc.loops[0].end, "2")
      assert_eq(doc.loops[0].mode, "static")
      let resolve = fn(_ : String) { Err("no fragments") }
      match @core.expand_loops(doc, resolve) {
        Err(e) => abort("expand: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT '1';\nSELECT '2';\n")
      }
    }
  }
}

///|
test "block: --@endloop still closes a loop (backward compatible)" {
  match @core.scan("--@loop i in 1..2\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 1)
      assert_eq(doc.doc_segs[0].kind, "loop")
      assert_eq(doc.loops[0].end_line, 3)
    }
  }
}

///|
/// 边界（T0r2.1.3）：空块体 ⇒ stmts 0；块仍是原子段。
test "block boundary: empty body counts zero statements (W6)" {
  match @core.scan("--@block prep {\n--}\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 1)
      assert_eq(doc.doc_segs[0].kind, "block")
      assert_eq(doc.doc_segs[0].stmts, 0)
      assert_eq(doc.doc_segs[0].line, 1)
      assert_eq(doc.doc_segs[0].end_line, 2)
    }
  }
}

///|
/// 边界（T0r2.1.3）：长块体（1000 条语句）——单遍扫描，无长度上限。
test "block boundary: long body (1000 statements) (W6)" {
  let mut body = ""
  let mut k = 0
  while k < 1000 {
    body = body + "SELECT " + k.to_string() + ";\n"
    k = k + 1
  }
  match @core.scan("--@block big {\n" + body + "--}\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => assert_eq(doc.doc_segs[0].stmts, 1000)
  }
}

///|
test "block: malformed / nested / misplaced blocks are rejected (W6)" {
  assert_true(@core.scan("--@block {\nSELECT 1;\n--}\n") is Err(_)) // no name
  assert_true(@core.scan("--@block 1bad {\nSELECT 1;\n--}\n") is Err(_)) // bad name
  assert_true(
    @core.scan("--@block a {\n--@block b {\n--}\n--}\n") is Err(_), // nested
  )
  assert_true(
    @core.scan("--@block a {\n--@loop i in 1..2 {\n--}\n--}\n") is Err(_), // loop in block
  )
  assert_true(
    @core.scan("--@loop i in 1..2 {\n--@block a {\n--}\n--}\n") is Err(_), // block in loop
  )
  assert_true(@core.scan("--@block a {\nSELECT 1;\n") is Err(_)) // unclosed
  assert_true(@core.scan("SELECT 1;\n--}\n") is Err(_)) // stray terminator
}

///|
test "transform/sink/dialect: recognized, structured, verbatim (20261202)" {
  match
    @core.scan(
      "--@transform py:etl.clean\n--@sink hive:dw.t1\n--@dialect pg\nSELECT 1;\n",
    ) {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.transforms.length(), 1)
      assert_eq(doc.transforms[0].spec, "py:etl.clean")
      assert_eq(doc.transforms[0].line, 1)
      assert_eq(doc.sinks.length(), 1)
      assert_eq(doc.sinks[0].spec, "hive:dw.t1")
      assert_eq(doc.dialects.length(), 1)
      assert_eq(doc.dialects[0], "pg")
      // 段修饰:注解自身不建段,吸附紧随的 SQL 段。
      assert_eq(doc.doc_segs.length(), 1)
      assert_eq(doc.doc_segs[0].kind, "sql")
      // 逐字透传:三行原样保留在输出中。
      let resolve = fn(_ : String) { Err("no such fragment") }
      let rendered = @core.render(doc, resolve)
      match rendered {
        Err(e) => abort("render: \{e.code}")
        Ok(text) => {
          assert_true(text.contains("--@transform py:etl.clean"))
          assert_true(text.contains("--@sink hive:dw.t1"))
          assert_true(text.contains("--@dialect pg"))
        }
      }
    }
  }
  // 错误三连:空 spec / 空名字 / 多 token。
  assert_true(@core.scan("--@transform\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@sink\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@dialect\nSELECT 1;\n") is Err(_))
  assert_true(@core.scan("--@dialect pg sql\nSELECT 1;\n") is Err(_))
  // --@etl 已删除:按未知注解 Raw 透传,不报错、不进结构化字段。
  match @core.scan("--@etl x\nSELECT 1;\n") {
    Err(_) => abort("--@etl must pass through as Raw")
    Ok(doc) => {
      assert_eq(doc.transforms.length(), 0)
      assert_eq(doc.sinks.length(), 0)
      assert_eq(doc.dialects.length(), 0)
    }
  }
}

///|
test "transform/sink/dialect attach to the following segment (20261202 P2)" {
  match
    @core.scan(
      "--@transform py:e.f\n--@sink hive:d.t\n--@dialect pg\nSELECT 1;\n--@dialect spark\nSELECT 2;\n",
    ) {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.doc_segs.length(), 2)
      // 三修饰吸附紧随的 SQL 段。
      assert_eq(doc.doc_segs[0].transforms[0], "py:e.f")
      assert_eq(doc.doc_segs[0].sinks[0], "hive:d.t")
      assert_eq(doc.doc_segs[0].dialect, "pg")
      // 用完即清空:下一段不带前段修饰,新 --@dialect 生效。
      assert_eq(doc.doc_segs[1].transforms.length(), 0)
      assert_eq(doc.doc_segs[1].sinks.length(), 0)
      assert_eq(doc.doc_segs[1].dialect, "spark")
    }
  }
}

///|
test "substitute vars escapes: $$ / $${X} / {{X}} (golden 327)" {
  let vars : Array[(String, @core.VarDef)] = [
    ("dt", @core.VarDef("dt", "2026-11-28", 1)),
  ]
  // `$$` → `$`;$`${X}` → `$` + 字面 `{X}` = `${X}`(逃逸优先于替换)。
  match @core.substitute_vars("$$", vars, 1) {
    Ok(s) => assert_eq(s, "$")
    Err(e) => abort("unexpected: \{e.code}")
  }
  match @core.substitute_vars("a$$b", vars, 1) {
    Ok(s) => assert_eq(s, "a$b")
    Err(e) => abort("unexpected: \{e.code}")
  }
  match @core.substitute_vars("'$${dt}'", vars, 1) {
    Ok(s) => assert_eq(s, "'${dt}'")
    Err(e) => abort("unexpected: \{e.code}")
  }
  // `{{X}}` → `{X}`;无配对 `}}` 保持字面量。
  match @core.substitute_vars("{{dt}}", vars, 1) {
    Ok(s) => assert_eq(s, "{dt}")
    Err(e) => abort("unexpected: \{e.code}")
  }
  match @core.substitute_vars("{{dt", vars, 1) {
    Ok(s) => assert_eq(s, "{{dt")
    Err(e) => abort("unexpected: \{e.code}")
  }
  // 裸 `$` 与既有替换语义回归不变。
  match @core.substitute_vars("$5 ${dt}", vars, 1) {
    Ok(s) => assert_eq(s, "$5 2026-11-28")
    Err(e) => abort("unexpected: \{e.code}")
  }
}

///|
test "loop mode: static <=100, dynamic >100 or non-literal (golden 326)" {
  // 字面量 1..3 → static(golden 105/121 已逐字节覆盖)。
  match @core.scan("--@loop i in 1..3\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => assert_eq(d.loops[0].mode, "static")
  }
  // 字面量 1..300 → 自动降级 dynamic,不报错。
  match @core.scan("--@loop i in 1..300\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => assert_eq(d.loops[0].mode, "dynamic")
  }
  // 非字面量(变量范围)→ dynamic。
  match @core.scan("--@loop i in ${a}..${b}\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => assert_eq(d.loops[0].mode, "dynamic")
  }
}

///|
test "expand_loops: static expands N iterations with loop var bound" {
  match @core.scan("--@loop i in 1..3\nSELECT '${i}';\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @core.expand_loops(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT '1';\nSELECT '2';\nSELECT '3';\n")
      }
    }
  }
}

///|
/// R258: the iteration body must inherit the caller's render mode/base.
///
/// `expand_loops` used to call its per-segment helper with only the positional
/// arguments, so the defaults (`Lenient`, `base=None`) applied inside every
/// statically expanded iteration: `--date` was silently dropped
/// (`{run_date}` stayed literal in the body while rendering outside the loop)
/// and `--render-mode strict` no longer rejected an unbound `${x}` there.
test "expand_loops: static body inherits --date base (R258)" {
  match
    @core.scan(
      "--@loop i in 1..2\nSELECT '${i}' AS n, '{run_date}' AS d;\n--@endloop\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      let base : String? = Some("20261231")
      match @core.expand_loops(doc, resolve, base~) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) =>
          assert_eq(
            s, "SELECT '1' AS n, '20261231' AS d;\nSELECT '2' AS n, '20261231' AS d;\n",
          )
      }
    }
  }
}

///|
/// R258 (second half): strict-mode rejection also applies inside a static
/// loop body — an unbound `${x}` must be `E_VAR_UNDEFINED`, not a silent
/// pass-through.
test "expand_loops: strict mode rejects unbound var in loop body (R258)" {
  match @core.scan("--@loop i in 1..2\nSELECT ${nope};\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @core.expand_loops(doc, resolve, mode=@core.strict_mode()) {
        Ok(s) => abort("expected E_VAR_UNDEFINED, got: " + s)
        Err(e) => assert_eq(e.code, "E_VAR_UNDEFINED")
      }
    }
  }
}

///|
test "expand_loops: dynamic keeps verbatim passthrough" {
  // >100 自动降级 dynamic:--@loop 行与 body 原样透传。
  match @core.scan("--@loop i in 1..300\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @core.expand_loops(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "--@loop i in 1..300\nSELECT 1;\n--@endloop\n")
      }
    }
  }
  // 非字面量范围同样 dynamic 透传。
  match @core.scan("--@loop i in ${a}..${b}\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @core.expand_loops(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) =>
          assert_eq(s, "--@loop i in ${a}..${b}\nSELECT 1;\n--@endloop\n")
      }
    }
  }
}

///|
/// R244: an Int32-overflowing bound is dynamic, so `expand_loops` must pass
/// the block through verbatim. The pre-fix parser wrapped the bound to `1`
/// and emitted `SELECT '1'` — a silently wrong iteration value.
test "expand_loops: Int32-overflowing bound stays verbatim (R244)" {
  match
    @core.scan(
      "--@loop i in 4294967297..4294967297\nSELECT '${i}';\n--@endloop\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      match @core.expand_loops(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) =>
          assert_eq(
            s, "--@loop i in 4294967297..4294967297\nSELECT '${i}';\n--@endloop\n",
          )
      }
    }
  }
}

///|
test "render_run: run-kind vars resolve via callback, build never evaluates" {
  match
    @core.scan(
      "--@var {\nCHK <- @run 'select max(ds) from db.cal'\n--}\nSELECT '${CHK}';\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      let seen_kind = StringBuilder()
      let eval = fn(v : @core.VarDef) {
        seen_kind.write_string(v.kind)
        Ok("2026-11-28")
      }
      match @core.render_run(doc, resolve, eval) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT '2026-11-28';\n")
      }
      assert_true(seen_kind.to_string() == "run")
      // build 路径(render)不执行:${CHK} 保持白名单 SQL 原文(R1)。
      match @core.render(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "SELECT 'select max(ds) from db.cal';\n")
      }
    }
  }
}

///|
test "render_run: run_eval error passthrough" {
  match
    @core.scan(
      "--@var {\nCHK <- @run 'select max(ds) from db.cal'\n--}\nSELECT '${CHK}';\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      let eval = fn(_ : @core.VarDef) {
        Err(@core.VsqlError("E_RUN_CONFIG", 1, "no sqlite"))
      }
      match @core.render_run(doc, resolve, eval) {
        Err(e) => assert_eq(e.code, "E_RUN_CONFIG")
        Ok(_) => abort("expected E_RUN_CONFIG")
      }
    }
  }
}

///|
test "run_query_allowed: §2.2 whitelist" {
  assert_true(@core.run_query_allowed("select max(ds) from db.cal"))
  assert_true(@core.run_query_allowed("WITH x AS (SELECT 1) SELECT * FROM x"))
  assert_true(@core.run_query_allowed("SELECT 1;"))
  // 非白名单语句。
  assert_true(!@core.run_query_allowed("INSERT INTO t SELECT 1"))
  assert_true(!@core.run_query_allowed("DROP TABLE t"))
  // 多语句:顶层出现额外 `;`。
  assert_true(!@core.run_query_allowed("SELECT 1; SELECT 2"))
}

///|
/// R271: the `;` test must follow the data-region ruling (§AB/§AC): a
/// semicolon inside a string literal / comment / dollar-quoted body / backtick
/// identifier is **data**, not a statement boundary. The old raw
/// `contains(";")` rejected legal single-statement `@run` queries
/// (`SELECT ';'`, `SELECT 1 -- a; b`), so the executor could never fetch them.
test "run_query_allowed: semicolons inside data are not statement boundaries (R271)" {
  assert_true(@core.run_query_allowed("SELECT ';' AS sep"))
  assert_true(@core.run_query_allowed("SELECT 'a;b' AS x FROM t"))
  assert_true(@core.run_query_allowed("SELECT \"a;b\" FROM t"))
  assert_true(@core.run_query_allowed("SELECT `a;b` FROM t"))
  assert_true(@core.run_query_allowed("SELECT $tag$ a;b $tag$ AS x"))
  assert_true(@core.run_query_allowed("SELECT 1 -- a; b"))
  // A comment-only tail is not a second statement (`;` already closed it).
  assert_true(@core.run_query_allowed("SELECT 1; -- done"))
  // Real multi-statement input is still rejected.
  assert_true(!@core.run_query_allowed("SELECT ';'; SELECT 2"))
  assert_true(!@core.run_query_allowed("SELECT 1;\nSELECT 2"))
}

///|
/// R274: the first **word** is judged on code, not on the raw text prefix.
/// A read statement that opens with a comment (`/* nightly */ SELECT 1`,
/// `-- c\nSELECT 1`) is legal and must pass — the old raw-prefix test rejected
/// it, so the executor could never fetch it (same defect family as R271). And
/// the keyword must be a whole word: `selectx` / `withhold` are not `SELECT` /
/// `WITH`, they only failed later, inside sqlite.
test "run_query_allowed: leading comments skipped, keyword must be a word (R274)" {
  assert_true(@core.run_query_allowed("/* nightly */ SELECT 1"))
  assert_true(@core.run_query_allowed("-- daily\nSELECT 1"))
  assert_true(
    @core.run_query_allowed(
      "/* a */ -- b\n  /* c */ WITH x AS (SELECT 1) SELECT * FROM x",
    ),
  )
  // Comments between the keyword and the rest are fine (word boundary is `/`).
  assert_true(@core.run_query_allowed("SELECT/*c*/1"))
  // Non-read statements behind a comment are still rejected.
  assert_true(!@core.run_query_allowed("/* nightly */ DROP TABLE t"))
  assert_true(!@core.run_query_allowed("-- c\nINSERT INTO t VALUES (1)"))
  // Bare prefix is not the keyword.
  assert_true(!@core.run_query_allowed("selectx 1"))
  assert_true(!@core.run_query_allowed("withhold 1"))
  // Comment-only input has no statement at all.
  assert_true(!@core.run_query_allowed("-- nothing here"))
  assert_true(!@core.run_query_allowed("/* unterminated"))
}

///|
test "split_statements: top-level semicolons, quotes and comments (W2)" {
  // 顶层 ; 切分,语句保留原文含分号,trim 去空段。
  assert_eq(@core.split_statements("SELECT a;\nSELECT b;"), [
    "SELECT a;", "SELECT b;",
  ])
  // 单引号字符串(含 '' 转义)内分号不切。
  assert_eq(@core.split_statements("SELECT 'a;b', 'it''s;x';"), [
    "SELECT 'a;b', 'it''s;x';",
  ])
  // -- 行注释内分号不切(注释至换行为止)。
  assert_eq(@core.split_statements("-- c;oment\nSELECT 1;"), [
    "-- c;oment\nSELECT 1;",
  ])
  // 尾段无分号 + 空段剔除。
  assert_eq(@core.split_statements("SELECT 1;\n\nSELECT 2"), [
    "SELECT 1;", "SELECT 2",
  ])
  // 空输入。
  assert_eq(@core.split_statements("").length(), 0)
  assert_eq(@core.split_statements("  ;\n ; ").length(), 0)
}

///|
test "split_statements: double-quoted identifiers and block comments (R255)" {
  // 双引号标识符(含 "" 转义)内分号不切:PG/Spark 标识符可以合法含 `;`。
  assert_eq(@core.split_statements("SELECT \"a;b\", \"c\"\";d\" FROM t;"), [
    "SELECT \"a;b\", \"c\"\";d\" FROM t;",
  ])
  // 跨行块注释内分号不切。
  assert_eq(@core.split_statements("/* a;b\n c;d */ SELECT 1;"), [
    "/* a;b\n c;d */ SELECT 1;",
  ])
  // 混合:两条语句,第一条同时含双引号标识符与块注释。
  assert_eq(
    @core.split_statements(
      "INSERT OVERWRITE TABLE t SELECT \"a;b\" /* x;y */ FROM s;\nSELECT 2;",
    ),
    ["INSERT OVERWRITE TABLE t SELECT \"a;b\" /* x;y */ FROM s;", "SELECT 2;"],
  )
  // 块注释结束后仍能正常切分(状态复位)。
  assert_eq(@core.split_statements("/* c */ SELECT 1; SELECT 2;"), [
    "/* c */ SELECT 1;", "SELECT 2;",
  ])
}

///|
test "scan A1: paren named" {
  let doc = match
    @core.scan("--@loop lp1(var, 'x')\nSELECT ${var};\n--@endloop") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_true(doc.loops.length() == 1)
  assert_eq(doc.loops[0].name, "lp1")
  assert_eq(doc.loops[0].loop_var, "var")
  assert_eq(doc.loops[0].sep, "x")
  assert_eq(doc.loops[0].mode, "dynamic")
}

///|
test "render A1: paren dynamic loop var passes through (双 ctx)" {
  // 动态 paren 循环的循环变量由执行器注入:渲染期原样透传。
  let doc = match
    @core.scan("--@loop lp1(var, 'x')\nSELECT ${var};\n--@endloop") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match @core.render(doc, resolve) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(s) => assert_eq(s, "--@loop lp1(var, 'x')\nSELECT ${var};\n--@endloop")
  }
}

///|
test "scan A1: paren sep default" {
  let doc2 = match @core.scan("--@loop lp2(v)\nSELECT 1;\n--@endloop") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc2.loops[0].sep, ",")
  assert_eq(doc2.loops[0].loop_var, "v")
}

///|
/// R268: the loop head's closing `)` is found quote-aware, so a separator that
/// itself contains `)` is expressible. The plain `find(")")` closed the head
/// inside the quoted `<sep>` and the whole line died as `E_LOOP_SYNTAX`.
test "scan R268: paren sep may contain a closing paren" {
  let doc = match
    @core.scan("--@loop lp3(v, '); ')\nSELECT ${v};\n--@endloop") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code} \{e.message}")
  }
  assert_eq(doc.loops.length(), 1)
  assert_eq(doc.loops[0].name, "lp3")
  assert_eq(doc.loops[0].sep, "); ")
  assert_eq(doc.loops[0].loop_var, "v")
  // A `''` escape inside the separator is one quote, and a `(` in it is fine.
  let d2 = match
    @core.scan("--@loop lp4(v, 'a'')b(c')\nSELECT 1;\n--@endloop") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code} \{e.message}")
  }
  assert_eq(d2.loops[0].sep, "a')b(c")
  // The tail parameter still parses after a `)`-carrying separator.
  let d3 = match
    @core.scan(
      "--@loop lp5(v, ')') parallel_work_id=\"w1\"\nSELECT 1;\n--@endloop",
    ) {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code} \{e.message}")
  }
  assert_eq(d3.loops[0].sep, ")")
  assert_eq(d3.loops[0].parallel_work_id, "w1")
}

///|
/// R270: the inline loop body's `{` must be found OUTSIDE the quoted `<sep>`.
/// The plain `find("{")` matched a `{` inside the separator, sliced the header
/// there, and the legal form `--@loop l(x, '{') { … --}` died as E_LOOP_SYNTAX.
test "scan R270: inline loop sep may contain a brace" {
  let doc = match @core.scan("--@loop lp6(v, '{') { SELECT 1; --}") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code} \{e.message}")
  }
  assert_eq(doc.loops.length(), 1)
  assert_eq(doc.loops[0].name, "lp6")
  assert_eq(doc.loops[0].sep, "{")
  assert_eq(doc.loops[0].loop_var, "v")
  assert_eq(doc.loops[0].end_line, 1)
  assert_eq(doc.doc_segs.length(), 1)
  assert_eq(doc.doc_segs[0].kind, "loop")
  // 普通单行 inline 形态不受影响（无引号 `{` 仍正常切分）。
  let d2 = match @core.scan("--@loop i in 1..2 { SELECT '${i}'; --}") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code} \{e.message}")
  }
  assert_eq(d2.loops[0].end, "2")
  assert_eq(d2.loops[0].mode, "static")
}

///|
test "scan A1: paren nameless" {
  let doc3 = match @core.scan("--@loop(v)\nSELECT 1;\n--@endloop") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc3.loops[0].name, "loop1")
}

///|
test "scan A1: range preserved" {
  let doc4 = match @core.scan("--@loop i in 1..3\nSELECT ${i};\n--@endloop") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc4.loops[0].loop_var, "")
  assert_eq(doc4.loops[0].sep, "")
  assert_true(doc4.loops[0].mode == "static")
}

///|
test "scan A1: paren bad var E_LOOP_NAME" {
  assert_true(
    match @core.scan("--@loop lp(1x)\nSELECT 1;\n--@endloop") {
      Err(e) => e.code == "E_LOOP_NAME"
      Ok(_) => false
    },
  )
}

///|
test "scan A1: dual-form E_LOOP_SYNTAX message" {
  assert_true(
    match @core.scan("--@loop oops\nSELECT 1;\n--@endloop") {
      Err(e) =>
        e.code == "E_LOOP_SYNTAX" && e.message.contains("--@loop <name>(<var>")
      Ok(_) => false
    },
  )
}

///|
test "scan A3: save quoted form strips quotes" {
  let doc = match @core.scan("--@save 'out/a.sql'\nSELECT 1;\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc.saves.length(), 1)
  assert_eq(doc.saves[0].path, "out/a.sql")
}

///|
test "scan A3: save bare path kept as compat (file form)" {
  let doc = match @core.scan("--@save out/b.sql\nSELECT 1;\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc.saves.length(), 1)
  assert_eq(doc.saves[0].path, "out/b.sql")
}

///|
/// R278: `mode=` 只在**空白分隔的尾 token** 上才是写模式。旧实现按
/// `path.find("mode=")` 任意位置匹配，合法路径 `out/mode=1.sql` 被当成
/// `mode=1.sql` 而报 E_SAVE_MODE（rc=1）——路径里出现这三个字符不等于
/// 作者在声明写模式。
test "R278: save path containing mode= is not a save mode" {
  let doc = match @core.scan("--@save out/mode=1.sql\nSELECT 1;\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc.saves[0].path, "out/mode=1.sql")
  assert_eq(doc.saves[0].mode, "overwrite")
  // 空白分隔的尾 token 仍是写模式（含 dir 形态 + 引号内空白的路径）
  let doc2 = match @core.scan("--@save dir:'a b' mode=append\nSELECT 1;\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc2.saves[0].path, "a b")
  assert_eq(doc2.saves[0].mode, "append")
  assert_eq(doc2.saves[0].kind, "dir")
}

///|
/// R278: `dir:` 形态的每段渲染——文件名主干与渲染正文。此前 `dir:'out'`
/// 一个文件都产不出（CLI 把整串当路径写，rc=3）。
test "R278: render_segments_named names one file per segment" {
  let src = "--@sql first\nSELECT 1;\n--@save dir:'out'\n--@block blk {\nSELECT 2;\n--}\nSELECT 3;\n"
  let doc = match @core.scan(src) {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no such fragment") }
  let named = match @core.render_segments_named(doc, resolve) {
    Ok(v) => v
    Err(e) => abort("render: \{e.code}")
  }
  assert_eq(named.length(), 3)
  assert_eq(named[0].0, "first")
  // 与整篇渲染同口径：段内注解行（`--@sql`）是 SQL 注释，随正文一起留下
  assert_eq(named[0].1, "--@sql first\nSELECT 1;")
  assert_eq(named[1].0, "blk")
  assert_eq(named[2].0, "seg3")
  assert_eq(named[2].1, "SELECT 3;")
}

///|
/// R278: 静态展开的循环每迭代一个文件（`<循环名>=<值>`；循环名与绑定变量
/// 不同时用 `<循环名>_<变量>=<值>`）；dynamic loop 无法在编译期命名 →
/// fail-closed E_SAVE_DIR_LOOP（不猜名字，猜出来的名字会被下一次迭代覆盖）。
test "R278: render_segments_named expands static loops, rejects dynamic" {
  let src = "--@loop months in 1..3\n--@save dir:'out'\nSELECT '${months}' AS m;\n--}\n"
  let doc = match @core.scan(src) {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc.loops[0].mode, "static")
  let resolve = fn(_ : String) { Err("no such fragment") }
  let named = match @core.render_segments_named(doc, resolve) {
    Ok(v) => v
    Err(e) => abort("render: \{e.code}")
  }
  assert_eq(named.length(), 3)
  assert_eq(named[0].0, "months=1")
  assert_eq(named[0].1, "SELECT '1' AS m;")
  assert_eq(named[2].0, "months=3")
  // 列表式循环（迭代值来自运行期变量）→ dynamic：无法枚举迭代值
  let dyn_src = "--@loop months(m)\n--@save dir:'out'\nSELECT '${m}';\n--}\n"
  let dyn_doc = match @core.scan(dyn_src) {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(dyn_doc.loops[0].mode, "dynamic")
  assert_true(
    match @core.render_segments_named(dyn_doc, resolve) {
      Err(e) => e.code == "E_SAVE_DIR_LOOP"
      Ok(_) => false
    },
  )
}

///|
test "scan A3: save dir form validated" {
  // dir:'目录' canonical 形态:合法。R278 起 path 存**目录本身**（剥掉 `dir:`
  // 前缀与引号）、kind=dir——旧实现原样存 `dir:'out/d'`，plan.json 因此携带
  // 一个不是路径的 path，CLI 写盘 rc=3。
  let doc = match @core.scan("--@save dir:'out/d'\nSELECT 1;\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc.saves.length(), 1)
  assert_eq(doc.saves[0].path, "out/d")
  assert_eq(doc.saves[0].kind, "dir")
  // 引号全路径形态 kind=file。
  let doc2 = match @core.scan("--@save 'out/a.sql'\nSELECT 1;\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(doc2.saves[0].path, "out/a.sql")
  assert_eq(doc2.saves[0].kind, "file")
  // dir: 未引号 → E_SAVE_SYNTAX。
  assert_true(
    match @core.scan("--@save dir:out/d\nSELECT 1;\n") {
      Err(e) => e.code == "E_SAVE_SYNTAX"
      Ok(_) => false
    },
  )
}

///|
test "render: nested braces around var substitutes and keeps braces (护栏)" {
  // PLAN_ALIGN_GRAMMAR §4 护栏格:{{a${dt}}} 内嵌变量。
  // 实测锚定(与对端期望一致):双括号保留 + 内部 ${dt} 照常替换 →
  // {{a2026-11-28}};本仓实现天然满足,无漂移。金样锁死该真值。
  let doc = match
    @core.scan("--@var dt 2026-11-28\nSELECT '{{a${dt}}}' AS x;\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match @core.render(doc, resolve) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(s) => assert_eq(s, "SELECT '{{a2026-11-28}}' AS x;\n")
  }
}

///|
test "render T20: lenient date passthrough without --date" {
  let doc = match
    @core.scan(
      "--@var {\nMONS <- 'm1'\n--}\nSELECT ${MONS}, ${run_date-1}, {run_month-1&1};\n",
    ) {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  match @core.render(doc, fn(_ : String) { Err("no fragments") }) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(s) => assert_eq(s, "SELECT m1, ${run_date-1}, {run_month-1&1};\n")
  }
}

///|
test "render T20: lenient --date evaluates date exprs" {
  let doc = match @core.scan("SELECT ${run_date-1}, {run_month-1&1};\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  match
    @core.render(
      doc,
      fn(_ : String) { Err("no fragments") },
      base=Some("20261203"),
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(s) => assert_eq(s, "SELECT 20261202, 20261101;\n")
  }
}

///|
test "render T20: strict rejects unbound var and unbound run_date" {
  let doc = match @core.scan("SELECT ${X}, ${run_date-1};\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  match
    @core.render(
      doc,
      fn(_ : String) { Err("no fragments") },
      mode=@core.strict_mode(),
    ) {
    Err(e) => assert_eq(e.code, "E_VAR_UNDEFINED")
    Ok(_) => abort("expected E_VAR_UNDEFINED")
  }
  // explicit binding satisfies strict
  let doc2 = match
    @core.scan("--@var {\nrun_date <- run_date\n--}\nSELECT ${run_date-1};\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  match
    @core.render(
      doc2,
      fn(_ : String) { Err("no fragments") },
      mode=@core.strict_mode(),
      base=Some("20261203"),
    ) {
    Err(e) => abort("unexpected: \{e.code} \{e.message}")
    Ok(s) => assert_eq(s, "SELECT 20261202;\n")
  }
  // no explicit binding -> E_DATE_UNBOUND even with base (doc has no ${X})
  let doc3 = match @core.scan("SELECT ${run_date-1};\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  match
    @core.render(
      doc3,
      fn(_ : String) { Err("no fragments") },
      mode=@core.strict_mode(),
      base=Some("20261203"),
    ) {
    Err(e) => assert_eq(e.code, "E_DATE_UNBOUND")
    Ok(_) => abort("expected E_DATE_UNBOUND")
  }
}

///|
test "render T20: escape regression 327 intact" {
  let doc = match @core.scan("SELECT $${X}, $$, {{X}};\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  match @core.render(doc, fn(_ : String) { Err("no fragments") }) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(s) => assert_eq(s, "SELECT ${X}, $, {X};\n")
  }
}

///|
test "render: 引用绑定 run_date <- run_date 输出基准日(第1-3轮对拍 vools)" {
  // vools runtime.py: 绑定后 ${run_date} 剥 $ 归一 {run_date} 交 formatEx
  // 用 ctx 值计算 -> 输出基准日, 非字面标记
  let doc = match
    @core.scan("--@var {\nrun_date <- run_date\n--}\nSELECT ${run_date};\n") {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match
    @core.render(doc, resolve, mode=@core.strict_mode(), base=Some("20261203")) {
    Ok(r) => r
    Err(e) => abort("render: \{e.code}")
  }
  assert_eq(rendered, "SELECT 20261203;\n")
}

///|
test "render: 引用绑定在 lenient+base 下同样输出基准日(模式无关)" {
  let doc = match
    @core.scan("--@var {\nrun_date <- run_date\n--}\nSELECT ${run_date};\n") {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  // lenient + base: 与 strict 同语义(绑定命中 -> 基准日)
  let rendered = match @core.render(doc, resolve, base=Some("20261203")) {
    Ok(r) => r
    Err(e) => abort("render: \{e.code}")
  }
  assert_eq(rendered, "SELECT 20261203;\n")
  // lenient 无 base: 字面透传(执行器侧注入)
  let rendered2 = match @core.render(doc, resolve) {
    Ok(r) => r
    Err(e) => abort("render2: \{e.code}")
  }
  assert_eq(rendered2, "SELECT run_date;\n")
}

///|
test "bugfind 第五批: @save 堆叠与指令剥离" {
  match @core.scan("--@save out/a.sql\n--@save out/b.sql\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => assert_eq(doc.saves.length(), 2)
  }
  // 渲染文本不含 save 指令(指令在 scan 期消费, 不下沉)
  match @core.scan("--@save out/a.sql\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no fragments") }
      let rendered = match @core.render(doc, resolve) {
        Ok(r) => r
        Err(e) => abort("render: \{e.code}")
      }
      assert_false(rendered.contains("@save"))
      assert_true(rendered.contains("SELECT 1;"))
    }
  }
}

///|
test "render guard: auto 缺省(变量照常渲染)" {
  let doc = match @core.scan("--@render auto\n--@var a '1'\nSELECT ${a};\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(doc, resolve) {
    Ok(r) => r
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(rendered, "SELECT '1';\n")
}

///|
test "render guard: none + 无引用(通过)" {
  let doc = match @core.scan("--@render none\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(doc, resolve) {
    Ok(r) => r
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(rendered, "SELECT 1;\n")
}

///|
test "render guard: none + 有引用(E_RENDER_GUARD)" {
  let doc = match @core.scan("--@render none\n--@var a '1'\nSELECT ${a};\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match @core.render(doc, resolve) {
    Err(e) => assert_eq(e.code, "E_RENDER_GUARD")
    Ok(_) => abort("expected E_RENDER_GUARD")
  }
}

///|
test "render guard: vars 一致(通过)" {
  let doc = match @core.scan("--@render vars=a\n--@var a '1'\nSELECT ${a};\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(doc, resolve) {
    Ok(r) => r
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(rendered, "SELECT '1';\n")
}

///|
test "render guard: vars 双向不一致(E_RENDER_GUARD)" {
  let doc = match
    @core.scan("--@render vars=a,c\n--@var a '1'\nSELECT ${a}, ${b};\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match @core.render(doc, resolve) {
    Err(e) => {
      assert_eq(e.code, "E_RENDER_GUARD")
      assert_true(e.message.contains("b"))
      assert_true(e.message.contains("c"))
    }
    Ok(_) => abort("expected E_RENDER_GUARD")
  }
}

///|
test "render guard: 同段重复 --@render(E_RENDER_SYNTAX)" {
  match @core.scan("--@render auto\n--@render none\nSELECT 1;\n") {
    Err(e) => assert_eq(e.code, "E_RENDER_SYNTAX")
    Ok(_) => abort("expected E_RENDER_SYNTAX")
  }
}

///|
test "render guard: render_sites 边界语料(转义/字面量/三形态)" {
  // 直接边界测试(render_sites 单元级, 不经渲染管线)
  // 1. $$ 转义: "$${a}" 整段字面量, 无 refs
  // 2. {X} 数字/引号字面量排除
  // 3. $X 裸标识符**不计入**(R261: 渲染器不替换它, 见下)
  // 4. ${X} 计入
  // 5. 未闭合 { 跳过
  // 6. 去重
  let cases : Array[(String, Bool)] = [
    ("$${a}", false),
    ("{'json'}", false),
    ("{123}", false),
    ("{a b}", false),
    ("${a}", true),
    // R261: `$X` 是字面量(GRAMMAR_NOTES §4 2026-12-02 裁定), 渲染器只替换
    // `${X}`; 守卫把 `$X`/`$1`/`$tag$` 计入会让 `--@render none` 误杀合法 SQL。
    ("$a", false),
    ("$1", false),
    ("SELECT $1, $2", false),
    ("$tag$ x $tag$", false),
    // R265: 裸标识符 `{a}` 同一条裁定的另一半 —— 渲染器(write_brace_escaped)
    // 只算日期表达式, `{a}` 逐字原样输出, 守卫不得计入(否则 `--@render none`
    // 对 `SELECT '{col}'` 报 E_RENDER_GUARD 假阳性)。BUG-55 的日期算术仍计入。
    ("{a}", false),
    ("{a}${a}", true), // 只有 ${a} 计入, 去重后单一 a
    ("{a}b}", false), // 第一个 } 截断: 裸标识符 a 仍不计入
    ("{col}", false),
    ("SELECT '{col}' FROM t", false),
    ("unterminated {", false),
    ("", false),
    // BUG-55: 单花括号日期算术渲染层会求值, 守卫必须计入
    ("{run_date-1}", true),
    ("{run_date}", true),
    ("{run_date+7}", true),
  ]
  for (text, expect_ref) in cases {
    let refs = @core.render_sites(text)
    if expect_ref {
      assert_true(refs.length() >= 1)
    } else {
      assert_eq(refs.length(), 0)
    }
  }
  // 去重断言: {a}${a} 只一个 a
  let dedup = @core.render_sites("{a}${a}")
  assert_eq(dedup.length(), 1)
}

///|
/// R265: `--@render none` must not reject a bare `{ident}` — the renderer
/// (`substitute_vars` → `write_brace_escaped`) leaves it verbatim (only date
/// arithmetic is evaluated), so the guard's "会被替换" claim was false and a
/// legal `SELECT '{col}' FROM t` died with E_RENDER_GUARD. Same class as R261
/// (`$X` / `$1` / `$tag$`), just the other half of the 2026-12-02 ruling.
test "render guard: 裸 {X} 不是渲染引用, --@render none 不再误杀 (R265)" {
  let doc = match @core.scan("--@render none\nSELECT '{col}' FROM t;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match @core.render(doc, resolve) {
    // rendered verbatim: the guard passing is only credible because the
    // renderer really does not substitute it
    Ok(text) => assert_true(text.contains("'{col}'"))
    Err(e) => abort("expected render to pass, got \{e.code}: \{e.message}")
  }
  // vars= 白名单同样按真实引用判定: 声明了一个从不渲染的名字 = extra
  let vars_doc = match @core.scan("--@render vars=col\nSELECT '{col}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  match @core.render(vars_doc, resolve) {
    Err(e) => assert_eq(e.code, "E_RENDER_GUARD")
    Ok(_) =>
      abort("expected E_RENDER_GUARD for a declared-but-never-rendered name")
  }
}

///|
test "render guard: 单花括号日期算术也受 --@render none 约束(R259)" {
  // BUG-55: 渲染层对 `{run_date-1}` 真求值(见下), 守卫却曾按 is_ident 放行。
  let doc = match @core.scan("--@render none\nSELECT '{run_date-1}' AS d;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match @core.render(doc, resolve) {
    Err(e) => {
      assert_eq(e.code, "E_RENDER_GUARD")
      assert_true(e.message.contains("run_date-1"))
    }
    Ok(_) => abort("expected E_RENDER_GUARD")
  }
  // 对照: 同一段换成 auto 时渲染层确实替换(证明上面不是空断言)
  let doc_auto = match
    @core.scan("--@render auto\nSELECT '{run_date-1}' AS d;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  let rendered = match @core.render(doc_auto, resolve, base=Some("20260101")) {
    Ok(r) => r
    Err(e) => abort("unexpected: \{e.code}")
  }
  assert_eq(rendered, "SELECT '20251231' AS d;\n")
}

///|
test "render guard: check_render_declaration 边界语料(vars 白名单)" {
  // 1. auto 直接通过
  match @core.check_render_declaration("auto", ["a"]) {
    Ok(_) => ()
    Err(e) => abort("auto: \{e.code}")
  }
  // 2. vars= 空声明 + 空 refs → Ok
  match @core.check_render_declaration("vars=", []) {
    Ok(_) => ()
    Err(e) => abort("vars= empty: \{e.code}")
  }
  // 3. vars= 空声明 + 有 refs → Err(missing)
  match @core.check_render_declaration("vars=", ["a"]) {
    Err(e) => {
      assert_eq(e.code, "E_RENDER_GUARD")
      assert_true(e.message.contains("a"))
    }
    Ok(_) => abort("vars= empty + refs: expected Err")
  }
  // 4. vars=a,a 重复声明 + refs=[a] → Ok(重复声明允许, 非守卫职责)
  match @core.check_render_declaration("vars=a,a", ["a"]) {
    Ok(_) => ()
    Err(e) => abort("vars=a,a: unexpected \{e.code}")
  }
  // 5. vars= 带空格 → trim 生效
  match @core.check_render_declaration("vars= a , b ", ["a", "b"]) {
    Ok(_) => ()
    Err(e) => abort("vars spaced: \{e.message}")
  }
  // 6. 非法 decl → Err
  match @core.check_render_declaration("foo", []) {
    Err(e) => assert_eq(e.code, "E_RENDER_GUARD")
    Ok(_) => abort("foo: expected Err")
  }
}

///|
test "scan: 行式 --@var 含 <- 报错引导块式(场景2实战 bug 回归)" {
  // 行式 `--@var run_date <- run_date` 曾被静默误解析为字面量值 '<- run_date';
  // 修复后显式报 E_VAR_ENTRY 引导块式 `--@var { NAME <- expr --}`。
  match @core.scan("--@var run_date <- run_date\nSELECT 1;\n") {
    Err(e) => {
      assert_eq(e.code, "E_VAR_ENTRY")
      assert_true(e.message.contains("block form"))
    }
    Ok(_) => abort("expected E_VAR_ENTRY for line-form <- binding")
  }
  // 行式字面量值(不含 <-)仍正常解析
  match @core.scan("--@var a 'x'\nSELECT 1;\n") {
    Err(e) => abort("literal line-form should parse: \{e.code}")
    Ok(d) => assert_eq(d.vars.length(), 1)
  }
}

///|
test "scan: var 块前允许文件头注释(场景2实战 bug 回归)" {
  // has_non_var_segment 曾对注释行返回 true, 误触发 E_VAR_POS;
  // 修复后注释/空行不计入位置约束。
  match
    @core.scan(
      "-- 文件头注释\n-- 第二行注释\n\n--@var { a <- '1' --}\nSELECT ${a};\n",
    ) {
    Err(e) => abort("header comments before var block: \{e.code}")
    Ok(d) => assert_eq(d.vars.length(), 1)
  }
  // SQL 语句在 var 块前仍报 E_VAR_POS(位置约束不被注释豁免破坏)
  match @core.scan("SELECT 1;\n--@var { a <- '1' --}\n") {
    Err(e) => assert_eq(e.code, "E_VAR_POS")
    Ok(_) => abort("expected E_VAR_POS for SQL before var block")
  }
}

///|
test "scan: 块式 --@var { NAME <- expr --} 引用绑定正常(场景2正向)" {
  match @core.scan("--@var { run_date <- run_date --}\nSELECT 1;\n") {
    Err(e) => abort("block-form <- should parse: \{e.code}")
    Ok(d) => {
      assert_eq(d.vars.length(), 1)
      assert_eq(d.vars[0].0, "run_date")
      assert_eq(d.vars[0].1.value, "run_date")
    }
  }
}

///|
test "render: 引用绑定 run_date <- run_date 输出基准日(--date 传参)" {
  // 场景2 正向: 块式 var 绑定 + --date 基准日 → ${run_date} 输出基准日(非字面量)。
  let doc = match
    @core.scan("--@var { run_date <- run_date --}\nSELECT '${run_date}';\n") {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(doc, resolve, base=Some("20261210")) {
    Ok(r) => r
    Err(e) => abort("render: \{e.code}")
  }
  assert_eq(rendered, "SELECT '20261210';\n")
}

///|
test "render: lenient 未绑定占位符透传(场景3 抽象层正向)" {
  // 场景3 正向: schema 绑定替换, env/batch_id 未绑定原样透传(lenient)。
  let doc = match
    @core.scan(
      "--@var schema dwd\nSELECT ${schema}.${env} FROM t WHERE b='${batch_id}';\n",
    ) {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match @core.render(doc, resolve) {
    Ok(r) => r
    Err(e) => abort("render: \{e.code}")
  }
  assert_eq(rendered, "SELECT dwd.${env} FROM t WHERE b='${batch_id}';\n")
}

///|
/// R254: SQL before the unified terminator (`SELECT 2; --}`) is one statement,
/// not two. The terminator segment used to carry the whole source line on top
/// of the extracted body, so render emitted the statement twice and it ran
/// twice downstream.
test "block: SQL before --} is rendered once (R254)" {
  match @core.scan("--@block b {\nSET x = 1;\nSELECT 2; --}\nSELECT 9;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(doc) =>
      match @core.render(doc, fn(_ : String) { Err("no fragments") }) {
        Err(e) => abort("render: \{e.code}")
        Ok(text) =>
          assert_eq(
            text, "--@block b {\nSET x = 1;\nSELECT 2;\n--}\nSELECT 9;\n",
          )
      }
  }
}

///|
/// R261: `--@render none` must not fire on SQL that carries a PG positional
/// parameter (`$1`) or a dollar-quoted body (`$tag$ … $tag$`) — the renderer
/// never substitutes bare `$X` (GRAMMAR_NOTES §4 2026-12-02 裁定), so neither
/// is a render site. Control: `${a}` still fails the guard.
test "render guard: bare $X is a literal, not a render site (R261)" {
  let resolve = fn(_ : String) { Err("no fragments") }
  // `$1` positional parameter: renders unchanged and passes the guard.
  let positional = match
    @core.scan("--@render none\nSELECT * FROM t WHERE id = $1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  let rendered = match @core.render(positional, resolve) {
    Ok(r) => r
    Err(e) => abort("unexpected guard error: \{e.code} \{e.message}")
  }
  assert_eq(rendered, "SELECT * FROM t WHERE id = $1;\n")
  // Dollar-quoted body.
  let quoted = match @core.scan("--@render none\nSELECT $tag$ x $tag$;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  match @core.render(quoted, resolve) {
    Ok(_) => ()
    Err(e) => abort("unexpected guard error: \{e.code} \{e.message}")
  }
  // Control: a real `${a}` reference still trips `none`.
  let real = match @core.scan("--@render none\n--@var a '1'\nSELECT ${a};\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(d) => d
  }
  match @core.render(real, resolve) {
    Err(e) => assert_eq(e.code, "E_RENDER_GUARD")
    Ok(_) => abort("expected E_RENDER_GUARD for ${a}")
  }
}

///|
/// R267 (BUG-83/84/86): 美元引用与反引号是**数据** —— `dollar_quote_open` /
/// `dollar_quote_end` / `scan_sql_line` / `count_stmt_blocks` 是同一份词法边界,
/// 三处调用方(语句切分、段内语句块、段语句计数)因此不可能再各自漂移。
test "sqlscan: dollar-quote and backtick boundaries are data (R267)" {
  // 定界符识别:定位参数 `$1` 与裸 `$` 不是字面量。
  assert_true(@core.dollar_quote_open("$1 x", 0) is None)
  assert_true(@core.dollar_quote_open("$ x", 0) is None)
  assert_eq(@core.dollar_quote_open("$tag$ x", 0), Some("$tag$"))
  assert_eq(@core.dollar_quote_open("$$x", 0), Some("$$"))
  // 闭合定位(0-based:闭合定界符起于 10,止于 15)。
  assert_eq(@core.dollar_quote_end("$tag$ a;b $tag$;", 0), Some(15))
  // 未闭合的开定界符不是字面量(按普通字符透传)。
  assert_true(@core.dollar_quote_end("$tag$ unterminated", 0) is None)
  // 单行:字面量体内的撇号与分号都不进 code。
  let st0 = @core.SqlScanState::initial()
  let (code1, st1) = @core.scan_sql_line("SELECT $tag$ it's ; $tag$ AS x;", st0)
  assert_eq(code1, "SELECT  AS x;")
  assert_true(st1.at_top_level())
  // 跨行:撇号不翻引号状态,闭合定界符之后才回到 code。
  let (_, st2) = @core.scan_sql_line("SELECT $tag$ it's", st0)
  assert_false(st2.at_top_level())
  assert_eq(st2.dollar_tag, "$tag$")
  assert_false(st2.squote)
  let (code3, st3) = @core.scan_sql_line("; still $tag$;", st2)
  assert_true(st3.at_top_level())
  assert_eq(code3, ";")
  // 反引号标识符:`a;b` 是一个名字。
  let (code4, st4) = @core.scan_sql_line("SELECT `a;b` FROM t;", st0)
  assert_eq(code4, "SELECT `a;b` FROM t;")
  assert_true(st4.at_top_level())
  // 语句块计数(与 split_stmt_blocks 同口径):分号、空行、数据区间。
  assert_eq(@core.count_stmt_blocks(["SELECT 1;"]), 1)
  assert_eq(@core.count_stmt_blocks(["SELECT 1;", "SELECT 2;"]), 2)
  assert_eq(
    @core.count_stmt_blocks(["SELECT * FROM a", "", "SELECT * FROM b"]),
    2,
  )
  assert_eq(@core.count_stmt_blocks(["SELECT $tag$ ; $tag$;"]), 1)
  assert_eq(
    @core.count_stmt_blocks(["SELECT $tag$ it's", "; $tag$;", "SELECT 2;"]),
    2,
  )
  assert_eq(@core.count_stmt_blocks(["SELECT `a;b`;"]), 1)
  assert_eq(@core.count_stmt_blocks([""]), 0)
}

///|
/// R267 (BUG-83/86): 方言改写的语句切分也必须把美元引用与反引号当数据。
test "split_statements: dollar-quoted and backtick regions never split (R267)" {
  let s = "SELECT $tag$ a;b $tag$; SELECT 2;"
  let parts = @core.split_statements(s)
  assert_eq(parts.length(), 2)
  assert_true(parts[0].contains("a;b"))
  // 反引号标识符同理。
  assert_eq(@core.split_statements("SELECT `a;b`;").length(), 1)
  // 定位参数不是字面量:照常切分。
  assert_eq(@core.split_statements("SELECT $1; SELECT 2;").length(), 2)
  // 跨行字面量体内即便出现 `--` 注释标记也不切分。
  assert_eq(
    @core.split_statements("SELECT $f$ -- not a comment;\n$f$;").length(),
    1,
  )
}

///|
/// G3（PLAN_CLIP_FEATURE_GAP_20261223）：@save mode=append 解析——mode 进 SaveSpec，
/// plan.json saves 携带写模式（clip vkit DataFrameApi.saveMode 对账）。
test "scan save mode append lands in spec" {
  match @core.scan("--@save out.tbl mode=append\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: " + e.code)
    Ok(doc) => {
      assert_eq(doc.saves.length(), 1)
      assert_eq(doc.saves[0].path, "out.tbl")
      assert_eq(doc.saves[0].mode, "append")
    }
  }
}

///|
/// G3：@save 无 mode= 默认 overwrite（存量兼容——旧语料不破坏）。
test "scan save default mode overwrite" {
  match @core.scan("--@save out.tbl\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: " + e.code)
    Ok(doc) => {
      assert_eq(doc.saves.length(), 1)
      assert_eq(doc.saves[0].mode, "overwrite")
    }
  }
}

///|
/// G3：非法 mode fail-closed E_SAVE_MODE（clip saveMode 非法即 IllegalArgumentException）。
test "scan save invalid mode rejected" {
  match @core.scan("--@save out.tbl mode=bogus\nSELECT 1;\n") {
    Err(e) => assert_eq(e.code, "E_SAVE_MODE")
    Ok(_) => abort("expected E_SAVE_MODE")
  }
}

///|
/// G3：mode= 与引号路径形态组合（`'…sql' mode=ignore` 剥引号 + mode 解析）。
test "scan save quoted path with mode" {
  match @core.scan("--@save 'out.sql' mode=ignore\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: " + e.code)
    Ok(doc) => {
      assert_eq(doc.saves.length(), 1)
      assert_eq(doc.saves[0].path, "out.sql")
      assert_eq(doc.saves[0].mode, "ignore")
    }
  }
}

///|
/// G3：is_valid_save_mode 4 态白名单（overwrite/append/ignore/error 合法，其余非法）。
test "save mode whitelist" {
  assert_true(@core.is_valid_save_mode("overwrite"))
  assert_true(@core.is_valid_save_mode("append"))
  assert_true(@core.is_valid_save_mode("ignore"))
  assert_true(@core.is_valid_save_mode("error"))
  assert_false(@core.is_valid_save_mode("bogus"))
  assert_false(@core.is_valid_save_mode(""))
}
