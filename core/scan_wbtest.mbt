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

///|
test "R242: loop mode counts in Int64 (no Int32 wrap to static)" {
  match scan("--@loop i in 0..4294967296\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops.length(), 1)
      // Old Int32 arithmetic wrapped to 1 instance and marked this static,
      // so --expand-loops would attempt ~4.3 billion iterations.
      assert_eq(doc.loops[0].mode, "dynamic")
    }
  }
  match scan("--@loop i in 1..3\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => assert_eq(doc.loops[0].mode, "static")
  }
}

///|
test "R242: negative literal loop bound is dynamic, count is exact" {
  match scan("--@loop i in -1..1000000\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops[0].mode, "dynamic")
      match loop_instance_count(doc.loops[0].start, doc.loops[0].end) {
        Some(c) => assert_eq(c, 1000002L)
        None => abort("expected an instance count for a literal range")
      }
    }
  }
  assert_true(is_loop_bound_literal("-42"))
  assert_false(is_loop_bound_literal("-"))
  assert_false(is_loop_bound_literal("1x"))
}

///|
/// R244: a literal range whose bound overflows Int32 must not be `static`.
/// The old unchecked Int32 parser wrapped `4294967297` to `1`, so the range
/// counted as one instance and `--expand-loops` iterated the wrapped value.
test "R244: Int32-overflowing loop bound is dynamic, not static" {
  match scan("--@loop i in 4294967297..4294967297\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops[0].mode, "dynamic")
      // 计数仍是精确的 Int64 值（lint 依赖它判 5000 上限）。
      match loop_instance_count(doc.loops[0].start, doc.loops[0].end) {
        Some(c) => assert_eq(c, 1L)
        None => abort("expected an Int64 instance count")
      }
    }
  }
}

///|
test "R242: quoted --@var values keep semicolons and non-BMP chars" {
  // Block form: the `;` inside the value does not split entries, and the
  // emoji survives (the old per-character rebuild dropped surrogate pairs).
  match scan("--@var {\nA <- 'x;y😀'\nB <- 'ok'\n--}\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 2)
      assert_eq(doc.vars[0].1.value, "x;y😀")
      assert_eq(doc.vars[1].1.value, "ok")
    }
  }
  // Inline form: same rule for the quoted `;`.
  match scan("--@var { A <- 'x;y'; B <- 'ok' --}\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 2)
      assert_eq(doc.vars[0].1.value, "x;y")
      assert_eq(doc.vars[1].1.value, "ok")
    }
  }
}
