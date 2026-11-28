// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: white-box tests for scanner internals.

///|
test "is_ident accepts valid names" {
  assert_true(is_ident("dt"))
  assert_true(is_ident("_x"))
  assert_true(is_ident("x9"))
  assert_true(is_ident("a_b_c"))
}

///|
test "is_ident rejects invalid names" {
  assert_false(is_ident(""))
  assert_false(is_ident("9bad"))
  assert_false(is_ident("a-b"))
  assert_false(is_ident("a b"))
}

///|
test "split_once_space splits on first space" {
  let (a, b) = split_once_space("name value here")
  assert_eq(a, "name")
  assert_eq(b, "value here")
  let (c, d) = split_once_space("only")
  assert_eq(c, "only")
  assert_eq(d, "")
}

///|
test "is_annotation requires boundary" {
  assert_true(is_annotation("--@var dt 1", "--@var"))
  assert_true(is_annotation("--@var", "--@var"))
  assert_false(is_annotation("--@varx dt", "--@var"))
  assert_false(is_annotation("--check x", "--@var"))
}

///|
test "loop annotation recognized and closed" {
  match
    scan("--@loop i in 1..3\n--@var dt 2026-11-28\n--@endloop\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops.length(), 1)
      assert_eq(doc.loops[0].name, "i")
      assert_eq(doc.loops[0].start, "1")
      assert_eq(doc.loops[0].end, "3")
      assert_eq(doc.loops[0].line, 1)
      assert_eq(doc.loops[0].end_line, 3)
    }
  }
}

///|
test "loop without endloop keeps error-free scan but open end" {
  match scan("--@loop i in 1..3\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops.length(), 1)
      assert_eq(doc.loops[0].end_line, -1)
    }
  }
}

///|
test "loop invalid range rejected" {
  match scan("--@loop i in 3\nSELECT 1;\n") {
    Err(e) => {
      assert_eq(e.code, "E_LOOP_RANGE")
      assert_eq(e.line, 1)
    }
    Ok(_) => abort("expected E_LOOP_RANGE")
  }
}
