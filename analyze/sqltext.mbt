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
///
/// R268: `count_lines` is the authority on how many lines the text has (a
/// trailing newline does not add one). The old guard compared
/// `i + 1 == count_lines(text)`, which never matched, so every rendered text
/// ending in `\n` gained a phantom empty last line — the trailing statement's
/// `end_line` (and any per-line pass) pointed one line past the real end.
pub fn split_sql_lines(text : String) -> Array[SqlLine] {
  let out : Array[SqlLine] = []
  if text.is_empty() {
    return out
  }
  let total = count_lines(text)
  let parts = text.split("\n")
  let mut i : Int32 = 0
  for v in parts {
    if i >= total {
      break
    }
    out.push(SqlLine(i + 1, v.to_owned()))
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
  let mut st : @core.SqlScanState = @core.SqlScanState::initial()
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
    //
    // R267: the scan itself is `@core.scan_sql_line` — the SAME lexer the
    // segment-level statement counter (`@core.count_stmt_blocks`) and the
    // dialect rewrite splitter (`@core.split_statements`) use, so a
    // dollar-quoted literal or a backtick identifier can never be counted as
    // one thing here and another there.
    let (code, next) = @core.scan_sql_line(l.text, st)
    st = next
    let mut boundary = false
    if in_region && closes_region {
      // 区块终结行(`--}` / `--@endloop`,可内联在行尾)本身就是边界。
      in_region = false
      boundary = true
    } else if !in_region {
      // R246: `;` inside an open literal (`'a;` continued on the next line) is
      // not a terminator, and a blank line inside one is not a separator.
      boundary = st.at_top_level() &&
        (
          code.trim().has_suffix(";") ||
          (is_blank && start > 0 && buf.length() > 1)
        )
    }
    if boundary {
      let text = join_lines(buf)
      // 无 SQL 的块不是语句:纯注解块(`--}` / `--@endloop` / 单独成段的
      // `--@check`·`--@depgate` 组)与纯注释块都丢弃,免得 plan.json /
      // plan.db / deps 出现幽灵节点(R282:旧判据恒为 false,守卫从未生效)。
      if !text.trim().is_empty() && !is_sql_free(text) {
        out.push(StmtBlock(start, l.line, text))
      }
      buf = []
      start = -1
      st = @core.SqlScanState::initial()
    }
  }
  let tail = join_lines(buf)
  if !tail.trim().is_empty() && !is_sql_free(tail) {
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
/// True when the block carries **no SQL**: every non-blank line is either a
/// vsql directive (`--@xxx …`, `--}` / `--@endloop`) or comment text (a `--`
/// line comment / the body of a `/* … */` block comment). Nothing in such a
/// block can be executed, so it must not become a plan statement node.
///
/// R282: two defects closed here.
/// (a) The old `is_directive_only` ended with `!seen`, which is `true` **only
/// for empty text** — and both call sites already reject empty text, so the
/// guard never fired. A `--@check` / `--@depgate` group separated from its SQL
/// by a blank line therefore became its own `plan.statements[]` node
/// (`"text": "--@check rowcount >= 1\n--@depgate need=ods.dim"`, `deps: []`) —
/// exactly the ghost node the call site says it drops. A dangling `--}` /
/// `--@endloop` block had the same fate.
/// (b) A plain comment block had the same fate for a different reason: the old
/// predicate only recognised `--@` lines, so `-- a note` + blank line + SQL put
/// a comment-only "statement" into plan.json / plan.db / deps.
fn is_sql_free(text : String) -> Bool {
  let mut st : @core.SqlScanState = @core.SqlScanState::initial()
  for line in text.split("\n") {
    let t = line.trim().to_owned()
    if t.is_empty() {
      continue
    }
    if t.has_prefix("--@") || t.has_suffix("--}") || t.has_prefix("--@endloop") {
      // 注解行是语义行,不是注释:里面可能带真 SQL(`--@block b { SET x=1; --}`),
      // 所以必须走 is_directive_line 判定,不能按注释吞掉(BUG-8 口径)。
      if !is_directive_line(t) {
        return false
      }
      continue
    }
    // 普通行:同一 lexer 剥 `--` 行注释与 `/* */` 块注释,剩余无代码即非 SQL。
    let (code, next) = @core.scan_sql_line(line.to_owned(), st)
    st = next
    if !code.trim().is_empty() {
      return false
    }
  }
  true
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
