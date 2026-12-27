// SPDX-License-Identifier: Apache-2.0
// vsql-mbt tests: golden cases (tests/golden/*.vsql vs *.sql).
//
// Comparison is whitespace-normalized (token streams must match), per
// PLAN.md §4: 逐字节比对（除空白规范化）.

///|
/// 读金样文件并归一行尾（LF）。见 tests/eol_test.mbt：检出成 CRLF 时
/// 逐字节比对必须先归一，否则 Windows CI 全组金样变红。
fn read_golden(p : String) -> String {
  read_text_lf(p)
}

///|
fn next_ws_pos(s : StringView) -> Int32? {
  let mut best : Int32? = None
  for sep in [" ", "\t", "\n", "\r"] {
    match s.find(sep) {
      Some(p) =>
        match best {
          Some(b) => if p < b { best = Some(p) }
          None => best = Some(p)
        }
      None => ()
    }
  }
  best
}

///|
fn normalize_ws(s : String) -> String {
  let out = StringBuilder()
  let mut cur = StringBuilder()
  let mut rest : StringView = s
  let mut first_tok = true
  while rest.length() > 0 {
    match next_ws_pos(rest) {
      None => {
        cur.write_stringview(rest)
        break
      }
      Some(p) => {
        cur.write_stringview(rest[0:p])
        rest = rest[p + 1:]
        let token = cur.to_string()
        cur = StringBuilder()
        if !token.is_empty() {
          if !first_tok {
            out.write_stringview(" ")
          }
          out.write_stringview(token)
          first_tok = false
        }
      }
    }
  }
  let token = cur.to_string()
  if !token.is_empty() {
    if !first_tok {
      out.write_stringview(" ")
    }
    out.write_stringview(token)
  }
  out.to_string()
}

///|
fn run_golden(case_name : String) -> Unit {
  let base = "tests/golden/" + case_name
  let input = read_golden(base + ".vsql")
  let expected = read_golden(base + ".sql")
  let resolve = fn(path : String) { Ok(read_golden("tests/golden/" + path)) }
  match @core.scan(input) {
    Err(e) =>
      abort(
        "scan failed for \{case_name}: [\{e.code}] line \{e.line}: \{e.message}",
      )
    Ok(doc) => {
      let dialect = @dialect.SparkDialect() as &@dialect.Dialect
      match @emit.emit_sql(doc, dialect, resolve) {
        Err(e) =>
          abort(
            "emit failed for \{case_name}: [\{e.code}] line \{e.line}: \{e.message}",
          )
        Ok(r) => {
          let actual = normalize_ws(r.sql)
          let want = normalize_ws(expected)
          if actual != want {
            abort(
              "golden mismatch for \{case_name}:\n  actual:   \{actual}\n  expected: \{want}",
            )
          }
        }
      }
    }
  }
}

///|
test "golden 01 passthrough" {
  run_golden("01_passthrough")
}

///|
test "golden 02 var basic" {
  run_golden("02_var_basic")
}

///|
test "golden 03 var multiple" {
  run_golden("03_var_multiple")
}

///|
test "golden 04 var identifier" {
  run_golden("04_var_identifier")
}

///|
test "golden 05 check passthrough" {
  run_golden("05_check_passthrough")
}

///|
test "golden 06 save consumed" {
  run_golden("06_save_consumed")
}

///|
test "golden 07 sql inline" {
  run_golden("07_sql_inline")
}

///|
test "golden 08 fragment vars" {
  run_golden("08_fragment_vars")
}

///|
test "golden 09 unknown annotation" {
  run_golden("09_unknown_annotation")
}

///|
test "golden 10 comments preserved" {
  run_golden("10_comments_preserved")
}

///|
test "golden 11 indented annotations" {
  run_golden("11_indented_annotations")
}

///|
test "golden 12 var multiword" {
  run_golden("12_var_multiword")
}

///|
test "golden 13 dollar literal" {
  run_golden("13_dollar_literal")
}

///|
test "golden 14 blank lines" {
  run_golden("14_blank_lines")
}

///|
test "example daily_etl uses include and renders its fragment" {
  let input = @xfs.read_file_to_string("examples/daily_etl.vsql") catch {
    _ => abort("cannot read examples/daily_etl.vsql")
  }
  let fragment = @xfs.read_file_to_string("examples/fragments/order_items.sql") catch {
    _ => abort("cannot read examples/fragments/order_items.sql")
  }
  let doc = match @core.scan(input) {
    Ok(d) => d
    Err(e) => abort("daily_etl scan failed: \{e.code} at line \{e.line}")
  }
  let resolve = fn(path : String) {
    if path == "fragments/order_items.sql" {
      Ok(fragment)
    } else {
      Err("unexpected fragment: " + path)
    }
  }
  let rendered = match @core.render(doc, resolve) {
    Ok(sql) => sql
    Err(e) => abort("daily_etl render failed: \{e.code}")
  }
  assert_true(rendered.contains("order_items_stg"))
  assert_true(rendered.contains("ods.items_raw"))
  assert_true(rendered.contains("2026-11-28"))
}
