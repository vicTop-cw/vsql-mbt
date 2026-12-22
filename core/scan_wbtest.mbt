// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: white-box tests for scanner internals.

///|
test "is_ident accepts valid names" {
  assert_true(is_ident("dt"))
  assert_true(is_ident("_x"))
  assert_true(is_ident("x9"))
  assert_true(is_ident("a_b_c"))
}

///|
test "is_ident rejects invalid names" {
  assert_false(is_ident(""))
  assert_false(is_ident("9bad"))
  assert_false(is_ident("a-b"))
  assert_false(is_ident("a b"))
}

///|
test "split_once_space splits on first space" {
  let (a, b) = split_once_space("name value here")
  assert_eq(a, "name")
  assert_eq(b, "value here")
  let (c, d) = split_once_space("only")
  assert_eq(c, "only")
  assert_eq(d, "")
}

///|
test "is_annotation requires boundary" {
  assert_true(is_annotation("--@var dt 1", "--@var"))
  assert_true(is_annotation("--@var", "--@var"))
  assert_false(is_annotation("--@varx dt", "--@var"))
  assert_false(is_annotation("--check x", "--@var"))
}

///|
test "loop annotation recognized and closed" {
  match
    scan("--@loop i in 1..3\n--@var dt 2026-11-28\n--@endloop\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops.length(), 1)
      assert_eq(doc.loops[0].name, "i")
      assert_eq(doc.loops[0].start, "1")
      assert_eq(doc.loops[0].end, "3")
      assert_eq(doc.loops[0].line, 1)
      assert_eq(doc.loops[0].end_line, 3)
    }
  }
}

///|
test "loop without endloop keeps error-free scan but open end" {
  match scan("--@loop i in 1..3\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops.length(), 1)
      assert_eq(doc.loops[0].end_line, -1)
    }
  }
}

///|
test "loop invalid range rejected" {
  match scan("--@loop i in 3\nSELECT 1;\n") {
    Err(e) => {
      assert_eq(e.code, "E_LOOP_RANGE")
      assert_eq(e.line, 1)
    }
    Ok(_) => abort("expected E_LOOP_RANGE")
  }
}

///|
test "R242: loop mode counts in Int64 (no Int32 wrap to static)" {
  match scan("--@loop i in 0..4294967296\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops.length(), 1)
      // Old Int32 arithmetic wrapped to 1 instance and marked this static,
      // so --expand-loops would attempt ~4.3 billion iterations.
      assert_eq(doc.loops[0].mode, "dynamic")
    }
  }
  match scan("--@loop i in 1..3\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => assert_eq(doc.loops[0].mode, "static")
  }
}

///|
test "R242: negative literal loop bound is dynamic, count is exact" {
  match scan("--@loop i in -1..1000000\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops[0].mode, "dynamic")
      match loop_instance_count(doc.loops[0].start, doc.loops[0].end) {
        Some(c) => assert_eq(c, 1000002L)
        None => abort("expected an instance count for a literal range")
      }
    }
  }
  assert_true(is_loop_bound_literal("-42"))
  assert_false(is_loop_bound_literal("-"))
  assert_false(is_loop_bound_literal("1x"))
}

///|
/// R244: a literal range whose bound overflows Int32 must not be `static`.
/// The old unchecked Int32 parser wrapped `4294967297` to `1`, so the range
/// counted as one instance and `--expand-loops` iterated the wrapped value.
test "R244: Int32-overflowing loop bound is dynamic, not static" {
  match scan("--@loop i in 4294967297..4294967297\nSELECT 1;\n--@endloop\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops[0].mode, "dynamic")
      // 计数仍是精确的 Int64 值（lint 依赖它判 5000 上限）。
      match loop_instance_count(doc.loops[0].start, doc.loops[0].end) {
        Some(c) => assert_eq(c, 1L)
        None => abort("expected an Int64 instance count")
      }
    }
  }
}

///|
test "R242: quoted --@var values keep semicolons and non-BMP chars" {
  // Block form: the `;` inside the value does not split entries, and the
  // emoji survives (the old per-character rebuild dropped surrogate pairs).
  match scan("--@var {\nA <- 'x;y😀'\nB <- 'ok'\n--}\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 2)
      assert_eq(doc.vars[0].1.value, "x;y😀")
      assert_eq(doc.vars[1].1.value, "ok")
    }
  }
  // Inline form: same rule for the quoted `;`.
  match scan("--@var { A <- 'x;y'; B <- 'ok' --}\nSELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 2)
      assert_eq(doc.vars[0].1.value, "x;y")
      assert_eq(doc.vars[1].1.value, "ok")
    }
  }
}

///|
/// R260: CRLF input is normalized to LF at the scan boundary. The `\r` used to
/// ride inside `Raw` / SQL segments, so the same template written with CRLF
/// emitted SQL — and plan `statements[].text` — that differ byte-for-byte from
/// the LF version (AGENTS §7.3 keeps plan_hash / golden comparison LF-only).
test "R260: CRLF input normalizes to LF at the scan boundary" {
  match scan("SELECT 1;\r\n--@save out\\a.sql\r\nSELECT 2;\r\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      // the save path keeps its own characters (the CLI writes the literal
      // path); only the line terminator is normalized away
      assert_eq(doc.saves[0].path, "out\\a.sql")
      match render(doc, fn(_p) { Err("no fragment") }) {
        Err(_) => abort("render failed")
        Ok(text) => {
          assert_eq(text, "SELECT 1;\nSELECT 2;\n")
          assert_false(text.contains("\r"))
        }
      }
    }
  }
}

///|
/// R262: a leading UTF-8 BOM must not survive the scan boundary. PowerShell
/// 5.1 / Notepad write `.vsql` with one, and U+FEFF used to ride inside the
/// first `Raw` segment: `emit-sql` then printed a document whose first three
/// bytes were EF BB BF (rejected as a syntax error by many DB clients), and
/// `plan.json` carried U+FEFF inside `statements[].text`, so a BOM-authored
/// template produced a different plan than the same template without one.
/// Prefix-only rule: a U+FEFF that is not the first unit is content.
test "R262: a leading UTF-8 BOM is stripped at the scan boundary" {
  let bom : String = "\u{FEFF}"
  match scan(bom + "SELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      let text = pass_through_text(doc)
      assert_eq(text, "SELECT 1;\n")
      assert_false(text.has_prefix(bom))
    }
  }
  // BOM-free input is untouched (zero regression for the existing corpus).
  match scan("SELECT 1;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => assert_eq(pass_through_text(doc), "SELECT 1;\n")
  }
  // A U+FEFF on line 2 is content, not a BOM: only the first unit is stripped.
  match scan("SELECT 1;\n" + bom + "SELECT 2;\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => assert_true(pass_through_text(doc).contains(bom + "SELECT 2;"))
  }
}

///|
/// R263: the normalization is a public single source so raw-text consumers
/// (the CLI read boundary, the dialect diff report) fold exactly like `scan`.
/// Boundary rules pinned here: BOM stripped once (prefix only), `\r\n` folded
/// to `\n`, a lone `\r` inside a line preserved, idempotent.
test "R263: normalize_source strips a leading BOM once and folds CRLF" {
  let bom : String = "\u{FEFF}"
  assert_eq(normalize_source(bom + "a\r\nb\r\n"), "a\nb\n")
  assert_eq(normalize_source("a\nb\n"), "a\nb\n")
  // a lone CR is content (old Mac line endings are not part of the contract)
  assert_eq(normalize_source("a\rb"), "a\rb")
  // mid-file U+FEFF is content, only the prefix is a BOM
  assert_eq(normalize_source("a\n" + bom + "b"), "a\n" + bom + "b")
  // idempotent
  let once = normalize_source(bom + "a\r\n")
  assert_eq(normalize_source(once), once)
}

///|
/// R263: the `--@var` block opener line may already carry entries
/// (`--@var { x <- 'a' ;` with `--}` on a later line). They used to be dropped
/// silently: the block scan started on the next line, so `x` stayed unbound and
/// `${x}` passed through unrendered with exit 0 (lenient) — a fake green.
test "R263: --@var block opener-line entries are bound, not dropped" {
  match scan("--@var { x <- 'a' ; y <- 'b' ;\n--}\nSELECT '${x}', '${y}';\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.vars.length(), 2)
      assert_eq(doc.vars[0].1.value, "a")
      assert_eq(doc.vars[1].1.value, "b")
      match render(doc, fn(_p) { Err("no fragment") }) {
        Err(_) => abort("render failed")
        Ok(text) => assert_eq(text, "SELECT 'a', 'b';\n")
      }
    }
  }
  // zero regression: an opener with nothing after `{` still reads the body
  match scan("--@var {\n  x <- 'a' ;\n--}\nSELECT '${x}';\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => assert_eq(doc.vars[0].1.value, "a")
  }
  // the inline-terminated form keeps working
  match scan("--@var { x <- 'a' --}\nSELECT '${x}';\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => assert_eq(doc.vars[0].1.value, "a")
  }
}

///|
/// R263: `@run` right values are single-quoted SQL literals. A double-quoted
/// value used to slip through (only `'` was recognized as a quote), so the
/// quote characters stayed in the bound value and the emit printed broken SQL:
/// `SELECT '"SELECT max(dt) FROM t"'`. Fail closed instead of inventing a
/// second quoting style.
test "R263: double-quoted @run SQL is rejected, not bound verbatim" {
  match
    scan(
      "--@var { m <- @run_pg \"SELECT max(dt) FROM t\" ;\n--}\nSELECT '${m}';\n",
    ) {
    Err(e) => assert_eq(e.code, "E_VAR_ENTRY")
    Ok(_) => abort("double-quoted @run value must be rejected")
  }
  // single quotes keep working (the documented form)
  match scan("--@var { m <- @run_pg 'SELECT 1' ;\n--}\nSELECT '${m}';\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => assert_eq(doc.vars[0].1.value, "SELECT 1")
  }
}

///|
/// R264: the `parallel_work_id` group is **optional**, so the canonical
/// spelling is `--@loop lp1(i) parallel_work_id="w1" {` — SYNTAX §4.2 writes
/// `[parallel_work_id="…"]`, where the brackets mark the group as optional
/// (same convention as `[名]` and `[, '<sep>']`). The old parser demanded
/// literal brackets, so the canonical three-way form died with
/// `E_LOOP_PARAM` while the undocumented bracket shape passed.
test "R264: paren loop header takes parallel_work_id without brackets" {
  match scan("--@loop lp1(i) parallel_work_id=\"w1\" {\nSELECT ${i};\n--}\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops.length(), 1)
      assert_eq(doc.loops[0].parallel_work_id, "w1")
      assert_eq(doc.loops[0].loop_var, "i")
    }
  }
  // the pre-R264 bracket spelling keeps working (goldens 319 / 320 use it)
  match
    scan("--@loop lp1(i) [parallel_work_id=\"w1\"] {\nSELECT ${i};\n--}\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => assert_eq(doc.loops[0].parallel_work_id, "w1")
  }
}

///|
/// R264: the range form cut its parameters only at `" ["`, so a bare
/// `parallel_work_id="w2"` was swallowed into `end` — the plan carried
/// `end = 2 parallel_work_id="w2"`, the loop silently downgraded from
/// `static` to `dynamic`, and the id was lost (rc=0, no diagnostic).
test "R264: range loop header keeps end clean and keeps parallel_work_id" {
  match scan("--@loop r1 in 1..2 parallel_work_id=\"w2\" {\nSELECT 2;\n--}\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops[0].end, "2")
      assert_eq(doc.loops[0].parallel_work_id, "w2")
      assert_eq(doc.loops[0].mode, "static")
    }
  }
  // tab separates the parameter group too (SYNTAX §1: `<TAB>` is whitespace)
  match
    scan("--@loop r1 in 1..2\tparallel_work_id=\"w2\" {\nSELECT 2;\n--}\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops[0].end, "2")
      assert_eq(doc.loops[0].parallel_work_id, "w2")
    }
  }
  // bracket spelling stays accepted
  match
    scan("--@loop r1 in 1..2 [parallel_work_id=\"w2\"] {\nSELECT 2;\n--}\n") {
    Err(e) => abort("unexpected scan error: \{e.code}")
    Ok(doc) => {
      assert_eq(doc.loops[0].end, "2")
      assert_eq(doc.loops[0].parallel_work_id, "w2")
    }
  }
}

///|
/// R264: accepting the canonical spelling must not turn the loop header into a
/// free-form tail — unknown / malformed parameters stay fail-closed in both
/// forms.
test "R264: unknown loop parameters still fail closed" {
  match scan("--@loop lp1(i) bogus=\"w1\" {\nSELECT 1;\n--}\n") {
    Err(e) => assert_eq(e.code, "E_LOOP_PARAM")
    Ok(_) => abort("unknown paren loop parameter must be rejected")
  }
  match scan("--@loop r1 in 1..2 bogus=\"w2\" {\nSELECT 1;\n--}\n") {
    Err(e) => assert_eq(e.code, "E_LOOP_PARAM")
    Ok(_) => abort("unknown range loop parameter must be rejected")
  }
  match scan("--@loop r1 in 1..2 x {\nSELECT 1;\n--}\n") {
    Err(e) => assert_eq(e.code, "E_LOOP_PARAM")
    Ok(_) => abort("stray range tail must be rejected")
  }
}
