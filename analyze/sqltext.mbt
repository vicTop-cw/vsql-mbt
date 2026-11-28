// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: rendered-SQL line text helpers shared by deps / lint.

///|
/// One rendered line of rendered SQL text (1-based line numbers).
pub struct SqlLine {
  line : Int32
  text : String
}

///|
pub fn SqlLine::SqlLine(line : Int32, text : String) -> SqlLine {
  { line, text, }
}

///|
/// Splits rendered SQL into 1-based numbered lines.
pub fn split_sql_lines(text : String) -> Array[SqlLine] {
  let ends_nl = text.has_suffix("\n")
  let parts = text.split("\n")
  let out : Array[SqlLine] = []
  let mut i : Int32 = 0
  for v in parts {
    let s = v.to_owned()
    if ends_nl && s.is_empty() && i + 1 == count_lines(text) {
      i = i + 1
      continue
    }
    out.push(SqlLine(i + 1, s))
    i = i + 1
  }
  out
}

///|
/// Number of lines as a human counts them (a trailing newline does not add one).
fn count_lines(text : String) -> Int32 {
  if text.is_empty() {
    0
  } else {
    let parts = text.split("\n")
    let mut n : Int32 = 0
    for _ in parts {
      n = n + 1
    }
    if text.has_suffix("\n") {
      n - 1
    } else {
      n
    }
  }
}

///|
/// One statement block: its start/end line range and its full text.
pub struct StmtBlock {
  start_line : Int32
  end_line : Int32
  text : String
}

///|
pub fn StmtBlock::StmtBlock(
  start_line : Int32,
  end_line : Int32,
  text : String,
) -> StmtBlock {
  { start_line, end_line, text, }
}

///|
/// Splits rendered SQL into statement blocks (1-based line ranges).
///
/// Boundaries: a `;` at parenthesis depth 0, or a blank line at depth 0
/// (the common separator for semicolon-less templates). Quote and paren
/// state are tracked per line so `(` inside a quoted string or a blank
/// line inside a subquery does not split. A trailing block with no
/// terminator is kept.
pub fn split_stmt_blocks(lines : Array[SqlLine]) -> Array[StmtBlock] {
  let out : Array[StmtBlock] = []
  let mut buf : Array[String] = []
  let mut start : Int32 = -1
  let mut depth : Int32 = 0
  let mut in_squote : Bool = false
  for l in lines {
    let is_blank = l.text.trim().is_empty()
    if start < 0 && !is_blank {
      start = l.line
    }
    buf.push(l.text)
    let (d, sq) = scan_line_state(l.text, depth, in_squote)
    depth = d
    in_squote = sq
    let boundary = depth == 0 &&
      (l.text.has_suffix(";") || (is_blank && start > 0 && buf.length() > 1))
    if boundary {
      let text = join_lines(buf)
      if !text.trim().is_empty() {
        out.push(StmtBlock(start, l.line, text))
      }
      buf = []
      start = -1
      depth = 0
      in_squote = false
    }
  }
  let tail = join_lines(buf)
  if !tail.trim().is_empty() {
    out.push(StmtBlock(start, lines[lines.length() - 1].line, tail))
  }
  out
}

///|
/// Walks one line updating paren depth and single-quote state.
fn scan_line_state(
  line : String,
  depth_in : Int32,
  squote_in : Bool,
) -> (Int32, Bool) {
  let mut depth = depth_in
  let mut in_q = squote_in
  let n = line.length()
  let mut i : Int32 = 0
  while i < n {
    let c = line[i]
    if in_q {
      if c == 0x27 {
        in_q = false
      }
    } else if c == 0x27 {
      in_q = true
    } else if c == 0x28 {
      depth = depth + 1
    } else if c == 0x29 {
      depth = depth - 1
    }
    i = i + 1
  }
  (depth, in_q)
}

///|
fn join_lines(lines : Array[String]) -> String {
  let sb = StringBuilder()
  let mut first = true
  for l in lines {
    if !first {
      sb.write_stringview("\n")
    }
    sb.write_stringview(l)
    first = false
  }
  sb.to_string()
}
