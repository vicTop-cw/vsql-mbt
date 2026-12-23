// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: tests for project.yaml config parsing (§13).

///|
test "parse_config: empty content defaults to sqlite (缺省可用)" {
  match @core.parse_config("") {
    Err(m) => abort("parse_config: \{m}")
    Ok(c) => {
      assert_eq(c.dialect, "sqlite")
      assert_eq(c.dialects.length(), 1)
      assert_true(@core.has_dialect(c, "sqlite"))
    }
  }
}

///|
test "parse_config: explicit dialect + dialects registry" {
  let c = @core.parse_config(
    "# comment\ndialect: spark24\ndialects:\n  sqlite:\n    path: ./.vsql/vars.db\n  pg:\n    host: db.example.org\n",
  )
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      assert_eq(cfg.dialect, "spark24")
      // 注册序:内嵌 sqlite 在前,注册项去重保序。
      assert_eq(cfg.dialects.length(), 2)
      assert_eq(cfg.dialects[0], "sqlite")
      assert_eq(cfg.dialects[1], "pg")
      assert_true(@core.has_dialect(cfg, "pg"))
    }
  }
}

///|
test "parse_config: malformed top-level line is E_RUN_CONFIG (fail-closed)" {
  match @core.parse_config("dialect spark24\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG")
  }
  match @core.parse_config("dialect:\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for empty dialect value")
  }
}

///|
test "parse_config: inline comments and unknown keys tolerated" {
  match @core.parse_config("dialect: pg # output dialect\nfuture_key: x\n") {
    Err(m) => abort("parse_config: \{m}")
    Ok(c) => {
      assert_eq(c.dialect, "pg")
      assert_eq(c.dialects[0], "sqlite")
    }
  }
}

///|
test "resolve_run_dialect: plain @run falls back to built-in sqlite" {
  let c = match @core.parse_config("") {
    Ok(cfg) => cfg
    Err(m) => abort("parse_config: \{m}")
  }
  match @core.resolve_run_dialect(c, "") {
    Ok(d) => assert_eq(d, "sqlite")
    Err(m) => abort("resolve_run_dialect: \{m}")
  }
}

///|
test "resolve_run_dialect: registered explicit dialect resolves" {
  let c = @core.parse_config(
    "dialects:\n  sqlite:\n    path: ./.vsql/vars.db\n  pg:\n    host: db\n",
  )
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      match @core.resolve_run_dialect(cfg, "pg") {
        Ok(d) => assert_eq(d, "pg")
        Err(m) => abort("resolve_run_dialect: \{m}")
      }
      // 未注册方言 fail-closed,不静默兜底。
      assert_true(@core.resolve_run_dialect(cfg, "spark") is Err(_))
    }
  }
}

///|
test "resolve_run_dialect: unregistered dialect is E_RUN_CONFIG" {
  let c = @core.parse_config("")
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) =>
      match @core.resolve_run_dialect(cfg, "mysql") {
        Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
        Ok(d) => abort("expected E_RUN_CONFIG, got " + d)
      }
  }
}

///|
/// 边界四问（T0r2.4.1）之空输入深化：纯注释文档 → sqlite 缺省可用。
test "config boundary: comment-only content defaults to sqlite" {
  let c = @core.parse_config("# only comments\n# no effective lines\n")
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      assert_eq(cfg.dialect, "sqlite")
      assert_eq(cfg.dialects.length(), 1)
    }
  }
}

///|
/// 边界四问（T0r2.4.1）之极值：大量方言注册（50 条）→ 全部注册且保序、sqlite 预注册。
test "config boundary: many dialects registered in order" {
  let sb = StringBuilder()
  sb.write_string("dialects:\n")
  for i in 0..<50 {
    sb.write_string("  pg\{i}:\n")
  }
  let c = @core.parse_config(sb.to_string())
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      assert_eq(cfg.dialects.length(), 51)
      assert_true(@core.has_dialect(cfg, "pg0"))
      assert_true(@core.has_dialect(cfg, "pg49"))
    }
  }
}

///|
/// 边界四问（T0r2.4.1）之非法输入：dialect 键空值 → E_RUN_CONFIG fail-closed。
test "config boundary: empty dialect value is E_RUN_CONFIG" {
  match @core.parse_config("dialect:\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for empty dialect value")
  }
}

///|
/// R257: section heads are key+empty-value, not an exact whole-line match.
/// `dialects:   # runtime registry` (inline comment) and `dialects :`
/// (YAML allows a space before the colon) used to fall through to
/// "unknown top-level key, ignored" — the indented entries were dropped and
/// `resolve_run_dialect` then rejected a dialect the file did register.
test "config: dialects header tolerates inline comment (R257)" {
  let c = @core.parse_config(
    "# project\ndialects:   # runtime registry\n  pg:\n    host: x\n",
  )
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      assert_true(@core.has_dialect(cfg, "pg"))
      assert_true(@core.resolve_run_dialect(cfg, "pg") is Ok(_))
    }
  }
}

///|
test "config: space before colon on dialects header keeps registry (R257)" {
  let c = @core.parse_config("dialects :\n  pg:\n    host: x\n")
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => assert_true(@core.has_dialect(cfg, "pg"))
  }
}

///|
test "config: lint header tolerates inline comment (R257)" {
  let c = @core.parse_config(
    "lint:  # severity overrides\n  W_DANGEROUS: error\n",
  )
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => assert_eq(cfg.lint_severity.length(), 1)
  }
}

///|
/// A non-empty value on a section head is outside the schema. Silently
/// ignoring it is a false green (`dialects: pg` looks registered but
/// registers nothing), so it is fail-closed like other malformed lines.
test "config: inline section value is E_RUN_CONFIG (fail-closed, R257)" {
  match @core.parse_config("dialects: pg\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for inline dialects value")
  }
  match @core.parse_config("lint: W_DANGEROUS: error\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for inline lint value")
  }
}

///|
/// 深化（T0r2.4.2）：lint 块 severity 解析——W_* 升 error / 降 warning，保序。
test "config lint: severity upgrades and downgrades keep order" {
  let c = @core.parse_config(
    "lint:\n  W_UNCOVERED_DEP: error\n  W_FULL_TABLE_SCAN: warning\n  W_DANGEROUS: error\n",
  )
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      assert_eq(cfg.lint_severity.length(), 3)
      assert_eq(cfg.lint_severity[0].0, "W_UNCOVERED_DEP")
      assert_eq(cfg.lint_severity[0].1, "error")
      assert_eq(cfg.lint_severity[1].0, "W_FULL_TABLE_SCAN")
      assert_eq(cfg.lint_severity[1].1, "warning")
      assert_eq(cfg.lint_severity[2].1, "error")
    }
  }
}

///|
/// R259: lint 块内非法 level 由「静默忽略」改为 fail-closed。旧实现把
/// `W_DANGEROUS: Error`（大小写错）整条丢掉，门禁仍是 warning —— 用户以为
/// 升级了 severity，实际假绿（与 BUG-48 同族）。契约变更后此用例改判。
test "config lint: invalid level is E_RUN_CONFIG (fail-closed, R259)" {
  match @core.parse_config("lint:\n  W_UNCOVERED_DEP: critical\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for bad severity level")
  }
  // 大小写/拼写错同样拒（这是唯一能防假绿的位置）
  match @core.parse_config("lint:\n  W_DANGEROUS: Error\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for capitalized level")
  }
  // 空 level 也拒
  match @core.parse_config("lint:\n  W_DANGEROUS:\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for empty level")
  }
  // 缺冒号的行同样拒（不再静默跳过）
  match @core.parse_config("lint:\n  W_DANGEROUS error\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for line without colon")
  }
}

///|
/// R259: level 行尾注释先剥再判（`area: error  # note` 是合法写法），
/// 不能因为带了注释就被拒或被静默丢弃。
test "config lint: inline comment after level is stripped (R259)" {
  let c = @core.parse_config("lint:\n  W_DANGEROUS: error  # gate\n")
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      assert_eq(cfg.lint_severity.length(), 1)
      assert_eq(cfg.lint_severity[0].1, "error")
    }
  }
}

///|
/// 深化（T0r2.4.2）：dialect 下深缩进字段明细（path:/host: 等）被跳过，不注册为方言。
test "config dialects: nested field details are skipped" {
  let c = @core.parse_config(
    "dialects:\n  pg:\n    host: localhost\n    port: 5432\n  mysql:\n    path: ./mysql.db\n",
  )
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      assert_eq(cfg.dialects.length(), 3)
      assert_true(@core.has_dialect(cfg, "pg"))
      assert_true(@core.has_dialect(cfg, "mysql"))
      assert_true(!@core.has_dialect(cfg, "host"))
      assert_true(!@core.has_dialect(cfg, "port"))
      assert_true(!@core.has_dialect(cfg, "path"))
    }
  }
}

///|
/// R268: `dialects: default: <name>` is the dialect a plain `@run` resolves to
/// (AGENTS §4 / §13), not a registered dialect name. The parser used to push
/// it into the registry, so `@run` still went to sqlite (the documented switch
/// did nothing) while a phantom dialect `default` resolved successfully.
test "config R268: dialects.default drives plain @run, is not a dialect name" {
  let c = match
    @core.parse_config(
      "dialects:\n  default: pg\n  pg:\n    host: db\n    port: 5432\n",
    ) {
    Ok(cfg) => cfg
    Err(m) => abort("parse_config: \{m}")
  }
  assert_eq(c.default_dialect, "pg")
  // No phantom `default` dialect; the real one is registered.
  assert_true(!@core.has_dialect(c, "default"))
  assert_true(@core.has_dialect(c, "pg"))
  assert_eq(c.dialects.length(), 2)
  // A plain `@run` now follows the config, not the built-in sqlite.
  match @core.resolve_run_dialect(c, "") {
    Ok(d) => assert_eq(d, "pg")
    Err(m) => abort("resolve_run_dialect: \{m}")
  }
  // An explicit suffix still wins over the default.
  match @core.resolve_run_dialect(c, "sqlite") {
    Ok(d) => assert_eq(d, "sqlite")
    Err(m) => abort("resolve_run_dialect: \{m}")
  }
  // Without the key the built-in default still applies.
  let c2 = match @core.parse_config("") {
    Ok(cfg) => cfg
    Err(m) => abort("parse_config: \{m}")
  }
  assert_eq(c2.default_dialect, "")
  match @core.resolve_run_dialect(c2, "") {
    Ok(d) => assert_eq(d, "sqlite")
    Err(m) => abort("resolve_run_dialect: \{m}")
  }
  // A default pointing at an UNREGISTERED dialect stays fail-closed.
  let c3 = match @core.parse_config("dialects:\n  default: oracle\n") {
    Ok(cfg) => cfg
    Err(m) => abort("parse_config: \{m}")
  }
  match @core.resolve_run_dialect(c3, "") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(d) => abort("expected E_RUN_CONFIG, got " + d)
  }
  // An empty value on the key is E_RUN_CONFIG (fail-closed, no silent sqlite).
  match @core.parse_config("dialects:\n  default:\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for empty dialects.default")
  }
  // Inline comment and inline value are handled like the other entries.
  let c4 = match
    @core.parse_config("dialects:\n  default: pg   # runtime default\n") {
    Ok(cfg) => cfg
    Err(m) => abort("parse_config: \{m}")
  }
  assert_eq(c4.default_dialect, "pg")
}

///|
/// 凭据引用（T0r2.4.3）：dialect 内 `*_ref` 收进 credential_refs，
/// env:/file: 前缀合法、保序、键名 `<dialect>.<key>`。
test "config creds: env/file refs collected in order" {
  let c = @core.parse_config(
    "dialects:\n  pg:\n    host: 127.0.0.1\n    user: v\n    password_ref: env:VSQL_PG_PW\n  mysql:\n    user: v\n    password_ref: file:~/.vsql/mysql.pw\n",
  )
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      assert_eq(cfg.credential_refs.length(), 2)
      assert_eq(cfg.credential_refs[0].0, "pg.password_ref")
      assert_eq(cfg.credential_refs[0].1, "env:VSQL_PG_PW")
      assert_eq(cfg.credential_refs[1].0, "mysql.password_ref")
      assert_eq(cfg.credential_refs[1].1, "file:~/.vsql/mysql.pw")
    }
  }
}

///|
/// 凭据引用（T0r2.4.3）之非法输入：明文（无前缀）→ E_RUN_CONFIG fail-closed。
test "config creds: plaintext credential is E_RUN_CONFIG" {
  match @core.parse_config("dialects:\n  pg:\n    password_ref: hunter2\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for plaintext credential ref")
  }
}

///|
/// 凭据引用（T0r2.4.3）之边界：空值（env:/file: 后无内容）→ E_RUN_CONFIG。
test "config creds: empty ref value is E_RUN_CONFIG" {
  match @core.parse_config("dialects:\n  pg:\n    password_ref: env:\n") {
    Err(m) => assert_true(m.contains("E_RUN_CONFIG"))
    Ok(_) => abort("expected E_RUN_CONFIG for empty ref value")
  }
}

///|
/// 凭据引用（T0r2.4.3）之空输入：无 *_ref 的合法配置 → 空 credential_refs。
test "config creds: config without refs yields empty list" {
  let c = @core.parse_config(
    "dialects:\n  sqlite:\n    path: ./.vsql/vars.db\n",
  )
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => assert_eq(cfg.credential_refs.length(), 0)
  }
}

///|
/// R261: a UTF-8 BOM (`\u{FEFF}`) on the first line must not drop the whole
/// file. PowerShell 5.1 writes UTF-8 with BOM, and `trim()` does not strip
/// U+FEFF, so the first key used to become "\u{FEFF}lint" — an unknown
/// top-level key — and every override below it silently vanished (fail-open:
/// the gate stayed advisory with no diagnostic).
test "config: leading UTF-8 BOM keeps lint/dialects blocks (R261)" {
  let c = @core.parse_config(
    "\u{FEFF}lint:\n  W_DANGEROUS: error\n  E_BLOCK_UNMATCHED: warning\n",
  )
  match c {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => {
      assert_eq(cfg.lint_severity.length(), 2)
      assert_eq(cfg.lint_severity[0].0, "W_DANGEROUS")
      assert_eq(cfg.lint_severity[0].1, "error")
      assert_eq(cfg.lint_severity[1].0, "E_BLOCK_UNMATCHED")
      assert_eq(cfg.lint_severity[1].1, "warning")
    }
  }
}

///|
/// R261 boundary: the BOM strip must not mangle a BOM-free config, and a BOM
/// only ever appears at the very start (a mid-file U+FEFF stays an ordinary
/// character of its line).
test "config: BOM strip is prefix-only (R261)" {
  match @core.parse_config("dialect: pg\n") {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => assert_eq(cfg.dialect, "pg")
  }
  match @core.parse_config("\u{FEFF}dialects:\n  pg:\n    host: x\n") {
    Err(m) => abort("parse_config: \{m}")
    Ok(cfg) => assert_true(@core.has_dialect(cfg, "pg"))
  }
}

///|
/// G5（PLAN_CLIP_FEATURE_GAP_20261223）：credential_refs 多缺失一次报全——
/// clip vkit MissingConfigException「点名所有缺失项」+ contract.validate
/// 「返回全部断链问题」同口径。多凭据配置全错时收集全部一次点名（计数头 + 逐条）。
test "parse_config: multi credential problems reported together (G5)" {
  match
    @core.parse_config(
      "dialects:\n  postgres:\n    pg_ref: plain_text\n  mysql:\n    mysql_ref: env:\n",
    ) {
    Ok(_) => abort("expected Err with all problems")
    Err(msg) => {
      // 计数头：2 处问题
      assert_true(msg.contains("2 credential ref problem"))
      // 两条都点名（pg_ref + mysql_ref）
      assert_true(msg.contains("pg_ref"))
      assert_true(msg.contains("mysql_ref"))
      // 首停语义已除：两条问题都在（非只报第一个）
      assert_true(msg.contains("plain_text"))
      assert_true(msg.contains("env:"))
    }
  }
}

///|
/// G5：单缺失仍报（收集器不破坏单错路径——1 处问题计数头 + 点名）。
test "parse_config: single credential problem still reported (G5)" {
  match @core.parse_config("dialects:\n  pg:\n    pg_ref: bad\n") {
    Ok(_) => abort("expected Err")
    Err(msg) => {
      assert_true(msg.contains("1 credential ref problem"))
      assert_true(msg.contains("pg_ref"))
    }
  }
}

///|
/// G5：合法 credential_refs 全收（env:/file: 前缀合法，零问题 Ok 路径不破坏）。
test "parse_config: valid credential refs collected without problems (G5)" {
  match
    @core.parse_config(
      "dialects:\n  pg:\n    pg_ref: env:PG_PASS\n  mysql:\n    mysql_ref: file:/etc/my.cnf\n",
    ) {
    Err(m) => abort("parse_config: " + m)
    Ok(cfg) => {
      assert_eq(cfg.credential_refs.length(), 2)
      assert_true(@core.has_dialect(cfg, "pg"))
      assert_true(@core.has_dialect(cfg, "mysql"))
    }
  }
}

///|
/// G5：非法 ref 不进 credential_refs（fail-closed 语义保持——错误项被收集报全但不消费）。
test "parse_config: invalid refs not collected (G5 fail-closed)" {
  match @core.parse_config("dialects:\n  pg:\n    pg_ref: plain_text\n") {
    Ok(_) => abort("expected Err")
    Err(msg) => {
      assert_true(msg.contains("pg_ref"))
      // 计数头 1 处（非法 ref 被收集但不进 credential_refs）
      assert_true(msg.contains("1 credential ref problem"))
    }
  }
}
