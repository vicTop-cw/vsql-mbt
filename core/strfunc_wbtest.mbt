// R237: 字符串函数嵌套调用白盒锁测试（eval_str_func_expr 为包内私有）

///|
test "str func expr: nested call upper(trim(...))" {
  match eval_str_func_expr("upper(trim('  abc  '))", []) {
    Ok(v) => assert_eq(v, "ABC")
    Err(_) => abort("nested upper(trim) failed")
  }
}

///|
test "str func expr: nested with comma inside quotes" {
  // split_top_commas 的深度跟踪：引号内逗号不切参
  match eval_str_func_expr("concat(trim('a,b'), 'x')", []) {
    Ok(v) => assert_eq(v, "a,bx")
    Err(_) => abort("nested comma-in-quote failed")
  }
}

///|
test "str func expr: quoted literal ending with ) stays literal" {
  match eval_str_func_expr("concat('abc)', 'x')", []) {
    Ok(v) => assert_eq(v, "abc)x")
    Err(_) => abort("quoted-rparen literal failed")
  }
}

///|
test "str func expr: unbalanced parens rejected" {
  match eval_str_func_expr("upper('abc'", []) {
    Err(_) => assert_true(true)
    Ok(v) => abort("unbalanced should fail: got " + v)
  }
}
