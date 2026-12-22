// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: W2 statement splitter (§4 — 段内顶层 `;` 切出的多语句
// 属同一节点、执行期顺序跑).

///|
/// Splits rendered SQL into statements at top-level `;` (§4).
///
/// - Single-quoted strings (including the `''` escaped quote) never
///   contribute a split point.
/// - Double-quoted identifiers (including the `""` escaped quote) never
///   contribute a split point — PostgreSQL/Spark identifiers may legally
///   contain `;` (`SELECT "a;b"`), and splitting inside one corrupted the
///   dialect rewrite output (R255).
/// - `--` line comments never contribute a split point (the scan stops
///   at the end of the line; the newline itself is kept).
/// - `/* ... */` block comments (which may span lines) never contribute a
///   split point (R255: `/* keep ; inside */ SELECT 2;` used to be split
///   into two statements).
/// - Backtick identifiers (`MySQL`/`Spark` `` `a;b` ``) never contribute a
///   split point (R267).
/// - PostgreSQL dollar-quoted literals (`$$ … $$` / `$tag$ … $tag$`, may span
///   lines) never contribute a split point (R267): splitting inside a
///   function body corrupted the dialect rewrite output. `$1` positional
///   parameters and a bare `$` are not literals (see `dollar_quote_end`).
/// - Each statement keeps its original text including the trailing `;`,
///   trimmed; empty segments are dropped.
///
/// Pure function: no IO, no execution (R1).
pub fn split_statements(text : String) -> Array[String] {
  let raw : Array[String] = []
  let n = text.length()
  let mut start = 0
  let mut in_str = false
  let mut in_ident = false
  let mut in_backtick = false
  let mut in_block = false
  let mut i = 0
  while i < n {
    let c = text[i].to_int()
    if in_block {
      // 块注释可跨行:内部的 `;`/引号一律不参与切分。
      if c == 0x2A && i + 1 < n && text[i + 1].to_int() == 0x2F {
        in_block = false
        i = i + 2
        continue
      }
    } else if in_ident {
      if c == 0x22 {
        // "" 转义双引号:跳过一对。
        if i + 1 < n && text[i + 1].to_int() == 0x22 {
          i = i + 2
          continue
        }
        in_ident = false
      }
    } else if in_str {
      if c == 0x27 {
        // '' 转义引号:跳过一对。
        if i + 1 < n && text[i + 1].to_int() == 0x27 {
          i = i + 2
          continue
        }
        in_str = false
      }
    } else if in_backtick {
      if c == 0x60 {
        in_backtick = false
      }
    } else if c == 0x27 {
      in_str = true
    } else if c == 0x22 {
      in_ident = true
    } else if c == 0x60 {
      in_backtick = true
    } else if c == 0x24 {
      // 美元引用整体是数据:区间内的 `;` 不切分(R267)。
      match dollar_quote_end(text[:], i) {
        Some(end) => {
          i = end
          continue
        }
        None => ()
      }
    } else if c == 0x2F && i + 1 < n && text[i + 1].to_int() == 0x2A {
      in_block = true
      i = i + 2
      continue
    } else if c == 0x2D && i + 1 < n && text[i + 1].to_int() == 0x2D {
      // -- 行注释:内部分号不切,扫描至换行(换行符下一轮正常处理)。
      while i < n && text[i].to_int() != 0x0A {
        i = i + 1
      }
      continue
    } else if c == 0x3B {
      raw.push(text[start:i + 1].to_owned())
      start = i + 1
    }
    i = i + 1
  }
  if start < n {
    raw.push(text[start:n].to_owned())
  }
  let res : Array[String] = []
  for s in raw {
    let t = s.trim().to_owned()
    // 仅由分号组成的空语句剔除(如 "  ;"):剥尾分号后判空。
    let mut body = t
    while body.has_suffix(";") {
      body = body[0:body.length() - 1].to_owned()
    }
    if !body.trim().to_owned().is_empty() {
      res.push(t)
    }
  }
  res
}
