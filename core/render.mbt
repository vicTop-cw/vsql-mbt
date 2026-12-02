// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: render (variable substitution + pass-through).

///|
/// Renders a scanned document into target SQL text.
///
/// - `Var` / `Save` segments are consumed (compiler directives); the
///   lines are removed from the output entirely.
/// - `Check` segments are emitted verbatim (pass-through rendering:
///   downstream runtimes still see the check comment).
/// - `Sql` segments are replaced by the fragment content (loaded via
///   `resolve_fragment`), with `${name}` substitution applied to it.
/// - `Raw` segments are emitted after `${name}` substitution (blank
///   lines and indentation preserved byte-for-byte).
///
/// `resolve_fragment` is the only IO escape hatch; core itself is pure.
/// Errors carry the 1-based line of the offending segment.
pub fn render(
  doc : Document,
  resolve_fragment : (String) -> Result[String, String],
) -> Result[String, VsqlError] {
  let parts : Array[String] = []
  for seg in doc.segments {
    match seg {
      Var(_, _, _, _) => ()
      Save(_, _, _) => ()
      LoopStart(_, _, _, _, raw) => parts.push(raw)
      LoopEnd(raw, _) => parts.push(raw)
      Check(_, _, raw) => parts.push(raw)
      After(_, _, raw) => parts.push(raw)
      BlockStart(_, _, raw) => parts.push(raw)
      BlockEnd(raw, _) => parts.push(raw)
      Transform(_, _, raw) => parts.push(raw)
      Sink(_, _, raw) => parts.push(raw)
      Dialect(_, _, raw) => parts.push(raw)
      Sql(path, line, _) =>
        match resolve_fragment(path) {
          Err(msg) =>
            return Err(
              VsqlError("E_SQL_NO_FILE", line, "fragment not found: " + msg),
            )
          Ok(content) =>
            match
              substitute_vars(strip_trailing_newlines(content), doc.vars, line) {
              Err(e) => return Err(e)
              Ok(c) => parts.push(c)
            }
        }
      Raw(text, line) =>
        match substitute_vars(text, doc.vars, line) {
          Err(e) => return Err(e)
          Ok(c) => parts.push(c)
        }
    }
  }
  let body = join_by(parts, "\n")
  if doc.ends_with_newline && !body.has_suffix("\n") {
    Ok(body + "\n")
  } else {
    Ok(body)
  }
}

///|
/// Substitutes `${name}` occurrences in `text` using `vars`.
///
/// - `${name}` with a defined name -> replaced by its value.
/// - `${...}` with an invalid name -> `E_VAR_BAD_NAME`.
/// - `${name}` for an undefined name -> `E_VAR_UNDEFINED`.
/// - A `$` not opening `${...}` and an unterminated `${` are kept
///   literal (pass-through principle).
/// - Escapes (§4 占位符转义, escape-wins): `$$` -> `$` (so `$${X}`
///   renders as the literal `${X}`), `{{X}}` -> `{X}`; unmatched `{{`
///   without a closing `}}` stays literal. Escape checks precede
///   substitution at every position.
pub fn substitute_vars(
  text : String,
  vars : Array[(String, VarDef)],
  line : Int32,
) -> Result[String, VsqlError] {
  let sb = StringBuilder()
  let mut rest : StringView = text
  while rest.length() > 0 {
    match rest.find("$") {
      None => {
        write_brace_escaped(sb, rest)
        break
      }
      Some(p) => {
        write_brace_escaped(sb, rest[0:p])
        rest = rest[p:]
        // rest 以 `$` 开头:依次判 `$$`(转义)、`${`(替换)、裸 `$`(字面量)。
        if rest.length() >= 2 && rest[1:2].to_owned() == "$" {
          sb.write_string("$")
          rest = rest[2:]
        } else if rest.length() >= 2 && rest[1:2].to_owned() == "{" {
          let after = rest[2:]
          match after.find("}") {
            None => {
              sb.write_stringview(rest)
              break
            }
            Some(j) => {
              let name = after[0:j].to_owned()
              if !is_ident(name) {
                return Err(
                  VsqlError(
                    "E_VAR_BAD_NAME",
                    line,
                    "invalid variable name in substitution: " + name,
                  ),
                )
              }
              match find_var(vars, name) {
                None =>
                  return Err(
                    VsqlError(
                      "E_VAR_UNDEFINED",
                      line,
                      "variable " + name + " is not defined by any --@var",
                    ),
                  )
                Some(def) => sb.write_stringview(def.value)
              }
              rest = after[j + 1:]
            }
          }
        } else {
          sb.write_string("$")
          rest = rest[1:]
        }
      }
    }
  }
  Ok(sb.to_string())
}

///|
/// Writes `view` to `sb`, unescaping `{{...}}` -> `{...}` (§4 占位符
/// 转义); an unmatched `{{` or a missing closing `}}` stays literal.
/// Called on chunks that contain no `$`, so `${...}` substitution is
/// never affected.
fn write_brace_escaped(sb : StringBuilder, view : StringView) -> Unit {
  let mut rest = view
  while rest.length() > 0 {
    match rest.find("{{") {
      None => {
        sb.write_stringview(rest)
        break
      }
      Some(p) => {
        sb.write_stringview(rest[0:p])
        let inner = rest[p + 2:]
        match inner.find("}}") {
          None => {
            sb.write_stringview(rest[p:])
            break
          }
          Some(j) => {
            sb.write_string("{")
            sb.write_stringview(inner[0:j])
            sb.write_string("}")
            rest = inner[j + 2:]
          }
        }
      }
    }
  }
}

///|
/// Renders only the pass-through lines without variable substitution.
///
/// Used by lint when the full render fails (e.g. an undefined variable):
/// consumed `Var` / `Save` lines are dropped, everything else — SQL,
/// `--@check` / `--@sql` / loop lines, comments — is kept verbatim.
pub fn pass_through_text(doc : Document) -> String {
  let parts : Array[String] = []
  for seg in doc.segments {
    match seg {
      Var(_, _, _, _) => ()
      Save(_, _, _) => ()
      Check(_, _, raw) => parts.push(raw)
      After(_, _, raw) => parts.push(raw)
      BlockStart(_, _, raw) => parts.push(raw)
      BlockEnd(raw, _) => parts.push(raw)
      LoopStart(_, _, _, _, raw) => parts.push(raw)
      LoopEnd(raw, _) => parts.push(raw)
      Sql(_, _, raw) => parts.push(raw)
      Transform(_, _, raw) => parts.push(raw)
      Sink(_, _, raw) => parts.push(raw)
      Dialect(_, _, raw) => parts.push(raw)
      Raw(text, _) => parts.push(text)
    }
  }
  let body = join_by(parts, "\n")
  if doc.ends_with_newline && !body.has_suffix("\n") {
    body + "\n"
  } else {
    body
  }
}

///|
/// Drops trailing newline characters (fragment inlining must not add
/// blank lines between segments).
fn strip_trailing_newlines(s : String) -> String {
  let mut t = s
  while t.has_suffix("\n") {
    t = t[0:t.length() - 1].to_owned()
  }
  t
}

///|
fn join_by(parts : Array[String], sep : String) -> String {
  let sb = StringBuilder()
  let mut first = true
  for p in parts {
    if !first {
      sb.write_stringview(sep)
    }
    sb.write_stringview(p)
    first = false
  }
  sb.to_string()
}
