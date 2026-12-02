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
