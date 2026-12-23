// Black-box tests for the date expression engine (T20.D1).
// Fixed base 20261203 (Thursday). Date-list ordering is a self-consistent
// placeholder pending the vools diff (R4) — see PLAN_TWO_PHASE_RENDER §5.

///|
test "datefmt: basic variables" {
  let base : String? = Some("20261203")
  assert_eq(@core.eval_date_expr("run_date", base), Ok("20261203"))
  assert_eq(@core.eval_date_expr("run_date_std", base), Ok("2026-12-03"))
  assert_eq(@core.eval_date_expr("run_week_begin", base), Ok("20261130"))
  assert_eq(@core.eval_date_expr("run_week_begin_std", base), Ok("2026-11-30"))
  assert_eq(@core.eval_date_expr("run_week_end", base), Ok("20261206"))
  assert_eq(@core.eval_date_expr("run_month_begin", base), Ok("20261201"))
  assert_eq(@core.eval_date_expr("run_month_end", base), Ok("20261231"))
  assert_eq(@core.eval_date_expr("run_month_end_std", base), Ok("2026-12-31"))
}

///|
/// R248: `civil_from_days` used `yoe / 36524` where the leap-correction term
/// needs `yoe / 100`, so every base date with year-of-era >= 100 decoded up to
/// three days early (`19991231` -> `19991228`). The 2026 fixtures sit at
/// year-of-era 26 and masked it.
test "datefmt: historical bases decode to the right day (R248)" {
  assert_eq(@core.eval_date_expr("run_date", Some("19991231")), Ok("19991231"))
  assert_eq(@core.eval_date_expr("run_date", Some("20000101")), Ok("20000101"))
  assert_eq(@core.eval_date_expr("run_date", Some("20000301")), Ok("20000301"))
  assert_eq(@core.eval_date_expr("run_date", Some("19600101")), Ok("19600101"))
  assert_eq(
    @core.eval_date_expr("run_date+1", Some("19991231")),
    Ok("20000101"),
  )
}

///|
/// R248: pre-1970 bases have a negative day number, and `%` truncates toward
/// zero — `(z + 3) % 7` went negative, so `run_week` failed and
/// `run_week_begin` / `run_week_end` anchored on the wrong weekday
/// (1969-12-27 Saturday yielded 1969-12-28 as "Monday").
test "datefmt: ISO week arithmetic is correct before 1970 (R248)" {
  let base : String? = Some("19691227")
  assert_eq(@core.eval_date_expr("run_date-1", base), Ok("19691226"))
  assert_eq(@core.eval_date_expr("run_week_begin", base), Ok("19691222"))
  assert_eq(@core.eval_date_expr("run_week_end", base), Ok("19691228"))
  assert_eq(@core.eval_date_expr("run_week+0", base), Ok("19691227"))
  assert_eq(@core.eval_date_expr("run_week+0&3", base), Ok("19691224"))
  assert_eq(@core.eval_date_expr("run_week+0&7", base), Ok("19691228"))
}

///|
test "datefmt: single date offsets" {
  let base : String? = Some("20261203")
  assert_eq(@core.eval_date_expr("run_date-1", base), Ok("20261202"))
  assert_eq(@core.eval_date_expr("run_date+1", base), Ok("20261204"))
  assert_eq(@core.eval_date_expr("run_day-1", base), Ok("20261202"))
  assert_eq(@core.eval_date_expr("run_month-1&1", base), Ok("20261101"))
  assert_eq(@core.eval_date_expr("run_month-1&31", base), Ok("20261130"))
  assert_eq(@core.eval_date_expr("run_week-1&5", base), Ok("20261127"))
  assert_eq(@core.eval_date_expr("run_week+0&3", base), Ok("20261202"))
  assert_eq(@core.eval_date_expr("run_week+0&4", base), Ok("20261203"))
}

///|
/// R260: `&K` alone (no offset) is a legal single-date form per
/// vsql_syntax §3 (`([+-]N)?(&K)?` — both optional). The parser only honoured
/// `&K` when an offset was present, so `run_week&1` / `run_month&15` degraded
/// to InvalidExpr (lenient: placeholder passed through; strict: E_DATE_EXPR)
/// even though the evaluator resolves `spec.wd` for both kinds.
test "datefmt: &K without an offset is a dated expression (R260)" {
  let base : String? = Some("20261203") // Thursday
  assert_true(@core.is_date_expr("run_week&1"))
  assert_true(@core.is_date_expr("run_month&15"))
  assert_eq(@core.eval_date_expr("run_week&1", base), Ok("20261130"))
  assert_eq(@core.eval_date_expr("run_week&4", base), Ok("20261203"))
  assert_eq(@core.eval_date_expr("run_week&7", base), Ok("20261206"))
  assert_eq(@core.eval_date_expr("run_month&15", base), Ok("20261215"))
  assert_eq(@core.eval_date_expr("run_month&31", base), Ok("20261231"))
  assert_eq(@core.eval_date_expr("run_month_std&1", base), Ok("2026-12-01"))
  // out-of-range &K is still rejected
  assert_true(@core.eval_date_expr("run_week&0", base) is Err(_))
  assert_true(@core.eval_date_expr("run_week&8", base) is Err(_))
  assert_true(@core.eval_date_expr("run_month&32", base) is Err(_))
}

///|
test "datefmt: base accepts both formats" {
  assert_eq(
    @core.eval_date_expr("run_date-1", Some("2026-12-03")),
    Ok("20261202"),
  )
}

///|
test "datefmt: missing base" {
  match @core.eval_date_expr("run_date-1", None) {
    Err(@core.MissingBase) => ()
    _ => abort("expected MissingBase")
  }
}

///|
test "datefmt: invalid expressions" {
  let base : String? = Some("20261203")
  // illegal w/d values must error, never degrade silently
  assert_true(@core.eval_date_expr("run_week-1&0", base) is Err(_))
  assert_true(@core.eval_date_expr("run_week-1&8", base) is Err(_))
  assert_true(@core.eval_date_expr("run_month-1&32", base) is Err(_))
  // bare run_week / run_month are not basic variables
  assert_true(@core.eval_date_expr("run_week", base) is Err(_))
  assert_true(@core.eval_date_expr("run_month", base) is Err(_))
  // not a date expression at all
  assert_true(@core.is_date_expr("SELECT 1") is false)
}

///|
/// R244: offsets that overflow Int32 must be rejected, not wrapped. The
/// unchecked parser turned `4294967297` into `1`, so `run_date+4294967297`
/// silently rendered the same date as `run_date+1`.
test "datefmt: overflowing offset/count is rejected (R244)" {
  let base : String? = Some("20261203")
  assert_true(@core.eval_date_expr("run_date+4294967297", base) is Err(_))
  assert_true(@core.eval_date_expr("run_date-4294967297", base) is Err(_))
  assert_true(@core.eval_date_expr("run_month+2147483648", base) is Err(_))
  assert_true(@core.eval_date_expr("run_days>4294967297", base) is Err(_))
  assert_true(@core.eval_date_expr("run_days>1&4294967297", base) is Err(_))
  // 边界值与普通值仍照常求值。
  assert_eq(@core.eval_date_expr("run_date+1", base), Ok("20261204"))
}

///|
test "datefmt: is_date_expr and base name" {
  assert_true(@core.is_date_expr("run_date-1"))
  assert_true(@core.is_date_expr("run_date"))
  assert_true(@core.is_date_expr("run_month_begin"))
  assert_true(@core.is_date_expr("run_days>2"))
  assert_true(@core.is_date_expr("run_date_std") && !@core.is_date_expr("MONS"))
  assert_eq(@core.date_expr_base_name("run_date-1"), "run_date")
  assert_eq(@core.date_expr_base_name("run_week_begin"), "run_week_begin")
}

///|
test "datefmt: date list (vools 对拍 2026-12-03 实测)" {
  let base : String? = Some("20261203")
  match @core.eval_date_expr("run_days>2", base) {
    Ok(s) => assert_eq(s, "'20261203'，'20261204'，'20261205'")
    Err(_) => abort("expected Ok")
  }
  match @core.eval_date_expr("run_weeks>1&3", base) {
    Ok(s) => assert_eq(s, "'20261203'，'20261209'")
    Err(_) => abort("expected Ok")
  }
  match @core.eval_date_expr("run_months<1&15", base) {
    Ok(s) => assert_eq(s, "'20261115'，'20261203'")
    Err(_) => abort("expected Ok")
  }
}

///|
test "datefmt: bugfind boundary corpus (T20 第2轮)" {
  let base : String? = Some("20261203")
  // 跨年与闰年截断
  assert_eq(@core.eval_date_expr("run_month+2&31", base), Ok("20270228"))
  assert_eq(@core.eval_date_expr("run_month+2&29", base), Ok("20270228"))
  assert_eq(@core.eval_date_expr("run_month+3&31", base), Ok("20270331"))
  assert_eq(@core.eval_date_expr("run_month-12&31", base), Ok("20251231"))
  // 闰日基准
  let leap : String? = Some("20240229")
  assert_eq(@core.eval_date_expr("run_date+1", leap), Ok("20240301"))
  assert_eq(@core.eval_date_expr("run_month-1&31", leap), Ok("20240131"))
  assert_eq(@core.eval_date_expr("run_month_begin+1", leap), Ok("20240301"))
  // 列表升序:< 过去也按时间升序
  assert_eq(
    @core.eval_date_expr("run_days<2", base),
    Ok("'20261201'，'20261202'，'20261203'"),
  )
}

///|
test "datefmt: bugfind day/date must not accept _begin/_end (T20 第2轮)" {
  let base : String? = Some("20261203")
  // vools 基础变量表没有 run_date_begin / run_day_end:
  // date/day 系带 _begin/_end 属非法表达式,不得误算成 run_date
  assert_true(@core.eval_date_expr("run_date_begin", base) is Err(_))
  assert_true(@core.eval_date_expr("run_day_end-1", base) is Err(_))
}

///|
test "render: escape interaction with date exprs (T20 第2轮)" {
  // 转义优先:被转义的日期表达式保持字面,即使 --date 已给
  let doc = match
    @core.scan("SELECT $${run_date-1}, {{run_date-1}}, ${run_date-1};\n") {
    Ok(d) => d
    Err(e) => abort("unexpected: \{e.code}")
  }
  match
    @core.render(
      doc,
      fn(_ : String) { Err("no fragments") },
      base=Some("20261203"),
    ) {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(s) => assert_eq(s, "SELECT ${run_date-1}, {run_date-1}, 20261202;\n")
  }
}

///|
test "datefmt: bugfind 第二批边界语料" {
  let base : String? = Some("20261203")
  // week_end + 偏移组合: week 系偏移单位=周, -1 即上周日(11-29)
  assert_eq(@core.eval_date_expr("run_week_end-1", base), Ok("20261129"))
  // month 列表 _std 格式(_std 语法位置在方向符之前; 列表项单引号包裹)
  assert_eq(
    @core.eval_date_expr("run_months_std>1", base),
    Ok("'2026-12-03'，'2027-01-03'"),
  )
  // date 系不允许 & 偏移(run_date&31 非法)
  assert_true(@core.eval_date_expr("run_date&31", base) is Err(_))
  // 大 count 列表(>1000 行)按上限截断或拒绝, 不得崩溃
  let big = @core.eval_date_expr("run_days>5000", base)
  assert_true(big is Ok(_) || big is Err(_))
  // w 边界: 周一起始(20261130)与周日结束(20261206)
  assert_eq(@core.eval_date_expr("run_week_begin", base), Ok("20261130"))
  assert_eq(@core.eval_date_expr("run_week_end", base), Ok("20261206"))
}

///|
/// R247: the CLI gate for `--date` relies on this validator. It must accept
/// the two documented forms and reject impossible / malformed bases (which
/// used to slip through and leave `${run_date}` unrendered at exit 0).
test "datefmt: is_valid_base_date accepts documented forms only (R247)" {
  assert_true(@core.is_valid_base_date("20261203"))
  assert_true(@core.is_valid_base_date("2026-12-03"))
  assert_true(@core.is_valid_base_date("20240229")) // leap day
  assert_false(@core.is_valid_base_date("20261301")) // month 13
  assert_false(@core.is_valid_base_date("20260230")) // Feb 30
  assert_false(@core.is_valid_base_date("2026123")) // 7 digits
  assert_false(@core.is_valid_base_date("2026/12/03"))
  assert_false(@core.is_valid_base_date(""))
  assert_false(@core.is_valid_base_date("abcd1234"))
}

///|
/// R269: every computed date must land in the documented `yyyyMMdd` /
/// `yyyy-MM-dd` domain (years 1..9999, months 1..12); anything else is an
/// invalid date expression. Three silent-corruption paths were open:
///   (a) `add_months` returned `(total / 12, total % 12 + 1)` without a domain
///       check, so a negative month total produced month 0 —
///       `run_month-24313` on 20260101 printed `00000001`;
///   (b) day/week offsets were added in unchecked Int32 — `run_date+2147483647`
///       wrapped to a negative day number and printed `-58775850622`;
///   (c) a date list materialised `count` items before consulting the domain —
///       `run_days>2147483647` ran for hours instead of failing.
test "datefmt: out-of-domain arithmetic is rejected, not formatted (R269)" {
  let base : String? = Some("20260101")
  // (a) negative month total: month 0 / negative year used to be formatted.
  assert_true(@core.eval_date_expr("run_month-24313", base) is Err(_))
  assert_true(@core.eval_date_expr("run_month_begin-24313", base) is Err(_))
  assert_true(@core.eval_date_expr("run_month_end-24313", base) is Err(_))
  // (b) Int32 overflow on day / week offsets.
  assert_true(@core.eval_date_expr("run_date+2147483647", base) is Err(_))
  assert_true(@core.eval_date_expr("run_date-1000000", base) is Err(_))
  assert_true(@core.eval_date_expr("run_week+400000000", base) is Err(_))
  assert_true(@core.eval_date_expr("run_week_begin+400000000", base) is Err(_))
  assert_true(@core.eval_date_expr("run_week_end-400000000", base) is Err(_))
  // (c) out-of-domain years (5-digit / negative) have no valid shape.
  assert_true(@core.eval_date_expr("run_date_std-3000000", base) is Err(_))
  assert_true(@core.eval_date_expr("run_month+100000", base) is Err(_))
  // (c) a 2^31-item list is rejected up front instead of hanging.
  assert_true(@core.eval_date_expr("run_days>2147483647", base) is Err(_))
  assert_true(@core.eval_date_expr("run_months<2147483647", base) is Err(_))
  assert_true(@core.eval_date_expr("run_days<2147483647", base) is Err(_))
  // the domain edges themselves still evaluate.
  assert_eq(
    @core.eval_date_expr("run_date-1", Some("00010102")),
    Ok("00010101"),
  )
  assert_true(@core.eval_date_expr("run_date-1", Some("00010101")) is Err(_))
  assert_eq(
    @core.eval_date_expr("run_date+1", Some("99991230")),
    Ok("99991231"),
  )
  assert_true(@core.eval_date_expr("run_date+1", Some("99991231")) is Err(_))
}

///|
/// R269: the month-domain fix must not shift the offsets that already worked
/// (`-13` months from 20260101 is still 20241201, `&31` still truncates to the
/// month end) and month lists walk the same helper.
test "datefmt: month offsets across years stay correct (R269)" {
  let base : String? = Some("20260101")
  assert_eq(@core.eval_date_expr("run_month-13", base), Ok("20241201"))
  assert_eq(@core.eval_date_expr("run_month-13&31", base), Ok("20241231"))
  assert_eq(@core.eval_date_expr("run_month-25", base), Ok("20231201"))
  assert_eq(
    @core.eval_date_expr("run_months<2", base),
    Ok("'20251101'，'20251201'，'20260101'"),
  )
  // a month list whose far end leaves the domain is rejected, not truncated
  assert_true(@core.eval_date_expr("run_months<100000", base) is Err(_))
}

///|
/// G4（PLAN_CLIP_FEATURE_GAP_20261223）：run_date_std 形态对账——clip vkit SqlRender
/// 的 `{run_date_std}`（yyyy-MM-dd）与 `{run_date}`（yyyyMMdd）并存语义显式锁。
/// `_std` 后缀已完整支持（take_std + fmt_date），本测试对账 clip 语义不漂移。
test "datefmt: run_date_std vs run_date dual format (G4 clip 对账)" {
  let base : String? = Some("20261128")
  // 基础形态 yyyyMMdd
  assert_eq(@core.eval_date_expr("run_date", base), Ok("20261128"))
  // 标准形态 yyyy-MM-dd（clip SqlRender {run_date_std}）
  assert_eq(@core.eval_date_expr("run_date_std", base), Ok("2026-11-28"))
  // 偏移组合：_std 前缀 + 偏移
  assert_eq(@core.eval_date_expr("run_date_std-1", base), Ok("2026-11-27"))
  assert_eq(@core.eval_date_expr("run_date+1", base), Ok("20261129"))
  // 两形态同源（同日不同格式，非独立计算）
  let std_v = match @core.eval_date_expr("run_date_std", base) {
    Ok(v) => v
    Err(_) => abort("run_date_std 应 Ok")
  }
  let basic_v = match @core.eval_date_expr("run_date", base) {
    Ok(v) => v
    Err(_) => abort("run_date 应 Ok")
  }
  // std 是 basic 的连字符形态（去连字符相等）
  assert_eq(std_v.replace_all(old="-", new=""), basic_v)
}

///|
/// G4：looks_like_date_expr 对 run_date_std 族判定（白名单 date_std 首位匹配）——
/// clip SqlRender datePattern 的 `{run_date(_std)?([+-]\d+)?}` 语义对账。
test "datefmt: looks_like covers run_date_std family (G4 clip 对账)" {
  assert_true(@core.looks_like_date_expr("run_date_std"))
  assert_true(@core.looks_like_date_expr("run_date_std-1"))
  assert_true(@core.looks_like_date_expr("run_date_std+5"))
  assert_true(@core.looks_like_date_expr("run_date"))
  // 非日期表达式族不误判
  assert_false(@core.looks_like_date_expr("unknown_var"))
  assert_false(@core.looks_like_date_expr("biz"))
}
