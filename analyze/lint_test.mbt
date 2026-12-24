// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: lint v0 tests.

///|
test "lint reports unclosed loop with line" {
  match @core.scan("--@loop i in 1..3\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT 1;\n")
      assert_eq(r.errors, 1)
      assert_true(r.findings[0].code == "E_LOOP_UNCLOSED")
      assert_eq(r.findings[0].line, 1)
      assert_false(r.ok())
    }
  }
}

///|
test "lint reports dangling endloop" {
  match @core.scan("--@endloop\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT 1;\n")
      assert_eq(r.errors, 1)
      assert_true(r.findings[0].code == "E_LOOP_DANGLING")
    }
  }
}

///|
test "lint reports unbound variable (双 ctx:透传 + 提示)" {
  match @core.scan("--@var a 1\nSELECT '${nope}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT '${nope}';\n")
      assert_eq(r.errors, 0)
      assert_true(r.findings[0].code == "W_VAR_UNBOUND")
      assert_eq(r.findings[0].line, 2)
    }
  }
}

///|
test "lint reports dangerous statements" {
  match @core.scan("--@var a 1\nDROP TABLE t;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "DROP TABLE t;\n")
      assert_true(r.warnings >= 1)
      assert_true(r.findings[0].code == "W_DANGEROUS")
      assert_eq(r.findings[0].line, 1)
    }
  }
}

///|
test "lint reports full table scan" {
  match @core.scan("--@var a 1\nSELECT x FROM dwh.t1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT x FROM dwh.t1;\n")
      let fts = r.findings.filter(fn(f) { f.code == "W_FULL_TABLE_SCAN" })
      assert_eq(fts.length(), 1)
    }
  }
}

///|
test "lint ok for clean annotated document" {
  match
    @core.scan(
      "--@var dt 2026-11-28\nINSERT OVERWRITE TABLE dwh.t1 PARTITION (dt='${dt}')\nSELECT x FROM dwh.t1_stg WHERE dt = '${dt}';\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(
        doc, "INSERT OVERWRITE TABLE dwh.t1 PARTITION (dt='2026-11-28')\nSELECT x FROM dwh.t1_stg WHERE dt = '2026-11-28';\n",
      )
      assert_true(r.ok())
      assert_eq(r.errors, 0)
    }
  }
}

///|
test "lint render text empty report is ok" {
  // M4：一份只有注解、没有任何 SQL 段的文档不再渲染 "ok"——W_NO_SEGMENT 会
  // 提示「plan 为空」（Python E_NO_NODE 的编译期可见化）。这里改用一份**有
  // 段且无发现**的干净文档来断言 "ok" 的渲染形态。
  match @core.scan("--@var {\n  d <- '2026-11-28';\n--}\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT 1;\n")
      assert_true(r.ok())
      assert_eq(r.findings.length(), 0)
      assert_eq(@analyze.render_lint_text(r), "ok")
    }
  }
}

///|
test "M4: annotation-only document warns W_NO_SEGMENT (no error)" {
  match @core.scan("--@var {\n  a <- 1;\n--}\n--@check c > 0\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "")
      // 编译期前端仍产空 plan（不硬拒），但必须**可见**——warning 不是 error。
      assert_true(r.ok())
      assert_eq(r.errors, 0)
      assert_eq(r.warnings, 1)
      assert_eq(r.findings[0].code, "W_NO_SEGMENT")
    }
  }
}

///|
test "w7: same-file read-then-write inversion is E_ORDER_CONFLICT" {
  // 段 1 读 dwh.a,段 2 写 dwh.a → 数据倒挂(PLAN_DAG_MODES §5)。
  match
    @core.scan(
      "--@sql s1\nSELECT x FROM dwh.a;\n--@sql s2\nINSERT INTO dwh.a SELECT 1;\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(
        doc, "SELECT x FROM dwh.a;\nINSERT INTO dwh.a SELECT 1;\n",
      )
      let text = @analyze.render_lint_text(r)
      assert_true(text.contains("E_ORDER_CONFLICT"))
    }
  }
}

///|
test "w7: forward self-read is legal (no E_ORDER_CONFLICT)" {
  // 段 1 写 dwh.a,段 2 读 dwh.a → 正向自读合法,不报。
  match
    @core.scan(
      "--@sql s1\nINSERT INTO dwh.a SELECT 1;\n--@sql s2\nSELECT x FROM dwh.a;\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(
        doc, "INSERT INTO dwh.a SELECT 1;\nSELECT x FROM dwh.a;\n",
      )
      let text = @analyze.render_lint_text(r)
      assert_true(!text.contains("E_ORDER_CONFLICT"))
    }
  }
}

///|
test "w7: read-only table without --@after is W_UNCOVERED_DEP" {
  // 无 after 链 → 本地不产出的读表未覆盖。
  match @core.scan("SELECT x FROM dwh.dim;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT x FROM dwh.dim;\n")
      let text = @analyze.render_lint_text(r)
      assert_true(text.contains("W_UNCOVERED_DEP"))
    }
  }
  // 有 after 链 → 假定覆盖,不报(精确跨文件判定属 build_dag)。
  match @core.scan("--@after other.vsql\nSELECT x FROM dwh.dim;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT x FROM dwh.dim;\n")
      let text = @analyze.render_lint_text(r)
      assert_true(!text.contains("W_UNCOVERED_DEP"))
    }
  }
}

///|
test "w7: duplicate @sql name is E_SQL_DUP" {
  match @core.scan("--@sql s1\nSELECT 1;\n--@sql s1\nSELECT 2;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT 1;\nSELECT 2;\n")
      assert_true(@analyze.render_lint_text(r).contains("E_SQL_DUP"))
    }
  }
}

///|
test "w7: literal loop range over 5000 is E_LOOP_LIMIT, 300 is silent" {
  match @core.scan("--@loop i in 1..5001\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(
        doc, "--@loop i in 1..5001\nSELECT 1;\n--@endloop\n",
      )
      assert_true(@analyze.render_lint_text(r).contains("E_LOOP_LIMIT"))
    }
  }
  // 101–5000 自动降级 dynamic,不报错。
  match @core.scan("--@loop i in 1..300\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "--@loop i in 1..300\nSELECT 1;\n--@endloop\n")
      assert_true(!@analyze.render_lint_text(r).contains("E_LOOP_LIMIT"))
    }
  }
}

///|
test "R242: literal loop cap also covers negative and overflowing bounds" {
  // 旧实现:负下界被只收数字的解析器判 None ⇒ 整条上限判定跳过;
  // `0..4294967296` 在 Int32 下回绕成 1 实例 ⇒ 也不报。两种都必须是
  // E_LOOP_LIMIT(实例数 1000002 / 4294967297,均 > 5000)。
  for
    src in [
      "--@loop i in -1..1000000\nSELECT 1;\n--@endloop\n", "--@loop i in 0..4294967296\nSELECT 1;\n--@endloop\n",
    ] {
    match @core.scan(src) {
      Err(e) => abort("unexpected: \{e.code}")
      Ok(doc) => {
        let r = @analyze.lint(doc, src)
        assert_true(@analyze.render_lint_text(r).contains("E_LOOP_LIMIT"))
      }
    }
  }
  // 负下界小范围(-5..-1 = 5 实例)不误报。
  let small = "--@loop i in -5..-1\nSELECT 1;\n--@endloop\n"
  match @core.scan(small) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, small)
      assert_true(!@analyze.render_lint_text(r).contains("E_LOOP_LIMIT"))
    }
  }
}

///|
test "w7: parallel_work_id undefined variable is E_PARALLEL_VAR" {
  match
    @core.scan(
      "--@var dt 2026-11-28\n--@loop i in 1..2 [parallel_work_id=\"${nope}\"]\nSELECT 1;\n--@endloop\n",
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT 1;\n")
      let text = @analyze.render_lint_text(r)
      if !text.contains("E_PARALLEL_VAR") {
        abort("parallel debug: loops=\{doc.loops.length()} text=[\{text}]")
      }
    }
  }
}

///|
/// R275：E_PARALLEL_VAR 的判据是**引用**而不是「整串恰好是 `${X}`」。
///
/// 拼接形态 `parallel_work_id="job-${nope}"` 旧实现整段不匹配判据 ⇒ 未定义
/// 引用静默通过（rc=0、无 error），而同一个名字写成 `${nope}` 才报错；
/// 转义 `$${nope}` 渲染后是字面量，任何情况下都不是引用（escape-wins）。
test "R275: parallel_work_id checks embedded refs and honors $$ escape" {
  let embedded = "--@loop i in 1..2 parallel_work_id=\"job-${nope}\" {\nSELECT ${i};\n--}\n"
  match @core.scan(embedded) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let text = @analyze.render_lint_text(@analyze.lint(doc, "SELECT 1;\n"))
      assert_true(text.contains("E_PARALLEL_VAR"))
      assert_true(text.contains("nope"))
    }
  }
  // 同一名字已绑定 ⇒ 零 E_PARALLEL_VAR（不误报）
  let bound = "--@var {\n  sfx <- 'a' ;\n--}\n--@loop i in 1..2 parallel_work_id=\"job-${sfx}\" {\nSELECT ${i};\n--}\n"
  match @core.scan(bound) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let text = @analyze.render_lint_text(@analyze.lint(doc, "SELECT 1;\n"))
      assert_true(!text.contains("E_PARALLEL_VAR"))
    }
  }
  // `$${nope}` 是转义后的字面量 ⇒ 不是引用，不得报 error
  let escaped = "--@loop i in 1..2 parallel_work_id=\"$${nope}\" {\nSELECT ${i};\n--}\n"
  match @core.scan(escaped) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let text = @analyze.render_lint_text(@analyze.lint(doc, "SELECT 1;\n"))
      assert_true(!text.contains("E_PARALLEL_VAR"))
    }
  }
}

///|
test "w7: severity overrides upgrade W_UNCOVERED_DEP to error" {
  match @core.scan("SELECT x FROM dwh.dim;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint_with_severity(doc, "SELECT x FROM dwh.dim;\n", [
        ("W_UNCOVERED_DEP", "error"),
      ])
      let text = @analyze.render_lint_text(r)
      assert_true(text.contains("E:1 W_UNCOVERED_DEP"))
    }
  }
}

///|
test "t8: dangling modifier upgraded to E_DANGLING_MODIFIER (error)" {
  // 文件尾只有修饰符没有 SQL → §5 E_DANGLING_MODIFIER(error,换码自 W_ANN_DANGLING)。
  match @core.scan("--@transform py:etl.clean\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "")
      let text = @analyze.render_lint_text(r)
      assert_true(text.contains("E_DANGLING_MODIFIER"))
      assert_true(!text.contains("W_ANN_DANGLING"))
    }
  }
}

///|
test "lint: run_date* without explicit binding (T20.D4)" {
  match @core.scan("SELECT ${run_date-1};\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT ${run_date-1};\n")
      let mut found = false
      for f in r.findings {
        if f.code == "W_DATE_WITHOUT_BIND" {
          found = true
        }
      }
      assert_true(found)
    }
  }
}

///|
/// R258: the single-brace form `{run_date-1}` must trigger the same warning
/// as `${run_date-1}`. The brace scanner used to keep only identifier-shaped
/// refs, and a date *expression* is not an identifier — so the form the
/// renderer really evaluates (and the strict layer rejects with
/// `E_DATE_UNBOUND`) was the one form lint stayed silent about.
test "lint: single-brace date arithmetic is warned too (R258)" {
  match @core.scan("SELECT '{run_date-1}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT '{run_date-1}';\n")
      let mut found = false
      for f in r.findings {
        if f.code == "W_DATE_WITHOUT_BIND" {
          found = true
        }
      }
      assert_true(found)
    }
  }
  // 字面量花括号(`{0}` 格式位)仍不误报——只有日期表达式被提上来。
  match @core.scan("SELECT '{0}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT '{0}';\n")
      for f in r.findings {
        assert_true(f.code != "W_DATE_WITHOUT_BIND")
      }
    }
  }
}

///|
test "lint: run_date bound -> no W_DATE_WITHOUT_BIND (T20.D4)" {
  match
    @core.scan("--@var {\nrun_date <- run_date\n--}\nSELECT ${run_date-1};\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT ${run_date-1};\n")
      for f in r.findings {
        assert_true(f.code != "W_DATE_WITHOUT_BIND")
      }
    }
  }
}

///|
test "lint: loop 变量不触发 W_DATE_WITHOUT_BIND (bugfind 第三批)" {
  match @core.scan("--@loop iter(day)\nSELECT ${day};\n--@endloop\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT ${day};\n")
      let mut found = false
      for f in r.findings {
        if f.code == "W_DATE_WITHOUT_BIND" {
          found = true
        }
      }
      assert_false(found)
    }
  }
}

///|
test "lint reports unbound bare $X and {X} forms (三形态对拍)" {
  // $X 裸标识符形态
  match @core.scan("--@var a 1\nSELECT $nope;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT $nope;\n")
      assert_eq(r.errors, 0)
      let mut found = false
      for f in r.findings {
        if f.code == "W_VAR_UNBOUND" && f.message.contains("nope") {
          found = true
        }
      }
      assert_true(found)
    }
  }
  // {X} 裸花括号形态
  match @core.scan("--@var a 1\nSELECT {nope};\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT {nope};\n")
      assert_eq(r.errors, 0)
      let mut found = false
      for f in r.findings {
        if f.code == "W_VAR_UNBOUND" && f.message.contains("nope") {
          found = true
        }
      }
      assert_true(found)
    }
  }
}

///|
test "lint no duplicate extraction for ${X} form" {
  // ${nope} 只提取一次(单遍扫描无重复)
  match @core.scan("--@var a 1\nSELECT '${nope}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT '${nope}';\n")
      let mut count = 0
      for f in r.findings {
        if f.code == "W_VAR_UNBOUND" && f.message.contains("nope") {
          count = count + 1
        }
      }
      assert_eq(count, 1)
    }
  }
}

///|
/// R270: `$${X}` is an ESCAPED placeholder — the renderer outputs the literal
/// `${X}` (escape-wins, render.mbt consumes the whole `{…}` group after `$$`),
/// so `X` is never substituted. The extractor swallowed only `$$` and then read
/// `{X}` as a single-brace reference: lint reported W_VAR_UNBOUND for `nope`
/// and W_DATE_WITHOUT_BIND for `run_date+1` on text the renderer leaves alone.
test "lint: $$ escape suppresses placeholder refs (R270)" {
  let src = "SELECT '$${nope}' AS a;\nSELECT '$${run_date+1}' AS b;\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, src)
      for f in r.findings {
        assert_false(f.code == "W_VAR_UNBOUND")
        assert_false(f.code == "W_DATE_WITHOUT_BIND")
      }
    }
  }
  // 非转义形态的提取不被误伤：`${nope}` 仍报 W_VAR_UNBOUND。
  match @core.scan("--@var a 1\nSELECT '${nope}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT '${nope}';\n")
      let mut found = false
      for f in r.findings {
        if f.code == "W_VAR_UNBOUND" && f.message.contains("nope") {
          found = true
        }
      }
      assert_true(found)
    }
  }
}

///|
/// R265: a pg dollar-quoted literal (`$tag$ … $tag$`) is a string, not a
/// variable. The old extractor took the opening tag for a bare `$X` and also
/// re-scanned the body, so `SELECT $tag$ hi $tag$;` produced TWO identical
/// `W_VAR_UNBOUND variable \`tag\`` warnings for one literal.
test "lint: pg 美元引用 $tag$…$tag$ 不报 W_VAR_UNBOUND (R265)" {
  let src = "SELECT $tag$ hi $tag$;\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, src)
      let mut count = 0
      for f in r.findings {
        if f.code == "W_VAR_UNBOUND" {
          count = count + 1
        }
      }
      assert_eq(count, 0)
    }
  }
  // the bare `$X` advisory itself is untouched (no closing tag -> still a ref)
  match @core.scan("--@var a 1\nSELECT $nope;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT $nope;\n")
      let mut found = false
      for f in r.findings {
        if f.code == "W_VAR_UNBOUND" && f.message.contains("nope") {
          found = true
        }
      }
      assert_true(found)
    }
  }
}

///|
/// R257: `core.parse_check_spec` records `E_CHECK_PARAM` / `E_CHECK_INT` /
/// `E_CHECK_CONFLICT` on `CheckSpec.codes`, and its module docs promise they
/// are surfaced by lint/preflight -- but nothing consumed them, so a typo'd
/// gate passed every gate silently (the scan contract "never fails on check
/// content" stayed true, the diagnostics just never appeared).
test "lint surfaces @check spec parse codes (R257)" {
  let src = "--@check bogus=1\n--@check min=abc\n--@check assert skip\nSELECT 1;\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT 1;\n")
      let mut param = 0
      let mut ints = 0
      let mut conflict = 0
      for f in r.findings {
        if f.code == "E_CHECK_PARAM" {
          param = param + 1
          assert_eq(f.level, "error")
          assert_eq(f.line, 1)
        } else if f.code == "E_CHECK_INT" {
          ints = ints + 1
          assert_eq(f.line, 2)
        } else if f.code == "E_CHECK_CONFLICT" {
          conflict = conflict + 1
        }
      }
      assert_eq(param, 1)
      assert_eq(ints, 1)
      assert_eq(conflict, 1)
      assert_false(r.ok())
    }
  }
}

///|
/// A well-formed gate must stay clean (no false positives from R257).
test "lint leaves a valid @check spec alone (R257)" {
  let src = "--@after ods.a\n--@check dep wait(interval=5, timeout=60) need=ods.a\nSELECT 1 FROM ods.a WHERE dt='1';\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT 1 FROM ods.a WHERE dt='1';\n")
      for f in r.findings {
        assert_false(f.code.has_prefix("E_CHECK"))
      }
    }
  }
}

///|
/// R259: `E_SAVE_LOOP_FIXED` must test the loop's iteration BINDING. The paren
/// canonical form `--@loop months(m)` binds `m`, so `out/m_${m}.parquet` is a
/// per-iteration path and must not be an error; the old rule looked for
/// `${months}` (the loop name), rejecting the correct file and letting the
/// overwrite-same-file form through.
test "lint E_SAVE_LOOP_FIXED follows the paren loop variable, not the loop name (R259)" {
  // (a) 正确写法:`${m}` 是循环变量 → 无 E_SAVE_LOOP_FIXED。
  let ok_src = "--@loop months(m)\n--@save out/m_${m}.parquet\nSELECT 1 AS m;\n--}\n"
  match @core.scan(ok_src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, ok_src)
      let text = @analyze.render_lint_text(r)
      assert_true(!text.contains("E_SAVE_LOOP_FIXED"))
    }
  }
  // (b) 固定路径(每轮覆盖同一文件)→ 必须报错,且消息点名 `${m}`。
  let bad_src = "--@loop months(m)\n--@save out/fixed.parquet\nSELECT 1 AS m;\n--}\n"
  match @core.scan(bad_src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, bad_src)
      let text = @analyze.render_lint_text(r)
      assert_true(text.contains("E_SAVE_LOOP_FIXED"))
      assert_true(text.contains("`m`"))
    }
  }
  // (c) 只写 `${months}`(循环名)仍按固定路径处理——name 不是绑定变量。
  let name_src = "--@loop months(m)\n--@save out/m_${months}.parquet\nSELECT 1 AS m;\n--}\n"
  match @core.scan(name_src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, name_src)
      assert_true(@analyze.render_lint_text(r).contains("E_SAVE_LOOP_FIXED"))
    }
  }
  // (d) range 款 name 即绑定变量,存量写法不受影响。
  let range_src = "--@loop i in 1..3\n--@save out/p_${i}.parquet\nSELECT ${i};\n--@endloop\n"
  match @core.scan(range_src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, range_src)
      assert_true(!@analyze.render_lint_text(r).contains("E_SAVE_LOOP_FIXED"))
    }
  }
}

///|
/// R278: `dir:` 形态的路径是**目录**，文件名由段名 + 迭代值自动生成，故不该
/// 要求路径里出现循环变量（旧规则会把 `--@save dir:'out'` 报成
/// E_SAVE_LOOP_FIXED，而它本来就不需要变量）。判据改为「能否在编译期枚举
/// 迭代值」：静态展开的 range loop 放行，dynamic loop 报 E_SAVE_DIR_LOOP。
test "lint dir save inside loop checks expandability, not the path variable (R278)" {
  // (a) 静态 range loop + dir 形态 → 不报（文件名自动带迭代值）。
  let static_src = "--@loop months in 1..3\n--@save dir:'out'\nSELECT ${months};\n--}\n"
  match @core.scan(static_src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let text = @analyze.render_lint_text(@analyze.lint(doc, static_src))
      assert_true(!text.contains("E_SAVE_LOOP_FIXED"))
      assert_true(!text.contains("E_SAVE_DIR_LOOP"))
    }
  }
  // (b) 列表式（运行期才知道迭代值）→ dynamic：编译期无法命名 → 报错。
  let dyn_src = "--@loop months(m)\n--@save dir:'out'\nSELECT 1 AS m;\n--}\n"
  match @core.scan(dyn_src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let text = @analyze.render_lint_text(@analyze.lint(doc, dyn_src))
      assert_true(text.contains("E_SAVE_DIR_LOOP"))
      assert_true(!text.contains("E_SAVE_LOOP_FIXED"))
      assert_true(text.contains("`m`"))
    }
  }
}

///|
/// R259: `--@block` (v2 core construct) and `--@render` are vsql annotations,
/// so a file whose ONLY annotation is one of them is not "plain SQL". The old
/// `W_MISSING_ANNOTATION` premise ("no vsql annotations found") was simply
/// false for those two.
test "lint W_MISSING_ANNOTATION counts --@block and --@render (R259)" {
  let block_src = "--@block b1 {\nSELECT 1;\n--}\n"
  match @core.scan(block_src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, block_src)
      assert_true(
        !@analyze.render_lint_text(r).contains("W_MISSING_ANNOTATION"),
      )
    }
  }
  let render_src = "--@render auto\nSELECT 1;\n"
  match @core.scan(render_src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, render_src)
      assert_true(
        !@analyze.render_lint_text(r).contains("W_MISSING_ANNOTATION"),
      )
    }
  }
  // 真正的 plain SQL 仍然要报。
  match @core.scan("SELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT 1;\n")
      assert_true(@analyze.render_lint_text(r).contains("W_MISSING_ANNOTATION"))
    }
  }
}

///|
/// R264: `--@sink` / `--@transform` parameters are whitespace-separated, and
/// `<TAB>` is whitespace (`is_annotation` already accepts `--@sink<TAB>…`).
/// Both parsers split on `" "` only, so a tab-separated spec glued its
/// parameters onto the head token and every parameter check disappeared:
/// `--@sink pg:t<TAB>mode=bogus` was `ok` (target `t<TAB>mode=bogus`, mode
/// unset) while the space-separated spelling of the same input raised
/// `E_SINK_MODE`.
fn first_lint_code(src : String) -> String {
  match @core.scan(src) {
    Err(_) => "SCAN_ERROR"
    Ok(doc) => {
      let r = @analyze.lint(doc, src)
      if r.findings.length() == 0 {
        ""
      } else {
        r.findings[0].code
      }
    }
  }
}

///|
test "R264: tab-separated sink and transform params are validated" {
  // space-separated controls (the pre-R264 behaviour)
  assert_eq(
    first_lint_code("--@sink pg:t mode=bogus\nSELECT 1;\n"),
    "E_SINK_MODE",
  )
  assert_eq(
    first_lint_code("--@transform col=a bogus=1\nSELECT 1;\n"),
    "E_TRANSFORM_PARAM",
  )
  // tab-separated spellings must reach the same verdicts
  assert_eq(
    first_lint_code("--@sink pg:t\tmode=bogus\nSELECT 1;\n"),
    "E_SINK_MODE",
  )
  assert_eq(
    first_lint_code("--@transform col=a\tbogus=1\nSELECT 1;\n"),
    "E_TRANSFORM_PARAM",
  )
  // and a legal tab-separated spec stays clean
  match @core.scan("--@sink pg:t\tmode=append\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "--@sink pg:t\tmode=append\nSELECT 1;\n")
      assert_eq(r.errors, 0)
    }
  }
}

///|
/// Counts findings carrying `code` (R267 regression locks).
fn count_finding_code(r : @analyze.LintReport, code : String) -> Int32 {
  let mut n : Int32 = 0
  for f in r.findings {
    if f.code == code {
      n = n + 1
    }
  }
  n
}

///|
/// R267 (BUG-84): 段语句计数与语句切分口径一致之后, 空行分隔(无分号)模板里
/// 的两条语句各自参与依赖归属 —— 此前 `stmts` 恒为 0, 两张读表都被静默漏报。
test "w7: blank-line separated statements each report W_UNCOVERED_DEP (R267)" {
  let src = "SELECT x FROM a_tbl\n\nSELECT y FROM b_tbl\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, src)
      assert_eq(count_finding_code(r, "W_UNCOVERED_DEP"), 2)
    }
  }
}

///|
/// R267 (BUG-85): `--@block` 是一个渲染语句, 它的 `stmts` 记的是体内语句数。
/// 归属时按 1 计 —— 此前按体内条数计, 块段把**下一段**的语句吞掉, 读表被报到
/// 块的起始行(第 1 行), 后续段的读表也可能整段丢失。
test "w7: block segment does not swallow the next segment's statement (R267)" {
  let src = "--@block b {\nSELECT * FROM x1;\nSELECT * FROM x2;\n--}\nSELECT * FROM x3;\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, src)
      let mut x3_line = -1
      let mut x3_count = 0
      for f in r.findings {
        if f.code == "W_UNCOVERED_DEP" && f.message.contains("x3") {
          x3_line = f.line
          x3_count = x3_count + 1
        }
      }
      assert_eq(x3_count, 1)
      assert_eq(x3_line, 5)
      // 块内两张表仍按块段上报(同为第 1 行)。
      assert_eq(count_finding_code(r, "W_UNCOVERED_DEP"), 3)
    }
  }
}

///|
/// R273: W_DANGEROUS must read each line's CODE, not its raw text. A per-line
/// scan carries no cross-line state, so a multi-line `/* ... */` block comment
/// (or a multi-line string literal) that merely mentions `drop table` was read
/// as code and produced a phantom dangerous-statement warning.
test "lint: multi-line comment body is not a dangerous statement (R273)" {
  let block = "--@sql s1\nSELECT 1 /* note\nDROP TABLE x\nstill note */ AS a FROM t WHERE dt = '2026-12-01';\n"
  match @core.scan(block) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, block)
      assert_eq(count_finding_code(r, "W_DANGEROUS"), 0)
    }
  }
  let literal = "--@sql s1\nSELECT 'a\nDROP TABLE x\nb' AS a FROM t WHERE dt = '2026-12-01';\n"
  match @core.scan(literal) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, literal)
      assert_eq(count_finding_code(r, "W_DANGEROUS"), 0)
    }
  }
  // Positive control: a real dangerous statement still reports.
  let real = "--@sql s1\nDROP TABLE IF EXISTS t;\n"
  match @core.scan(real) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, real)
      assert_eq(count_finding_code(r, "W_DANGEROUS"), 1)
    }
  }
}

///|
/// G1：W_DYNAMIC_TABLE——动态表名占位 `{X}` 报 warning（依赖图可能漏边，
/// 点名供人工核对；clip vkit SqlParser dynamic=true 同口径）。
test "lint reports dynamic_table_placeholder" {
  match @core.scan("SELECT * FROM {dt_tbl};\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT * FROM {dt_tbl};\n")
      assert_true(count_finding_code(r, "W_DYNAMIC_TABLE") >= 1)
      // 占位符文本在 finding 消息中点名
      let found = r.findings.any(fn(f) {
        f.code == "W_DYNAMIC_TABLE" && f.message.contains("{dt_tbl}")
      })
      assert_true(found)
    }
  }
}

///|
/// G1：W_DYNAMIC_TABLE 不触发——固定表名（无占位符）零 W_DYNAMIC_TABLE（不误报）。
test "lint_no_dynamic_table_when_fixed_name" {
  match @core.scan("SELECT * FROM real_tbl;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT * FROM real_tbl;\n")
      assert_eq(count_finding_code(r, "W_DYNAMIC_TABLE"), 0)
    }
  }
}

///|
/// R276（M4 巡检批）：注释里的 `${X}` 不是引用——整行注释 / 行尾注释 /
/// 多行块注释都应被词法器剥掉，不再误报 W_VAR_UNBOUND。
/// 对照：同样的占位符出现在 SQL 代码里（含单引号字符串内）仍必须报。
test "R276: comment text is not a variable reference" {
  let src = "-- 说明：${nope} 由上层注入\nSELECT 1; -- 尾注释里也写了 ${nope2}\n/* 块注释\n   ${nope3}\n*/\nSELECT '${real}' AS v;\n"
  match @core.scan(src) {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "")
      assert_eq(count_finding_code(r, "W_VAR_UNBOUND"), 1)
      let mut only_real = false
      for f in r.findings {
        if f.code == "W_VAR_UNBOUND" {
          if f.message.contains("`real`") {
            only_real = true
          }
        }
      }
      assert_true(only_real)
    }
  }
}
