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
  /// G1（PLAN_CLIP_FEATURE_GAP_20261223）：动态表名占位清单——`{X}`/`${X}` 形态的
  /// FROM/JOIN 表名（渲染前是占位符，deps 无法解析真实表）。clip vkit SqlParser
  /// 标 `dynamic=true` 不猜；本仓口径：这些位**不进 reads**（避免幽灵边），单独
  /// 收集供 lint 报 W_DYNAMIC_TABLE（依赖图可能漏边，提示人工核对）。
  dynamic_reads : Array[String]
}

///|
pub fn DepStmt::DepStmt(
  start_line : Int32,
  end_line : Int32,
  reads : Array[DepEdge],
  writes : Array[DepEdge],
  partitions : Array[@core.PartitionSpec],
  full_table_scan : Bool,
  dynamic_reads : Array[String],
) -> DepStmt {
  {
    start_line,
    end_line,
    reads,
    writes,
    partitions,
    full_table_scan,
    dynamic_reads,
  }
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
/// - `UPDATE <t>`, `DELETE FROM <t>`, `MERGE INTO <t>` -> write edges
///   (kinds `Update` / `Delete` / `Merge`, R256); `MERGE ... USING <s>`
///   also yields a read edge to `<s>`.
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
    let (reads, writes, dyn_reads) = extract_block_deps(b, tl)
    let parts = extract_partition_specs(b.text, tl)
    let fts = has_full_table_scan(tl, reads)
    statements.push(
      DepStmt(b.start_line, b.end_line, reads, writes, parts, fts, dyn_reads),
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
    // G1：动态表名占位——`{X}`/`${X}` 渲染前无法解析真实表，点名供人工核对
    // （不进 reads 避免幽灵边；lint 据此报 W_DYNAMIC_TABLE）。
    for d in s.dynamic_reads {
      sb.write_stringview(label + ": dynamic_table " + d + "\n")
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
    @core.Update => "write"
    @core.Delete => "write"
    @core.Merge => "write"
  }
}

///|
/// Extracts read/write edges from one statement block. `tl` is the
/// already-lowercased block text (keyword offsets are valid in the original
/// text for ASCII SQL).
fn extract_block_deps(
  b : StmtBlock,
  tl : String,
) -> (Array[DepEdge], Array[DepEdge], Array[String]) {
  let label = stmt_label(b.start_line)
  let mut reads : Array[DepEdge] = []
  let mut writes : Array[DepEdge] = []
  // G1：动态表名占位（{X}/${X}）——不进 reads，单独收集。
  let mut dynamic_reads : Array[String] = []
  // R255: a CTE alias is not a table. `WITH c AS (...) SELECT * FROM c`
  // reported a phantom read edge to `c` (and a bogus `c` node/lineage).
  let ctes = cte_names(tl)
  // R256: `DELETE FROM t` is a WRITE, not a read. Its `FROM` token must not
  // become a read edge, so the target is resolved first and the matching
  // `from` hit is suppressed below.
  let del = delete_target(b.text, tl)
  let del_tbl = match del {
    Some((t, _)) => t
    None => ""
  }

  for (pos, line_in_blk) in find_all_words_in(tl, "from") {
    // R279: a FROM clause is a LIST of table references, not "the token right
    // after the keyword". `walk_from_clause` enumerates the whole list —
    // comma-separated items, `JOIN <item>` chains, and parenthesized table
    // references — so every source table becomes a read edge.
    //
    // G1/R275：动态表名占位探测——`FROM {X}` / `FROM ${X}` / `FROM dwd.t_${X}`
    // 渲染前都不是真实表，进 reads 就是幽灵边。判据见
    // `dynamic_placeholder_of`（整段表表达式，前缀与内嵌同一口径），由 walker
    // 在每个 item 位置调用。
    let items : Array[(String, Int32, Bool)] = []
    let dyns : Array[String] = []
    walk_from_clause(b.text, pos + 4, 0, items, dyns)
    for d in dyns {
      dynamic_reads = add_unique_str(dynamic_reads, d)
    }
    for (tbl, _, via_join) in items {
      if !tbl.is_empty() && !is_cte_name(tbl, ctes) && tbl != del_tbl {
        let kind = if via_join {
          @core.DepKind::join()
        } else {
          @core.DepKind::read()
        }
        reads = add_edge(reads, label, tbl, kind, b.start_line + line_in_blk)
      }
    }
  }
  for (pos, line_in_blk) in find_all_words_in(tl, "join") {
    // R280: `JOIN <item>` goes through the SAME item reader as the FROM list.
    //
    // `walk_from_clause` stops at `ON` / `USING` (`is_from_clause_stop`), so
    // joins written *after* the first `ON` are only reached from here — but
    // this loop used to read one raw `table_token`, which is exactly the
    // reader R279 replaced. That resurrected the whole phantom-edge family on
    // the JOIN path only: `FROM a CROSS JOIN UNNEST(arr)`, `JOIN EXPLODE(arr)`,
    // `JOIN TABLE(flatten(...))` and `JOIN LATERAL (SELECT …)` each produced a
    // `read UNNEST` / `read EXPLODE` / `read TABLE` / `read LATERAL` edge — a
    // phantom DAG node in `graph`, a bogus `W_UNCOVERED_DEP` in `lint`, and a
    // table that does not exist in every downstream consumer of deps. The
    // FROM path was clean (R279) and this path was not, which is the same
    // "position is classified, the item is not" split as BUG-124.
    let items : Array[(String, Int32, Bool)] = []
    let dyns : Array[String] = []
    let _ = parse_table_item(b.text, pos + 4, 0, true, items, dyns)
    for d in dyns {
      dynamic_reads = add_unique_str(dynamic_reads, d)
    }
    for (tbl, _, via_join) in items {
      if !tbl.is_empty() && !is_cte_name(tbl, ctes) {
        // The item's own flag decides read vs join: a parenthesized group
        // recursed into here re-classifies its first item as a plain read,
        // exactly like the FROM path does, so both paths land on the same
        // (table, kind) and `add_edge` collapses them instead of reporting
        // the same table twice with two kinds.
        let kind = if via_join {
          @core.DepKind::join()
        } else {
          @core.DepKind::read()
        }
        reads = add_edge(reads, label, tbl, kind, b.start_line + line_in_blk)
      }
    }
  }
  // R256: `MERGE INTO t USING s ON ...` reads `s` as its source.
  match merge_source(b.text, tl) {
    None => ()
    Some((tbl, line_in_blk)) =>
      if !tbl.is_empty() && !is_cte_name(tbl, ctes) {
        reads = add_edge(
          reads,
          label,
          tbl,
          @core.DepKind::read(),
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
  // R281: MySQL's `REPLACE [INTO] <t>` is an upsert — an insert that
  // overwrites — and used to yield no write edge at all.
  match replace_target(b.text, tl) {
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
  match update_target(b.text, tl) {
    None => ()
    Some((tbl, line_in_blk)) =>
      writes = add_edge(
        writes,
        label,
        tbl,
        @core.DepKind::update(),
        b.start_line + line_in_blk,
      )
  }
  match del {
    None => ()
    Some((tbl, line_in_blk)) =>
      writes = add_edge(
        writes,
        label,
        tbl,
        @core.DepKind::delete(),
        b.start_line + line_in_blk,
      )
  }
  // R279: PostgreSQL's `DELETE FROM t USING s1, s2 WHERE …` reads the USING
  // tables as well — they were invisible (only the write target was reported,
  // so a delete that reads a fact table looked like it read nothing). A
  // `USING (col, …)` column list belongs to a JOIN and is not a table source,
  // so a `(` right after the keyword keeps the old behaviour.
  match del {
    None => ()
    Some(_) =>
      match find_word_in(tl, "using") {
        None => ()
        Some((pos, line_in_blk)) =>
          if next_non_ws_char(b.text, pos + 5) != 0x28 {
            let items : Array[(String, Int32, Bool)] = []
            let dyns : Array[String] = []
            walk_from_clause(b.text, pos + 5, 0, items, dyns)
            for d in dyns {
              dynamic_reads = add_unique_str(dynamic_reads, d)
            }
            for (tbl, _, _) in items {
              if !tbl.is_empty() && !is_cte_name(tbl, ctes) && tbl != del_tbl {
                reads = add_edge(
                  reads,
                  label,
                  tbl,
                  @core.DepKind::read(),
                  b.start_line + line_in_blk,
                )
              }
            }
          }
      }
  }
  match merge_target(b.text, tl) {
    None => ()
    Some((tbl, line_in_blk)) =>
      writes = add_edge(
        writes,
        label,
        tbl,
        @core.DepKind::merge(),
        b.start_line + line_in_blk,
      )
  }
  (reads, writes, dynamic_reads)
}

///|
/// Collects CTE alias names from a statement's leading `WITH ... AS (...)`
/// clause (already-lowercased text). A CTE alias is NOT a table, so a
/// `FROM <alias>` edge would be a phantom dependency (R255).
fn cte_scan(tl : String) -> (Array[String], Int32) {
  let out : Array[String] = []
  let total = tl.length()
  // R273: leading trivia is trivia. A statement block keeps its leading
  // comment / `--@sql` directive lines, so a perfectly legal
  //
  //     --@sql s1
  //     WITH c AS (SELECT * FROM ods.t1) SELECT * FROM c;
  //
  // did not start with `with` as far as this scan was concerned: no CTE alias
  // was collected, so `FROM c` became a phantom read edge, a phantom DAG node
  // and a bogus `W_UNCOVERED_DEP` on `c`. `lead_kw_pos` already skipped
  // comments; only this scan was trivia-blind (same family as R272).
  let start = skip_ws_comments(tl, 0)
  let mut cur : StringView = tl[start:]
  if !has_prefix_ci_word(cur, "with") {
    return (out, 0)
  }
  cur = skip_ws(cur[4:])
  let mut round : Int32 = 0
  // R280: 64 was a silent ceiling — a `WITH` clause with 65+ CTEs stopped
  // collecting aliases, so `FROM c70` became a phantom read edge to a name
  // that is not a table (bogus node + W_UNCOVERED_DEP). Each iteration
  // consumes at least the alias name, so the loop is self-terminating; the
  // cap only guards pathological input.
  while round < 4096 {
    round = round + 1
    if has_prefix_ci_word(cur, "recursive") {
      cur = skip_ws(cur[9:])
    }
    let n0 = cur.length()
    let mut i : Int32 = 0
    if i < n0 && (cur[i] == 0x22 || cur[i] == 0x60) {
      // 引号别名:整段消耗,`""` 转义。
      let q = cur[i]
      let mut j : Int32 = i + 1
      let mut closed : Int32 = -1
      while j < n0 {
        if cur[j] == q {
          if q == 0x22 && j + 1 < n0 && cur[j + 1] == 0x22 {
            j = j + 2
            continue
          }
          closed = j
          j = j + 1
          break
        }
        j = j + 1
      }
      if closed < 0 {
        return (out, total - cur.length())
      }
      i = j
    } else {
      while i < n0 && is_ident_char(cur[i]) {
        i = i + 1
      }
    }
    if i == 0 {
      return (out, total - cur.length())
    }
    let name = strip_ident_quotes(cur[0:i].to_owned())
    cur = skip_ws(cur[i:])
    // 可选列名清单 `name (c1, c2) AS (...)`。
    if !cur.is_empty() && cur[0] == 0x28 {
      match closing_paren_at(cur, 0) {
        Some(c) => cur = skip_ws(cur[c + 1:])
        None => return (out, total - cur.length())
      }
    }
    if !has_prefix_ci_word(cur, "as") {
      return (out, total - cur.length())
    }
    cur = skip_ws(cur[3:])
    if cur.is_empty() || cur[0] != 0x28 {
      return (out, total - cur.length())
    }
    let body_end = match closing_paren_at(cur, 0) {
      Some(c) => c
      None => return (out, total - cur.length())
    }
    out.push(name)
    cur = skip_ws(cur[body_end + 1:])
    if cur.is_empty() || cur[0] != 0x2C {
      return (out, total - cur.length())
    }
    cur = skip_ws(cur[1:])
  }
  (out, total - cur.length())
}

///|
/// CTE alias names only (thin wrapper over `cte_scan`).
fn cte_names(tl : String) -> Array[String] {
  let (names, _) = cte_scan(tl)
  names
}

///|
/// Char offset of the statement's leading keyword (after any `WITH ...` CTE
/// clause), or -1 when it is not `kw`. Statement-head scoping is what keeps a
/// nested `UPDATE` in `MERGE ... WHEN MATCHED THEN UPDATE SET ...` from being
/// mistaken for an `UPDATE <table>` statement (R256).
///
/// Leading `--@...` directive lines and comments are skipped: a statement
/// block keeps its directive lines (`--@check` / `--@loop ...`), so the head
/// is the first actual SQL keyword, not the block's first word.
fn lead_kw_pos(tl : String, kw : String) -> Int32 {
  let mut p = skip_ws_comments(tl, 0)
  if has_prefix_ci_word(tl[p:], "with") {
    let (_, end) = cte_scan(tl[p:].to_owned())
    if end > 0 {
      p = skip_ws_comments(tl, p + end)
    }
  }
  if has_prefix_ci_word(tl[p:], kw) {
    p
  } else {
    -1
  }
}

///|
/// Offset of the first non-whitespace, non-comment char at/after `start`.
/// Skips `--` line comments (which covers `--@...` directives) and `/* */`
/// block comments.
fn skip_ws_comments(tl : String, start : Int32) -> Int32 {
  let n = tl.length()
  let mut i = start
  while i < n {
    let c = tl[i]
    if c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D {
      i = i + 1
    } else if c == 0x2D && i + 1 < n && tl[i + 1] == 0x2D {
      while i < n && tl[i] != 0x0A {
        i = i + 1
      }
    } else if c == 0x2F && i + 1 < n && tl[i + 1] == 0x2A {
      i = i + 2
      while i < n {
        if tl[i] == 0x2A && i + 1 < n && tl[i + 1] == 0x2F {
          i = i + 2
          break
        }
        i = i + 1
      }
    } else {
      break
    }
  }
  i
}

///|
/// 0-based line number of char `pos` inside `tl`.
fn line_at(tl : String, pos : Int32) -> Int32 {
  let mut line : Int32 = 0
  let mut i : Int32 = 0
  while i < pos && i < tl.length() {
    if tl[i] == 0x0A {
      line = line + 1
    }
    i = i + 1
  }
  line
}

///|
/// Index of the `)` closing the `(` at `open_idx` (paren-balanced, quoted
/// runs and comments skipped). `None` when unterminated.
///
/// R266: single-quoted literals were the only skipped region, so a `)` inside
/// a double-quoted identifier / backtick identifier / block comment /
/// dollar-quoted string closed the clause early. On a statement head that
/// broke `cte_scan`'s body end, and `lead_kw_pos` then missed the real head —
/// `WITH c AS (SELECT ")") INSERT INTO t …` silently lost its `t` write edge.
fn closing_paren_at(s : StringView, open_idx : Int32) -> Int32? {
  let n = s.length()
  let mut depth : Int32 = 0
  let mut in_quote = false
  let mut in_dquote = false
  let mut in_bquote = false
  let mut in_block = false
  let mut i : Int32 = open_idx
  while i < n {
    let c = s[i]
    if in_block {
      if c == 0x2A && i + 1 < n && s[i + 1] == 0x2F {
        in_block = false
        i = i + 2
        continue
      }
      i = i + 1
      continue
    }
    if in_quote {
      if c == 0x27 {
        if i + 1 < n && s[i + 1] == 0x27 {
          i = i + 2
          continue
        }
        in_quote = false
      }
      i = i + 1
      continue
    }
    if in_dquote {
      if c == 0x22 {
        if i + 1 < n && s[i + 1] == 0x22 {
          i = i + 2
          continue
        }
        in_dquote = false
      }
      i = i + 1
      continue
    }
    if in_bquote {
      if c == 0x60 {
        if i + 1 < n && s[i + 1] == 0x60 {
          i = i + 2
          continue
        }
        in_bquote = false
      }
      i = i + 1
      continue
    }
    if c == 0x27 {
      in_quote = true
    } else if c == 0x22 {
      in_dquote = true
    } else if c == 0x60 {
      in_bquote = true
    } else if c == 0x2F && i + 1 < n && s[i + 1] == 0x2A {
      in_block = true
      i = i + 2
      continue
    } else if c == 0x2D && i + 1 < n && s[i + 1] == 0x2D {
      while i < n && s[i] != 0x0A {
        i = i + 1
      }
      continue
    } else if c == 0x24 {
      match @core.dollar_quote_end(s, i) {
        Some(end) => {
          i = end
          continue
        }
        None => ()
      }
    } else if c == 0x28 {
      depth = depth + 1
    } else if c == 0x29 {
      depth = depth - 1
      if depth == 0 {
        return Some(i)
      }
    }
    i = i + 1
  }
  None
}

///|
/// True when `tbl` names one of the statement's CTE aliases (case-insensitive).
fn is_cte_name(tbl : String, ctes : Array[String]) -> Bool {
  let lt = tbl.to_lower()
  for c in ctes {
    if c.to_lower() == lt {
      return true
    }
  }
  false
}

///|
/// Appends an edge, deduplicating on (stmt, table, kind).
///
/// R280: the key used to be (table, kind) only — the statement label was
/// dropped, so `flatten_graph` collapsed edges *across statements*: the first
/// statement to read a table owned its read edge and every later statement
/// reading the same table silently produced none. Two `INSERT INTO dwd.t`
/// statements reported one `write dwd.t` edge; `S1: read ods.a` appeared in
/// the statement block while `S3 -> ods.a [read]` was missing below it. The
/// report contradicted itself, and any consumer reading `edges` (the
/// `S<line> -> table [kind]` contract) under-counted. Within one statement the
/// label is constant, so this is a no-op there: the double count from the
/// FROM walker plus the JOIN loop still collapses to a single edge.
fn add_edge(
  list : Array[DepEdge],
  stmt : String,
  table : String,
  kind : @core.DepKind,
  line : Int32,
) -> Array[DepEdge] {
  for e in list {
    if e.stmt == stmt && e.table == table && e.kind == kind {
      return list
    }
  }
  let out = list
  out.push(DepEdge(stmt, table, kind, line))
  out
}

///|
/// G1/R275：`FROM` / `JOIN` 后的表表达式是否是（含）动态表名占位。
///
/// 旧判据只看表表达式 token 的**首字符**（`{` 或 `$`+`{`）：前缀形态
/// `FROM {X}` / `FROM ${X}` 收进 `dynamic_reads`，可「占位埋在名字里」的常见
/// 写法 —— `FROM dwd.t_${sfx}`、`FROM "${db}".orders` —— 首字符是普通表名/
/// 引号，于是 `table_token` 在占位符处截断（`is_tbl_char` 不含 `$`/`{`），
/// 产出一条**幽灵读边** `dwd.t_`：一张不存在的表进了 deps / plan statements /
/// lineage / DAG 节点，lint 还照着它配一条假 `W_UNCOVERED_DEP`，而 G1 要消灭
/// 的正是这一类边（clip `dynamic=true` 同口径）。
///
/// 现按整段表表达式判据：只收集表名可能出现的字符（标识符字符、`.`、反引号、
/// 双引号、`$`、`{`、`}`），遇到空白 / `,` / `;` / `)` / 注释起始 `/` / 字符串
/// 起始 `'` 即止；段内出现 `{`（`${X}` 与 `{X}` 都含它）即动态。前缀与内嵌、
/// 加引号与不加引号因此同一口径。返回供 `W_DYNAMIC_TABLE` 点名的人读文本
/// （整段原样），无占位符时 `None`。
fn dynamic_placeholder_of(s : StringView) -> String? {
  let t = skip_ws(s)
  if t.is_empty() {
    return None
  }
  let n = t.length()
  let mut i : Int32 = 0
  while i < n {
    let c = t[i]
    // 表表达式字符集：标识符/`.`/反引号 + 双引号/`$`/`{`/`}`
    if is_tbl_char(c) || c == 0x22 || c == 0x24 || c == 0x7B || c == 0x7D {
      i = i + 1
    } else {
      break
    }
  }
  let raw = t[0:i].to_owned()
  if raw.contains("{") {
    Some(raw)
  } else {
    None
  }
}

///|
/// G1：字符串数组去重追加（dynamic_reads 收集——同一占位符多次出现只记一次）。
fn add_unique_str(list : Array[String], item : String) -> Array[String] {
  if item == "" {
    return list
  }
  for s in list {
    if s == item {
      return list
    }
  }
  let out = list
  out.push(item)
  out
}

///|
/// Table name of an `INSERT [OVERWRITE|INTO] [TABLE] <t>` statement:
/// (table, 0-based line in the block of the INSERT keyword).
///
/// R281: the statement may carry a dialect modifier **between** `INSERT` and
/// the table. The reader used to skip only `OVERWRITE` / `INTO` / `TABLE`, so
/// the modifier itself was read as the table name and the real target lost its
/// write edge — the same "phantom node + invisible real table" shape R256
/// closed for `UPDATE`:
///
/// - `INSERT IGNORE INTO dwd.i1 SELECT …` (MySQL) -> `write IGNORE`
/// - `INSERT OR REPLACE INTO dwd.r2 SELECT …` (SQLite) -> `write OR`
///
/// SQLite is the embedded default dialect (`@run` with no configured dialect)
/// and MySQL is implemented in `dialect/mysql.mbt`, so both forms are in scope.
fn insert_target(text : String, tl : String) -> (String, Int32)? {
  let pos = lead_kw_pos(tl, "insert")
  if pos < 0 {
    return None
  }
  let rest = skip_optional_kws(skip_insert_modifiers(text[pos + 6:]), [
    "OVERWRITE", "INTO", "TABLE",
  ])
  let tbl = table_token(rest)
  if tbl.is_empty() {
    None
  } else {
    Some((tbl, line_at(tl, pos)))
  }
}

///|
/// MySQL / SQLite insert modifiers (`INSERT IGNORE …`, `INSERT OR REPLACE …`,
/// `INSERT LOW_PRIORITY …`) — words that stand between `INSERT` and the
/// target table and are **not** table names.
fn is_insert_modifier(w : String) -> Bool {
  w == "ignore" ||
  w == "or" ||
  w == "replace" ||
  w == "abort" ||
  w == "fail" ||
  w == "rollback" ||
  w == "low_priority" ||
  w == "high_priority" ||
  w == "delayed"
}

///|
/// Lowercased leading identifier word of `s` ("" when `s` does not start with
/// an identifier character).
fn leading_ident_lower(s : StringView) -> String {
  let n = s.length()
  let mut i : Int32 = 0
  while i < n && is_ident_char(s[i]) {
    i = i + 1
  }
  if i == 0 {
    ""
  } else {
    s[0:i].to_owned().to_lower()
  }
}

///|
/// R281: skips the insert modifiers before the table reference.
///
/// A word is only consumed as a modifier when a clause keyword
/// (`INTO` / `OVERWRITE` / `TABLE`) or another modifier follows it — otherwise
/// `INSERT INTO ignore` would eat a table **literally named** `ignore` and the
/// write edge would vanish the other way round. The loop always advances, so
/// it terminates; the round cap is only a guard.
fn skip_insert_modifiers(s : StringView) -> StringView {
  let mut cur : StringView = skip_ws(s)
  let mut rounds : Int32 = 0
  while rounds < 8 {
    rounds = rounds + 1
    let w = leading_ident_lower(cur)
    if w.is_empty() || !is_insert_modifier(w) {
      return cur
    }
    let rest = skip_ws(cur[w.length():])
    let next = leading_ident_lower(rest)
    let followed_by_clause = next == "into" ||
      next == "overwrite" ||
      next == "table" ||
      is_insert_modifier(next)
    if !followed_by_clause {
      return cur
    }
    cur = rest
  }
  cur
}

///|
/// Table name of a MySQL `REPLACE [INTO] <t> …` statement:
/// (table, 0-based line in the block of the REPLACE keyword).
///
/// R281: `REPLACE INTO t` is MySQL's upsert — an insert that overwrites — and
/// it used to produce **no** write edge at all (only its `SELECT` sources were
/// read), so the write vanished from plan / lineage / DAG while the same file's
/// `INSERT … SELECT` reported one. It is recorded with the `Insert` kind
/// (same data-flow direction, and the plan schema's write kinds stay closed).
fn replace_target(text : String, tl : String) -> (String, Int32)? {
  let pos = lead_kw_pos(tl, "replace")
  if pos < 0 {
    return None
  }
  let rest = skip_optional_kws(text[pos + 7:], ["INTO", "TABLE"])
  let tbl = table_token(rest)
  if tbl.is_empty() {
    None
  } else {
    Some((tbl, line_at(tl, pos)))
  }
}

///|
/// Table name of an `UPDATE <t> SET ...` statement:
/// (table, 0-based line in the block of the UPDATE keyword).
///
/// R256: `UPDATE dwd.t SET ...` used to yield NO edge at all — the write
/// target was invisible to plan/lineage/lint (silent lineage loss).
fn update_target(text : String, tl : String) -> (String, Int32)? {
  let pos = lead_kw_pos(tl, "update")
  if pos < 0 {
    return None
  }
  let tbl = table_token(text[pos + 6:])
  if tbl.is_empty() {
    None
  } else {
    Some((tbl, line_at(tl, pos)))
  }
}

///|
/// Table name of a `DELETE FROM <t>` statement:
/// (table, 0-based line in the block of the DELETE keyword).
///
/// R256: `DELETE FROM dwd.t` used to be reported as a **read** edge (and a
/// bogus `full_table_scan`), i.e. the wrong direction of the lineage.
fn delete_target(text : String, tl : String) -> (String, Int32)? {
  let pos = lead_kw_pos(tl, "delete")
  if pos < 0 {
    return None
  }
  let rest = skip_optional_kws(text[pos + 6:], ["FROM"])
  let tbl = table_token(rest)
  if tbl.is_empty() {
    None
  } else {
    Some((tbl, line_at(tl, pos)))
  }
}

///|
/// Table name of a `MERGE [INTO] <t> ...` statement:
/// (table, 0-based line in the block of the MERGE keyword).
fn merge_target(text : String, tl : String) -> (String, Int32)? {
  let pos = lead_kw_pos(tl, "merge")
  if pos < 0 {
    return None
  }
  let rest = skip_optional_kws(text[pos + 5:], ["INTO"])
  let tbl = table_token(rest)
  if tbl.is_empty() {
    None
  } else {
    Some((tbl, line_at(tl, pos)))
  }
}

///|
/// Source table of a `MERGE INTO <t> USING <s> ...` statement:
/// (table, 0-based line in the block of the USING keyword).
fn merge_source(text : String, tl : String) -> (String, Int32)? {
  // Only a MERGE statement has a `USING` source; bare `USING` elsewhere is
  // not a table read.
  if lead_kw_pos(tl, "merge") < 0 {
    return None
  }
  match find_word_in(tl, "using") {
    None => None
    Some((pos, line_in_blk)) => {
      let tbl = table_token(text[pos + 5:])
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
  let pos = lead_kw_pos(tl, "create")
  if pos < 0 {
    return None
  }
  let rest = skip_optional_kws(text[pos + 6:], [
    "TABLE", "OR", "REPLACE", "IF", "NOT", "EXISTS", "EXTERNAL", "TEMPORARY", "TEMP",
    "TRANSIENT", "GLOBAL", "LOCAL", "UNLOGGED", "MATERIALIZED", "VIEW",
  ])
  let tbl = table_token(rest)
  if tbl.is_empty() {
    None
  } else {
    Some((tbl, line_at(tl, pos)))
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
        for pair in split_partition_pairs(inner) {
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
///
/// R252: quote-aware and paren-balanced — a `)` inside a single-quoted
/// partition value (`PARTITION (label='a)b')`) used to close the clause early,
/// truncating the value to `label='a` and corrupting the reported partition.
fn until_close(text : String, open_pos : Int32) -> StringView {
  let mut depth : Int32 = 0
  let mut i : Int32 = open_pos
  let n = text.length()
  let mut in_quote = false
  while i < n {
    let c = text[i]
    if in_quote {
      if c == 0x27 {
        if i + 1 < n && text[i + 1] == 0x27 {
          i = i + 2
          continue
        }
        in_quote = false
      }
    } else if c == 0x27 {
      in_quote = true
    } else if c == 0x28 {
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
///
/// R256: string literals and comments are skipped — `WHERE b = 'dt = x'` and
/// `WHERE /* dt = 'x' */ b = 1` used to fake a partition predicate (and so
/// suppress a real `full_table_scan`).
fn has_partition_predicate(where_text : StringView) -> Bool {
  let n = where_text.length()
  let mut i : Int32 = 0
  while i < n {
    let c = where_text[i]
    if c == 0x27 { // ': skip a quoted literal (`''` escapes one quote)
      i = i + 1
      while i < n {
        if where_text[i] == 0x27 {
          if i + 1 < n && where_text[i + 1] == 0x27 {
            i = i + 2
            continue
          }
          i = i + 1
          break
        }
        i = i + 1
      }
      continue
    }
    if c == 0x2F && i + 1 < n && where_text[i + 1] == 0x2A { // `/*`
      i = i + 2
      while i < n {
        if where_text[i] == 0x2A && i + 1 < n && where_text[i + 1] == 0x2F {
          i = i + 2
          break
        }
        i = i + 1
      }
      continue
    }
    if c == 0x2D && i + 1 < n && where_text[i + 1] == 0x2D { // `--`
      while i < n && where_text[i] != 0x0A {
        i = i + 1
      }
      continue
    }
    // R266: a dollar-quoted literal is data — `$tag$ dt = 'x' $tag$` must not
    // fake a partition predicate (it made a real full scan report as
    // `full_table_scan=false`).
    if c == 0x24 {
      match @core.dollar_quote_end(where_text, i) {
        Some(end) => {
          i = end
          continue
        }
        None => ()
      }
    }
    if is_ident_char(c) {
      let s = i
      let mut j : Int32 = i
      while j < n && is_ident_char(where_text[j]) {
        j = j + 1
      }
      let word = where_text[s:j].to_owned()
      if is_partition_like(word) && predicate_op_follows(where_text, j) {
        return true
      }
      i = j
    } else if c == 0x60 || c == 0x22 {
      // R268: 引号标识符(MySQL/Spark 反引号、PG 双引号)只是列名的壳,判定要
      // 看壳里的名字。旧实现把反引号当普通字符跳过,于是 `` WHERE `dt` = 'x' ``
      // 不构成分区谓词 → 假报 `full_table_scan`(W_FULL_TABLE_SCAN 误报)。
      let (word, next_i) = read_quoted_ident(where_text, i)
      if is_partition_like(word) && predicate_op_follows(where_text, next_i) {
        return true
      }
      i = next_i
    } else {
      i = i + 1
    }
  }
  false
}

///|
/// Reads the quoted identifier starting at `i` (`"` or `` ` ``) and returns
/// its (already lowercased) inner name plus the index just past the closing
/// quote. A doubled quote is one literal quote; an unterminated quote runs to
/// the end of the view.
fn read_quoted_ident(s : StringView, i : Int32) -> (String, Int32) {
  let n = s.length()
  let q = s[i]
  let mut j = i + 1
  let mut closed = n
  while j < n {
    if s[j] == q {
      if j + 1 < n && s[j + 1] == q {
        j = j + 2
        continue
      }
      closed = j
      break
    }
    j = j + 1
  }
  // Unterminated: run to the end of the view (`closed` still equals `n`), and
  // never hand back an index past it.
  let next_i = if closed >= n { n } else { closed + 1 }
  (strip_ident_quotes(s[i + 1:closed].to_owned()), next_i)
}

///|
/// True when a comparison operator that makes a partition predicate follows
/// position `pos` (skipping whitespace): `= < > <= >= <> !=` or `IN` /
/// `BETWEEN`.
fn predicate_op_follows(s : StringView, pos : Int32) -> Bool {
  let rest = skip_ws(s[pos:])
  if rest.is_empty() {
    return false
  }
  let rc = rest[0]
  if rc == 0x3D || rc == 0x3C || rc == 0x3E || rc == 0x21 {
    return true
  }
  has_prefix_ci_word(rest, "IN") || has_prefix_ci_word(rest, "BETWEEN")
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
///
/// R245: a backtick-quoted run is consumed as a whole (anything up to the
/// closing backtick), so `` `表😀` `` keeps its name instead of being cut at
/// the first non-ASCII unit. The old scan only accepted `is_tbl_char` units,
/// which truncated `` `t😀x` `` to `t` — a silent dep/lineage corruption that
/// could collide with a real table named `t`.
fn table_token(s : StringView) -> String {
  let (tbl, _) = table_token_span(s)
  tbl
}

///|
/// R279: table token reader that also reports the **raw span length** it
/// consumed (leading whitespace included), so the FROM-clause walker advances
/// past exactly what it read — the old `table_token` only returned the name.
fn table_token_span(s : StringView) -> (String, Int32) {
  let t = skip_ws(s)
  let lead = s.length() - t.length()
  if t.is_empty() || t[0] == 0x28 {
    return ("", 0)
  }
  let n = t.length()
  let mut i : Int32 = 0
  while i < n {
    let c = t[i]
    if c == 0x60 { // '`': quoted run — next backtick closes it
      let mut j : Int32 = i + 1
      while j < n && t[j] != 0x60 {
        j = j + 1
      }
      if j >= n {
        return (strip_ident_quotes(t[0:i].to_owned()), lead + i)
      }
      i = j + 1
    } else if c == 0x22 { // '"': quoted identifier, `""` escapes one quote
      let mut j : Int32 = i + 1
      let mut closed : Int32 = -1
      while j < n {
        if t[j] == 0x22 {
          if j + 1 < n && t[j + 1] == 0x22 {
            j = j + 2
            continue
          }
          closed = j
          j = j + 1
          break
        }
        j = j + 1
      }
      if closed < 0 {
        return (strip_ident_quotes(t[0:i].to_owned()), lead + i)
      }
      i = j
    } else if is_tbl_char(c) {
      i = i + 1
    } else {
      break
    }
  }
  (strip_ident_quotes(t[0:i].to_owned()), lead + i)
}

///|
/// R279: walks the table reference list introduced by `FROM` / `JOIN`.
///
/// The old extraction took **one** `table_token` right after the keyword, so
/// only the first source of a clause ever became a read edge:
///
/// - `SELECT * FROM ods.a, ods.b WHERE …` — the classic implicit join —
///   yielded only `read ods.a`. `ods.b` vanished from deps / plan statements /
///   lineage / DAG nodes, and lint then reported a **false**
///   `W_UNCOVERED_DEP` for whatever consumed `ods.b`; rc=0, no diagnostic.
/// - `SELECT * FROM (ods.a)` — a parenthesized table reference (legal in
///   PostgreSQL and Spark: the grammar's `'(' table_ref ')'`) — yielded
///   nothing at all: `table_token` returns "" for a leading `(`, and the
///   parenthesis is an expression group so nothing inside counts either.
///   `FROM ods.a JOIN (ods.b JOIN ods.c ON …) ON …` lost both inner tables
///   the same way.
///
/// The walker enumerates comma-separated items, `[LEFT|RIGHT|FULL|INNER|
/// CROSS|NATURAL|SEMI|ANTI] [OUTER] JOIN <item>` chains, and parenthesized
/// table references (recursed into; a **query** group — `(SELECT …)`,
/// `(WITH …)`, `(VALUES …)` — is skipped because the global `from` scan walks
/// its own clause). It stops at the first clause keyword (`WHERE` / `GROUP` /
/// `ON` / `USING` / `LATERAL` / …), so a comma in `GROUP BY a, b` or in a
/// function argument list is never a table separator.
///
/// Appends `(table, offset, via_join)` to `out_tbl` and the raw text of
/// dynamic table placeholders (`FROM {X}` / `FROM dwd.t_${X}`) to `out_dyn` —
/// those must not become read edges (G1).
fn walk_from_clause(
  text : String,
  start : Int32,
  depth : Int32,
  out_tbl : Array[(String, Int32, Bool)],
  out_dyn : Array[String],
) -> Unit {
  let n = text.length()
  let mut pos = start
  let mut want_item = true
  let mut from_join = false
  let mut rounds = 0
  // R280: the round cap used to be 64, and every table reference costs about
  // three rounds (item, `,`, alias), so a FROM list with 23+ entries was
  // silently cut: `SELECT * FROM t1 a1, …, t40 a40` reported 22 reads, rc=0,
  // no diagnostic — 18 real read edges (and their DAG nodes / lineage) were
  // simply missing. Every branch below either advances `pos` or breaks, so
  // the loop terminates on its own; the cap stays only as a guard against a
  // pathological statement, sized so that no legal clause can reach it.
  while rounds < 100000 && pos < n {
    rounds = rounds + 1
    pos = skip_ws_comments(text, pos)
    if pos >= n {
      break
    }
    if want_item {
      want_item = false
      let next = parse_table_item(text, pos, depth, from_join, out_tbl, out_dyn)
      if next <= pos {
        break
      }
      pos = next
      continue
    }
    // Between two items.
    if text[pos] == 0x2C {
      pos = pos + 1
      want_item = true
      from_join = false
      continue
    }
    if !is_ident_char(text[pos]) {
      break
    }
    let w = word_span(text, pos)
    if w.is_empty() {
      break
    }
    if w == "join" {
      pos = pos + w.length()
      want_item = true
      from_join = true
      continue
    }
    if is_join_modifier(w) {
      pos = pos + w.length()
      continue
    }
    if is_from_clause_stop(w) {
      break
    }
    // An alias / `as` / any other word: not a clause keyword, so keep looking
    // for the next `,` or `JOIN`.
    pos = pos + w.length()
  }
}

///|
/// R279: reads **one** table reference at `start` and returns the offset just
/// past it (the same offset when nothing could be consumed).
///
/// It pushes a read edge for a real table, skips the constructs that look like
/// a table but are not:
///
/// - a parenthesized table reference `(t1)` / `(t1 JOIN t2 …)` — recursed, its
///   inner tables are reads; a query group `(SELECT …)` is skipped (its own
///   FROM clause is walked by the global scan);
/// - a table-valued function `UNNEST(…)` / `EXPLODE(…)` / `TABLE(…)` — the
///   argument list is skipped, no edge (`read UNNEST` was the phantom edge the
///   old single-token reader produced as soon as a comma list reached it);
/// - `LATERAL (…)` — a wrapper, not a table; `LATERAL VIEW …` stops the list;
/// - `ONLY t` (PostgreSQL) — `only` is a wrapper, `t` is the read.
fn parse_table_item(
  text : String,
  start : Int32,
  depth : Int32,
  from_join : Bool,
  out_tbl : Array[(String, Int32, Bool)],
  out_dyn : Array[String],
) -> Int32 {
  let n = text.length()
  let pos = skip_ws_comments(text, start)
  if pos >= n {
    return n
  }
  if is_ident_char(text[pos]) {
    let w = word_span(text, pos)
    if w == "lateral" {
      let after = skip_ws_comments(text, pos + w.length())
      if after < n && text[after] == 0x28 {
        return parse_table_item(text, after, depth, from_join, out_tbl, out_dyn)
      }
      return pos
    }
    if w == "only" {
      return parse_table_item(
        text,
        pos + w.length(),
        depth,
        from_join,
        out_tbl,
        out_dyn,
      )
    }
  }
  if text[pos] == 0x28 {
    match closing_paren_at(text, pos) {
      None => n
      Some(close) => {
        if !group_starts_query(text, pos + 1) && depth < 8 {
          walk_from_clause(text, pos + 1, depth + 1, out_tbl, out_dyn)
        }
        close + 1
      }
    }
  } else {
    match dynamic_placeholder_of(text[pos:]) {
      Some(d) => {
        out_dyn.push(d)
        pos + d.length()
      }
      None => {
        let (tbl, span) = table_token_span(text[pos:])
        if span <= 0 {
          return pos
        }
        let after = skip_ws_comments(text, pos + span)
        if after < n && text[after] == 0x28 {
          // Table-valued function: `UNNEST(…)`, `EXPLODE(…)`, `TABLE(…)`.
          match closing_paren_at(text, after) {
            Some(close) => close + 1
            None => n
          }
        } else {
          if !tbl.is_empty() {
            out_tbl.push((tbl, pos, from_join))
          }
          pos + span
        }
      }
    }
  }
}

///|
/// R279: the first char at/after `pos` that is not whitespace, or `0` past the
/// end (used to tell `USING (cols)` from `USING <table list>`).
fn next_non_ws_char(text : String, pos : Int32) -> UInt16 {
  let n = text.length()
  let mut i = pos
  while i < n {
    let c = text[i]
    if c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D {
      i = i + 1
    } else {
      return c
    }
  }
  0
}

///|
/// R279: lowercase identifier-bounded word starting at `pos`.
fn word_span(text : String, pos : Int32) -> String {
  let n = text.length()
  let mut i = pos
  while i < n && is_ident_char(text[i]) {
    i = i + 1
  }
  text[pos:i].to_owned().to_lower()
}

///|
/// R279: join modifiers that may precede the `join` keyword
/// (`LEFT OUTER JOIN`, `NATURAL LEFT JOIN`, `SEMI JOIN`, …).
fn is_join_modifier(w : String) -> Bool {
  match w {
    "inner"
    | "left"
    | "right"
    | "full"
    | "cross"
    | "natural"
    | "outer"
    | "semi"
    | "anti"
    | "asof" => true
    _ => false
  }
}

///|
/// R279: words that end a FROM clause. A comma after one of these belongs to
/// that clause (or to a function argument list), not to the table list.
fn is_from_clause_stop(w : String) -> Bool {
  match w {
    "on"
    | "using"
    | "where"
    | "group"
    | "order"
    | "having"
    | "limit"
    | "offset"
    | "union"
    | "intersect"
    | "except"
    | "minus"
    | "window"
    | "qualify"
    | "fetch"
    | "returning"
    | "select"
    | "from"
    | "set"
    | "values"
    | "when"
    | "then"
    | "else"
    | "end"
    | "lateral"
    | "view"
    | "distribute"
    | "cluster"
    | "sort"
    | "insert"
    | "create"
    | "update"
    | "delete"
    | "with"
    | "tablesample"
    | "pivot"
    | "unpivot" => true
    _ => false
  }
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
/// Removes identifier quoting (backtick / double quote) **one quoted run at a
/// time**.
///
/// R255: PostgreSQL/Spark identifiers may be double-quoted (`FROM "ods"."t"`)
/// and the old `table_token` stopped at the `"`, so a quoted table produced NO
/// dependency edge at all (silent lineage loss). Runs are copied as whole
/// substrings (non-BMP safe, same rule as R245).
///
/// R269: but the quote characters of the **other** style are data, not shells.
/// The old implementation dropped every backtick and double quote in the
/// token, so `` `tbl"x` `` (Spark) and `"a`b"` (PG) — both legal identifiers —
/// lost their inner quote and collapsed to `tblx` / `ab`: a silent lineage
/// corruption that can collide with a real table of that name. Now only the
/// delimiter actually opened is closed, and doubling *that* delimiter is still
/// one literal quote (`"a""b"` -> `a"b`, ```` ``a`` ```` -> `` a` ``).
fn strip_ident_quotes(s : String) -> String {
  let out = StringBuilder()
  let n = s.length()
  // 0 = outside any quoted run, otherwise the delimiter that opened it.
  let mut quote : UInt16 = 0
  let mut start : Int32 = 0 // start of the pending literal run
  let mut i : Int32 = 0
  while i < n {
    let c = s[i]
    if quote == 0 {
      if c == 0x60 || c == 0x22 {
        if i > start {
          out.write_stringview(s[start:i])
        }
        quote = c
        i = i + 1
        start = i
      } else {
        i = i + 1
      }
    } else if c == quote {
      if i + 1 < n && s[i + 1] == quote {
        // 成对引号是转义(`""` -> `"`),只保留一个。
        if i > start {
          out.write_stringview(s[start:i])
        }
        out.write_stringview(s[i:i + 1])
        i = i + 2
        start = i
      } else {
        if i > start {
          out.write_stringview(s[start:i])
        }
        quote = 0
        i = i + 1
        start = i
      }
    } else {
      i = i + 1
    }
  }
  if n > start {
    out.write_stringview(s[start:])
  }
  out.to_string()
}

///|
/// Splits a PARTITION clause body on top-level commas (R252).
///
/// A comma inside a single-quoted value belongs to the value: the old
/// `inner.split(",")` cut `label='a,b'` into `label='a` and `b'`, so the
/// reported partition was `label=''a'` — misleading for plan/lint consumers.
fn split_partition_pairs(s : StringView) -> Array[String] {
  let out : Array[String] = []
  let n = s.length()
  let mut start : Int32 = 0
  let mut i : Int32 = 0
  let mut in_quote = false
  while i < n {
    let c = s[i]
    if in_quote {
      if c == 0x27 {
        if i + 1 < n && s[i + 1] == 0x27 {
          i = i + 2
          continue
        }
        in_quote = false
      }
    } else if c == 0x27 {
      in_quote = true
    } else if c == 0x2C {
      out.push(s[start:i].to_owned())
      start = i + 1
    }
    i = i + 1
  }
  out.push(s[start:].to_owned())
  out
}

///|
/// Strips one matching pair of single quotes and unescapes doubled quotes.
///
/// R266: `PARTITION (label='a''b')` reported the value as `a''b` — the SQL
/// literal's `''` escape is one quote, so consumers comparing the planned
/// partition value to a real date/label never matched.
fn strip_quotes(s : String) -> String {
  let n = s.length()
  if n >= 2 && s[0] == 0x27 && s[n - 1] == 0x27 {
    let inner = s[1:n - 1].to_owned()
    if !inner.contains("''") {
      return inner
    }
    let sb = StringBuilder()
    let chars : Array[Char] = []
    for ch in inner {
      chars.push(ch)
    }
    let m = chars.length()
    let mut i : Int32 = 0
    while i < m {
      if chars[i] == '\'' && i + 1 < m && chars[i + 1] == '\'' {
        sb.write_char('\'')
        i = i + 2
      } else {
        sb.write_char(chars[i])
        i = i + 1
      }
    }
    sb.to_string()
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
/// Counts `\n` in `s[from:to]` (clamped to the view length).
fn count_newlines(s : StringView, from : Int32, to : Int32) -> Int32 {
  let n = s.length()
  let limit = if to < n { to } else { n }
  let mut count : Int32 = 0
  let mut k = from
  while k < limit {
    if s[k] == 0x0A {
      count = count + 1
    }
    k = k + 1
  }
  count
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
  let mut in_quote = false
  let mut in_dquote = false
  let mut in_backtick = false
  let mut in_block = false
  // R271: 括号组按「组内首个词是不是 SELECT/WITH」分类 —— 查询括号(子查询 /
  // 派生表,含 `EXISTS (SELECT …)` / `IN (SELECT …)`)里的关键字是 SQL 结构,
  // 表达式括号(函数实参列表)里的 `from` 是**表达式语法**,不是表引用:
  // `EXTRACT(YEAR FROM dt)` / `SUBSTRING(name FROM 2 FOR 3)` / `TRIM(x FROM y)`
  // 各造一条幽灵读边(`read dt` / `read 2`)。deps 是 plan/lineage/lint 的共同
  // 输入, 幽灵边会一路污染 DAG 与 W_UNCOVERED_DEP。
  let groups : Array[Bool] = []
  while i + m <= n {
    let c = tl[i]
    if c == 0x0A {
      line = line + 1
      i = i + 1
      continue
    }
    // R252: keywords inside a string literal or a `--` comment are data, not
    // SQL structure. `SELECT 'from fake_tbl'` used to report a phantom read
    // edge to `fake_tbl` and a bogus full_table_scan hit.
    // R255: a double-quoted identifier (`SELECT "from" FROM t`) is data too.
    // R256: `/* ... */` block comments are data as well — `SELECT /* from
    // fake_tbl */ 1` used to emit a phantom read edge (and a block comment
    // inside a WHERE clause could fake a partition predicate).
    if in_block {
      if c == 0x2A && i + 1 < n && tl[i + 1] == 0x2F {
        in_block = false
        i = i + 2
        continue
      }
      i = i + 1
      continue
    }
    if in_quote {
      if c == 0x27 {
        if i + 1 < n && tl[i + 1] == 0x27 {
          i = i + 2
          continue
        }
        in_quote = false
      }
      i = i + 1
      continue
    }
    if in_dquote {
      if c == 0x22 {
        if i + 1 < n && tl[i + 1] == 0x22 {
          i = i + 2
          continue
        }
        in_dquote = false
      }
      i = i + 1
      continue
    }
    // R268: a backtick identifier (MySQL/Spark `` `a;b` ``) is data too, the
    // SAME boundary `@core.scan_sql_line` (statement splitting / segment
    // counting) already honours. Without this the body was scanned as SQL:
    // `` SELECT `x from phantom` `` reported a phantom read edge,
    // `` SELECT `it's` FROM t `` flipped the quote state and LOST the real
    // read edge, and `` `a--b` `` swallowed the rest of the line.
    // `` `` `` escapes one backtick (same rule as `strip_ident_quotes`).
    if in_backtick {
      if c == 0x60 {
        if i + 1 < n && tl[i + 1] == 0x60 {
          i = i + 2
          continue
        }
        in_backtick = false
      }
      i = i + 1
      continue
    }
    if c == 0x27 {
      in_quote = true
      i = i + 1
      continue
    }
    if c == 0x22 {
      in_dquote = true
      i = i + 1
      continue
    }
    if c == 0x60 {
      in_backtick = true
      i = i + 1
      continue
    }
    if c == 0x2F && i + 1 < n && tl[i + 1] == 0x2A {
      in_block = true
      i = i + 2
      continue
    }
    if c == 0x2D && i + 1 < n && tl[i + 1] == 0x2D {
      while i < n && tl[i] != 0x0A {
        i = i + 1
      }
      continue
    }
    // R266: PG dollar-quoted strings (`$$ … $$` / `$tag$ … $tag$`) are data,
    // like single/double quotes and comments above. Without this the body was
    // scanned as SQL: `SELECT $tag$ from fake_tbl $tag$` produced a phantom
    // read edge and `WHERE note = $tag$ dt = 'x' $tag$` faked a partition
    // predicate. Newlines inside the skipped region still advance `line`.
    if c == 0x24 {
      match @core.dollar_quote_end(tl, i) {
        Some(end) => {
          line = line + count_newlines(tl, i, end)
          i = end
          continue
        }
        None => ()
      }
    }
    if c == first && word_at(tl, i, word) {
      let prev_ok = i == 0 || !is_ident_char(tl[i - 1])
      let next_ok = i + m == n || !is_ident_char(tl[i + m])
      if prev_ok && next_ok && !in_expression_group(groups) {
        out.push((i, line))
        i = i + m
        continue
      }
    }
    if c == 0x28 {
      groups.push(group_starts_query(tl, i + 1))
    } else if c == 0x29 {
      if groups.length() > 0 {
        let _ = groups.pop()
      }
    }
    i = i + 1
  }
  out
}

///|
/// True when the innermost open parenthesis is an **expression** group (a
/// function argument list) rather than a query group (subquery / derived
/// table). A keyword found there is not SQL structure (R271).
fn in_expression_group(groups : Array[Bool]) -> Bool {
  if groups.length() == 0 {
    false
  } else {
    !groups[groups.length() - 1]
  }
}

///|
/// Decides whether the parenthesis group starting at `from` is a query group:
/// true when its first word is `SELECT` or `WITH` (identifier-bounded,
/// case-insensitive). `tl` is already lowercased.
///
/// R272: comments are trivia, not the group's first word. The old scan only
/// skipped whitespace, so a perfectly legal `FROM (/* note */ SELECT …)` or
/// `FROM (\n-- note\nSELECT …)` classified the group as an **expression**
/// group; every keyword inside it was then treated as non-structure and the
/// subquery's real `FROM` produced no read edge at all (deps/plan/lint all
/// saw zero tables, rc=0). Skip `--` line comments and `/* … */` blocks too.
fn group_starts_query(tl : String, from : Int32) -> Bool {
  let n = tl.length()
  let mut i = from
  let mut scanning = true
  while i < n && scanning {
    let c = tl[i]
    if c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D {
      i = i + 1
    } else if c == 0x2D && i + 1 < n && tl[i + 1] == 0x2D {
      while i < n && tl[i] != 0x0A {
        i = i + 1
      }
    } else if c == 0x2F && i + 1 < n && tl[i + 1] == 0x2A {
      i = i + 2
      let mut closed = false
      while i + 1 < n {
        if tl[i] == 0x2A && tl[i + 1] == 0x2F {
          i = i + 2
          closed = true
          break
        }
        i = i + 1
      }
      if !closed {
        i = n
      }
    } else {
      scanning = false
    }
  }
  /// R279: `(VALUES …)` is a query expression too, not a parenthesized table
  /// reference — without it the FROM-clause walker descended into
  /// `FROM (VALUES (1),(2)) AS v(x)` and read `values` as a phantom table.
  has_prefix_ci_word(tl[i:], "select") ||
  has_prefix_ci_word(tl[i:], "with") ||
  has_prefix_ci_word(tl[i:], "values")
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
