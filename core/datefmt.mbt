// Date expression engine for the two-phase render model.
//
// Implements the formatEx-compatible subset (vools datetime/dates_format.py
// as the behaviour baseline): basic variables, single-date offsets and date
// lists. Pure functions only — no system clock, no timezone, no third-party
// dependency. The base date must be passed in explicitly; with no base the
// caller decides to pass through (lenient) or fail (strict).

///|
/// Why a date expression could not be evaluated.
#derive(Debug, Eq)
pub enum DateExprError {
  MissingBase
  InvalidExpr
}

///|
/// Returns true when `expr` is a date expression (basic variable, single-date
/// offset or date list). Checked BEFORE `is_ident`, so names like
/// `run_date-1` no longer fall into E_VAR_BAD_NAME.
pub fn is_date_expr(expr : String) -> Bool {
  parse_date_expr(expr) is Ok(_)
}

///|
/// True when `s` is a valid base date (`yyyyMMdd` or `yyyy-MM-dd`, same
/// formats `eval_date_expr` accepts).
///
/// R247: the CLI validates `--date` with this. Before, a malformed base was
/// carried silently into the renderer, where `InvalidExpr` degraded to the
/// lenient pass-through — `emit-sql --date 20261301 t.vsql` printed the raw
/// `${run_date}` with exit 0 instead of rejecting the bad flag.
pub fn is_valid_base_date(s : String) -> Bool {
  parse_base(s) is Ok(_)
}

///|
/// Loose probe: `run_` + a known date stem, without validating ranges.
/// Used by the renderer to distinguish "shape looks like a date expression
/// but is invalid" (`E_DATE_EXPR`) from "not a date expression at all".
pub fn looks_like_date_expr(expr : String) -> Bool {
  if !expr.has_prefix("run_") {
    return false
  }
  let rest = expr[4:]
  let stems = [
    "date_std", "date", "day", "week_begin", "week_end", "week", "month_begin", "month_end",
    "month", "days", "weeks", "months",
  ]
  for s in stems {
    if rest.has_prefix(s) {
      return true
    }
  }
  false
}

///|
/// The base variable this expression derives from (run_date / run_week /
/// run_month / run_day / plural forms), for lint reporting.
pub fn date_expr_base_name(expr : String) -> String {
  match parse_date_expr(expr) {
    Ok(spec) => {
      let plural = spec.kind is DDates ||
        spec.kind is DWeeks ||
        spec.kind is DMonths
      let stem = match spec.kind {
        DDate | DDates => "date"
        DDay => "day"
        DWeek | DWeekBegin | DWeekEnd | DWeeks => "week"
        DMonth | DMonthBegin | DMonthEnd | DMonths => "month"
      }
      let b = if spec.begin_end == 1 {
        "_begin"
      } else if spec.begin_end == -1 {
        "_end"
      } else {
        ""
      }
      if plural {
        "run_\{stem}"
      } else {
        "run_\{stem}\{b}"
      }
    }
    Err(_) => ""
  }
}

///|
/// Evaluates a date expression against an explicit base date
/// (`yyyyMMdd` or `yyyy-MM-dd`). Returns the formatted replacement.
pub fn eval_date_expr(
  expr : String,
  base : String?,
) -> Result[String, DateExprError] {
  let spec = match parse_date_expr(expr) {
    Ok(s) => s
    Err(e) => return Err(e)
  }
  let base_str = match base {
    Some(b) => b
    None => return Err(MissingBase)
  }
  let base_t = match parse_base(base_str) {
    Ok(t) => t
    Err(_) => return Err(InvalidExpr)
  }
  let (by, bm, bd) = base_t
  let z0 = days_from_civil(by, bm, bd)
  match spec.kind {
    DDate | DDay => fmt_z(z0.to_int64() + spec.off.to_int64(), spec.std)
    DWeek => {
      // base week Monday + (w-1) days + N weeks; w omitted -> base weekday
      let w = match spec.wd {
        -1 => iso_week(z0)
        w => w
      }
      if w < 1 || w > 7 {
        return Err(InvalidExpr)
      }
      let monday = z0.to_int64() - (iso_week(z0) - 1).to_int64()
      fmt_z(monday + (w - 1).to_int64() + spec.off.to_int64() * 7L, spec.std)
    }
    DWeekBegin => {
      let monday = z0.to_int64() - (iso_week(z0) - 1).to_int64()
      fmt_z(monday + spec.off.to_int64() * 7L, spec.std)
    }
    DWeekEnd => {
      let sunday = z0.to_int64() - (iso_week(z0) - 1).to_int64() + 6L
      fmt_z(sunday + spec.off.to_int64() * 7L, spec.std)
    }
    DMonth => {
      // base month + N months, day from &d or the base day; truncate to
      // month end when the target month is shorter.
      let d = match spec.wd {
        -1 => bd
        d => d
      }
      if d < 1 || d > 31 {
        return Err(InvalidExpr)
      }
      match add_months(by, bm, spec.off) {
        Err(e) => Err(e)
        Ok((ty, tm)) => {
          let td = if d > days_in_month(ty, tm) {
            days_in_month(ty, tm)
          } else {
            d
          }
          Ok(fmt_date((ty, tm, td), spec.std))
        }
      }
    }
    DMonthBegin =>
      match add_months(by, bm, spec.off) {
        Err(e) => Err(e)
        Ok((ty, tm)) => Ok(fmt_date((ty, tm, 1), spec.std))
      }
    DMonthEnd =>
      match add_months(by, bm, spec.off) {
        Err(e) => Err(e)
        Ok((ty, tm)) => Ok(fmt_date((ty, tm, days_in_month(ty, tm)), spec.std))
      }
    DDates | DWeeks | DMonths => {
      // Date list: always includes the base date itself, then `count`
      // projected dates. ORDER/PROJECTION still pending a vools diff
      // (R4) — the self-consistent choice here is base-first ascending
      // for `>` and base-last descending for `<`.
      let count = if spec.off < 0 { -spec.off } else { spec.off }
      // 对拍(vools EnhancedDateFormatter,2026-12-03 实测):目标集 =
      // anchor + k×step(k=1..count),并总是包含基准日本身;按时间升序。
      let anchor_z : Int64 = match spec.kind {
        DWeeks => {
          let w = match spec.wd {
            -1 => iso_week(z0)
            w => w
          }
          if w < 1 || w > 7 {
            return Err(InvalidExpr)
          }
          z0.to_int64() - (iso_week(z0) - 1).to_int64() + (w - 1).to_int64()
        }
        _ => z0.to_int64()
      }
      if anchor_z < min_day_number() || anchor_z > max_day_number() {
        return Err(InvalidExpr)
      }
      let z_items : Array[Int32] = []
      if spec.kind is DMonths {
        let dd = match spec.wd {
          -1 => bd
          d => d
        }
        if dd < 1 || dd > 31 {
          return Err(InvalidExpr)
        }
        // R269: the far end of the list is checked **before** the loop, so an
        // absurd count (`run_months<2147483647`) fails as InvalidExpr instead
        // of running for hours and then emitting a wall of out-of-domain
        // dates.
        match add_months(by, bm, spec.list_dir * count) {
          Err(e) => return Err(e)
          Ok(_) => ()
        }
        for k in 1..<=count {
          let (ty, tm) = match add_months(by, bm, spec.list_dir * k) {
            Ok(v) => v
            Err(e) => return Err(e)
          }
          let td = if dd > days_in_month(ty, tm) {
            days_in_month(ty, tm)
          } else {
            dd
          }
          z_items.push(days_from_civil(ty, tm, td))
        }
      } else {
        let step_days = step(spec.kind).to_int64()
        // R269: same fail-fast shape for fixed-step lists — the walk is
        // monotone, so the far end decides whether every item stays inside
        // the supported year range.
        let far = anchor_z + (spec.list_dir * count).to_int64() * step_days
        if far < min_day_number() || far > max_day_number() {
          return Err(InvalidExpr)
        }
        for k in 1..<=count {
          let z_t = anchor_z + (spec.list_dir * k).to_int64() * step_days
          z_items.push(z_t.to_int())
        }
      }
      z_items.push(z0)
      // 时间升序(过去式目标在前,未来式基准在前)
      let n = z_items.length()
      let mut i = 0
      while i < n - 1 {
        let mut j = 0
        while j < n - 1 - i {
          if z_items[j] > z_items[j + 1] {
            let tmp = z_items[j]
            z_items[j] = z_items[j + 1]
            z_items[j + 1] = tmp
          }
          j = j + 1
        }
        i = i + 1
      }
      let items : Array[String] = []
      for z_i in z_items {
        items.push("'\{fmt_date(civil_from_days(z_i), spec.std)}'")
      }
      Ok(items.join("，"))
    }
  }
}

///|
fn step(kind : DateKind) -> Int32 {
  match kind {
    DDates => 1
    DWeeks => 7
    _ => 1
  }
}

///|
/// R269: the output domain of every date expression. `parse_base` only accepts
/// 4-digit proleptic Gregorian years (`y > 0`), and the documented output
/// shapes are `yyyyMMdd` / `yyyy-MM-dd` — so a computed date outside
/// 1..9999 has **no** valid rendering at all. Before this every arithmetic
/// path (`z0 + off`, `add_months`) ran in unchecked Int32: `run_date+2147483647`
/// printed `-58775850622`, `run_date-1000000` printed `-7120204`,
/// `run_month+100000` printed `103590501`, all with exit 0. Reject instead —
/// the same "invalid date expression" rule already applied to bad w/d.
const MIN_YEAR : Int32 = 1

///|
const MAX_YEAR : Int32 = 9999

///|
/// Lowest supported day number (0001-01-01).
fn min_day_number() -> Int64 {
  days_from_civil(MIN_YEAR, 1, 1).to_int64()
}

///|
/// Highest supported day number (9999-12-31).
fn max_day_number() -> Int64 {
  days_from_civil(MAX_YEAR, 12, 31).to_int64()
}

///|
/// The single funnel from a day number to a formatted date: range-checked
/// first, so Int32 overflow can never leak out as a wrapped / negative year.
fn fmt_z(z : Int64, std : Bool) -> Result[String, DateExprError] {
  if z < min_day_number() || z > max_day_number() {
    return Err(InvalidExpr)
  }
  let t = civil_from_days(z.to_int())
  if t.0 < MIN_YEAR || t.0 > MAX_YEAR {
    return Err(InvalidExpr)
  }
  Ok(fmt_date(t, std))
}

// ── parsing �──

///|
priv enum DateKind {
  DDate
  DDay
  DWeek
  DMonth
  DWeekBegin
  DWeekEnd
  DMonthBegin
  DMonthEnd
  DDates
  DWeeks
  DMonths
}

///|

///|
priv struct DateSpec {
  kind : DateKind
  std : Bool
  off : Int32
  wd : Int32 // &w / &d, -1 = omitted
  begin_end : Int32 // 0 none; 1 begin; -1 end
  list_dir : Int32 // 0 single; +1 future; -1 past
}

///|
fn parse_date_expr(expr : String) -> Result[DateSpec, DateExprError] {
  let bad : Result[DateSpec, DateExprError] = Err(InvalidExpr)
  if !expr.has_prefix("run_") {
    return bad
  }
  let rest = expr[4:].to_owned()
  // plural list forms first (days/weeks/months)
  for pair in [(DDates, "days"), (DWeeks, "weeks"), (DMonths, "months")] {
    let (k, name) = pair
    if rest.has_prefix(name) {
      let after = rest[name.length():].to_owned()
      let (std, after) = take_std(after)
      if after.is_empty() {
        return bad
      }
      let (dir, after) = if after[0] == 0x3E {
        (1, after[1:].to_owned())
      } else if after[0] == 0x3C {
        (-1, after[1:].to_owned())
      } else {
        return bad
      }
      if after.is_empty() {
        return bad
      }
      let (count, after) = take_int(after)
      let (wd, after) = take_amp(after)
      if !after.is_empty() || count == 0 {
        return bad
      }
      if k is DWeeks && wd != -1 && (wd < 1 || wd > 7) {
        return bad
      }
      if k is DMonths && wd != -1 && (wd < 1 || wd > 31) {
        return bad
      }
      return Ok({ kind: k, std, off: count, wd, begin_end: 0, list_dir: dir, })
    }
  }
  // single-date forms
  for
    pair in [(DDay, "day"), (DDate, "date"), (DWeek, "week"), (DMonth, "month")] {
    let (k, name) = pair
    if rest.has_prefix(name) {
      let after = rest[name.length():].to_owned()
      let (be, after) = take_begin_end(after)
      let (std, after) = take_std(after)
      let (has_off, off, after) = if after.is_empty() {
        (false, 0, after)
      } else {
        take_signed(after)
      }
      let (wd, after) = take_amp(after)
      if !after.is_empty() {
        return bad
      }
      if k is DWeek && wd != -1 && (wd < 1 || wd > 7) {
        return bad
      }
      if k is DMonth && wd != -1 && (wd < 1 || wd > 31) {
        return bad
      }
      // bare run_week / run_month are not basic variables; an explicit offset
      // (even +0) or a `&K` truncation makes it a valid dated expression.
      //
      // R260: the `&K` form was rejected because the check only looked at the
      // offset. vsql_syntax §3 spells the single-date grammar as
      // `run_(week|month)(_begin|_end)?(_std)?([+-]N)?(&K)?` — both groups are
      // optional — and the evaluator already resolves `DWeek` / `DMonth` from
      // `spec.wd`. So `run_week&1` (Monday of the base week) and
      // `run_month&15` (the 15th of the base month) fell into InvalidExpr:
      // lenient render passed the placeholder through, strict render reported
      // E_DATE_EXPR.
      if !has_off && be == 0 && wd == -1 && !(k is DDate) {
        if k is DWeek || k is DMonth {
          return bad
        }
      }
      // begin/end force w/d at evaluation time; promote the kind so the
      // evaluator can dispatch (run_week_begin -> DWeekBegin, ...)
      // begin/end 与 & 截断组仅 week/month 系支持; date/day 系带之属非法
      // (vools 正则: run_date([+-]N)? 无 & 组; wd 哨兵 -1 = omitted)
      if (k is DDate || k is DDay) && (be != 0 || wd != -1) {
        return bad
      }
      let kind2 : DateKind = match (k, be) {
        (DWeek, 1) => DWeekBegin
        (DWeek, -1) => DWeekEnd
        (DMonth, 1) => DMonthBegin
        (DMonth, -1) => DMonthEnd
        (k, _) => k
      }
      return Ok({ kind: kind2, std, off, wd, begin_end: be, list_dir: 0, })
    }
  }
  bad
}

///|
fn take_std(s : String) -> (Bool, String) {
  if s.has_prefix("_std") {
    (true, s[4:].to_owned())
  } else {
    (false, s)
  }
}

///|
fn take_begin_end(s : String) -> (Int32, String) {
  if s.has_prefix("_begin") {
    (1, s[6:].to_owned())
  } else if s.has_prefix("_end") {
    (-1, s[4:].to_owned())
  } else {
    (0, s)
  }
}

///|
fn take_signed(s : String) -> (Bool, Int32, String) {
  let mut i = 0
  let n = s.length()
  if i < n && (s[i] == 0x2B || s[i] == 0x2D) {
    i = i + 1
    let start = i
    while i < n && s[i] >= 0x30 && s[i] <= 0x39 {
      i = i + 1
    }
    if i == start {
      return (false, 0, s)
    }
    let v = match parse_int_checked(s[start:i].to_owned()) {
      Some(n) => n
      // R244: 越界字面量按「不匹配」处理（不消费），让调用方判 InvalidExpr，
      // 而不是拿回绕后的值算出一个错日期。
      None => return (false, 0, s)
    }
    (true, if s[0] == 0x2D { -v } else { v }, s[i:].to_owned())
  } else {
    (false, 0, s)
  }
}

///|
fn take_int(s : String) -> (Int32, String) {
  let n = s.length()
  let mut i = 0
  while i < n && s[i] >= 0x30 && s[i] <= 0x39 {
    i = i + 1
  }
  if i == 0 {
    (0, s)
  } else {
    match parse_int_checked(s[0:i].to_owned()) {
      Some(v) => (v, s[i:].to_owned())
      // R244: 越界计数不消费，交由调用方判非法（count==0 / 残留文本）。
      None => (0, s)
    }
  }
}

///|
fn take_amp(s : String) -> (Int32, String) {
  if s.has_prefix("&") {
    take_int(s[1:].to_owned())
  } else {
    (-1, s)
  }
}

///|
fn parse_int(s : String) -> Int32 {
  let mut n = 0
  let mut i = 0
  while i < s.length() {
    let c = s[i].to_int()
    if c < 0x30 || c > 0x39 {
      return 0
    }
    n = n * 10 + (c - 0x30)
    i = i + 1
  }
  n
}

///|
/// R244: overflow-checked decimal parse for date offsets/counts. `None` when a
/// digit is non-numeric or the value exceeds Int32 — the unchecked `parse_int`
/// wrapped (`run_date+4294967297` was treated as `+1`), silently emitting a
/// wrong date instead of rejecting the expression.
fn parse_int_checked(s : String) -> Int32? {
  if s.is_empty() {
    return None
  }
  let mut n = 0
  let mut i = 0
  let limit = 2147483647
  while i < s.length() {
    let c = s[i].to_int()
    if c < 0x30 || c > 0x39 {
      return None
    }
    let d = c - 0x30
    if n > (limit - d) / 10 {
      return None
    }
    n = n * 10 + d
    i = i + 1
  }
  Some(n)
}

// ── civil calendar (Howard Hinnant algorithm, zero-dependency) ──

///|
fn days_from_civil(y : Int32, m : Int32, d : Int32) -> Int32 {
  let y = if m <= 2 { y - 1 } else { y }
  let era = (if y >= 0 { y } else { y - 399 }) / 400
  let yoe = y - era * 400
  let mp = (m + 9) % 12
  let doy = (153 * mp + 2) / 5 + d - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  era * 146097 + doe - 719468
}

///|
/// R248: `doy` subtracts the leap-count correction `yoe/4 - yoe/100`. The
/// divisor was `36524` instead of `100`, so for any `yoe >= 100` (about every
/// date before 2000-03-01, e.g. year-of-era 300..399) the correction was
/// skipped and the result landed up to three days early: base 19991231
/// returned 19991228, 19600101 returned 19591229. The 2026-era tests never
/// noticed because `yoe = 26` makes both divisors zero.
fn civil_from_days(z : Int32) -> (Int32, Int32, Int32) {
  let z = z + 719468
  let era = (if z >= 0 { z } else { z - 146096 }) / 146097
  let doe = z - era * 146097
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let y = yoe + era * 400
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp = (5 * doy + 2) / 153
  let d = doy - (153 * mp + 2) / 5 + 1
  let m = if mp < 10 { mp + 3 } else { mp - 9 }
  (if m <= 2 { y + 1 } else { y }, m, d)
}

///|
fn is_leap(y : Int32) -> Bool {
  y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)
}

///|
fn days_in_month(y : Int32, m : Int32) -> Int32 {
  match m {
    1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
    4 | 6 | 9 | 11 => 30
    2 => if is_leap(y) { 29 } else { 28 }
    _ => 30
  }
}

///|
/// ISO weekday (Monday = 1 .. Sunday = 7).
///
/// R248: `%` truncates toward zero, so `z + 3` negative (any base date before
/// 1969-12-29) yielded 0 or a negative weekday: `run_week` failed as
/// `InvalidExpr` and `run_week_begin` / `run_week_end` computed from a
/// non-Monday anchor (1969-12-27 Saturday produced Sunday 12-28 as "Monday").
/// Normalise the remainder into 0..6 before adding 1.
fn iso_week(z : Int32) -> Int32 {
  let r = (z + 3) % 7
  let n = if r < 0 { r + 7 } else { r }
  n + 1
}

///|
/// Month arithmetic: computed in Int64 (so `y * 12 + off` stays exact for the
/// whole Int32 offset domain) and **validated** before it is ever formatted.
///
/// R269: the old body returned `(total / 12, total % 12 + 1)` unchecked, and
/// `fmt_date` printed whatever came out. `run_month-24313` on 20260101 has
/// `total = -1` → year 0 / month 0 → `00000001`; `run_month+100000` gave a
/// 5-digit year (`103590501`). No such shape is a `yyyyMMdd` date, so both are
/// `InvalidExpr` — the same "invalid date expression" rule the grammar already
/// applies to bad `&K` values (`w/d` out of range).
fn add_months(
  y : Int32,
  m : Int32,
  off : Int32,
) -> Result[(Int32, Int32), DateExprError] {
  let total = y.to_int64() * 12L + (m - 1).to_int64() + off.to_int64()
  let ty = total / 12L
  let tm = total % 12L // 0-based; negative totals land below zero
  if ty < MIN_YEAR.to_int64() || ty > MAX_YEAR.to_int64() || tm < 0L || tm > 11L {
    return Err(InvalidExpr)
  }
  Ok((ty.to_int(), tm.to_int() + 1))
}

///|
/// True when every unit of `s` is an ASCII decimal digit (non-empty).
fn all_digits(s : StringView) -> Bool {
  if s.length() == 0 {
    return false
  }
  for i = 0; i < s.length(); i = i + 1 {
    let c = s[i].to_int()
    if c < 0x30 || c > 0x39 {
      return false
    }
  }
  true
}

///|
fn parse_base(s : String) -> Result[(Int32, Int32, Int32), DateExprError] {
  // accepts yyyyMMdd and yyyy-MM-dd
  //
  // R247: the digits and the two `-` separators are verified. Taking
  // `s[5:7]` / `s[8:10]` on trust meant `2026/12/03` (and any other 10-char
  // string whose slices happened to parse as numbers) was accepted as a base
  // date, so a malformed `--date` silently produced dates from garbage.
  let n = s.length()
  if n == 8 {
    if all_digits(s) {
      let y = parse_int(s[0:4].to_owned())
      let m = parse_int(s[4:6].to_owned())
      let d = parse_int(s[6:8].to_owned())
      if y > 0 && m >= 1 && m <= 12 && d >= 1 && d <= days_in_month(y, m) {
        return Ok((y, m, d))
      }
    }
    Err(InvalidExpr)
  } else if n == 10 {
    if s[4] == 0x2D &&
      s[7] == 0x2D &&
      all_digits(s[0:4]) &&
      all_digits(s[5:7]) &&
      all_digits(s[8:10]) {
      let y = parse_int(s[0:4].to_owned())
      let m = parse_int(s[5:7].to_owned())
      let d = parse_int(s[8:10].to_owned())
      if y > 0 && m >= 1 && m <= 12 && d >= 1 && d <= days_in_month(y, m) {
        return Ok((y, m, d))
      }
    }
    Err(InvalidExpr)
  } else {
    Err(InvalidExpr)
  }
}

///|

///|
fn pad2(n : Int32) -> String {
  if n < 10 {
    "0\{n}"
  } else {
    n.to_string()
  }
}

///|
fn pad4(n : Int32) -> String {
  let s = n.to_string()
  let mut out = s
  while out.length() < 4 {
    out = "0\{out}"
  }
  out
}

///|
fn fmt_date(t : (Int32, Int32, Int32), std : Bool) -> String {
  let (y, m, d) = t
  let y_s = pad4(y)
  let m_s = pad2(m)
  let d_s = pad2(d)
  if std {
    "\{y_s}-\{m_s}-\{d_s}"
  } else {
    "\{y_s}\{m_s}\{d_s}"
  }
}
