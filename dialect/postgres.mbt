// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: PostgreSQL implementation (W3 second dialect).
//
// Scope (per PLAN.md W3): prove the Dialect trait is pluggable — adding a
// dialect is one struct + one impl, no core changes. Syntax full-coverage is
// explicitly out of scope; the known difference points are documented here
// and exercised by the dialect diff report (`@dialect_diff`):
//
// - Identifier quoting: PostgreSQL double-quotes identifiers; an embedded
//   `"` is escaped by doubling it (Spark: backticks, embedded `` ` `` doubled).
// - Parameter placeholders: this template language uses named `${name}`
//   placeholders, which vsql consumes during render in every dialect. The
//   native parameterized-query convention still differs — PostgreSQL uses
//   positional `$1`/`$2`/… placeholders (no named parameters); Spark SQL has
//   no positional placeholders at all (literals only, or bind variables in
//   the catalog API).
// - Type mapping: Spark SQL -> PostgreSQL logical type mapping via
//   `pg_type`; unmapped types pass through unchanged.
// - Spark-specific statements: `INSERT OVERWRITE TABLE` is rewritten to the
//   PostgreSQL equivalent (DELETE + INSERT, see `rewrite_insert_overwrite`).
//   Other Spark statements pass through unchanged.

///|
/// PostgreSQL dialect.
pub struct PostgresDialect {}

///|
pub fn PostgresDialect::PostgresDialect() -> PostgresDialect {
  PostgresDialect::{ }
}

///|
pub impl Dialect for PostgresDialect with fn name(_) {
  "postgres"
}

///|
/// Quotes an identifier with double quotes; embedded double quotes are
/// doubled (PostgreSQL escape rule).
pub impl Dialect for PostgresDialect with fn escape_ident(_, id : String) {
  let sb = StringBuilder()
  sb.write_stringview("\"")
  let mut rest : StringView = id
  while rest.length() > 0 {
    match rest.find("\"") {
      None => {
        sb.write_stringview(rest)
        break
      }
      Some(p) => {
        sb.write_stringview(rest[0:p])
        sb.write_stringview("\"\"")
        rest = rest[p + 1:]
      }
    }
  }
  sb.write_stringview("\"")
  sb.to_string()
}

///|
/// Statement-level rewrite (W8): Spark `INSERT OVERWRITE TABLE` -> the
/// PostgreSQL equivalent (DELETE + INSERT overwrite semantics). See
/// `rewrite_insert_overwrite` below. Everything else passes through.
pub impl Dialect for PostgresDialect with fn transform_statement(
  _,
  stmt : String,
) -> String {
  rewrite_insert_overwrite(stmt)
}

///|
/// Document-level transform for a dialect (R251).
///
/// `transform_statement` is statement-level, but the MCP/playground adapters
/// hand it the WHOLE rendered document. For PostgreSQL that meant only the
/// first `INSERT OVERWRITE` was rewritten and a later one passed through as
/// invalid PostgreSQL syntax (the same class as R250 in the CLI). Split into
/// top-level statements and rewrite each; documents where nothing changes are
/// returned byte-identically (identity stays identity).
pub fn transform_document(d : &Dialect, text : String) -> String {
  match transform_document_checked(d, text) {
    Ok(s) => s
    // R277: 动态分区无法表达成静态 DELETE。旧接口保持「原样透传」——半改写
    // 的文档（部分语句 DELETE+INSERT、另一条还是 Spark 语法）比原样更坏；
    // 需要 fail-closed 的调用方（CLI / MCP）走 checked 形态显式报错。
    Err(_) => text
  }
}

///|
/// R277: `transform_document` with an explicit error channel.
///
/// The PostgreSQL rewrite of `INSERT OVERWRITE` needs a **static** DELETE
/// predicate. A Spark dynamic partition (`PARTITION (dt)` / `PARTITION (dt, hr)`)
/// has no `=` for that key — the old code pasted the bare column name into
/// WHERE (`DELETE FROM t WHERE dt`, `… AND hr`), which is not valid PostgreSQL
/// (a boolean expression is required) and exited 0. Measured:
/// `INSERT OVERWRITE TABLE t PARTITION (dt) SELECT …` → `DELETE FROM t WHERE dt;`
/// and `PARTITION (dt='x', hr)` → `DELETE FROM t WHERE dt='x' AND hr;`.
/// Faking a predicate (bare key → `IS NOT NULL`) would delete the wrong rows,
/// so the honest answer is a diagnostic: `Err(message)` for the caller to
/// surface as a hard failure instead of emitting broken SQL.
pub fn transform_document_checked(
  d : &Dialect,
  text : String,
) -> Result[String, String] {
  if d.name() != "postgres" {
    return Ok(d.transform_statement(text))
  }
  let stmts = @core.split_statements(text)
  if stmts.length() <= 1 {
    return rewrite_insert_overwrite_checked(text)
  }
  let parts : Array[String] = []
  let mut changed = false
  for s in stmts {
    let r = match rewrite_insert_overwrite_checked(s) {
      Ok(v) => v
      Err(message) => return Err(message)
    }
    if r != s {
      changed = true
    }
    parts.push(r)
  }
  if !changed {
    return Ok(text)
  }
  let sb = StringBuilder()
  let mut first = true
  for p in parts {
    if first {
      first = false
    } else {
      sb.write_string("\n")
    }
    sb.write_string(p)
  }
  let body = sb.to_string()
  if text.has_suffix("\n") {
    Ok(body + "\n")
  } else {
    Ok(body)
  }
}

///|
/// Rewrites Spark `INSERT OVERWRITE TABLE <table> [PARTITION (col = val)]`
/// into the PostgreSQL equivalent: `DELETE FROM <table> [WHERE col = val]`
/// followed by `INSERT INTO <table> ...` (the remainder, verbatim).
///
/// - Matching is case-insensitive on the keywords; the SELECT body is kept
///   verbatim (render placeholders already resolved upstream).
/// - `INSERT OVERWRITE DIRECTORY ...` (filesystem target) and every other
///   statement pass through unchanged (identity) — PostgreSQL has no
///   equivalent for a filesystem write.
pub fn rewrite_insert_overwrite(stmt : String) -> String {
  match rewrite_insert_overwrite_checked(stmt) {
    Ok(s) => s
    // R277: 动态分区（`PARTITION (dt)`）不可静态表达 → 原样透传；
    // fail-closed 的调用方走 checked 形态（见 transform_document_checked）。
    Err(_) => stmt
  }
}

///|
/// R277: `rewrite_insert_overwrite` with an error channel. `Err` currently
/// means「PARTITION 里有动态分区列（无 `=`）」——那是 Spark 的「按查询结果写
/// 分区」，PostgreSQL 的静态 `DELETE … WHERE` 表达不了；旧实现把裸列名塞进
/// WHERE，产出 `DELETE FROM t WHERE dt` / `… AND hr` 这种非法 SQL（rc=0、
/// 无诊断）。只有 `key = 'literal'` 形态的静态分区可以改写。
pub fn rewrite_insert_overwrite_checked(
  stmt : String,
) -> Result[String, String] {
  // R257: leading comment / blank lines must not hide the statement. A Spark
  // job almost always documents the load right above it (`-- refresh daily`),
  // and the prefix check used to look at the raw head of the chunk, so ANY
  // comment above `INSERT OVERWRITE TABLE` silently disabled the rewrite and
  // the Spark statement leaked into PostgreSQL output (exit 0).
  let (lead, core) = split_leading_trivia(stmt)
  // R273: a leading CTE clause does not move the write out of reach. Spark
  // accepts `WITH src AS (...) INSERT OVERWRITE TABLE t SELECT ...`; the old
  // prefix check only looked at the statement head (`with`), so the whole
  // statement passed through verbatim — Spark syntax leaked into PostgreSQL
  // output at exit 0 with no diagnostic (BUG-102 的同族，只是又深了一层).
  // The CTE clause belongs to the INSERT statement in PostgreSQL too, so the
  // DELETE stays first and the CTE rides along with the INSERT:
  //     DELETE FROM t;  WITH src AS (...) INSERT INTO t SELECT ...
  //
  // R284: 关键字之间的空白不限于单个 ASCII 空格 —— 旧实现用固定前缀
  // `"insert overwrite table "` 做 `has_prefix`，于是 `INSERT\nOVERWRITE
  // TABLE t` / `INSERT  OVERWRITE TABLE t` / `<TAB>` 分隔这些合法排版整条漏改，
  // Spark 语法原样漏进 PostgreSQL 产物（rc=0、无诊断）。与 R269 的「表名只认
  // 空格」同族：改为按词边界 + 空白游标匹配三个关键字（与 CTE 路径的
  // find_top_level_insert_overwrite 同一判据）。
  let cte_head = if insert_overwrite_head_end(core) >= 0 {
    0
  } else if starts_with_ci_word(core, 0, "with") {
    find_top_level_insert_overwrite(core)
  } else {
    -1
  }
  if cte_head < 0 {
    return Ok(stmt)
  }
  let cte_part = core[0:cte_head].trim().to_owned()
  let core = core[cte_head:]
  let head_end = insert_overwrite_head_end(core)
  if head_end < 0 {
    return Ok(stmt)
  }
  let body_start = head_end
  // table name: up to the first whitespace character.
  //
  // R269: the scan used to stop at the ASCII space only (0x20), so the very
  // common layout
  //     INSERT OVERWRITE TABLE dwd.t
  //     SELECT * FROM ods.s;
  // swallowed the next line into the table name and emitted
  //     DELETE FROM dwd.t
  //     SELECT;
  //     INSERT INTO dwd.t SELECT * FROM ods.s;
  // — an unqualified, malformed DELETE of the whole table. A `<TAB>` before
  // `PARTITION (...)` had the same effect (`DELETE FROM dwd.t<TAB>PARTITION;`,
  // predicate lost). Any of the four whitespace bytes ends the name.
  let n = core.length()
  let mut ts = body_start
  while ts < n && is_space_code(core[ts].to_int()) {
    ts += 1
  }
  // R284: `TABLE` must be separated from the table name by whitespace.
  if ts == body_start || ts >= n {
    return Ok(stmt)
  }
  let mut i = ts
  while i < n && !is_space_code(core[i].to_int()) {
    i += 1
  }
  let table = core[ts:i].to_owned()
  let mut where_clause = ""
  // optional PARTITION (col = val) — single-column Spark style
  // (i points at the space right after the table name)
  //
  // R250: the partition clause is sliced from the ORIGINAL `stmt`, not the
  // lowercased `low`. Taking it from `low` silently lowercased the column
  // and literal (`PARTITION (region='EU-West')` -> `WHERE region='eu-west'`),
  // so the DELETE targeted the wrong partition. The matching `)` is found
  // quote-aware via `closing_paren` — the old `find(")")` stopped at a `)`
  // inside a quoted literal (`PARTITION (label='a)b')`), emitting a truncated
  // `WHERE label='a` and corrupting the whole rewrite.
  // Skip the whitespace after the table name before testing `PARTITION`:
  // `TABLE t  PARTITION (...)` (two spaces) used to miss the single-space
  // prefix check and drop the predicate entirely.
  let mut j = i
  while j < n && is_space_code(core[j].to_int()) {
    j += 1
  }
  let tail = core[j:]
  let tail_low = tail.to_lower()
  if tail_low.has_prefix("partition") {
    match tail.find("(") {
      Some(o) =>
        match closing_paren(tail, o) {
          Some(c) => {
            let part = tail[o + 1:c].trim().to_owned()
            // R257: multi-column partitions are legal Spark
            // (`PARTITION (dt='x', region='EU')`). Pasting the raw pair list
            // into `WHERE` produced `WHERE dt='x', region='EU'` — invalid
            // SQL. Split on top-level commas and join with ` AND `.
            let conds : Array[String] = []
            for p in split_top_level_commas(part) {
              let t = p.trim().to_owned()
              if !t.is_empty() {
                // R277: 动态分区列（无 `=`）不能当 WHERE 条件用。裸列名塞进
                // DELETE 产出 `WHERE dt` / `… AND hr`（非法 SQL、rc=0）；
                // 补 `IS NOT NULL` 之类会删错数据。判为不可改写，交调用方报错。
                if !is_static_partition_predicate(t) {
                  return Err(
                    "E_DIALECT_PARTITION: dynamic partition key '" +
                    t +
                    "' in PARTITION(...) has no `=` value — a Spark dynamic partition cannot be expressed as a PostgreSQL DELETE predicate (only `key = 'literal'` partitions are rewritten)",
                  )
                }
                conds.push(t)
              }
            }
            where_clause = " WHERE " + conds.join(" AND ")
            i = j + c + 1
          }
          None => return Ok(stmt)
        }
      None => return Ok(stmt)
    }
  } else {
    i = j
  }
  let select_body = core[i:].to_owned()
  let sb = StringBuilder()
  sb.write_stringview(lead)
  sb.write_string("DELETE FROM ")
  sb.write_string(table)
  sb.write_string(where_clause)
  sb.write_string(";\n")
  if !cte_part.is_empty() {
    // R273: the CTE clause belongs to the INSERT statement, so it goes after
    // the DELETE and before `INSERT INTO`.
    sb.write_string(cte_part)
    sb.write_string("\n")
  }
  sb.write_string("INSERT INTO ")
  sb.write_string(table)
  sb.write_string(" ")
  sb.write_string(select_body.trim().to_owned())
  Ok(sb.to_string())
}

///|
/// R277: true when a `PARTITION (...)` entry is a **static** predicate — it
/// carries a top-level `=` outside quotes/parentheses (`dt='2026-01-01'`,
/// `dt = 'x'`). A bare column (`dt`, `hr`) is a Spark *dynamic* partition and
/// yields `false`. Quote/paren aware so a value such as `dt='a=b'` still counts.
fn is_static_partition_predicate(t : String) -> Bool {
  let n = t.length()
  let mut depth : Int32 = 0
  let mut in_quote = false
  let mut i = 0
  while i < n {
    let c = t[i].to_int()
    if in_quote {
      if c == 0x27 {
        if i + 1 < n && t[i + 1].to_int() == 0x27 {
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
    } else if c == 0x3D && depth == 0 {
      return true
    }
    i = i + 1
  }
  false
}

///|
/// True when `s` has `word` at `i` with identifier boundaries, case-insensitive
/// (ASCII). Used by the CTE detection below (R273).
fn starts_with_ci_word(s : StringView, i : Int32, word : String) -> Bool {
  let n = s.length()
  let m = word.length()
  if i + m > n {
    return false
  }
  if i > 0 && is_ident_code(s[i - 1].to_int()) {
    return false
  }
  let mut k = 0
  while k < m {
    if lower_code(s[i + k].to_int()) != lower_code(word[k].to_int()) {
      return false
    }
    k = k + 1
  }
  i + m == n || !is_ident_code(s[i + m].to_int())
}

///|
/// Char offset of the top-level `INSERT OVERWRITE TABLE ` keyword sequence in
/// `s`, or -1. Paren / quote / comment aware, so a nested statement inside a
/// CTE body (or a mention inside a literal or a comment) never matches (R273).
fn find_top_level_insert_overwrite(s : String) -> Int32 {
  let n = s.length()
  let mut depth : Int32 = 0
  let mut in_quote = false
  let mut in_dquote = false
  let mut in_bquote = false
  let mut i : Int32 = 0
  while i < n {
    let c = s[i].to_int()
    if in_quote {
      if c == 0x27 {
        if i + 1 < n && s[i + 1].to_int() == 0x27 {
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
        if i + 1 < n && s[i + 1].to_int() == 0x22 {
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
        if i + 1 < n && s[i + 1].to_int() == 0x60 {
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
      i = i + 1
      continue
    }
    if c == 0x22 {
      in_dquote = true
      i = i + 1
      continue
    }
    if c == 0x60 {
      in_bquote = true
      i = i + 1
      continue
    }
    if c == 0x2D && i + 1 < n && s[i + 1].to_int() == 0x2D {
      while i < n && s[i].to_int() != 0x0A {
        i = i + 1
      }
      continue
    }
    if c == 0x2F && i + 1 < n && s[i + 1].to_int() == 0x2A {
      let mut k = i + 2
      let mut closed = false
      while k + 1 < n {
        if s[k].to_int() == 0x2A && s[k + 1].to_int() == 0x2F {
          closed = true
          k = k + 2
          break
        }
        k = k + 1
      }
      i = if closed { k } else { n }
      continue
    }
    if c == 0x28 {
      depth = depth + 1
    } else if c == 0x29 {
      depth = depth - 1
    } else if depth == 0 &&
      (c == 0x49 || c == 0x69) &&
      starts_with_ci_word(s, i, "insert") {
      // `insert` must be followed by `overwrite table ` to be the Spark form.
      let mut k = i + 6
      while k < n && is_space_code(s[k].to_int()) {
        k = k + 1
      }
      if starts_with_ci_word(s, k, "overwrite") {
        k = k + 9
        while k < n && is_space_code(s[k].to_int()) {
          k = k + 1
        }
        if starts_with_ci_word(s, k, "table") {
          return i
        }
      }
    }
    i = i + 1
  }
  -1
}

///|
/// R284: Char offset right after the statement-head `INSERT OVERWRITE TABLE`
/// keyword sequence (case-insensitive, any whitespace bytes between words,
/// identifier boundaries enforced), or -1. The head used to be checked with a
/// literal `"insert overwrite table "` prefix, so newline/TAB/double-space
/// layouts (`INSERT\nOVERWRITE TABLE t`) slipped past the rewrite and leaked
/// Spark syntax into PostgreSQL output at exit 0.
fn insert_overwrite_head_end(s : StringView) -> Int32 {
  let n = s.length()
  if !starts_with_ci_word(s, 0, "insert") {
    return -1
  }
  let mut k = 6
  let mut saw_space = false
  while k < n && is_space_code(s[k].to_int()) {
    saw_space = true
    k = k + 1
  }
  if !saw_space || !starts_with_ci_word(s, k, "overwrite") {
    return -1
  }
  k = k + 9
  saw_space = false
  while k < n && is_space_code(s[k].to_int()) {
    saw_space = true
    k = k + 1
  }
  if !saw_space || !starts_with_ci_word(s, k, "table") {
    return -1
  }
  k + 5
}

///|
/// ASCII identifier char code check (CTE detection helper, R273).
fn is_ident_code(c : Int32) -> Bool {
  (c >= 0x41 && c <= 0x5A) ||
  (c >= 0x61 && c <= 0x7A) ||
  (c >= 0x30 && c <= 0x39) ||
  c == 0x5F
}

///|
/// ASCII lowercase of a char code (identity for everything else).
fn lower_code(c : Int32) -> Int32 {
  if c >= 0x41 && c <= 0x5A {
    c + 32
  } else {
    c
  }
}

///|
/// Splits `stmt` into (leading trivia, code). Leading trivia is the exact
/// prefix made of blank lines, `--` line comments and `/* ... */` block
/// comments; `code` starts at the first real statement character (R257).
///
/// R271: 旧实现按「整行」判定注释 —— 一行里先有 `/* note */` / `/* …` +
/// 收尾行,后面紧跟代码时被整行当 trivia 吞掉,于是
/// `/* note */ INSERT OVERWRITE TABLE t SELECT 1;` 的前缀检查看不到
/// `insert overwrite table`,**整条 Spark 语法原样漏进 PostgreSQL 产物**
/// (rc=0、无任何诊断)。现在按字符游标消耗 trivia:同行注释结束后继续看
/// 下一个字符,代码在哪就从哪开始。
fn split_leading_trivia(s : String) -> (String, String) {
  let n = s.length()
  let mut i = 0
  while i < n {
    let c = s[i].to_int()
    if c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D {
      i = i + 1
      continue
    }
    if c == 0x2D && i + 1 < n && s[i + 1].to_int() == 0x2D {
      while i < n && s[i].to_int() != 0x0A {
        i = i + 1
      }
      continue
    }
    if c == 0x2F && i + 1 < n && s[i + 1].to_int() == 0x2A {
      let mut k = i + 2
      let mut closed = false
      while k + 1 < n {
        if s[k].to_int() == 0x2A && s[k + 1].to_int() == 0x2F {
          closed = true
          k = k + 2
          break
        }
        k = k + 1
      }
      if !closed {
        // Unterminated block comment: not trivia (same as before — the caller
        // then sees a non-`INSERT` head and passes the statement through).
        break
      }
      i = k
      continue
    }
    break
  }
  (s[0:i].to_owned(), s[i:].to_owned())
}

///|
fn is_space_code(c : Int32) -> Bool {
  c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D
}

///|
/// Splits on top-level commas (quote- and paren-aware; `''` escape honoured).
/// Used for the Spark multi-column `PARTITION (...)` pair list (R257).
fn split_top_level_commas(s : String) -> Array[String] {
  let out : Array[String] = []
  let n = s.length()
  let mut start = 0
  let mut depth : Int32 = 0
  let mut in_quote = false
  let mut i = 0
  while i < n {
    let c = s[i].to_int()
    if in_quote {
      if c == 0x27 {
        if i + 1 < n && s[i + 1].to_int() == 0x27 {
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
    } else if c == 0x2C && depth == 0 {
      out.push(s[start:i].to_owned())
      start = i + 1
      i = i + 1
      continue
    }
    i = i + 1
  }
  out.push(s[start:].to_owned())
  out
}

///|
/// Returns the index of the `)` that closes the `(` at `open_idx`, counting
/// nested parentheses and skipping `)` inside single-quoted literals (with
/// `''` escape). `None` when unterminated. Used by the PARTITION rewrite so a
/// `)` inside a quoted partition value does not truncate the clause.
fn closing_paren(s : StringView, open_idx : Int32) -> Int32? {
  let n = s.length()
  let mut i = open_idx
  let mut depth : Int32 = 0
  let mut in_quote = false
  while i < n {
    let c = s[i].to_int()
    if in_quote {
      if c == 0x27 {
        if i + 1 < n && s[i + 1].to_int() == 0x27 {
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
        return Some(i)
      }
    }
    i = i + 1
  }
  None
}

///|
/// Spark SQL -> PostgreSQL type mapping (logical names, lowercase).
/// Unmapped types are returned unchanged (pass-through principle).
pub fn pg_type(spark_type : String) -> String {
  match spark_type.to_lower() {
    "string" => "text"
    "varchar" => "text"
    "char" => "character"
    "boolean" => "boolean"
    "int" => "int4"
    "integer" => "int4"
    "bigint" => "int8"
    "smallint" => "int2"
    "tinyint" => "int2"
    "double" => "float8"
    "float" => "float4"
    "decimal" => "numeric"
    "timestamp" => "timestamp"
    "date" => "date"
    "binary" => "bytea"
    x => x
  }
}

///|
/// Native parameterized-query placeholder convention per dialect (note
/// field of the dialect diff report). vsql's own template placeholders are
/// named `${name}` and are consumed at render time in every dialect.
pub fn pg_param_note() -> String {
  "PostgreSQL: positional $1, $2, … (no named parameters)  |  " +
  "Spark SQL: no positional placeholders (literals or catalog bind variables)"
}
