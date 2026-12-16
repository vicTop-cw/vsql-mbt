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
test "emit-sql pipeline: spark preserves insert overwrite" {
  let rendered = "INSERT OVERWRITE TABLE dwd.t SELECT 1;"
  assert_eq(emit_sql_with_dialect(rendered, "spark"), rendered)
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
      "emit-sql", "emit-plan", "deps", "graph", "lint", "dialect", "dialect-diff",
      "preflight", "doctor", "run",
    ] {
    assert_true(is_known_command(c))
  }
  assert_false(is_known_command("lnt"))
  assert_false(is_known_command("emit_sql"))
  assert_false(is_known_command(""))
}
