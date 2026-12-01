// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: black-box tests for scanner, substitution and render.

///|
test "scan recognizes all four annotations" {
  match
    @core.scan(
      "--@var a 1\n--@check c > 0\n--@sql f.sql\n--@save out.sql\nSELECT 1;\n",
    ) {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 1)
      assert_eq(doc.checks.length(), 1)
      assert_eq(doc.includes.length(), 1)
      assert_eq(doc.saves.length(), 1)
      assert_eq(doc.segments.length(), 5)
    }
  }
}

///|
test "scan line numbers are 1-based" {
  match @core.scan("SELECT 1;\n--@var a 1\nSELECT 2;\n") {
    Err(_) => abort("unexpected scan error")
    Ok(doc) =>
      match @core.find_var(doc.vars, "a") {
        Some(def) => assert_eq(def.line, 2)
        None => abort("var a not found")
      }
  }
}

///|
test "scan keeps unknown annotations as pass-through" {
  match @core.scan("--@loop i in 1..3\nSELECT 1;\n") {
    Err(_) => abort("unexpected scan error")
    Ok(doc) => {
      assert_eq(doc.segments.length(), 2)
      assert_eq(doc.vars.length(), 0)
    }
  }
}

///|
test "scan var missing value" {
  match @core.scan("--@var dt\nSELECT 1;\n") {
    Err(e) => {
      assert_eq(e.code, "E_VAR_MISSING")
      assert_eq(e.line, 1)
    }
    Ok(_) => abort("expected E_VAR_MISSING")
  }
}

///|
test "scan var invalid name" {
  match @core.scan("--@var 9bad x\n") {
    Err(e) => assert_eq(e.code, "E_VAR_NAME")
    Ok(_) => abort("expected E_VAR_NAME")
  }
}

///|
test "scan var redefined" {
  match @core.scan("--@var dt 1\n--@var dt 2\n") {
    Err(e) => {
      assert_eq(e.code, "E_VAR_REDEFINE")
      assert_eq(e.line, 2)
    }
    Ok(_) => abort("expected E_VAR_REDEFINE")
  }
}

///|
test "bare --@check is the default depgate (Clip semantics)" {
  match @core.scan("SELECT 1;\n--@check\n") {
    Err(e) => abort("bare --@check must be valid: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.checks.length(), 1)
      assert_eq(doc.checks[0].mode, "dep")
      assert_eq(doc.checks[0].opts.length(), 0)
    }
  }
}

///|
test "--@depgate / --@resgate enter checks (Clip 2026-11-28)" {
  match
    @core.scan(
      "--@depgate need=20261112\nSELECT 1;\n--@resgate min=1\nSELECT 2;\n",
    ) {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.checks.length(), 2)
      assert_eq(doc.checks[0].mode, "dep")
      assert_eq(doc.checks[0].spec, "dep need=20261112")
      assert_eq(doc.checks[1].mode, "result")
      assert_eq(doc.checks[1].spec, "result min=1")
      // raw line is kept verbatim for byte-for-byte pass-through
      // (T0.2 修复：原用例把同一批 raw 同时推进 seg1/seg2，导致 seg2[0] 永远
      //  等于第一条；改为按顺序收集 Check 段 raw 再按下标断言。)
      let raws : Array[String] = []
      for seg in doc.segments {
        match seg {
          @core.Check(_spec, _l, raw) => raws.push(raw)
          _ => ()
        }
      }
      assert_eq(raws.length(), 2)
      assert_eq(raws[0], "--@depgate need=20261112")
      assert_eq(raws[1], "--@resgate min=1")
    }
  }
}

///|
test "scan empty sql path" {
  match @core.scan("--@sql\n") {
    Err(e) => assert_eq(e.code, "E_SQL_EMPTY")
    Ok(_) => abort("expected E_SQL_EMPTY")
  }
}

///|
test "scan empty save path" {
  match @core.scan("--@save\n") {
    Err(e) => assert_eq(e.code, "E_SAVE_EMPTY")
    Ok(_) => abort("expected E_SAVE_EMPTY")
  }
}

///|
test "substitute vars basic" {
  let vars : Array[(String, @core.VarDef)] = [
    ("dt", @core.VarDef("dt", "2026-11-28", 1)),
  ]
  match @core.substitute_vars("WHERE dt = '${dt}' AND x = '${dt}'", vars, 2) {
    Ok(s) => assert_eq(s, "WHERE dt = '2026-11-28' AND x = '2026-11-28'")
    Err(e) => abort("unexpected: \{e.code}")
  }
}

///|
test "substitute undefined var" {
  let vars : Array[(String, @core.VarDef)] = []
  match @core.substitute_vars("SELECT ${nope}", vars, 1) {
    Err(e) => {
      assert_eq(e.code, "E_VAR_UNDEFINED")
      assert_eq(e.line, 1)
    }
    Ok(_) => abort("expected E_VAR_UNDEFINED")
  }
}

///|
test "substitute bad name" {
  let vars : Array[(String, @core.VarDef)] = []
  match @core.substitute_vars("SELECT ${1bad}", vars, 1) {
    Err(e) => assert_eq(e.code, "E_VAR_BAD_NAME")
    Ok(_) => abort("expected E_VAR_BAD_NAME")
  }
}

///|
test "substitute keeps dollar and unterminated literals" {
  let vars : Array[(String, @core.VarDef)] = [("x", @core.VarDef("x", "V", 1))]
  match @core.substitute_vars("a $5 b ${x c", vars, 1) {
    Ok(s) => assert_eq(s, "a $5 b ${x c")
    Err(e) => abort("unexpected: \{e.code}")
  }
}

///|
test "render consumes var and save, passes check through" {
  match
    @core.scan("--@var dt 1\n--@check ok > 0\n--@save o.sql\nSELECT '${dt}';\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("should not resolve") }
      match @core.render(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "--@check ok > 0\nSELECT '1';\n")
      }
    }
  }
}

///|
test "render fragment inlined with substitution" {
  match @core.scan("--@var s dwh\n--@sql f.sql\nSELECT 1;\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Ok("INSERT INTO ${s}.t1 VALUES (1);\n") }
      match @core.render(doc, resolve) {
        Err(e) => abort("unexpected: \{e.code}")
        Ok(s) => assert_eq(s, "INSERT INTO dwh.t1 VALUES (1);\nSELECT 1;\n")
      }
    }
  }
}

///|
test "render missing fragment error carries line" {
  match @core.scan("SELECT 1;\n--@sql missing.sql\n") {
    Err(e) => abort("unexpected: \{e.code}")
    Ok(doc) => {
      let resolve = fn(_ : String) { Err("no such fragment") }
      match @core.render(doc, resolve) {
        Err(e) => {
          assert_eq(e.code, "E_SQL_NO_FILE")
          assert_eq(e.line, 2)
        }
        Ok(_) => abort("expected E_SQL_NO_FILE")
      }
    }
  }
}
