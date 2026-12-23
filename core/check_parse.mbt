// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: Clip-aligned check-spec parser (2026-11-28 depgate/resgate).
//
// `parse_check_spec` mirrors the option grammar of Clip's `_parse_check`
// (Jump/common/vsql.py, 2026-11-28): a mode head token (`assert` /
// `result|resgate|res` / `dep|depgate`), a `wait(...)` prefix, `k=v` options
// and bare flags, with stable error codes:
//
// - `E_CHECK_PARAM`    unrecognized option (bare token, `k=v` with an
//                      unknown key, or an empty key — values are always
//                      kept for pass-through)
// - `E_CHECK_INT`      `min` / `max` / `wait.interval` / `wait.timeout`
//                      must be non-negative integers
// - `E_CHECK_CONFLICT` incompatible option combinations
//
// This module is pure text: no IO, no execution. Scanning never fails on
// check content — errors are recorded as `codes` on the `CheckSpec` and
// surfaced by `@analyze.lint` / `@analyze.preflight`.

///|
pub const E_CHECK_PARAM : String = "E_CHECK_PARAM"

///|
pub const E_CHECK_INT : String = "E_CHECK_INT"

///|
pub const E_CHECK_CONFLICT : String = "E_CHECK_CONFLICT"

///|
/// Normalizes a check annotation into the internal spec grammar that
/// `parse_check_spec` consumes:
/// - `--@check <rest>`   -> `<rest>` (a non-empty spec already starts with
///   its own head token; an empty one is the bare default depgate)
/// - `--@depgate <rest>` -> `dep <rest>` (or bare `dep` when empty)
/// - `--@resgate <rest>` -> `result <rest>` (or bare `result` when empty)
///
/// The normalization is the "equivalent `--@check` transformation" from the
/// alignment plan: after it, all three annotations parse through one path.
pub fn check_spec(tag : String, rest : String) -> String {
  let r = rest.trim().to_owned()
  match tag {
    "--@check" => r
    "--@depgate" => if r.is_empty() { "dep" } else { "dep " + r }
    "--@resgate" => if r.is_empty() { "result" } else { "result " + r }
    _ => r
  }
}

///|
/// Parses a normalized check spec into a `CheckSpec` carrying `mode`,
/// `opts` (canonical order, stringified) and `codes` (stable error codes).
///
/// The `spec` field holds the normalized form; callers that must pass the
/// annotation through byte-for-byte use the original line (`raw`) from the
/// scanned segment, which is untouched by this module.
pub fn parse_check_spec(spec : String, line : Int32) -> CheckSpec {
  let s0 = spec.trim().to_owned()

  // 1. Mode head token (Clip `_parse_check` dispatch).
  let mut s = s0
  let mut mode = "dep" // depgate is the default
  let words = split_words(s0)
  if words.length() > 0 {
    let head = words[0].to_lower()
    if head == "result" || head == "resgate" || head == "res" {
      mode = "result"
      s = s[head.length():].trim().to_owned()
    } else if head == "dep" || head == "depgate" {
      mode = "dep"
      s = s[head.length():].trim().to_owned()
    } else if has_prefix_ci_word(s0, "assert") {
      mode = "assert"
      s = s0[6:].trim().to_owned()
    } else if words[0].find("=") is Some(_) ||
      head == "skip" ||
      has_prefix_ci_word(s0, "wait") {
      // Structured depgate written without a mode head: `--@check need=…`,
      // `--@check skip`, `--@check wait(interval=…)`. Keep parsing options.
    } else {
      // v0 legacy grammar `<target> <op> <expected>` (e.g. `rows_loaded > 0`).
      // Kept for compatibility per PLAN_ALIGN_CLIP §1 (deprecated); the
      // `target` / `op` / `expected` triplet is recovered by emit.
      return CheckSpec::with_mode(s0, line, "legacy", [], [])
    }
  }

  // 2. wait(...) prefix: k=v pairs, integer-validated (interval/timeout).
  let codes : Array[String] = []
  let mut wait_val = ""
  if has_prefix_ci_word(s, "wait") {
    let (w, w_codes, rest) = parse_wait(s)
    wait_val = w
    for c in w_codes {
      codes.push(c)
    }
    s = rest
  }

  // 3. Remaining tokens: bare flags and k=v options.
  let mut skip : Bool = false
  let mut need = ""
  let mut need_present : Bool = false
  let mut growth = ""
  let mut growth_present : Bool = false
  let mut expect = ""
  let mut expect_present : Bool = false
  let mut min = ""
  let mut min_present : Bool = false
  let mut max = ""
  let mut max_present : Bool = false
  let mut result = ""
  let mut result_present : Bool = false
  let mut rule = ""
  let mut rule_present : Bool = false
  let mut tb = ""
  let mut tb_present : Bool = false
  let mut part = ""
  let mut part_present : Bool = false
  let mut fixed = ""
  let mut fixed_present : Bool = false
  let mut metric = ""
  let mut metric_present : Bool = false
  let mut col = ""
  let mut col_present : Bool = false
  let mut op = ""
  let mut op_present : Bool = false
  let mut thr = ""
  let mut thr_present : Bool = false
  let mut predict = ""
  let mut predict_present : Bool = false

  for tok in split_words(s) {
    if tok == "skip" {
      skip = true
    } else {
      let eq = tok.find("=")
      match eq {
        None => codes.push(E_CHECK_PARAM)
        Some(pos) =>
          if pos == 0 {
            codes.push(E_CHECK_PARAM) // value without a key
          } else {
            let k = tok[0:pos].trim().to_owned()
            let v = tok[pos + 1:].trim().to_owned()
            if !is_known_key(k) {
              codes.push(E_CHECK_PARAM)
            }
            if k == "need" {
              need = v
              need_present = true
            } else if k == "growth" {
              // G2：PartitionGrowth 声明——growth=<col> 该依赖表须日增（clip 对账）。
              // 空值拒（E_CHECK_PARAM）：growth 无列名无意义（下游 runtime 无法比较）。
              if v == "" {
                codes.push(E_CHECK_PARAM)
              } else {
                growth = v
                growth_present = true
              }
            } else if k == "expect" {
              expect = v
              expect_present = true
            } else if k == "min" {
              min = v
              min_present = true
              if !is_nonneg_int(v) {
                codes.push(E_CHECK_INT)
              }
            } else if k == "max" {
              max = v
              max_present = true
              if !is_nonneg_int(v) {
                codes.push(E_CHECK_INT)
              }
            } else if k == "result" {
              result = v
              result_present = true
            } else if k == "rule" {
              rule = v
              rule_present = true
            } else if k == "tb" || k == "table" {
              tb = v
              tb_present = true
            } else if k == "part" {
              part = v
              part_present = true
            } else if k == "fixed" {
              fixed = v
              fixed_present = true
            } else if k == "metric" {
              metric = v
              metric_present = true
            } else if k == "col" {
              col = v
              col_present = true
            } else if k == "op" {
              op = v
              op_present = true
            } else if k == "thr" {
              thr = v
              thr_present = true
            } else if k == "predict" {
              predict = v
              predict_present = true
            }
            // `meta` / `wait` / `skip` as k=v forms: accepted pass-through
            // (bare `skip` and the `wait(...)` prefix are the primary forms).
          }
      }
    }
  }

  // 4. Conflict validation (Clip `_parse_check` tail checks).
  if (rule_present || tb_present) && mode == "assert" {
    codes.push(E_CHECK_CONFLICT)
  }
  if (rule_present || tb_present) && mode == "result" {
    codes.push(E_CHECK_CONFLICT)
  }
  if (rule_present || tb_present) && wait_val != "" {
    codes.push(E_CHECK_CONFLICT)
  }
  if skip && (mode == "assert" || mode == "result" || expect_present) {
    codes.push(E_CHECK_CONFLICT)
  }
  if (mode == "assert" || mode == "result") && wait_val != "" {
    codes.push(E_CHECK_CONFLICT)
  }

  // 5. Canonical opts (insertion order; stringified; bools as "1").
  let opts : Array[(String, String)] = []
  if need_present {
    opts.push(("need", need))
  }
  if growth_present {
    opts.push(("growth", growth))
  }
  if wait_val != "" {
    opts.push(("wait", wait_val))
  }
  if expect_present {
    opts.push(("expect", expect))
  }
  if min_present {
    opts.push(("min", min))
  }
  if max_present {
    opts.push(("max", max))
  }
  if result_present {
    opts.push(("result", result))
  }
  if skip {
    opts.push(("skip", "1"))
  }
  if rule_present {
    opts.push(("rule", rule))
  }
  if tb_present {
    opts.push(("tb", tb))
  }
  if part_present {
    opts.push(("part", part))
  }
  if fixed_present {
    opts.push(("fixed", fixed))
  }
  if metric_present {
    opts.push(("metric", metric))
  }
  if col_present {
    opts.push(("col", col))
  }
  if op_present {
    opts.push(("op", op))
  }
  if thr_present {
    opts.push(("thr", thr))
  }
  if predict_present {
    opts.push(("predict", predict))
  }

  CheckSpec::with_mode(spec, line, mode, opts, codes)
}

///|
/// Parses a `wait(...)` prefix into (inner k=v list, error codes, remaining
/// text). `inner` is `""` when `wait` is not a proper `wait(...)` prefix
/// (no matching close paren).
fn parse_wait(s : String) -> (String, Array[String], String) {
  let lp = s.find("(")
  match lp {
    None => ("", [], s)
    Some(p) =>
      match s.find(")") {
        None => ("", [E_CHECK_PARAM], s)
        Some(rp) =>
          if rp <= p {
            ("", [E_CHECK_PARAM], s)
          } else {
            let inner = s[p + 1:rp]
            let codes : Array[String] = []
            for pair in inner.split(",") {
              let kv = pair.trim().to_owned()
              if kv.is_empty() {
                continue
              }
              let eq = kv.find("=")
              match eq {
                None => codes.push(E_CHECK_PARAM)
                Some(pos) =>
                  if pos == 0 {
                    codes.push(E_CHECK_PARAM)
                  } else {
                    let k = kv[0:pos].trim().to_owned()
                    let v = kv[pos + 1:].trim().to_owned()
                    if (k == "interval" || k == "timeout") && !is_nonneg_int(v) {
                      codes.push(E_CHECK_INT)
                    }
                  }
              }
            }
            let parts : Array[String] = []
            for pair in inner.split(",") {
              let kv = pair.trim().to_owned()
              if !kv.is_empty() {
                parts.push(kv)
              }
            }
            (parts.join(","), codes, s[rp + 1:].trim().to_owned())
          }
      }
  }
}

///|
/// True for a recognized `k=v` option key.
fn is_known_key(k : String) -> Bool {
  let keys : Array[String] = [
    "need", "wait", "expect", "min", "max", "result", "skip", "meta", "rule", "tb",
    "table", "part", "fixed", "metric", "col", "op", "thr", "predict",
    // G2（PLAN_CLIP_FEATURE_GAP_20261223）：PartitionGrowth 依赖就绪门——
    // `growth=<col>` 声明「该依赖表须日增」（clip Checker.CheckMode.PartitionGrowth）。
     "growth",
  ]
  keys.contains(k)
}

///|
/// True when `s` is a non-negative decimal integer (Clip's `isdigit` check,
/// with an explicit leading-digit guard so that `""` is rejected).
pub fn is_nonneg_int(s : String) -> Bool {
  if s.is_empty() {
    return false
  }
  let n = s.length()
  let mut i : Int32 = 0
  while i < n {
    let c = s[i]
    if c < 0x30 || c > 0x39 {
      return false
    }
    i = i + 1
  }
  true
}

///|
/// Looks up an option value by key; returns `None` when absent.
pub fn opt_get(opts : Array[(String, String)], key : String) -> String? {
  for (k, v) in opts {
    if k == key {
      return Some(v)
    }
  }
  None
}

///|
/// True when an option key is present (regardless of its value).
pub fn opt_has(opts : Array[(String, String)], key : String) -> Bool {
  opt_get(opts, key) != None
}

///|
/// True when the spec has any stable parse error code recorded.
pub fn has_error(codes : Array[String]) -> Bool {
  codes.length() > 0
}

///|
/// The first recorded error code, or `""` when there are none.
pub fn first_code(codes : Array[String]) -> String {
  if codes.length() == 0 {
    ""
  } else {
    codes[0]
  }
}

///|
/// Splits `s` on whitespace into non-empty tokens.
///
/// R244: tokens are cut as whole substrings. The old per-character rebuild
/// (`s[i:i + 1]`) split surrogate pairs, so an option value holding a
/// non-BMP character (`--@check need=表😀`) was silently truncated to `表`
/// in `plan.json` (same family as BUG-12/15).
fn split_words(s : String) -> Array[String] {
  let out : Array[String] = []
  let n = s.length()
  let mut start = 0
  let mut i : Int32 = 0
  while i < n {
    let c = s[i]
    if c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D {
      if i > start {
        out.push(s[start:i].to_owned())
      }
      start = i + 1
    }
    i = i + 1
  }
  if n > start {
    out.push(s[start:].to_owned())
  }
  out
}

///|
/// Case-insensitive, identifier-bounded prefix check (`wait` matches
/// `wait(...)` or a bare `wait`, not `waitx`).
fn has_prefix_ci_word(s : String, word : String) -> Bool {
  let m = word.length()
  if s.length() < m {
    return false
  }
  if s[0:m].to_owned().to_lower() != word {
    return false
  }
  if m == s.length() {
    return true
  }
  let c = s[m]
  let is_ident : Bool = (c >= 0x41 && c <= 0x5A) ||
    (c >= 0x61 && c <= 0x7A) ||
    (c >= 0x30 && c <= 0x39) ||
    c == 0x5F
  !is_ident
}
