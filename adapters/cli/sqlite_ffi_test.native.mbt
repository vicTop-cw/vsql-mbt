// sqlite3 FFI binding tests (native-only): real sqlite execution against
// an in-memory database (:memory:). Complements the js/wasm stub tests.

///|
test "sqlite_eval: in-memory scalar query" {
  match @cli.sqlite_eval(":memory:", "select 1+1", 1) {
    Ok(v) => assert_eq(v, "2")
    Err(e) => abort("sqlite_eval failed: \{e.message}")
  }
}

///|
test "sqlite_eval: multi-row join with NULL skipped" {
  match
    @cli.sqlite_eval(
      ":memory:", "select 1 as v union all select 2 union all select null", 1,
    ) {
    Ok(v) => assert_eq(v, "1,2")
    Err(e) => abort("sqlite_eval failed: \{e.message}")
  }
}

///|
test "sqlite_eval: invalid sql -> E_RUN_CONFIG" {
  match @cli.sqlite_eval(":memory:", "select bogus_column", 1) {
    Err(e) => assert_eq(e.code, "E_RUN_CONFIG")
    Ok(_) => abort("expected E_RUN_CONFIG")
  }
}

///|
test "run eval: non-sqlite dialect rejected (方言守卫)" {
  let d = match
    @core.scan("--@var {\nQ <- @run_pg 'select 1'\n--}\nSELECT 1;\n") {
    Err(e) => abort("scan: \{e.code}")
    Ok(d) => d
  }
  match @cli.run_eval(d.vars[0].1, ":memory:") {
    Err(e) => assert_eq(e.code, "E_RUN_CONFIG")
    Ok(_) => abort("expected E_RUN_CONFIG")
  }
}

///|
test "sqlite_eval: limit 1000 rows (BUG-1 回归)" {
  let sql = "with recursive t(x) as (select 1 union all select x+1 from t where x < 1005) select x from t"
  match @cli.sqlite_eval(":memory:", sql, 1) {
    Ok(v) => {
      // 1000 行(逗号 999 个),第 1001 行起被截断——limit 截断是合法终态
      let mut commas = 0
      for i in 0..<v.length() {
        if v[i] == 0x2C {
          commas = commas + 1
        }
      }
      assert_eq(commas, 999)
      assert_true(v.has_prefix("1,"))
      assert_true(v.has_suffix(",1000"))
    }
    Err(e) => abort("sqlite_eval failed: \{e.message}")
  }
}

///|
test "sqlite_eval: 多语句仅执行首条(注入面安全语义)" {
  match
    @cli.sqlite_eval(":memory:", "select 1; drop table nothing; select 2", 1) {
    Ok(v) => assert_eq(v, "1")
    Err(e) => abort("sqlite_eval failed: \{e.message}")
  }
}

///|
test "bugfind: render_run 最小面(lenient 无 C 桥)" {
  let text = "--@var {\nMAXID <- @run 'select id from t'\n--}\nSELECT '${MAXID}' AS q;\n"
  let d = match @core.scan(text) {
    Ok(d) => d
    Err(e) => abort("scan: \{e.code}")
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match
    @core.render_run(d, resolve, fn(v : @core.VarDef) { Ok(v.value) }) {
    Ok(r) => r
    Err(e) => abort("render_run: \{e.code}")
  }
  assert_eq(rendered, "SELECT 'select id from t' AS q;\n")
}

///|
test "golden 357a: strict + 只 MAXID(--db 缺省)" {
  let text = "--@var {\nMAXID <- @run 'select id from t'\n--}\nSELECT '${MAXID}' AS q;\n"
  let d = match @core.scan(text) {
    Err(e) => abort("357a scan: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match
    @core.render_run(
      d,
      resolve,
      fn(v : @core.VarDef) { Ok(v.value) },
      mode=@core.strict_mode(),
      base=Some("20261203"),
    ) {
    Ok(r) => r
    Err(e) => abort("357a render: \{e.code}")
  }
  assert_eq(rendered, "SELECT 'select id from t' AS q;\n")
}

///|
test "golden 357b: strict + 只 run_date-1(未绑定 -> E_DATE_UNBOUND)" {
  let text = "SELECT ${run_date-1} AS rd;\n"
  let d = match @core.scan(text) {
    Err(e) => abort("357b scan: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  match
    @core.render_run(
      d,
      resolve,
      fn(v : @core.VarDef) { Ok(v.value) },
      mode=@core.strict_mode(),
      base=Some("20261203"),
    ) {
    Err(e) => assert_eq(e.code, "E_DATE_UNBOUND")
    Ok(_) => abort("357b: expected E_DATE_UNBOUND")
  }
}

///|
test "golden 357c: strict 组合(MAXID eval + run_date-1 表达式)" {
  let text = "--@var {\nMAXID <- @run 'select id from t'\nrun_date <- run_date\n--}\nSELECT '${MAXID}' AS q, ${run_date-1} AS rd;\n"
  let d = match @core.scan(text) {
    Err(e) => abort("357c scan: \{e.code}")
    Ok(d) => d
  }
  let resolve = fn(_ : String) { Err("no fragments") }
  let rendered = match
    @core.render_run(
      d,
      resolve,
      fn(v : @core.VarDef) { Ok(v.value) },
      mode=@core.strict_mode(),
      base=Some("20261203"),
    ) {
    Ok(r) => r
    Err(e) => abort("357c render: \{e.code}")
  }
  assert_eq(rendered, "SELECT 'select id from t' AS q, 20261202 AS rd;\n")
}
