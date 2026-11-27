// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: pass-through report tests.

///|
test "pass_through_report counts raw lines" {
  match @core.scan("--@var a 1\nSELECT 1;\n--@check c > 0\nSELECT 2;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.pass_through_report(doc)
      assert_eq(r.total_lines, 4)
      assert_eq(r.pass_through_lines, 2)
      assert_eq(r.lines[0], 2)
      assert_eq(r.lines[1], 4)
    }
  }
}
