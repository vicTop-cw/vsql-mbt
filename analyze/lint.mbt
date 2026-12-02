// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: lint v0 (W2) — annotation / dependency diagnostics.
//
// Rules (each finding carries a 1-based line and a human-readable reason):
// - E_LOOP_UNCLOSED      a `--@loop` with no matching `--@endloop` (error)
// - E_LOOP_DANGLING      an `--@endloop` with no open `--@loop` (error)
// - E_VAR_UNDEFINED      `${name}` used on a rendered line but no `--@var` (error)
// - W_DANGEROUS          dangerous DDL/DML in the rendered SQL (warning)
// - W_FULL_TABLE_SCAN    a read statement filters no partition-like column (warning)
// - W_MISSING_ANNOTATION the document has SQL but no vsql annotations (warning)
// - W_DANGLING_AFTER     a `--@after` that attaches to no segment (warning)
//
// Lint is advisory for W2: the `lint` subcommand exits non-zero only on
// errors. Pure analysis: no IO, no execution, no dialect.

///|
/// One lint finding.
pub struct LintFinding {
  code : String
  level : String // "error" | "warning"
  line : Int32
  message : String
}

///|
pub fn LintFinding::LintFinding(
  code : String,
  level : String,
  line : Int32,
  message : String,
) -> LintFinding {
  { code, level, line, message, }
}

///|
/// The full lint report for a scanned document + its rendered SQL.
pub struct LintReport {
  findings : Array[LintFinding]
  errors : Int32
  warnings : Int32
}

///|
pub fn LintReport::LintReport(
  findings : Array[LintFinding],
  errors : Int32,
  warnings : Int32,
) -> LintReport {
  { findings, errors, warnings, }
}

///|
/// True when the lint passed (no error-level findings).
pub fn LintReport::ok(self : LintReport) -> Bool {
  self.errors == 0
}

///|
/// Runs all lint rules over a scanned document and its rendered SQL.
pub fn lint(doc : @core.Document, rendered : String) -> LintReport {
  let findings : Array[LintFinding] = []
  let f1 = loop_findings(doc)
  let f2 = var_findings(doc)
  let f3 = dangerous_findings(rendered)
  let f4 = full_scan_findings(rendered)
  let f5 = missing_annotation_findings(doc, rendered)
  let f6 = dangling_after_findings(doc)
  append_all(findings, f1)
  append_all(findings, f2)
  append_all(findings, f3)
  append_all(findings, f4)
  append_all(findings, f5)
  append_all(findings, f6)
  append_all(findings, ann_findings(doc))
  // NOTE (T0r2.2): `var_line_findings` (W_VAR_LINE_DEPRECATED) is implemented
  // but intentionally NOT wired in yet — the 71 existing golden fixtures still
  // use the line form, so wiring it now would turn every lint/preflight
  // expectation red. It is enabled together with the fixture migration leaf.
  let _ = var_line_findings
  let mut errors : Int32 = 0
  let mut warnings : Int32 = 0
  for f in findings {
    if f.level == "error" {
      errors = errors + 1
    } else {
      warnings = warnings + 1
    }
  }
  LintReport(findings, errors, warnings)
}

///|
/// Deprecated line-form `--@var name value` (T0r2.2): the v2 grammar is the
/// block form `--@var { NAME <- 'value' --}`.
fn var_line_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for line in doc.var_line_deprecated {
    out.push(
      LintFinding(
        "W_VAR_LINE_DEPRECATED", "warning", line, "--@var line form is deprecated; use the block form `--@var { NAME <- 'value' --}`",
      ),
    )
  }
  out
}

///|
/// `--@after` entries that never attached to a segment (W6 裁定②): the
/// annotation sits after the last segment, or the file has no segment at all.
/// Dangling entries stay on `doc.afters`, so the graph builder would silently
/// ignore them — hence this warning.
fn dangling_after_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for a in doc.afters {
    let mut attached : Bool = false
    for s in doc.doc_segs {
      for sa in s.afters {
        if sa.line == a.line && sa.file == a.file {
          attached = true
        }
      }
    }
    if !attached {
      out.push(
        LintFinding(
          "W_DANGLING_AFTER",
          "warning",
          a.line,
          "--@after " + a.file + " attaches to no segment (dangling)",
        ),
      )
    }
  }
  out
}

///|
/// Unclosed and dangling loop findings.
fn loop_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let mut open : Int32 = 0
  for seg in doc.segments {
    match seg {
      @core.LoopStart(name, _start, _end, line, _raw) => {
        open = open + 1
        let _ = name
        let _ = line
      }
      @core.LoopEnd(_raw, line) =>
        if open > 0 {
          open = open - 1
        } else {
          out.push(
            LintFinding(
              "E_LOOP_DANGLING", "error", line, "--@endloop has no matching --@loop",
            ),
          )
        }
      _ => ()
    }
  }
  for l in doc.loops {
    if l.end_line == -1 {
      out.push(
        LintFinding(
          "E_LOOP_UNCLOSED",
          "error",
          l.line,
          "loop `" +
          l.name +
          "` opened at line " +
          l.line.to_string() +
          " is not closed with --@endloop",
        ),
      )
    }
  }
  out
}

///|
/// `${name}` references on rendered lines that no `--@var` defines.
fn var_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for seg in doc.segments {
    let (text, line) = match seg {
      @core.Raw(t, l) => (t, l)
      @core.Check(_spec, l, t) => (t, l)
      @core.LoopStart(_n, _s, _e, l, t) => (t, l)
      @core.LoopEnd(t, l) => (t, l)
      _ => continue
    }
    let _ = text
    let _ = line
    for name in each_subst_ref(text) {
      let defined = @core.find_var(doc.vars, name)
      match defined {
        Some(_) => ()
        None =>
          out.push(
            LintFinding(
              "E_VAR_UNDEFINED",
              "error",
              line,
              "variable `" + name + "` is not defined by any --@var",
            ),
          )
      }
    }
  }
  out
}

///|
/// Dangerous DDL/DML findings on the rendered SQL.
fn dangerous_findings(rendered : String) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let lines = split_sql_lines(rendered)
  for l in lines {
    if line_has_word(l.text, "DROP") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: DROP at line " + l.line.to_string(),
        ),
      )
    }
    if line_has_word(l.text, "TRUNCATE") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: TRUNCATE at line " + l.line.to_string(),
        ),
      )
    }
    if line_has_word(l.text, "DELETE") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: DELETE at line " + l.line.to_string(),
        ),
      )
    }
    if line_has_word(l.text, "ALTER") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: ALTER at line " + l.line.to_string(),
        ),
      )
    }
  }
  out
}

///|
/// Read statements that filter no partition-like column.
fn full_scan_findings(rendered : String) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let r = extract_deps(rendered)
  for s in r.statements {
    if s.full_table_scan {
      out.push(
        LintFinding(
          "W_FULL_TABLE_SCAN",
          "warning",
          s.start_line,
          "statement reads a table without a partition-like predicate (dt/ds/pt)",
        ),
      )
    }
  }
  out
}

///|
/// Warn when the document has SQL but no vsql annotations at all.
fn missing_annotation_findings(
  doc : @core.Document,
  rendered : String,
) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let v0 = doc.vars.length() == 0
  let v1 = doc.checks.length() == 0
  let v2 = doc.includes.length() == 0
  let v3 = doc.saves.length() == 0
  let v4 = doc.loops.length() == 0
  // `--@after` counts as a vsql annotation too (W6): a file whose only
  // annotation is a file-level dependency is not "plain SQL".
  let v5 = doc.afters.length() == 0
  // transform/sink/dialect 同理(transform/sink/dialect 对齐 S8)。
  let v6 = doc.transforms.length() == 0
  let v7 = doc.sinks.length() == 0
  let v8 = doc.dialects.length() == 0
  let none = v0 && v1 && v2 && v3 && v4 && v5 && v6 && v7 && v8
  if !none {
    return out
  }
  let lines = split_sql_lines(rendered)
  let mut has_sql = false
  for l in lines {
    if line_has_word(l.text, "SELECT") {
      has_sql = true
    }
    if line_has_word(l.text, "INSERT") {
      has_sql = true
    }
    if line_has_word(l.text, "CREATE") {
      has_sql = true
    }
    if line_has_word(l.text, "WITH") {
      has_sql = true
    }
  }
  if has_sql {
    out.push(
      LintFinding(
        "W_MISSING_ANNOTATION", "warning", 1, "no vsql annotations (--@var/--@check/--@sql/--@save/--@loop) found; the document is treated as plain SQL",
      ),
    )
  }
  out
}

///|
/// Renders the report for the `lint` CLI subcommand and golden files.
/// One finding per line: `E:<line> <CODE> <message>` / `W:<line> <CODE> <message>`.
/// An empty report renders as `ok`.
pub fn render_lint_text(r : LintReport) -> String {
  if r.findings.length() == 0 {
    return "ok"
  }
  let sb = StringBuilder()
  for f in r.findings {
    let prefix = if f.level == "error" { "E" } else { "W" }
    sb.write_stringview(
      prefix + ":" + f.line.to_string() + " " + f.code + " " + f.message + "\n",
    )
  }
  sb.to_string()
}

///|
/// All `${name}` identifiers referenced in `text` (undefined or defined).
fn each_subst_ref(text : String) -> Array[String] {
  let out : Array[String] = []
  let mut rest : StringView = text
  while true {
    match rest.find("${") {
      None => break
      Some(p) => {
        let after = rest[p + 2:]
        match after.find("}") {
          None => break
          Some(j) => {
            let name = after[0:j].to_owned()
            if @core.is_ident(name) {
              out.push(name)
            }
            rest = after[j + 1:]
          }
        }
      }
    }
  }
  out
}

///|
fn line_has_word(text : String, w : String) -> Bool {
  find_word(text, w) != None
}

///|
fn append_all(list : Array[LintFinding], more : Array[LintFinding]) -> Unit {
  for m in more {
    list.push(m)
  }
}

///|
/// transform/sink/dialect rules (alignment S8): per-annotation validation
/// via the P1 parsers (`E_TRANSFORM_PARAM/VALUE`, `E_SINK_UNKNOWN/MODE`,
/// `E_DIALECT_UNKNOWN`), plus `W_DIALECT_UNSUPPORTED` (valid name but no
/// renderer in this repo), `W_ANN_DANGLING` (annotation attaches to no
/// segment) and `W_MULTI_DIALECT` (several `--@dialect` on one segment).
fn ann_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for t in doc.transforms {
    match @core.parse_transform_spec(t.spec, t.line) {
      Ok(_) => ()
      Err(e) => out.push(LintFinding(e.code, "error", e.line, e.message))
    }
  }
  for s in doc.sinks {
    match @core.parse_sink_spec(s.spec, s.line) {
      Ok(_) => ()
      Err(e) => out.push(LintFinding(e.code, "error", e.line, e.message))
    }
  }
  for seg in doc.segments {
    match seg {
      @core.Dialect(name, line, _) => {
        match @core.parse_dialect_spec(name, line) {
          Ok(normalized) => {
            if !(normalized == "spark" || normalized == "pg") {
              out.push(
                LintFinding(
                  "W_DIALECT_UNSUPPORTED",
                  "warning",
                  line,
                  "--@dialect " + normalized + " has no renderer in this repo (Clip-side only)",
                ),
              )
            }
          }
          Err(e) => out.push(LintFinding(e.code, "error", e.line, e.message))
        }
      }
      _ => ()
    }
  }
  // 悬挂/重复:声明量 vs 附着量。
  let mut t_attached = 0
  let mut s_attached = 0
  let mut d_attached = 0
  for seg in doc.doc_segs {
    t_attached = t_attached + seg.transforms.length()
    s_attached = s_attached + seg.sinks.length()
    if seg.dialect != "" {
      d_attached = d_attached + 1
    }
  }
  if doc.transforms.length() > t_attached || doc.sinks.length() > s_attached {
    out.push(
      LintFinding(
        "W_ANN_DANGLING",
        "warning",
        0,
        "transform/sink annotations attach to no segment",
      ),
    )
  }
  if doc.dialects.length() > d_attached {
    if d_attached == 0 {
      out.push(
        LintFinding(
          "W_ANN_DANGLING",
          "warning",
          0,
          "--@dialect attaches to no segment",
        ),
      )
    } else {
      out.push(
        LintFinding(
          "W_MULTI_DIALECT",
          "warning",
          0,
          "multiple --@dialect on one segment",
        ),
      )
    }
  }
  out
}
