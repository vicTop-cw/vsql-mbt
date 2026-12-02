// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: project.yaml config parsing (PLAN_DAG_MODES §13).
//
// Minimal YAML subset for the vsql config schema — no third-party deps:
//   dialect: spark24            # output dialect (optional, default sqlite)
//   dialects:                   # runtime registry (names only here)
//     sqlite:
//       path: ./.vsql/vars.db
//     pg:
//       host: ...
//
// Embedded sqlite is usable by default (§13), so an empty config still
// yields dialect=sqlite with sqlite registered. Unknown top-level keys are
// ignored (config is not a schema validator); a non-empty line without a
// `:` is `E_RUN_CONFIG` (fail-closed, §13 约定). Pure parsing: no IO.

///|
/// The parsed vsql project config: output dialect plus the registered
/// runtime dialect names (insertion order, deduplicated, sqlite pre-regs).
/// `lint_severity` holds `lint:` block overrides (§5, e.g.
/// `W_UNCOVERED_DEP: error`), insertion order preserved.
pub struct VsqlConfig {
  dialect : String
  dialects : Array[String]
  lint_severity : Array[(String, String)]
}

///|
/// Pushes `s` unless already present (order-preserving dedup).
fn cfg_push_unique(a : Array[String], s : String) -> Unit {
  for x in a {
    if x == s {
      return
    }
  }
  a.push(s)
}

///|
/// Strips a trailing inline comment (` #...`) from a config value.
fn cfg_strip_comment(v : StringView) -> String {
  match v.find(" #") {
    Some(i) => v[0:i].trim().to_owned()
    None => v.trim().to_owned()
  }
}

///|
/// Parses the project.yaml content into a VsqlConfig. `Err` carries an
/// `E_RUN_CONFIG` message with the offending line (fail-closed per §13).
pub fn parse_config(content : String) -> Result[VsqlConfig, String] {
  let dialects : Array[String] = ["sqlite"]
  let mut dialect : String = ""
  let lint_severity : Array[(String, String)] = []
  let mut in_dialects = false
  let mut in_lint = false
  for line in content.split("\n") {
    let t = line.trim()
    if t.is_empty() || t.has_prefix("#") {
      continue
    }
    let indented = line.has_prefix(" ") || line.has_prefix("\t")
    if indented {
      if in_lint {
        // lint 块:`<CODE>: error|warning`(2 空格缩进)。
        match t.find(":") {
          Some(p) => {
            let key = t[0:p].trim().to_owned()
            let level = t[p + 1:].trim().to_owned()
            if !key.is_empty() && (level == "error" || level == "warning") {
              lint_severity.push((key, level))
            }
          }
          None => ()
        }
      }
      if in_dialects {
        // 缩进层级区分:2 空格 = 方言名;更深 = 该方言的字段明细(跳过)。
        let mut spaces = 0
        for ch in line {
          if ch == ' ' {
            spaces = spaces + 1
          } else {
            break
          }
        }
        if spaces <= 2 {
          match t.find(":") {
            Some(p) => {
              let name = t[0:p].trim().to_owned()
              if !name.is_empty() {
                cfg_push_unique(dialects, name)
              }
            }
            None =>
              // nested detail without a colon (e.g. stray text): ignore —
              // field details under a registered dialect carry no semantics.
              ()
          }
        }
      }
      continue
    }
    // top-level line
    if t == "dialects:" {
      in_dialects = true
      in_lint = false
      continue
    }
    if t == "lint:" {
      in_lint = true
      in_dialects = false
      continue
    }
    in_dialects = false
    in_lint = false
    match t.find(":") {
      Some(p) => {
        let key = t[0:p].trim().to_owned()
        let value = cfg_strip_comment(t[p + 1:])
        if key == "dialect" {
          if value.is_empty() {
            return Err("E_RUN_CONFIG: dialect key has an empty value")
          }
          dialect = value
        }
        // unknown top-level keys: ignored (lenient; §13 schema is open)
      }
      None => return Err("E_RUN_CONFIG: malformed config line: " + t.to_owned())
    }
  }
  let d = if dialect.is_empty() { "sqlite" } else { dialect }
  Ok({ dialect: d, dialects, lint_severity, })
}

///|
/// True when `name` is registered in the config's runtime dialect table
/// (the `@run_<X>` family consults this; sqlite is always available).
pub fn has_dialect(config : VsqlConfig, name : String) -> Bool {
  for d in config.dialects {
    if d == name {
      return true
    }
  }
  false
}

///|
/// Resolves the runtime dialect of one `@run` family entry against the
/// config (§11.4 / §13): plain `@run` (`entry_dialect` empty) resolves to
/// the built-in default `sqlite`; `@run_<X>` resolves to its explicit
/// suffix dialect `X`; a dialect not registered in project.yaml is
/// `E_RUN_CONFIG` (fail-closed, no silent fallback). Static validation
/// only — evaluation happens at render/run time or in a runtime (R1: this
/// never executes anything).
pub fn resolve_run_dialect(
  config : VsqlConfig,
  entry_dialect : String,
) -> Result[String, String] {
  let target = if entry_dialect.is_empty() { "sqlite" } else { entry_dialect }
  if has_dialect(config, target) {
    Ok(target)
  } else {
    Err(
      "E_RUN_CONFIG: dialect '" +
      target +
      "' is not registered in project.yaml (dialects registry)",
    )
  }
}
