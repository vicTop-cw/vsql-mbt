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
