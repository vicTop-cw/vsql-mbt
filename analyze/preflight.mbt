// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: preflight (W3) — annotation/dependency gate for consumers.
//
// `preflight` is the package-level gate that orchestration tools (fist-mbt)
// call on a SQL task payload before publish/execute:
//
// - scan errors (bad annotation syntax) fail the gate with the scanner's
//   structured error (stable code + 1-based line);
// - any lint finding at error level fails the gate (E_VAR_UNDEFINED,
//   E_LOOP_UNCLOSED, E_LOOP_DANGLING);
// - warnings (W_DANGEROUS, W_FULL_TABLE_SCAN, W_MISSING_ANNOTATION) are
//   reported but do NOT fail the gate (advisory, same as the lint CLI);
// - `deps` is extracted from the rendered SQL (best-effort render: on a
//   render error the pass-through text is used, mirroring the lint CLI),
//   so a failed gate still carries the readable tables the task touches.
//
// Pure analysis: no IO, no execution, no dialect.

///|
/// One structured preflight finding (same shape as a lint finding).
pub struct PreflightFinding {
  code : String
  level : String // "error" | "warning"
  line : Int32
  message : String
}

///|
pub fn PreflightFinding::PreflightFinding(
  code : String,
  level : String,
  line : Int32,
  message : String,
) -> PreflightFinding {
  { code, level, line, message, }
}

///|
/// The structured preflight result for one SQL task payload.
pub struct PreflightReport {
  ok : Bool
  scan_error : @core.VsqlError?
  findings : Array[PreflightFinding]
  errors : Int32
  warnings : Int32
  deps : DepsReport
  /// Registered sink targets in declaration order (S9).
  sinks : Array[String]
  /// Number of `--@transform` annotations (S9).
  transforms : Int32
  /// Normalized `--@dialect` names in declaration order (S9).
  dialects : Array[String]
}

///|
pub fn PreflightReport::PreflightReport(
  ok : Bool,
  scan_error : @core.VsqlError?,
  findings : Array[PreflightFinding],
  errors : Int32,
  warnings : Int32,
  deps : DepsReport,
  sinks : Array[String],
  transforms : Int32,
  dialects : Array[String],
) -> PreflightReport {
  {
    ok,
    scan_error,
    findings,
    errors,
    warnings,
    deps,
    sinks,
    transforms,
    dialects,
  }
}

///|
/// True when the task payload passes preflight (gate: no scan error and no
/// error-level lint finding).
pub fn PreflightReport::ok(self : PreflightReport) -> Bool {
  self.ok
}

///|
/// Runs the preflight gate over one SQL task payload (annotated-SQL text).
pub fn preflight(template : String) -> PreflightReport {
  match @core.scan(template) {
    Err(e) =>
      PreflightReport(
        false,
        Some(e),
        [PreflightFinding(e.code, "error", e.line, e.message)],
        1,
        0,
        extract_deps(""),
        [],
        0,
        [],
      )
    Ok(doc) => {
      let rendered = match
        @core.render(doc, fn(_ : String) { Err("no fragment") }) {
        Ok(s) => s
        Err(_) => @core.pass_through_text(doc)
      }
      let lint = lint(doc, rendered)
      let findings : Array[PreflightFinding] = []
      let mut errors : Int32 = 0
      let mut warnings : Int32 = 0
      for f in lint.findings {
        findings.push(PreflightFinding(f.code, f.level, f.line, f.message))
        if f.level == "error" {
          errors = errors + 1
        } else {
          warnings = warnings + 1
        }
      }
      let sink_list : Array[String] = []
      for s in doc.sinks {
        sink_list.push(s.spec)
      }
      PreflightReport(
        errors == 0,
        None,
        findings,
        errors,
        warnings,
        extract_deps(rendered),
        sink_list,
        doc.transforms.length(),
        doc.dialects,
      )
    }
  }
}

///|
/// W7 (T0.3.2): preflight gate with severity overrides applied to the
/// embedded lint findings (same shape as `lint_with_severity`; an empty
/// severity table yields the plain `preflight` result). A code upgraded to
/// `error` flips the gate (`ok() == false`) just like a native error.
pub fn preflight_with_severity(
  template : String,
  severity : Array[(String, String)],
) -> PreflightReport {
  if severity.length() == 0 {
    return preflight(template)
  }
  let base = preflight(template)
  // R261: severity overrides apply to **lint findings** only. A scan error is
  // not a lint finding: the document could not even be parsed, so its single
  // finding is the scanner's structural error. The old code routed it through
  // the same level table, so `lint: { E_BLOCK_UNMATCHED: warning }` turned a
  // syntax error into a warning and the gate returned ok()=true (exit 0) for a
  // document the scanner had just rejected — a fail-open gate. Keep the scan
  // failure as-is: it always fails the gate.
  match base.scan_error {
    Some(_) => return base
    None => ()
  }
  let findings : Array[PreflightFinding] = []
  let mut errors : Int32 = 0
  let mut warnings : Int32 = 0
  for f in base.findings {
    let mut level = f.level
    for pair in severity {
      if pair.0 == f.code {
        level = pair.1
      }
    }
    findings.push(PreflightFinding(f.code, level, f.line, f.message))
    if level == "error" {
      errors = errors + 1
    } else {
      warnings = warnings + 1
    }
  }
  PreflightReport(
    errors == 0,
    base.scan_error,
    findings,
    errors,
    warnings,
    base.deps,
    base.sinks,
    base.transforms,
    base.dialects,
  )
}

///|
/// Renders the report for CLI / agent consumption, one finding per line
/// (`E:` / `W:` prefix, same format as the lint CLI); an empty report
/// renders as `ok`.
pub fn render_preflight_text(r : PreflightReport) -> String {
  let summary = ("sink: " +
    r.sinks.length().to_string() +
    " / transform: " +
    r.transforms.to_string() +
    " / dialect: " +
    join_dialects(r.dialects))
    .trim_end()
    .to_owned()
  if r.findings.length() == 0 {
    // S9:即便全净也输出 sink/transform/dialect 汇总行。
    return "ok\n" + summary + "\n"
  }
  let sb = StringBuilder()
  for f in r.findings {
    let prefix = if f.level == "error" { "E" } else { "W" }
    sb.write_stringview(
      prefix + ":" + f.line.to_string() + " " + f.code + " " + f.message + "\n",
    )
  }
  sb.write_string(summary + "\n")
  sb.to_string()
}

///|
/// Joins normalized dialect names for the preflight summary line.
fn join_dialects(names : Array[String]) -> String {
  let sb = StringBuilder()
  let mut first = true
  for n in names {
    if !first {
      sb.write_string(",")
    }
    sb.write_string(n)
    first = false
  }
  sb.to_string()
}
