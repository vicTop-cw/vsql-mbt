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

///|
test "eval_str_func: join uses the supplied separator (R243)" {
  // 回归锁（BUG-13）：旧实现按 args[1] 切分、再用逗号拼回，
  // `join('a,b', ';')` 返回 "a,b"（分隔符被吞）。
  match @core.eval_str_func("join", ["a,b", ";"]) {
    Ok(v) => assert_eq(v, "a;b")
    Err(_) => abort("join separator failed")
  }
  // 与 split 的逗号列表语义配套：逗号列表 + 目标分隔符。
  match @core.eval_str_func("join", ["x,y", "|"]) {
    Ok(v) => assert_eq(v, "x|y")
    Err(_) => abort("join comma list failed")
  }
}

///|
test "eval_str_func: substr clamps an extreme length (R243)" {
  // 回归锁（BUG-14）：长度取 Int32 最大值时 `st + n` 回绕成负数，
  // 旧实现返回空串；应钳到串尾返回 "bc"。
  match @core.eval_str_func("substr", ["abc", "1", "2147483647"]) {
    Ok(v) => assert_eq(v, "bc")
    Err(_) => abort("substr extreme length should clamp")
  }
  match @core.eval_str_func("substr", ["abc", "0", "2147483647"]) {
    Ok(v) => assert_eq(v, "abc")
    Err(_) => abort("substr extreme length at 0 should clamp")
  }
}

///|
test "eval_str_func: format keeps non-BMP template text (R243)" {
  // 回归锁（BUG-15）：模板逐字符复制会把 emoji 拆成孤立码元后丢弃，
  // `format('😀{0}', 'x')` 旧实现只输出 "x"。
  match @core.eval_str_func("format", ["😀{0}", "x"]) {
    Ok(v) => assert_eq(v, "😀x")
    Err(_) => abort("format non-BMP prefix failed")
  }
  // 无占位符/未闭合 `{` 时也应原样保留非 BMP 文本。
  match @core.eval_str_func("sprintf", ["a😀b", "x"]) {
    Ok(v) => assert_eq(v, "a😀b")
    Err(_) => abort("format non-BMP passthrough failed")
  }
  match @core.eval_str_func("format", ["😀{0", "x"]) {
    Ok(v) => assert_eq(v, "😀{0")
    Err(_) => abort("format unmatched brace failed")
  }
}

///|
test "eval_str_func: int args reject overflow instead of wrapping" {
  // 回归锁（BUG-9）：旧 str_parse_int 直接累乘，4294967297 回绕成 1，
  // repeat('ab','4294967297') 静默产出 "ab"（错值且无告警）。
  match @core.eval_str_func("repeat", ["ab", "4294967297"]) {
    Err(e) => assert_true(e is @core.StrFuncError::BadArg(_, _))
    Ok(v) => abort("overflowing count should be BadArg, got: " + v)
  }
  match @core.eval_str_func("repeat", ["ab", "2147483648"]) {
    Err(e) => assert_true(e is @core.StrFuncError::BadArg(_, _))
    Ok(v) => abort("2^31 count should be BadArg, got: " + v)
  }
  // 边界内仍正常：2147483647 太大不实际构造，用 3 验证读数未误伤。
  match @core.eval_str_func("repeat", ["ab", "3"]) {
    Ok(v) => assert_eq(v, "ababab")
    Err(_) => abort("repeat 3 should still work")
  }
}

///|
/// R270: repeat / pad / pad_right 的输出规模必须**先判域再物化**。
/// 旧实现把 Int32 内的次数/宽度直接当循环上限：`repeat('ab','2147483647')`
/// 与 `pad('x','2147483647')` 逐字符写 2^31 次，`emit-sql` 实测 8s 不返回
/// (挂死/OOM，退出码永远不来)。现在按 1,000,000 字符上限记 BadArg。
test "eval_str_func: oversized repeat/pad output is rejected, not materialized (R270)" {
  match @core.eval_str_func("repeat", ["ab", "2147483647"]) {
    Err(e) => assert_true(e is @core.StrFuncError::BadArg(_, _))
    Ok(v) =>
      abort(
        "huge repeat should be BadArg, got length: " + v.length().to_string(),
      )
  }
  match @core.eval_str_func("pad", ["x", "2147483647"]) {
    Err(e) => assert_true(e is @core.StrFuncError::BadArg(_, _))
    Ok(v) =>
      abort("huge pad should be BadArg, got length: " + v.length().to_string())
  }
  match @core.eval_str_func("pad_right", ["x", "2147483647"]) {
    Err(e) => assert_true(e is @core.StrFuncError::BadArg(_, _))
    Ok(v) =>
      abort(
        "huge pad_right should be BadArg, got length: " + v.length().to_string(),
      )
  }
  // 上限之内仍正常（含多字符 * 次数的乘积判定）。
  match @core.eval_str_func("repeat", ["ab", "3"]) {
    Ok(v) => assert_eq(v, "ababab")
    Err(_) => abort("repeat 3 should still work")
  }
  match @core.eval_str_func("pad", ["x", "3"]) {
    Ok(v) => assert_eq(v, "00x")
    Err(_) => abort("pad 3 should still work")
  }
  // 宽度已够时原样返回（不走补零路径，也不该被上限误伤）。
  match @core.eval_str_func("pad_right", ["abcdef", "3"]) {
    Ok(v) => assert_eq(v, "abcdef")
    Err(_) => abort("pad_right shrink should still work")
  }
}

///|
/// R249: 字符串函数以「字符(Unicode 码点)」为坐标，与文档 §2 的
/// 「length = 字符长度」一致。旧实现按 UTF-16 码元计数/切片：length('😀') = 2，
/// substr('😀abc','0','1') 切出孤立代理项后被静默丢弃（空串），非 BMP 数据被无声截断。
test "eval_str_func: non-BMP uses code points (R249)" {
  match @core.eval_str_func("length", ["😀"]) {
    Ok(v) => assert_eq(v, "1")
    Err(_) => abort("length non-BMP failed")
  }
  match @core.eval_str_func("length", ["a😀b"]) {
    Ok(v) => assert_eq(v, "3")
    Err(_) => abort("length mixed non-BMP failed")
  }
  match @core.eval_str_func("substr", ["😀abc", "0", "1"]) {
    Ok(v) => assert_eq(v, "😀")
    Err(_) => abort("substr first code point failed")
  }
  match @core.eval_str_func("substr", ["😀abc", "1"]) {
    Ok(v) => assert_eq(v, "abc")
    Err(_) => abort("substr after non-BMP failed")
  }
  match @core.eval_str_func("substr", ["a😀", "-1"]) {
    Ok(v) => assert_eq(v, "😀")
    Err(_) => abort("substr negative start with non-BMP failed")
  }
  match @core.eval_str_func("indexof", ["😀a", "a"]) {
    Ok(v) => assert_eq(v, "1")
    Err(_) => abort("indexof char index failed")
  }
  match @core.eval_str_func("pad", ["😀", "3"]) {
    Ok(v) => assert_eq(v, "00😀")
    Err(_) => abort("pad char width failed")
  }
  match @core.eval_str_func("pad_right", ["😀", "2"]) {
    Ok(v) => assert_eq(v, "😀0")
    Err(_) => abort("pad_right char width failed")
  }
}
