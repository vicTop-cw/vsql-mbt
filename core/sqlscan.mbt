// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: 共享 SQL 词法边界(R267)。
//
// 一条「数据区间」裁定必须落到**每一个**扫描器(GRAMMAR_NOTES §AB 的同一条
// 教训): 美元引用 / 反引号标识符是数据, 任何把它当 SQL 的扫描器都会静默
// 产出错误结构。此前分析面的 deps 已经认识美元引用(R266), 但语句切分
// (`core/split_statements`)、段内语句块切分(`analyze/split_stmt_blocks`) 与
// 段语句计数(`core/count_top_semis`) 三处各写一份, 于是同一段 SQL 在
// plan(1 条)与累计计数(2 条)里条数不同, lint 的段归属随之漂移。
//
// 本文件是这些边界的**唯一真源**: `dollar_quote_open` / `dollar_quote_end`
// 决定「这是不是一个美元引用」, `scan_sql_line` 是逐行代码扫描器(跨行状态),
// `count_stmt_blocks` 用同一状态机数语句块。

///|
/// PostgreSQL 美元引用开始定界符(含 `$tag$` / `$$`), 起始于 `s[i]` 时返回它。
///
/// 只判**定界符是否合法**(PG 标识符规则: 首字符字母/下划线, 其余标识符
/// 字符), 不要求同处闭合 —— 跨行字面量需要先拿定界符再向后找闭合。
/// `$1` 之类的定位参数、裸 `$` 一律返回 `None`(不是字面量)。
pub fn dollar_quote_open(s : StringView, i : Int32) -> String? {
  let n = s.length()
  if i >= n || s[i] != 0x24 {
    return None
  }
  let mut j = i + 1
  if j < n && s[j] == 0x24 {
    return Some("$$")
  }
  if j >= n {
    return None
  }
  let c0 = s[j]
  let start_ok = (c0 >= 0x41 && c0 <= 0x5A) ||
    (c0 >= 0x61 && c0 <= 0x7A) ||
    c0 == 0x5F
  if !start_ok {
    return None
  }
  while j < n && is_sql_ident_char(s[j]) {
    j = j + 1
  }
  if j >= n || s[j] != 0x24 {
    return None
  }
  Some(s[i:j + 1].to_owned())
}

///|
/// Index just past a PostgreSQL dollar-quoted literal starting at `i`, or
/// `None` when `s[i]` does not open one / the literal is not closed on `s`.
///
/// Forms: `$$ … $$` (empty tag) and `$tag$ … $tag$` where `tag` follows the
/// PG identifier rule — so a positional parameter `$1` or a bare `$` never
/// opens a quote. An unterminated opening delimiter is not a string: the
/// caller keeps treating the `$` as an ordinary character.
pub fn dollar_quote_end(s : StringView, i : Int32) -> Int32? {
  match dollar_quote_open(s, i) {
    None => None
    Some(tag) => {
      let n = s.length()
      let dlen = tag.length()
      let mut k = i + dlen
      while k + dlen <= n {
        let mut m : Int32 = 0
        let mut same = true
        while m < dlen {
          if s[k + m] != s[i + m] {
            same = false
            break
          }
          m = m + 1
        }
        if same {
          return Some(k + dlen)
        }
        k = k + 1
      }
      None
    }
  }
}

///|
/// Lexical state carried across lines by `scan_sql_line`.
pub struct SqlScanState {
  depth : Int32
  squote : Bool
  dquote : Bool
  backtick : Bool
  block : Bool
  /// Opening delimiter of a dollar-quoted literal still open (`""` = none).
  dollar_tag : String
}

///|
pub fn SqlScanState::initial() -> SqlScanState {
  {
    depth: 0,
    squote: false,
    dquote: false,
    backtick: false,
    block: false,
    dollar_tag: "",
  }
}

///|
/// True when every literal / comment is closed and no parenthesis is open.
pub fn SqlScanState::at_top_level(self : SqlScanState) -> Bool {
  self.depth == 0 &&
  !self.squote &&
  !self.dquote &&
  !self.backtick &&
  !self.block &&
  self.dollar_tag.is_empty()
}

///|
/// True when the state is inside a **data region** (a literal / quoted
/// identifier / dollar-quoted body / block comment), regardless of parenthesis
/// depth. A per-line consumer that must not read data as structure asks this
/// about the state *entering* the line: the line then continues a region that
/// started earlier, so none of its text is SQL structure (R273).
pub fn SqlScanState::in_data_region(self : SqlScanState) -> Bool {
  self.squote ||
  self.dquote ||
  self.backtick ||
  self.block ||
  !self.dollar_tag.is_empty()
}

///|
/// Scans one rendered line: returns the **code** part (line / block comments
/// and quoted data removed) plus the updated lexical state.
///
/// Data regions never contribute code: single-quoted literals, double-quoted
/// identifiers, backtick identifiers (`a;b` is one MySQL/Spark name) and
/// PostgreSQL dollar-quoted literals (`$tag$ … $tag$`, `$$ … $$`, which may
/// span lines). Comment markers only count outside them, so `'a--b'`,
/// `"a--b"`, `` `a--b` `` and `$tag$ don't $tag$` keep their text.
///
/// R267: 旧实现只认单/双引号与注释, 美元引用与反引号是盲区; 美元引用体内的
/// 撇号还会翻掉引号状态, 把后面的语句一路并进同一块。
pub fn scan_sql_line(
  line : String,
  st : SqlScanState,
) -> (String, SqlScanState) {
  let sb = StringBuilder()
  let mut depth = st.depth
  let mut sq = st.squote
  let mut dq = st.dquote
  let mut bq = st.backtick
  let mut bc = st.block
  let mut dtag = st.dollar_tag
  let n = line.length()
  let mut i : Int32 = 0
  let mut seg : Int32 = 0
  // 上一行遗留的美元引用: 在找到闭合定界符之前整段都是数据。
  if !dtag.is_empty() {
    match line.find(dtag) {
      Some(p) => {
        i = p + dtag.length()
        seg = i
        dtag = ""
      }
      None => {
        i = n
        seg = n
      }
    }
  }
  while i < n {
    if bc {
      if line[i] == 0x2A && i + 1 < n && line[i + 1] == 0x2F {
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
    } else if bq {
      if c == 0x60 {
        bq = false
      }
    } else if c == 0x27 {
      sq = true
    } else if c == 0x22 {
      dq = true
    } else if c == 0x60 {
      bq = true
    } else if c == 0x24 {
      match dollar_quote_open(line[:], i) {
        Some(tag) => {
          let after = i + tag.length()
          let rest = line[after:n].to_owned()
          match rest.find(tag) {
            Some(rel) => {
              sb.write_stringview(line[seg:i])
              i = after + rel + tag.length()
              seg = i
              continue
            }
            None => {
              sb.write_stringview(line[seg:i])
              dtag = tag
              i = n
              seg = n
              continue
            }
          }
        }
        None => ()
      }
    } else if c == 0x2D && i + 1 < n && line[i + 1] == 0x2D {
      sb.write_stringview(line[seg:i])
      seg = n
      i = n
      continue
    } else if c == 0x2F && i + 1 < n && line[i + 1] == 0x2A {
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
  if !bc && seg < n {
    sb.write_stringview(line[seg:n])
  }
  (
    sb.to_string(),
    {
      depth,
      squote: sq,
      dquote: dq,
      backtick: bq,
      block: bc,
      dollar_tag: dtag,
    },
  )
}

///|
/// Number of statement **blocks** in `lines`, using exactly the boundary
/// rules of `analyze.split_stmt_blocks` (`R267`; that splitter delegates its
/// line scan to `scan_sql_line`, so the two cannot drift again).
///
/// - `;` at parenthesis depth 0 outside every data region / comment ends a
///   statement (the line's **code** must end with it);
/// - a blank line at depth 0 after a statement started ends one too (the
///   semicolon-less template style);
/// - a trailing block without either is counted once when it has text.
///
/// Used for `DocSeg.stmts` on plain SQL segments: lint attributes dependency
/// edges by that count, so it must equal what `extract_deps` sees.
pub fn count_stmt_blocks(lines : Array[String]) -> Int32 {
  let mut st = SqlScanState::initial()
  let mut count : Int32 = 0
  let mut buf_len : Int32 = 0
  let mut started = false
  for l in lines {
    let (code, next) = scan_sql_line(l, st)
    st = next
    let is_blank = l.trim().is_empty()
    if !is_blank {
      started = true
    }
    buf_len = buf_len + 1
    let boundary = st.at_top_level() &&
      (code.trim().has_suffix(";") || (is_blank && started && buf_len > 1))
    if boundary {
      count = count + 1
      buf_len = 0
      started = false
    }
  }
  if buf_len > 0 && started {
    count = count + 1
  }
  count
}

///|
fn is_sql_ident_char(c : UInt16) -> Bool {
  let v = c.to_int()
  v == 95 ||
  (v >= 65 && v <= 90) ||
  (v >= 97 && v <= 122) ||
  (v >= 48 && v <= 57)
}
