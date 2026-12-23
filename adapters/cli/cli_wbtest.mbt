// SPDX-License-Identifier: Apache-2.0
// White-box tests for the CLI path helpers (W5).

///|
/// W5 defect: `dirname_of` only scanned `/` (0x2F), so Windows paths
/// (`E:\...\daily_etl.vsql`) produced an empty base and `--@sql` fragments
/// resolved against the wrong directory (`fragment not found` + panic).
/// These cases pin both separators so the regression cannot come back.

///|
/// Mixed case engineered to be **discriminating**: the last separator is a
/// backslash, so the pre-fix implementation (which only scanned `/`) returns
/// `a/b` and this case goes red. The naive variant `E:\AI/vsql-mbt\t.vsql`
/// was NOT discriminating (the `/` happened to be last).
test "dirname_of: mixed separators" {
  assert_eq(dirname_of("a/b\\c\\t.vsql"), "a/b\\c")
}

///|
test "dirname_of: windows separator" {
  assert_eq(
    dirname_of("E:\\IDEProjects\\AI\\vsql-mbt\\examples\\daily_etl.vsql"),
    "E:\\IDEProjects\\AI\\vsql-mbt\\examples",
  )
}

///|
/// Same-separator-family case where the tail component itself carries a
/// forward slash (`...\examples/t.vsql`): the base must still come out of the
/// last separator. Distinct name keeps `moon`'s duplicate-test check quiet.
test "dirname_of: mixed separators (forward-slash tail)" {
  assert_eq(
    dirname_of("E:\\AI/vsql-mbt\\examples/t.vsql"),
    "E:\\AI/vsql-mbt\\examples",
  )
}

///|
test "dirname_of: no separator" {
  assert_eq(dirname_of("t.vsql"), "")
}

///|
/// Windows trailing separator: base must not keep the separator.
test "dirname_of: windows trailing separator" {
  assert_eq(dirname_of("E:\\dir\\"), "E:\\dir")
}

///|
test "join_path: empty base keeps relative path" {
  assert_eq(join_path("", "frag.sql"), "frag.sql")
}

///|
/// Joined results always use `/` (plan-side paths stay POSIX-shaped); the OS
/// accepts the mixed form on Windows as well.
test "join_path: joins with forward slash" {
  assert_eq(join_path("E:\\dir", "frag.sql"), "E:\\dir/frag.sql")
  assert_eq(join_path("a/b", "c.sql"), "a/b/c.sql")
}

// ── 边界审视叶（T0.1.3）：空输入 / 极值 / 非法输入 / 资源极限 ──
//
// 输入域四问（逐项给出用例或显式声明不适用）：
//   空输入   -> 用例 1/2（空串、空基 join）
//   极值     -> 用例 3/4/5（UNC、盘根、千字符长路径）
//   非法输入 -> 用例 6（只含分隔符；`..` 不归一——由调用方负责规范化）
//   资源极限 -> 声明不适用：纯线性扫描 + 单次切片，无递归/无分配放大

///|
test "boundary: empty path has no directory" {
  assert_eq(dirname_of(""), "")
}

///|
test "boundary: empty base join keeps relative path" {
  assert_eq(join_path("", ""), "")
  assert_eq(join_path("", "f.sql"), "f.sql")
}

///|
/// 极值：UNC 形态 `\\srv\share\dir\t.vsql` —— 取最后一个反斜杠为界，
/// 前导双反斜杠原样保留（不做归一化）。
test "boundary: unc path" {
  assert_eq(dirname_of("\\\\srv\\share\\dir\\t.vsql"), "\\\\srv\\share\\dir")
}

///|
/// 极值：盘根 `C:\t.vsql` -> 基为 `C:`；join 后为 `C:/f.sql`（POSIX 形态，Windows 可解析）。
test "boundary: drive root" {
  assert_eq(dirname_of("C:\\t.vsql"), "C:")
  assert_eq(join_path(dirname_of("C:\\t.vsql"), "f.sql"), "C:/f.sql")
}

///|
/// 极值：千字符级长路径 —— 线性扫描无长度上限；用「被切掉的后缀长度」做稳健断言
/// （避免手算 400 字符基数出错）。
test "boundary: long path" {
  let mut seg = ""
  let mut i = 0
  while i < 100 {
    seg = seg + "seg\\"
    i = i + 1
  }
  let p = "E:\\" + seg + "t.vsql"
  assert_eq(p.length() - dirname_of(p).length(), 7) // "\" + "t.vsql"
}

///|
/// 非法输入：只含分隔符 -> 保留除最后一个分隔符外的部分（不抛错、不归一化）。
test "boundary: only separators" {
  assert_eq(dirname_of("\\\\"), "\\")
  assert_eq(dirname_of("/"), "")
}

///|
/// 尾分隔符：base 已带分隔符时不得产生双分隔符（本轮加固，见 T0.1.3 交付物）。
test "boundary: join_path with trailing separator" {
  assert_eq(join_path("E:\\dir\\", "f.sql"), "E:\\dir\\f.sql")
  assert_eq(join_path("E:\\dir/", "f.sql"), "E:\\dir/f.sql")
}

///|
/// T19.1:`run` 是合法子命令(R1:输出执行就绪产物,零执行)。
test "split_command: run subcommand recognized" {
  match split_command(["run", "t.vsql"]) {
    (cmd, rest) => {
      assert_eq(cmd, "run")
      assert_eq(rest.length(), 1)
    }
  }
}

///|
test "dialect_flag: accepted on either side of the template path" {
  assert_eq(dialect_flag(["t.vsql", "--dialect", "postgres"]), "postgres")
  assert_eq(dialect_flag(["--dialect", "pg", "t.vsql"]), "pg")
  assert_eq(dialect_flag(["t.vsql"]), "spark")
}

///|
/// R244: `rest` is argv *after* the subcommand, so a leading flag sits at
/// index 0. The old helpers started at 1 and silently ignored it —
/// `emit-sql --date 20261203 t.vsql` passed date expressions through as text,
/// and `run --db x.db t.vsql` dropped the database.
test "R244: leading value flags are honored at index 0" {
  assert_eq(date_flag(["--date", "20261203", "t.vsql"]), Some("20261203"))
  assert_eq(date_flag(["t.vsql", "--date", "20261203"]), Some("20261203"))
  assert_eq(date_flag(["t.vsql"]), None)
  assert_eq(db_flag(["--db", "x.db", "t.vsql"]), Some("x.db"))
  assert_eq(db_flag(["t.vsql", "--db", "x.db"]), Some("x.db"))
  assert_eq(db_flag(["t.vsql"]), None)
  assert_true(
    render_mode_flag(["--render-mode", "strict", "t.vsql"])
    is @core.StrictExecute,
  )
  assert_true(
    render_mode_flag(["t.vsql", "--render-mode", "strict"])
    is @core.StrictExecute,
  )
  assert_true(render_mode_flag(["t.vsql"]) is @core.Lenient)
}

///|
test "dialect normalization: spark/postgres/mysql and aliases" {
  assert_eq(normalize_dialect_name("spark"), Ok("spark"))
  assert_eq(normalize_dialect_name("postgres"), Ok("pg"))
  assert_eq(normalize_dialect_name("pg"), Ok("pg"))
  // R222: mysql 有专属渲染器，normalize 直通。
  assert_eq(normalize_dialect_name("mysql"), Ok("mysql"))
  assert_true(
    normalize_dialect_name("oracle") is Err(_), // 无渲染器仍拒绝
  )
}

///|
test "emit-sql pipeline: postgres rewrites insert overwrite exactly" {
  let rendered = "INSERT OVERWRITE TABLE dwd.orders_daily PARTITION (dt='2026-11-28')\n" +
    "SELECT id FROM ods.orders WHERE dt='2026-11-28';"
  let expected = "DELETE FROM dwd.orders_daily WHERE dt='2026-11-28';\n" +
    "INSERT INTO dwd.orders_daily SELECT id FROM ods.orders WHERE dt='2026-11-28';"
  assert_eq(emit_sql_with_dialect(rendered, "postgres"), expected)
  assert_eq(emit_sql_with_dialect(rendered, "pg"), expected)
}

///|
test "emit-sql pipeline: postgres rewrites EVERY insert overwrite (R250)" {
  // R250: 旧实现把整份渲染文本一次丢给 statement-level 重写,只有首条
  // INSERT OVERWRITE 命中前缀,其余原样透传成非法 PG 语法。
  let rendered = "INSERT OVERWRITE TABLE a PARTITION (dt='X') SELECT 1;\n" +
    "INSERT OVERWRITE TABLE b PARTITION (dt='Y') SELECT 2;"
  let expected = "DELETE FROM a WHERE dt='X';\nINSERT INTO a SELECT 1;\n" +
    "DELETE FROM b WHERE dt='Y';\nINSERT INTO b SELECT 2;"
  assert_eq(emit_sql_with_dialect(rendered, "postgres"), expected)
}

///|
test "emit-sql pipeline: spark preserves insert overwrite" {
  let rendered = "INSERT OVERWRITE TABLE dwd.t SELECT 1;"
  assert_eq(emit_sql_with_dialect(rendered, "spark"), rendered)
}

///|
test "emit-sql pipeline: postgres keeps identity for unchanged documents (R255)" {
  // R255: the local split/re-join path normalized the separator to a single
  // `\n`, so `emit-sql --dialect postgres` on a document with nothing to
  // rewrite dropped the blank lines between statements. Identity must stay
  // identity (same contract as `transform_document`).
  let rendered = "SELECT 1;\n\nSELECT 2;\n"
  assert_eq(emit_sql_with_dialect(rendered, "postgres"), rendered)
  // 双引号标识符内的 `;` 不得切分(R255):PG 标识符可以合法含分号。
  let quoted = "INSERT OVERWRITE TABLE t SELECT \"a;b\" FROM s;\nSELECT 2;"
  assert_eq(
    emit_sql_with_dialect(quoted, "postgres"),
    "DELETE FROM t;\nINSERT INTO t SELECT \"a;b\" FROM s;\nSELECT 2;",
  )
}

///|
test "doctor: exact in-memory checks pass without sample files" {
  assert_true(doctor_main())
}

///|
/// R198 回归：子命令白名单是 usage 门的单一真源——拼错的子命令
/// （如 `lnt`）必须判未知，否则会被 split_command 静默当成 emit-sql。
test "is_known_command: exact whitelist only" {
  for
    c in [
      "emit-sql", "emit-plan", "emit-plan-db", "deps", "graph", "lint", "dialect",
      "dialect-diff", "preflight", "doctor", "run",
    ] {
    assert_true(is_known_command(c))
  }
  assert_false(is_known_command("lnt"))
  assert_false(is_known_command("emit_sql"))
  assert_false(is_known_command(""))
}

///|
/// R247: flag validation. Unrecognized flags and malformed values are usage
/// errors — before, `--dtae` / `--render-mode strcit` / `--date 20261301`
/// were silently ignored and the CLI produced unrendered output at exit 0.
test "cli_flag_error: unknown flags and bad values are rejected (R247)" {
  assert_eq(cli_flag_error("emit-sql", ["t.vsql"]), None)
  assert_true(cli_flag_error("emit-sql", ["--expand-loops", "t.vsql"]) is None)
  assert_eq(cli_flag_error("emit-sql", ["--date", "20261203", "t.vsql"]), None)
  assert_eq(
    cli_flag_error("emit-sql", ["--date", "2026-12-03", "t.vsql"]),
    None,
  )
  assert_true(
    cli_flag_error("emit-sql", ["--render-mode", "lenient", "t.vsql"]) is None,
  )
  assert_true(
    cli_flag_error("emit-sql", ["--render-mode", "strict", "t.vsql"]) is None,
  )
  assert_true(
    cli_flag_error("emit-sql", ["--dtae", "20261203", "t.vsql"]) is Some(_),
  )
  assert_true(cli_flag_error("emit-sql", ["--nope", "t.vsql"]) is Some(_))
  assert_true(
    cli_flag_error("emit-sql", ["--render-mode", "strcit", "t.vsql"]) is Some(_),
  )
  assert_true(
    cli_flag_error("emit-sql", ["--date", "20261301", "t.vsql"]) is Some(_),
  )
  assert_true(cli_flag_error("emit-sql", ["--date"]) is Some(_))
  assert_true(cli_flag_error("emit-sql", ["-o"]) is Some(_))
}

///|
/// R260: a flag the subcommand never reads is a usage error, not a silent
/// no-op. `emit-plan --expand-loops` / `emit-sql --db x` / `deps --json` all
/// used to be accepted with unchanged output (fake green).
test "cli_flag_error: flags are gated per subcommand (R260)" {
  // honoured combinations stay accepted
  assert_true(cli_flag_error("run", ["--db", "x.db", "t.vsql"]) is None)
  assert_true(cli_flag_error("run", ["--date", "20261203", "t.vsql"]) is None)
  assert_true(
    cli_flag_error("dialect", ["--date", "20261203", "t.vsql"]) is None,
  )
  assert_true(
    cli_flag_error("emit-plan", ["--render-mode", "strict", "t.vsql"]) is None,
  )
  assert_true(cli_flag_error("deps", ["--date", "20261203", "t.vsql"]) is None)
  assert_true(cli_flag_error("graph", ["--date", "20261203", "t.vsql"]) is None)
  assert_true(cli_flag_error("lint", ["--json", "t.vsql"]) is None)
  assert_true(
    cli_flag_error("preflight", ["--ignore-warn", "W_X", "t.vsql"]) is None,
  )
  assert_true(cli_flag_error("dialect-diff", ["-o", "r.md", "t.vsql"]) is None)
  // now rejected
  assert_true(
    cli_flag_error("emit-plan", ["--expand-loops", "t.vsql"]) is Some(_),
  )
  assert_true(cli_flag_error("emit-sql", ["--db", "x.db", "t.vsql"]) is Some(_))
  assert_true(cli_flag_error("deps", ["--json", "t.vsql"]) is Some(_))
  assert_true(
    cli_flag_error("emit-sql", ["--ignore-warn", "W_X", "t.vsql"]) is Some(_),
  )
  assert_true(cli_flag_error("run", ["--expand-loops", "t.vsql"]) is Some(_))
}

///|
/// R260: the shared render helper applies `--date`, so every subcommand that
/// renders through it gets the same output as `emit-sql`. The `dialect` branch
/// used to call `render_or_die` with defaults: `dialect --date` left
/// `${run_date}` unrendered while `emit-sql --date` computed it.
test "render_with_flags: --date reaches the shared render helper (R260)" {
  let doc = match @core.scan("SELECT '${run_date}' AS d;\n") {
    Ok(d) => d
    Err(e) => abort("scan failed: \{e.code}")
  }
  assert_eq(
    render_with_flags(doc, "t.vsql", ["--date", "20260101"]),
    "SELECT '20260101' AS d;\n",
  )
  // no flag: lenient pass-through, unchanged behaviour
  assert_eq(
    render_with_flags(doc, "t.vsql", []),
    "SELECT '${run_date}' AS d;\n",
  )
}

///|
/// R262: `--dialect` used to fall into the `_ => true` catch-all, so
/// `emit-plan --dialect pg` (and even `--dialect bogus`) exited 0 with
/// byte-identical output — a flag accepted but never read. Only the four
/// subcommands that consume it may take it.
test "R262: --dialect is gated per subcommand" {
  assert_true(flag_honored("emit-sql", "--dialect"))
  assert_true(flag_honored("dialect", "--dialect"))
  assert_true(flag_honored("dialect-diff", "--dialect"))
  assert_true(flag_honored("preflight", "--dialect"))
  assert_false(flag_honored("emit-plan", "--dialect"))
  assert_false(flag_honored("emit-plan-db", "--dialect"))
  assert_false(flag_honored("deps", "--dialect"))
  assert_false(flag_honored("graph", "--dialect"))
  assert_false(flag_honored("lint", "--dialect"))
  assert_false(flag_honored("run", "--dialect"))
  match cli_flag_error("emit-plan", ["--dialect", "pg", "t.vsql"]) {
    Some(msg) => {
      assert_true(msg.contains("--dialect"))
      assert_true(msg.contains("emit-plan"))
    }
    None => abort("expected --dialect to be rejected on emit-plan")
  }
  // the subcommands that do read it still pass the gate
  match cli_flag_error("emit-sql", ["--dialect", "pg", "t.vsql"]) {
    None => ()
    Some(msg) => abort("unexpected rejection: \{msg}")
  }
}

///|
/// R262: every diagnostic path printed the failure twice (detail line, then
/// the shorter `die_*` message) and usage errors printed `usage:` twice.
/// `diag_at_line` is the single composer: exactly one line, kind/line/code and
/// message intact.
test "R262: diagnostics are one composed line" {
  let s = diag_at_line("scan error", 3, "E_VAR_ENTRY", "boom")
  assert_eq(s, "scan error at line 3: [E_VAR_ENTRY] boom")
  assert_false(s.contains("\n"))
  let r = diag_at_line("render error", 12, "E_VAR_UNDEFINED", "undefined: x")
  assert_eq(r, "render error at line 12: [E_VAR_UNDEFINED] undefined: x")
  assert_false(r.contains("\n"))
}

///|
/// R275: `lint --json` / `preflight --json` embed finding messages (which can
/// carry user input, e.g. the whole `--@sink` spec) inside a JSON string.
/// The CLI's escaper only handled `" \ \n \r \t`, so any other C0 control
/// character went out raw — invalid JSON, and `JSON.parse` then rejects the
/// whole structured diagnostic channel. Same criterion as `adapters/mcp`'s
/// escaper (R248 fixed it there), now the same here.
test "R275: json_escape escapes every C0 control character" {
  assert_eq(json_escape("a\u{0007}b"), "a\\u0007b")
  assert_eq(json_escape("\u{0000}"), "\\u0000")
  assert_eq(json_escape("\u{001F}"), "\\u001f")
  // 既有口径不回退
  assert_eq(json_escape("q\"b\\c"), "q\\\"b\\\\c")
  assert_eq(json_escape("l1\nl2\tl3\r"), "l1\\nl2\\tl3\\r")
  assert_eq(json_escape("表😀x"), "表😀x")
}

///|
/// R263: --help / --version were honoured only as the sole argument; handed to
/// a subcommand they were accepted by the command-agnostic flag branch and then
/// ignored (emit-sql --help t.vsql rendered the template, exit 0).
test "R263: --help / --version are honoured in any position" {
  assert_true(wants_help(["--help"]))
  assert_true(wants_help(["-h"]))
  assert_true(wants_help(["help"]))
  assert_true(wants_help(["emit-sql", "--help", "t.vsql"]))
  assert_true(wants_help(["emit-sql", "-h", "t.vsql"]))
  assert_false(wants_help(["emit-sql", "t.vsql"]))
  // a bare `help` is only the help command when it is the whole argv
  assert_false(wants_help(["emit-sql", "help", "t.vsql"]))
  assert_true(wants_version(["--version"]))
  assert_true(wants_version(["emit-sql", "--version", "t.vsql"]))
  assert_false(wants_version(["emit-sql", "t.vsql"]))
}

///|
/// R263: a second positional .vsql path used to be dropped; locate_template
/// kept the first and the invocation looked successful (wrong artifact, exit 0).
test "R263: more than one template path is a usage error" {
  assert_eq(extra_template_error(["t.vsql"]), None)
  assert_eq(extra_template_error(["t.vsql", "-o", "out.sql"]), None)
  // the -o value is a path but not a template
  assert_eq(extra_template_error(["t.vsql", "-o", "out.vsql"]), None)
  assert_eq(extra_template_error(["--date", "20261203", "t.vsql"]), None)
  assert_eq(extra_template_error(["t.vsql", "--dialect", "pg"]), None)
  match extra_template_error(["a.vsql", "b.vsql"]) {
    Some(msg) => {
      assert_true(msg.contains("more than one template path"))
      assert_true(msg.contains("a.vsql"))
      assert_true(msg.contains("b.vsql"))
    }
    None => abort("two templates must be rejected")
  }
}
