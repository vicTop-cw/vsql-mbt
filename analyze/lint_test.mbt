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
  match @core.scan("--@var a 1\n--@check c > 0\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "")
      assert_eq(@analyze.render_lint_text(r), "ok")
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
