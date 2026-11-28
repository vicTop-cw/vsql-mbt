// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: table-level dependency inversion (W2).
//
// Extracts FROM / JOIN reads and INSERT / CREATE write targets from rendered
// SQL text (after `${var}` substitution), plus PARTITION predicates and
// full-table-scan hints. Pure text analysis: no IO, no execution, no dialect.
//
// Pass-through principle: statements that contain none of the recognized
// keywords contribute no dependencies and never an error.

///|
/// One dependency edge: statement label `stmt` reads/writes table `table`.
pub struct DepEdge {
  stmt : String
  table : String
  kind : @core.DepKind
  line : Int32
}

///|
pub fn DepEdge::DepEdge(
  stmt : String,
  table : String,
  kind : @core.DepKind,
  line : Int32,
) -> DepEdge {
  { stmt, table, kind, line, }
}

///|
/// One statement entry in the dependency report.
pub struct DepStmt {
  start_line : Int32
  end_line : Int32
  reads : Array[DepEdge]
  writes : Array[DepEdge]
  partitions : Array[@core.PartitionSpec]
  full_table_scan : Bool
}

///|
pub fn DepStmt::DepStmt(
  start_line : Int32,
  end_line : Int32,
  reads : Array[DepEdge],
  writes : Array[DepEdge],
  partitions : Array[@core.PartitionSpec],
  full_table_scan : Bool,
) -> DepStmt {
  { start_line, end_line, reads, writes, partitions, full_table_scan, }
}

///|
/// The full dependency report for a rendered SQL document.
pub struct DepsReport {
  statements : Array[DepStmt]
  nodes : Array[String]
  edges : Array[DepEdge]
}

///|
pub fn DepsReport::DepsReport(
  statements : Array[DepStmt],
  nodes : Array[String],
  edges : Array[DepEdge],
) -> DepsReport {
  { statements, nodes, edges, }
}

///|
/// Extracts table-level dependencies from rendered SQL text.
///
/// - `FROM` / `JOIN` -> read edges.
/// - `INSERT [OVERWRITE|INTO] [TABLE] <t>` -> write edge (kind `Insert`).
/// - `CREATE TABLE [IF NOT EXISTS] <t>` -> write edge (kind `Create`).
/// - `PARTITION (col='v', ...)` -> partition specs of the write statement.
/// - `full_table_scan` is true when the statement reads a table and its
///   WHERE clause applies no predicate on a partition-like column
///   (`dt`, `ds`, `pt`, or anything ending in `_dt` / `_ds` / `_date` / `_pt`).
pub fn extract_deps(rendered : String) -> DepsReport {
  let lines = split_sql_lines(rendered)
  let blocks = split_stmt_blocks(lines)
  let statements : Array[DepStmt] = []
  for b in blocks {
    // One lowercase per block: every keyword search below runs on `tl`.
    let tl = b.text.to_lower()
    let (reads, writes) = extract_block_deps(b, tl)
    let parts = extract_partition_specs(b.text, tl)
    let fts = has_full_table_scan(tl, reads)
    statements.push(
      DepStmt(b.start_line, b.end_line, reads, writes, parts, fts),
    )
  }
  let (nodes, edges) = flatten_graph(statements)
  DepsReport(statements, nodes, edges)
}

///|
/// Statement label used in reports and graphs, e.g. `S7` for the statement
/// starting at line 7.
pub fn stmt_label(start_line : Int32) -> String {
  "S" + start_line.to_string()
}

///|
/// Renders the report in the compact text form used by the `deps` CLI
/// subcommand and its golden files:
///
/// ```text
/// S7: read dwh.order_items_stg
/// S7: write dwh.order_items (dt='2026-11-28')
/// S7 -> dwh.order_items_stg [read]
/// S7 -> dwh.order_items [write]
/// ```
pub fn render_deps_text(r : DepsReport) -> String {
  let sb = StringBuilder()
  for s in r.statements {
    let label = stmt_label(s.start_line)
    for e in s.reads {
      sb.write_stringview(label + ": read " + e.table + "\n")
    }
    for e in s.writes {
      sb.write_stringview(label + ": write " + e.table)
      if s.partitions.length() > 0 {
        let parts : Array[String] = []
        for p in s.partitions {
          parts.push(p.column + "='" + p.value + "'")
        }
        sb.write_stringview(" (" + join_parts(parts, ", ") + ")")
      }
      sb.write_stringview("\n")
    }
    if s.full_table_scan {
      sb.write_stringview(label + ": full_table_scan\n")
    }
  }
  for e in r.edges {
    sb.write_stringview(
      e.stmt + " -> " + e.table + " [" + kind_name(e.kind) + "]\n",
    )
  }
  sb.to_string()
}

///|
/// Every table the document reads or writes, in first-seen order.
pub fn table_list(r : DepsReport) -> Array[String] {
  r.nodes
}

///|
pub fn kind_name(k : @core.DepKind) -> String {
  match k {
    @core.From => "read"
    @core.Join => "read"
    @core.Insert => "write"
    @core.Create => "write"
  }
}

///|
/// Extracts read/write edges from one statement block. `tl` is the
/// already-lowercased block text (keyword offsets are valid in the original
/// text for ASCII SQL).
fn extract_block_deps(
  b : StmtBlock,
  tl : String,
) -> (Array[DepEdge], Array[DepEdge]) {
  let label = stmt_label(b.start_line)
  let mut reads : Array[DepEdge] = []
  let mut writes : Array[DepEdge] = []

  for (pos, line_in_blk) in find_all_words_in(tl, "from") {
    let tbl = table_token(b.text[pos + 4:])
    if !tbl.is_empty() {
      reads = add_edge(
        reads,
        label,
        tbl,
        @core.DepKind::read(),
        b.start_line + line_in_blk,
      )
    }
  }
  for (pos, line_in_blk) in find_all_words_in(tl, "join") {
    let tbl = table_token(b.text[pos + 4:])
    if !tbl.is_empty() {
      reads = add_edge(
        reads,
        label,
        tbl,
        @core.DepKind::join(),
        b.start_line + line_in_blk,
      )
    }
  }
  match insert_target(b.text, tl) {
    None => ()
    Some((tbl, line_in_blk)) =>
      writes = add_edge(
        writes,
        label,
        tbl,
        @core.DepKind::insert(),
        b.start_line + line_in_blk,
      )
  }
  match create_target(b.text, tl) {
    None => ()
    Some((tbl, line_in_blk)) =>
      writes = add_edge(
        writes,
        label,
        tbl,
        @core.DepKind::create(),
        b.start_line + line_in_blk,
      )
  }
  (reads, writes)
}

///|
/// Appends an edge, deduplicating on (table, kind).
fn add_edge(
  list : Array[DepEdge],
  stmt : String,
  table : String,
  kind : @core.DepKind,
  line : Int32,
) -> Array[DepEdge] {
  for e in list {
    if e.table == table && kind == e.kind {
      return list
    }
  }
  let out = list
  out.push(DepEdge(stmt, table, kind, line))
  out
}

///|
/// Table name of an `INSERT [OVERWRITE|INTO] [TABLE] <t>` statement:
/// (table, 0-based line in the block of the INSERT keyword).
fn insert_target(text : String, tl : String) -> (String, Int32)? {
  match find_word_in(tl, "insert") {
    None => None
    Some((pos, line_in_blk)) => {
      let rest = skip_optional_kws(text[pos + 6:], [
        "OVERWRITE", "INTO", "TABLE",
      ])
      let tbl = table_token(rest)
      if tbl.is_empty() {
        None
      } else {
        Some((tbl, line_in_blk))
      }
    }
  }
}

///|
/// Table name of a `CREATE TABLE [IF NOT EXISTS] <t>` statement.
fn create_target(text : String, tl : String) -> (String, Int32)? {
  match find_word_in(tl, "create") {
    None => None
    Some((pos, line_in_blk)) => {
      let rest = skip_optional_kws(text[pos + 6:], [
        "TABLE", "OR", "REPLACE", "IF", "NOT", "EXISTS",
      ])
      let tbl = table_token(rest)
      if tbl.is_empty() {
        None
      } else {
        Some((tbl, line_in_blk))
      }
    }
  }
}

///|
/// Repeatedly strips leading `keyword` occurrences (case-insensitive,
/// identifier-bounded) together with the whitespace around them.
fn skip_optional_kws(s : StringView, kws : Array[String]) -> StringView {
  let mut cur : StringView = skip_ws(s)
  let mut rounds : Int32 = 0
  while rounds < 8 {
    rounds = rounds + 1
    let mut changed = false
    for kw in kws {
      if has_prefix_ci_word(cur, kw) {
        cur = skip_ws(cur[kw.length():])
        changed = true
      }
    }
    if !changed {
      return cur
    }
  }
  cur
}

///|
/// A `PARTITION (col='v', ...)` clause: each (column, value) pair. Values
/// are read from the original (case-preserved) text at offsets found in the
/// lowered text.
fn extract_partition_specs(
  text : String,
  tl : String,
) -> Array[@core.PartitionSpec] {
  let out : Array[@core.PartitionSpec] = []
  for (pos, _line) in find_all_words_in(tl, "partition") {
    let after = skip_ws(text[pos + 9:])
    let lp = after.find("(")
    match lp {
      None => ()
      Some(p) => {
        let paren_abs = pos + 9 + (text[pos + 9:].length() - after.length()) + p
        let inner = until_close(text, paren_abs)
        for pair in inner.split(",") {
          let kv = pair.trim().to_owned()
          if kv.is_empty() {
            continue
          }
          match kv.find("=") {
            None => ()
            Some(e) => {
              let col = kv[0:e].trim().to_owned()
              let val = strip_quotes(kv[e + 1:].trim().to_owned())
              if col.is_empty() {
                continue
              }
              out.push(@core.PartitionSpec(col, val))
            }
          }
        }
      }
    }
  }
  out
}

///|
/// Text between the opening paren at `open_pos` and its matching close.
fn until_close(text : String, open_pos : Int32) -> StringView {
  let mut depth : Int32 = 0
  let mut i : Int32 = open_pos
  let n = text.length()
  while i < n {
    let c = text[i]
    if c == 0x28 {
      depth = depth + 1
    } else if c == 0x29 {
      depth = depth - 1
      if depth == 0 {
        return text[open_pos + 1:i]
      }
    }
    i = i + 1
  }
  text[open_pos + 1:]
}

///|
/// True when the statement reads a table and its WHERE clause applies no
/// predicate on a partition-like column. `tl` is the lowered block text.
fn has_full_table_scan(tl : String, reads : Array[DepEdge]) -> Bool {
  if reads.length() == 0 {
    return false
  }
  match find_word_in(tl, "where") {
    None => true
    Some((p, _)) => !has_partition_predicate(tl[p:])
  }
}

///|
/// True when the (lowercased) WHERE-clause text predicates a partition-like
/// column (`col = / < / > / <= / >= / <> / IN / BETWEEN`).
fn has_partition_predicate(where_text : StringView) -> Bool {
  let n = where_text.length()
  let mut i : Int32 = 0
  while i < n {
    if is_ident_char(where_text[i]) {
      let s = i
      let mut j : Int32 = i
      while j < n && is_ident_char(where_text[j]) {
        j = j + 1
      }
      let word = where_text[s:j].to_owned()
      if is_partition_like(word) {
        let rest = skip_ws(where_text[j:])
        if !rest.is_empty() {
          let c = rest[0]
          if c == 0x3D || c == 0x3C || c == 0x3E || c == 0x21 {
            return true
          }
          if has_prefix_ci_word(rest, "IN") ||
            has_prefix_ci_word(rest, "BETWEEN") {
            return true
          }
        }
      }
      i = j
    } else {
      i = i + 1
    }
  }
  false
}

///|
/// True for partition-like column names (already lowercased): `dt`, `ds`,
/// `pt`, or anything ending in `_dt` / `_ds` / `_date` / `_pt`.
fn is_partition_like(col : String) -> Bool {
  col == "dt" ||
  col == "ds" ||
  col == "pt" ||
  col.has_suffix("_dt") ||
  col.has_suffix("_ds") ||
  col.has_suffix("_date") ||
  col.has_suffix("_pt")
}

///|
/// Table identifier immediately after leading whitespace: allows dots,
/// underscores and backtick quoting; backticks are stripped; a leading `(`
/// (subquery) yields "".
fn table_token(s : StringView) -> String {
  let t = skip_ws(s)
  if t.is_empty() || t[0] == 0x28 {
    return ""
  }
  let n = t.length()
  let mut i : Int32 = 0
  while i < n {
    let c = t[i]
    if is_tbl_char(c) {
      i = i + 1
    } else {
      break
    }
  }
  strip_backticks(t[0:i].to_owned())
}

///|
fn is_tbl_char(c : UInt16) -> Bool {
  (c >= 0x41 && c <= 0x5A) ||
  (c >= 0x61 && c <= 0x7A) ||
  (c >= 0x30 && c <= 0x39) ||
  c == 0x5F ||
  c == 0x2E ||
  c == 0x60
}

///|
/// Removes backtick quoting characters.
fn strip_backticks(s : String) -> String {
  let out = StringBuilder()
  let n = s.length()
  let mut i : Int32 = 0
  while i < n {
    let c = s[i]
    if c != 0x60 {
      out.write_stringview(s[i:i + 1])
    }
    i = i + 1
  }
  out.to_string()
}

///|
/// Strips one matching pair of single quotes.
fn strip_quotes(s : String) -> String {
  let n = s.length()
  if n >= 2 && s[0] == 0x27 && s[n - 1] == 0x27 {
    s[1:n - 1].to_owned()
  } else {
    s
  }
}

///|
/// Collects unique tables and edges (in first-seen order) across statements.
fn flatten_graph(
  statements : Array[DepStmt],
) -> (Array[String], Array[DepEdge]) {
  let mut nodes : Array[String] = []
  let mut edges : Array[DepEdge] = []
  for s in statements {
    for e in s.reads {
      nodes = add_node(nodes, e.table)
      edges = add_edge(edges, e.stmt, e.table, e.kind, e.line)
    }
    for e in s.writes {
      nodes = add_node(nodes, e.table)
      edges = add_edge(edges, e.stmt, e.table, e.kind, e.line)
    }
  }
  (nodes, edges)
}

///|
fn add_node(list : Array[String], n : String) -> Array[String] {
  for x in list {
    if x == n {
      return list
    }
  }
  let out = list
  out.push(n)
  out
}

///|
/// First case-insensitive word match (identifier-bounded):
/// returns (char offset of the word, 0-based line in the block).
fn find_word(text : String, word : String) -> (Int32, Int32)? {
  let all = find_all_words(text, word)
  if all.length() == 0 {
    None
  } else {
    Some(all[0])
  }
}

///|
/// All case-insensitive word matches (identifier-bounded).
fn find_all_words(text : String, word : String) -> Array[(Int32, Int32)] {
  let tl = text.to_lower()
  find_all_words_in(tl, word.to_lower())
}

///|
/// First word match in already-lowercased text (`word` lowercase).
fn find_word_in(tl : String, word : String) -> (Int32, Int32)? {
  let all = find_all_words_in(tl, word)
  if all.length() == 0 {
    None
  } else {
    Some(all[0])
  }
}

///|
/// All identifier-bounded word matches in already-lowercased text (both
/// `tl` and `word` lowercase). Single O(n) character scan with inline line
/// tracking — no per-match re-scans or re-lowercasing.
fn find_all_words_in(tl : String, word : String) -> Array[(Int32, Int32)] {
  let out : Array[(Int32, Int32)] = []
  let m = word.length()
  let n = tl.length()
  if m == 0 || n < m {
    return out
  }
  let first = word[0]
  let mut line : Int32 = 0
  let mut i : Int32 = 0
  while i + m <= n {
    let c = tl[i]
    if c == 0x0A {
      line = line + 1
      i = i + 1
      continue
    }
    if c == first && word_at(tl, i, word) {
      let prev_ok = i == 0 || !is_ident_char(tl[i - 1])
      let next_ok = i + m == n || !is_ident_char(tl[i + m])
      if prev_ok && next_ok {
        out.push((i, line))
        i = i + m
        continue
      }
    }
    i = i + 1
  }
  out
}

///|
/// True when `word` occurs in `tl` starting at offset `i`.
fn word_at(tl : String, i : Int32, word : String) -> Bool {
  let m = word.length()
  let mut k : Int32 = 0
  while k < m {
    if tl[i + k] != word[k] {
      return false
    }
    k = k + 1
  }
  true
}

///|
/// Skips leading whitespace (spaces/tabs/newlines), returns the remainder.
fn skip_ws(s : StringView) -> StringView {
  let mut i : Int32 = 0
  let n = s.length()
  while i < n {
    let c = s[i]
    if c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D {
      i = i + 1
    } else {
      break
    }
  }
  s[i:]
}

///|
/// Case-insensitive identifier-bounded prefix check.
fn has_prefix_ci_word(s : StringView, word : String) -> Bool {
  let m = word.length()
  if s.length() < m {
    return false
  }
  if s[0:m].to_owned().to_lower() != word.to_lower() {
    return false
  }
  if m == s.length() {
    return true
  }
  let c = s[m]
  !(is_ident_char(c) || c == 0x2E)
}

///|
fn is_ident_char(c : UInt16) -> Bool {
  (c >= 0x41 && c <= 0x5A) ||
  (c >= 0x61 && c <= 0x7A) ||
  (c >= 0x30 && c <= 0x39) ||
  c == 0x5F
}

///|
fn join_parts(parts : Array[String], sep : String) -> String {
  let sb = StringBuilder()
  let mut first = true
  for p in parts {
    if !first {
      sb.write_stringview(sep)
    }
    sb.write_stringview(p)
    first = false
  }
  sb.to_string()
}
