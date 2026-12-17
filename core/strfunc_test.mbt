// R233: 字符串函数求值器单测（一级核心函数）

///|
test "eval_str_func: upper/lower" {
  match @core.eval_str_func("upper", ["abc"]) {
    Ok(v) => assert_eq(v, "ABC")
    Err(_) => abort("upper failed")
  }
  match @core.eval_str_func("lower", ["ABC"]) {
    Ok(v) => assert_eq(v, "abc")
    Err(_) => abort("lower failed")
  }
}

///|
test "eval_str_func: trim/ltrim/rtrim" {
  match @core.eval_str_func("trim", ["  ab  "]) {
    Ok(v) => assert_eq(v, "ab")
    Err(_) => abort("trim failed")
  }
  match @core.eval_str_func("ltrim", ["  ab  "]) {
    Ok(v) => assert_eq(v, "ab  ")
    Err(_) => abort("ltrim failed")
  }
  match @core.eval_str_func("rtrim", ["  ab  "]) {
    Ok(v) => assert_eq(v, "  ab")
    Err(_) => abort("rtrim failed")
  }
  match @core.eval_str_func("trim", [" \t\n "]) {
    Ok(v) => assert_eq(v, "")
    Err(_) => abort("trim ws failed")
  }
}

///|
test "eval_str_func: length" {
  match @core.eval_str_func("length", ["hello"]) {
    Ok(v) => assert_eq(v, "5")
    Err(_) => abort("length failed")
  }
}

///|
test "eval_str_func: replace" {
  match @core.eval_str_func("replace", ["a-b-c", "-", "+"]) {
    Ok(v) => assert_eq(v, "a+b+c")
    Err(_) => abort("replace failed")
  }
}

///|
test "eval_str_func: split (comma join semantics)" {
  match @core.eval_str_func("split", ["a,b,c", ","]) {
    Ok(v) => assert_eq(v, "a,b,c")
    Err(_) => abort("split failed")
  }
  match @core.eval_str_func("split", ["x::y", "::"]) {
    Ok(v) => assert_eq(v, "x,y")
    Err(_) => abort("split multi failed")
  }
}

///|
test "eval_str_func: substr out-of-range start is empty (no crash)" {
  // 回归锁（R238）：start 超出串长且不给长度时，旧实现 len=sl-start 为负，
  // 切片 s[sl:sl+n] 端点倒置 → 运行时 panic。应为空串。
  match @core.eval_str_func("substr", ["abc", "5"]) {
    Ok(v) => assert_eq(v, "")
    Err(_) => abort("substr out-of-range should return empty, not error")
  }
  match @core.eval_str_func("substr", ["abc", "-9"]) {
    // 起点越界（含负向越界）→ 空串（不钳制，避免 native/js 后端分叉）。
    Ok(v) => assert_eq(v, "")
    Err(_) => abort("substr far-negative start should return empty")
  }
}

///|
test "eval_str_func: substr negative length rejected" {
  // 回归锁（R238）：负长度应显式 BadArg，而非切片端点倒置 panic。
  match @core.eval_str_func("substr", ["abc", "1", "-1"]) {
    Err(e) => assert_true(e is @core.StrFuncError::BadArg(_, _))
    Ok(v) => abort("substr negative length should be BadArg, got: " + v)
  }
}

///|
test "eval_str_func: error paths" {
  match @core.eval_str_func("nosuch", ["x"]) {
    Err(e) => assert_true(e is @core.StrFuncError::UnknownFunc(_))
    Ok(_) => abort("nosuch should fail")
  }
  match @core.eval_str_func("upper", ["a", "b"]) {
    Err(e) => assert_true(e is @core.StrFuncError::ArgCount(_, 1))
    Ok(_) => abort("argcount should fail")
  }
  match @core.eval_str_func("split", ["a", ""]) {
    Err(e) => assert_true(e is @core.StrFuncError::BadArg(_, _))
    Ok(_) => abort("badarg should fail")
  }
}
