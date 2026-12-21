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
/// Boundaries: a `;` at parenthesis depth 0 outside a single-quoted literal,
/// or a blank line at depth 0 (the common separator for semicolon-less
/// templates). Quote and paren state are tracked per line so `(` inside a
/// quoted string or a blank line inside a subquery does not split. A trailing
/// block with no terminator is kept.
///
/// R246: boundary detection sees the line's **code** (the `--` line comment
/// stripped, quote-aware). Two silent failures came from taking the raw line:
/// `SELECT 1; -- note` never ended in `;` (merged with the next statement),
/// and an apostrophe in a comment (`-- don't`) flipped the quote state for
/// every following line (statements merged or split at the wrong place).
pub fn split_stmt_blocks(lines : Array[SqlLine]) -> Array[StmtBlock] {
  let out : Array[StmtBlock] = []
  let mut buf : Array[String] = []
  let mut start : Int32 = -1
  let mut depth : Int32 = 0
  let mut in_squote : Bool = false
  let mut in_dquote : Bool = false
  let mut in_block_comment : Bool = false
  // v2 工程级构件(R3):`--@block … { … --}` 与 `--@loop … { … --}` /
  // `--@loop … --@endloop` 区块是**单节点**(AGENTS §4「--@block 多语句
  // 合并单节点」),体内顶层 `;` 与空行不切分,区间末行即区块边界。
  let mut in_region = false
  for l in lines {
    let t = l.text.trim().to_owned()
    let is_blank = t.is_empty()
    let opens_region = region_opens(t)
    let closes_region = region_closes(t)
    if opens_region && !in_region {
      in_region = true
    }
    if start < 0 && !is_blank {
      start = l.line
    }
    buf.push(l.text)
    // Boundary decisions use the code part only (R246): a trailing `-- note`
    // must not hide the terminating `;`, and its text must not leak quote
    // state into the next line either.
    //
    // R254: the code scan also tracks double-quoted identifiers and
    // `/* … */` block comments, so neither can flip the state.
    let (code, d, sq, dq, bc) = scan_line(
      l.text,
      depth,
      in_squote,
      in_dquote,
      in_block_comment,
    )
    depth = d
    in_squote = sq
    in_dquote = dq
    in_block_comment = bc
    let mut boundary = false
    if in_region && closes_region {
      // 区块终结行(`--}` / `--@endloop`,可内联在行尾)本身就是边界。
      in_region = false
      boundary = true
    } else if !in_region {
      // R246: `;` inside an open literal (`'a;` continued on the next line) is
      // not a terminator, and a blank line inside one is not a separator.
      boundary = depth == 0 &&
        !sq &&
        !dq &&
        !bc &&
        (
          code.trim().has_suffix(";") ||
          (is_blank && start > 0 && buf.length() > 1)
        )
    }
    if boundary {
      let text = join_lines(buf)
      // 纯注解块(`--}` / `--@endloop` / `--@xxx` 单独成段)不是 SQL 语句:
      // 丢弃,免得 plan.json / deps 出现幽灵节点(BUG: 区块终结行被当语句)。
      if !text.trim().is_empty() && !is_directive_only(text) {
        out.push(StmtBlock(start, l.line, text))
      }
      buf = []
      start = -1
      depth = 0
      in_squote = false
    }
  }
  let tail = join_lines(buf)
  if !tail.trim().is_empty() && !is_directive_only(tail) {
    out.push(StmtBlock(start, lines[lines.length() - 1].line, tail))
  }
  out
}

///|
/// True when the (trimmed) line opens a v2 region that must stay one node:
/// `--@block <name> {`, `--@loop <name> in a..b {` (brace form) and the
/// legacy `--@loop …` / `--@loop(<var>)` forms closed by `--@endloop`.
fn region_opens(t : String) -> Bool {
  if t.has_prefix("--@block") {
    // 块式形态带 `{`(含 `--@block b { ... --}` 单行形态)。
    return t.contains("{")
  }
  if t.has_prefix("--@var") {
    // R249: only the BLOCK form opens a region, and the block form is
    // `--@var { … --}` — the brace sits right after the marker. The old
    // `t.contains("{")` treated a line-form `--@var` whose *value* carries a
    // brace (`--@var payload {"a":1}`, or a mistyped legacy `--@var: …`) as a
    // region opener, so no `;` in the rest of the file split any more: every
    // following statement silently merged into one plan node.
    let rest = t[6:].trim_start()
    return rest.has_prefix("{")
  }
  t.has_prefix("--@loop")
}

///|
/// True when the (trimmed) line terminates one region: the unified `--}`
/// terminator (may sit at the end of a SQL line) or the legacy `--@endloop`.
fn region_closes(t : String) -> Bool {
  t.has_suffix("--}") || t.has_prefix("--@endloop")
}

///|
/// True when every non-blank line of the block is a vsql directive
/// (`--@xxx …`, `--}`, `--@endloop`) — i.e. the block carries no SQL.
fn is_directive_only(text : String) -> Bool {
  let mut seen = false
  for line in text.split("\n") {
    let t = line.trim().to_owned()
    if t.is_empty() {
      continue
    }
    seen = true
    if !is_directive_line(t) {
      return false
    }
  }
  !seen
}

///|
/// True when one (trimmed) line carries no SQL. A line may end with the
/// unified terminator `--}` yet still hold SQL before it
/// (`--@block b { SET x=1; --}` / `SELECT 1 --}`), so strip the terminator
/// first and only then classify the remainder. `--@var` stays a directive
/// even in block form: its body is `<-` expressions, never SQL.
fn is_directive_line(t : String) -> Bool {
  let mut body = t
  if body.has_suffix("--}") {
    let head = body[0:body.length() - 3].trim().to_owned()
    if head.is_empty() {
      return true
    }
    body = head
  }
  if body.has_prefix("--@var") {
    return true
  }
  if body.has_prefix("--@") {
    // 单行区块头 `--@block b { …` / `--@loop i in 1..2 { …`: `{` 之后若还有
    // 非空文本,那就是 SQL,不能按纯注解丢弃(BUG: 单行 block 的 SQL 被吞)。
    match body.find("{") {
      Some(open) => return body[open + 1:].trim().is_empty()
      None => return true
    }
  }
  false
}

///|
/// Scans one rendered line: returns the **code** part (line / block comments
/// removed) plus the updated paren-depth, quote and block-comment state.
///
/// Comment markers only count outside a quoted literal or a block comment:
/// `'a--b'` keeps its dashes, `"a--b"` (a quoted identifier) keeps its dashes,
/// and `/* don't */` neither starts a `--` comment nor flips the quote state.
///
/// R254: the R246 version stripped only `--` comments while tracking only
/// single quotes. A quoted identifier holding `--` or a block comment holding
/// an apostrophe therefore corrupted the state and silently merged the
/// following statements — plan nodes and table deps were polluted with no
/// diagnostic.
fn scan_line(
  line : String,
  depth_in : Int32,
  squote_in : Bool,
  dquote_in : Bool,
  block_in : Bool,
) -> (String, Int32, Bool, Bool, Bool) {
  let sb = StringBuilder()
  let mut depth = depth_in
  let mut sq = squote_in
  let mut dq = dquote_in
  let mut bc = block_in
  let n = line.length()
  let mut i : Int32 = 0
  // Start of the pending run of code characters (everything before it has
  // either been copied or is comment text).
  let mut seg : Int32 = 0
  while i < n {
    if bc {
      if line[i] == 0x2A && i + 1 < n && line[i + 1] == 0x2F { // `*/`
        bc = false
        i = i + 2
        seg = i
        continue
      }
      i = i + 1
      continue
    }
    let c = line[i]
    if sq {
      if c == 0x27 {
        sq = false
      }
    } else if dq {
      if c == 0x22 {
        dq = false
      }
    } else if c == 0x27 {
      sq = true
    } else if c == 0x22 {
      dq = true
    } else if c == 0x2D && i + 1 < n && line[i + 1] == 0x2D { // `--`
      sb.write_stringview(line[seg:i])
      seg = n
      i = n
      continue
    } else if c == 0x2F && i + 1 < n && line[i + 1] == 0x2A { // `/*`
      sb.write_stringview(line[seg:i])
      bc = true
      i = i + 2
      seg = i
      continue
    } else if c == 0x28 {
      depth = depth + 1
    } else if c == 0x29 {
      depth = depth - 1
    }
    i = i + 1
  }
  // A still-open block comment must not leak into the code; otherwise append
  // the tail run.
  if !bc && seg < n {
    sb.write_stringview(line[seg:n])
  }
  (sb.to_string(), depth, sq, dq, bc)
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
