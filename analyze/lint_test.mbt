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
test "lint reports undefined variable" {
  match @core.scan("--@var a 1\nSELECT '${nope}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.lint(doc, "SELECT '${nope}';\n")
      assert_eq(r.errors, 1)
      assert_true(r.findings[0].code == "E_VAR_UNDEFINED")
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
