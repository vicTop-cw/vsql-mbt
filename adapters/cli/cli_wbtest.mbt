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
