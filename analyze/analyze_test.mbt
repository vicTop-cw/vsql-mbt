// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: pass-through report tests.

///|
test "pass_through_report counts raw lines" {
  match @core.scan("--@var a 1\nSELECT 1;\n--@check c > 0\nSELECT 2;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let r = @analyze.pass_through_report(doc)
      assert_eq(r.total_lines, 4)
      assert_eq(r.pass_through_lines, 2)
      assert_eq(r.lines[0], 2)
      assert_eq(r.lines[1], 4)
    }
  }
}

///|
test "split_stmt_blocks: inline terminator keeps the SQL on that line" {
  // 回归锁（BUG-8）：`SELECT 1 --}` 曾被整行判为纯注解而丢弃。
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("--@loop i in 1..2 {\nSELECT 1 --}"),
  )
  assert_eq(blocks.length(), 1)
  assert_true(blocks[0].text.contains("SELECT 1"))
}

///|
test "split_stmt_blocks: single-line block stays one node and keeps SQL" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("--@block b { SET x=1; --}\nSELECT 2;"),
  )
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("SET x=1"))
  assert_true(blocks[1].text.contains("SELECT 2"))
}

///|
test "split_stmt_blocks: loop terminator is not a statement" {
  // 回归锁（BUG-7）：`--@endloop` 曾被当成独立语句节点。
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("--@loop i in 1..2\nSELECT 1;\n--@endloop\n"),
  )
  assert_eq(blocks.length(), 1)
  assert_true(blocks[0].text.contains("SELECT 1"))
}

///|
test "split_stmt_blocks: block body with blank line stays one node" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("--@block b {\nSET a=1;\n\nSET b=2;\n--}\n"),
  )
  assert_eq(blocks.length(), 1)
  assert_true(blocks[0].text.contains("SET a=1"))
  assert_true(blocks[0].text.contains("SET b=2"))
}

///|
/// R282: a block whose lines carry no SQL (directives / comments only) is not
/// a statement. The old `is_directive_only` ended with `!seen` — `true` only
/// for empty text, which both call sites had already rejected — so the guard
/// never fired: a `--@check` / `--@depgate` group separated from its SQL by a
/// blank line became its own `plan.statements[]` node with `deps: []`.
test "split_stmt_blocks: directive-only block is not a statement (R282)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines(
      "--@check rowcount >= 1\n--@depgate need=ods.dim\n\nSELECT * FROM ods.a;\n",
    ),
  )
  assert_eq(blocks.length(), 1)
  assert_true(blocks[0].text.contains("SELECT * FROM ods.a"))
  assert_false(blocks[0].text.contains("--@check"))
}

///|
/// R282: the same ghost-node shape for a **comment**-only block (the old
/// predicate only knew `--@` lines, so `-- a note` + blank line + SQL landed a
/// comment-only "statement" in plan.json / plan.db / deps).
test "split_stmt_blocks: comment-only block is not a statement (R282)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines(
      "-- nightly load note\n/* still a note */\n\nSELECT 1;\n",
    ),
  )
  assert_eq(blocks.length(), 1)
  assert_true(blocks[0].text.contains("SELECT 1"))
}

///|
/// R282: a dangling terminator block (`--}` alone) is dropped, while the BUG-8
/// rule stays intact: a line that holds SQL **before** `--}` is a statement.
test "split_stmt_blocks: lone terminator dropped, inline SQL kept (R282)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("--}\n\nSELECT 1 --}\n"),
  )
  assert_eq(blocks.length(), 1)
  assert_true(blocks[0].text.contains("SELECT 1"))
}

///|
/// R246: a `;` ending a line inside an open string literal is not a
/// terminator — the old splitter cut `SELECT 'a;` / `b' AS x;` into two nodes,
/// handing the plan two halves of one broken statement.
test "split_stmt_blocks: semicolon inside a multi-line literal does not split (R246)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("SELECT 'a;\nb' AS x;\nSELECT 2;\n"),
  )
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("SELECT 'a;\nb' AS x;"))
  assert_true(blocks[1].text.contains("SELECT 2"))
}

///|
/// R246: a trailing `-- comment` after the terminator must not hide the `;`
/// (`SELECT 1; -- note` used to merge with the next statement).
test "split_stmt_blocks: trailing comment after semicolon still ends the block (R246)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("SELECT 1; -- don't merge\nSELECT 2;\n"),
  )
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("SELECT 1;"))
  assert_true(blocks[1].text.contains("SELECT 2"))
}

///|
/// R246: an apostrophe inside a comment must not flip the quote state, which
/// used to swallow the next `;` and merge statements.
test "split_stmt_blocks: apostrophe in a comment does not corrupt quote state (R246)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("SELECT 1 -- don't\n;\nSELECT 2;\n"),
  )
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("SELECT 1"))
  assert_true(blocks[1].text.contains("SELECT 2"))
}

///|
/// R249: only `--@var {` opens a region. A line-form `--@var` whose value
/// carries a brace (or a mistyped legacy `--@var: …`) is not a block, so the
/// following `;` must still split statements. The old `contains("{")` check
/// swallowed the rest of the file into one plan node.
test "split_stmt_blocks: line-form --@var with a brace does not open a region (R249)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("--@var: A = '{\"a\":1}'\nSELECT 1;\nSELECT 2;\n"),
  )
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("SELECT 1"))
  assert_true(blocks[1].text.contains("SELECT 2"))
}

///|
/// R249: the block form (`--@var { … --}`) must keep opening one region, so a
/// `;` inside the var block still does not split statements.
test "split_stmt_blocks: block-form --@var still stays one node (R249)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines(
      "--@var {\nA <- upper('x');\nB <- lower('Y')\n--}\nSELECT '${A}';\n",
    ),
  )
  // 两个块：@var 区块(体内 `;` 未切分) + SELECT。
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("B <- lower"))
  assert_true(blocks[1].text.contains("SELECT '${A}'"))
}

///|
/// R254: a block comment holding an apostrophe (`/* don't */`) must not flip
/// the quote state — the R246 splitter then missed the following `;` and
/// silently merged statements (plan nodes / table deps polluted).
test "split_stmt_blocks: apostrophe in a block comment does not merge (R254)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("/* don't split */ SELECT 1;\nSELECT 2;\n"),
  )
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("SELECT 1"))
  assert_true(blocks[1].text.contains("SELECT 2"))
}

///|
/// R254: a `--` inside a double-quoted identifier is not a comment. The R246
/// splitter truncated the line there and merged the next statement.
test "split_stmt_blocks: double-quoted identifier keeps its dashes (R254)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines("SELECT \"a--b\" AS x;\nSELECT 2;\n"),
  )
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("\"a--b\""))
  assert_true(blocks[1].text.contains("SELECT 2"))
}

///|
/// R254: a multi-line block comment is comment text for the whole span — the
/// `;` and quote inside it must not terminate or merge statements.
test "split_stmt_blocks: multi-line block comment is transparent (R254)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines(
      "SELECT 1 /* it's;\nstill comment */ ;\nSELECT 2;\n",
    ),
  )
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("SELECT 1"))
  assert_true(blocks[1].text.contains("SELECT 2"))
}

///|
/// R267 (BUG-83): 语句块切分认美元引用 —— 体内的撇号不再翻引号状态, 两条
/// 语句不再被并成一段。
test "split_stmt_blocks: dollar-quoted body is data (R267)" {
  let blocks = @analyze.split_stmt_blocks(
    @analyze.split_sql_lines(
      "SELECT $tag$ it's ; not a split $tag$ AS x;\nSELECT 2 AS y;\n",
    ),
  )
  assert_eq(blocks.length(), 2)
  assert_true(blocks[0].text.contains("not a split"))
  assert_true(blocks[1].text.contains("SELECT 2"))
}

///|
/// R267: 段内语句块切分与 `DocSeg.stmts` 的计数必须是**同一口径** —— 否则
/// lint 按 `stmts` 游标做依赖归属时会错位(BUG-84/85 的根因)。
test "split_stmt_blocks and count_stmt_blocks agree (R267)" {
  let cases : Array[Array[String]] = [
    ["SELECT 1;", "SELECT 2;"],
    ["SELECT * FROM a", "", "SELECT * FROM b"],
    ["SELECT $tag$ ; $tag$;", "SELECT 2;"],
    ["SELECT $tag$ it's", "; $tag$;", "SELECT 2;"],
    ["SELECT `a;b`;", "SELECT 3;"],
    ["/* c; */ SELECT 1;", "--@render none", "SELECT 2;"],
  ]
  for lines in cases {
    let sb = StringBuilder()
    let mut first = true
    for l in lines {
      if !first {
        sb.write_char('\n')
      }
      sb.write_string(l)
      first = false
    }
    let blocks = @analyze.split_stmt_blocks(
      @analyze.split_sql_lines(sb.to_string()),
    )
    assert_eq(blocks.length(), @core.count_stmt_blocks(lines))
  }
}

///|
/// R268 invariant: a trailing newline does not add a line (the docs of
/// `split_sql_lines` / `count_lines` say so). The skip guard compared
/// `i + 1 == count_lines(text)`, which is off by one — every multi-line
/// rendered text got a phantom empty last line, so the trailing statement's
/// `end_line` pointed one past the real last line.
test "split_sql_lines: trailing newline adds no phantom line (R268)" {
  assert_eq(@analyze.split_sql_lines("SELECT 1\n").length(), 1)
  assert_eq(@analyze.split_sql_lines("SELECT 1").length(), 1)
  assert_eq(@analyze.split_sql_lines("a\nb\n").length(), 2)
  assert_eq(@analyze.split_sql_lines("a\n\nb\n").length(), 3)
  // The last real line still carries its text and 1-based number.
  let ls = @analyze.split_sql_lines("a\nb\n")
  assert_eq(ls[1].line, 2)
  assert_eq(ls[1].text, "b")
  // The trailing statement's block end is the real last line.
  let blocks = @analyze.split_stmt_blocks(@analyze.split_sql_lines("a\nb"))
  assert_eq(blocks.length(), 1)
  assert_eq(blocks[0].end_line, 2)
}
