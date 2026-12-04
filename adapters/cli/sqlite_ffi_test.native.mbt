// sqlite3 FFI binding tests (native-only): real sqlite execution against
// an in-memory database (:memory:). Complements the js/wasm stub tests.

///|
test "sqlite_eval: in-memory scalar query" {
  match sqlite_eval(":memory:", "select 1+1", 1) {
    Ok(v) => assert_eq(v, "2")
    Err(e) => abort("sqlite_eval failed: \{e.message}")
  }
}

///|
test "sqlite_eval: multi-row join with NULL skipped" {
  match
    sqlite_eval(
      ":memory:",
      "select 1 as v union all select 2 union all select null",
      1,
    ) {
    Ok(v) => assert_eq(v, "1,2")
    Err(e) => abort("sqlite_eval failed: \{e.message}")
  }
}

///|
test "sqlite_eval: invalid sql -> E_RUN_CONFIG" {
  match sqlite_eval(":memory:", "select bogus_column", 1) {
    Err(e) => assert_eq(e.code, "E_RUN_CONFIG")
    Ok(_) => abort("expected E_RUN_CONFIG")
  }
}

///|
test "run eval: non-sqlite dialect rejected (方言守卫)" {
  let d = match @core.scan("--@var {\nQ <- @run_pg 'select 1'\n--}\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(d) => d
  }
  match run_eval(d.vars[0].1, ":memory:") {
    Err(e) => assert_eq(e.code, "E_RUN_CONFIG")
    Ok(_) => abort("expected E_RUN_CONFIG")
  }
}
