// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: line-level annotation scanner.

///|
/// Scans annotated SQL text into a line-level document.
///
/// Recognized annotations (after optional leading whitespace):
/// - `--@var <name> <value>` — variable definition
/// - `--@check <spec>`       — check spec (pass-through rendered);
///                             bare `--@check` is the default depgate
/// - `--@depgate [<spec>]`   — dependency gate (= `--@check dep <spec>`)
/// - `--@resgate [<spec>]`   — result gate    (= `--@check result <spec>`)
/// - `--@sql <path>`         — inline SQL fragment
/// - `--@save <path>`        — save rendered output to path
///
/// Everything else — SQL, comments, blank lines, unknown `--@x` —
/// becomes a `Raw` pass-through segment, kept verbatim. Scanning is
/// pure text processing: no IO, no execution.
pub fn scan(text : String) -> Result[Document, VsqlError] {
  let ends_nl = text.has_suffix("\n")
  let mut lines : Array[String] = []
  for v in text.split("\n") {
    lines.push(v.to_owned())
  }
  // A trailing newline produces one extra empty element; drop it so the
  // line numbers match what a human sees.
  if ends_nl && lines.length() > 0 && lines[lines.length() - 1].is_empty() {
    let dropped : Array[String] = []
    let mut k : Int32 = 0
    while k < lines.length() - 1 {
      dropped.push(lines[k])
      k = k + 1
    }
    lines = dropped
  }

  let segments : Array[Segment] = []
  let vars : Array[(String, VarDef)] = []
  let checks : Array[CheckSpec] = []
  let includes : Array[SqlInclude] = []
  let saves : Array[SaveSpec] = []
  let loops : Array[LoopSpec] = []

  let mut i : Int32 = 0
  let open_stack : Array[Int32] = []
  for line in lines {
    let line_no : Int32 = i + 1
    let trimmed = line.trim().to_owned()
    if is_annotation(trimmed, "--@loop") {
      let rest = trimmed[7:].trim().to_owned()
      let (name, range) = split_once_str(rest, " in ")
      let (start, end) = split_once_str(range, "..")
      if name.is_empty() || range.is_empty() {
        return Err(
          VsqlError(
            "E_LOOP_SYNTAX", line_no, "loop syntax: `--@loop <name> in <start>..<end>`",
          ),
        )
      }
      if !is_ident(name) {
        return Err(
          VsqlError("E_LOOP_NAME", line_no, "invalid loop name: " + name),
        )
      }
      if start.is_empty() || end.is_empty() {
        return Err(
          VsqlError(
            "E_LOOP_RANGE",
            line_no,
            "loop range must be `<start>..<end>`: " + range,
          ),
        )
      }
      open_stack.push(loops.length())
      loops.push(LoopSpec(name, start, end, line_no, -1))
      segments.push(LoopStart(name, start, end, line_no, line))
    } else if is_annotation(trimmed, "--@endloop") {
      if open_stack.length() > 0 {
        let idx : Int32 = open_stack[open_stack.length() - 1]
        let _ = open_stack.pop()
        let l = loops[idx]
        loops[idx] = LoopSpec(l.name, l.start, l.end, l.line, line_no)
      }
      segments.push(LoopEnd(line, line_no))
    } else if is_annotation(trimmed, "--@var") {
      let rest = trimmed[6:].trim().to_owned()
      let (name, value) = split_once_space(rest)
      if name.is_empty() || value.is_empty() {
        return Err(
          VsqlError(
            "E_VAR_MISSING", line_no, "--@var requires `name` and `value`",
          ),
        )
      }
      if !is_ident(name) {
        return Err(
          VsqlError("E_VAR_NAME", line_no, "invalid variable name: " + name),
        )
      }
      match find_var(vars, name) {
        Some(prev) =>
          return Err(
            VsqlError(
              "E_VAR_REDEFINE",
              line_no,
              "variable " +
              name +
              " redefined (first defined at line " +
              prev.line.to_string() +
              ")",
            ),
          )
        None => ()
      }
      vars.push((name, VarDef(name, value, line_no)))
      segments.push(Var(name, value, line_no, line))
    } else if is_annotation(trimmed, "--@check") ||
      is_annotation(trimmed, "--@depgate") ||
      is_annotation(trimmed, "--@resgate") {
      // `--@check` / `--@depgate` / `--@resgate` share one grammar
      // (Clip `_parse_check`, 2026-11-28): the latter two are equivalent to
      // `--@check dep <rest>` / `--@check result <rest>`. Bare `--@check`
      // is the default depgate (Clip: mode defaults to meta/dep), so a
      // missing spec is no longer an error. The normalized form is stored
      // on `CheckSpec` (via `parse_check_spec`); `raw` keeps the original
      // line for byte-for-byte pass-through.
      let tag : String = if is_annotation(trimmed, "--@depgate") {
        "--@depgate"
      } else if is_annotation(trimmed, "--@resgate") {
        "--@resgate"
      } else {
        "--@check"
      }
      let len : Int32 = tag.length()
      let rest = trimmed[len:].trim().to_owned()
      let spec = check_spec(tag, rest)
      let parsed = parse_check_spec(spec, line_no)
      checks.push(parsed)
      segments.push(Check(spec, line_no, line))
    } else if is_annotation(trimmed, "--@sql") {
      let path = trimmed[6:].trim().to_owned()
      if path.is_empty() {
        return Err(VsqlError("E_SQL_EMPTY", line_no, "--@sql requires a path"))
      }
      includes.push(SqlInclude(path, line_no))
      segments.push(Sql(path, line_no, line))
    } else if is_annotation(trimmed, "--@save") {
      let path = trimmed[7:].trim().to_owned()
      if path.is_empty() {
        return Err(
          VsqlError("E_SAVE_EMPTY", line_no, "--@save requires a path"),
        )
      }
      saves.push(SaveSpec(path, line_no))
      segments.push(Save(path, line_no, line))
    } else {
      segments.push(Raw(line, line_no))
    }
    i = i + 1
  }

  Ok(Document(segments, vars, checks, includes, saves, loops, ends_nl))
}

///|
/// Splits `s` on the first occurrence of `sep` into (before, after).
fn split_once_str(s : String, sep : String) -> (String, String) {
  match s.find(sep) {
    None => (s, "")
    Some(p) => (s[0:p].to_owned(), s[p + sep.length():].to_owned())
  }
}

///|
/// True when `trimmed` (already left-trimmed) is the annotation `tag`
/// followed by end-of-line or whitespace: `--@var` matches, `--@varx` does not.
fn is_annotation(trimmed : String, tag : String) -> Bool {
  if !trimmed.has_prefix(tag) {
    return false
  }
  let rest = trimmed[tag.length():]
  rest.is_empty() || rest.has_prefix(" ") || rest.has_prefix("\t")
}

///|
/// Splits on the first space: (head, trimmed tail); no space -> (whole, "").
fn split_once_space(s : String) -> (String, String) {
  match s.find(" ") {
    Some(p) => (s[0:p].to_owned(), s[p + 1:].trim().to_owned())
    None => (s, "")
  }
}

///|
/// Finds a variable by name (definition order).
pub fn find_var(vars : Array[(String, VarDef)], name : String) -> VarDef? {
  for (n, def) in vars {
    if n == name {
      return Some(def)
    }
  }
  None
}

///|
/// True for a valid variable name: [A-Za-z_][A-Za-z0-9]* (ASCII).
pub fn is_ident(s : String) -> Bool {
  if s.is_empty() {
    return false
  }
  let n = s.length()
  let mut i : Int32 = 0
  while i < n {
    let c = s[i]
    let alpha = (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A)
    let digit = c >= 0x30 && c <= 0x39
    let ok = if i == 0 {
      alpha || c == 0x5F
    } else {
      alpha || digit || c == 0x5F
    }
    if !ok {
      return false
    }
    i = i + 1
  }
  true
}
