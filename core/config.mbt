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
/// `credential_refs` holds dialect-internal `*_ref` entries collected
/// under registered dialect names (§13 凭据只引用: `env:NAME` / `file:path`,
/// anything else is `E_RUN_CONFIG` fail-closed). Insertion order preserved.
pub struct VsqlConfig {
  dialect : String
  dialects : Array[String]
  lint_severity : Array[(String, String)]
  credential_refs : Array[(String, String)]
  /// `dialects: default: <name>` — the dialect a plain `@run` resolves to
  /// (§13 / AGENTS §4). Empty means the built-in default `sqlite`.
  ///
  /// R268: the parser used to treat the `default:` entry as just another
  /// dialect NAME, so `@run` still went to sqlite (the documented
  /// `dialects.default` switch did nothing) **and** a phantom dialect
  /// `default` became registered — `@run_default` resolved happily.
  default_dialect : String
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
  let credential_refs : Array[(String, String)] = []
  let mut default_dialect : String = ""
  let mut in_dialects = false
  let mut in_lint = false
  let mut cur_dialect : String = "" // 当前注册方言名（字段明细归属）
  // G5（PLAN_CLIP_FEATURE_GAP_20261223）：credential_refs 校验收集器——clip vkit
  // MissingConfigException「点名所有缺失项」+ contract.validate「返回全部断链问题」
  // 同口径。多凭据配置（pg_ref + mysql_ref + hive_ref 都错）首错即停只报第一个，
  // 调用方修一个又撞下一个；收集全部一次报省往返。结构性错误（malformed line /
  // 空值）仍首停（YAML 解析中断后续行不可信，收集无意义）。
  let cfg_problems : Array[String] = []
  // R261: strip a leading UTF-8 BOM. PowerShell 5.1 / some Windows editors
  // write `project.yaml` with a BOM (`\u{FEFF}lint:`). `trim()` does not remove
  // U+FEFF, so the first key became "\u{FEFF}lint" — an unknown top-level key
  // — and the whole block below it was dropped with no diagnostic: lint
  // severity overrides, the `dialects` registry and `credential_refs` all
  // silently vanished (fail-open: an upgraded gate stayed advisory).
  // Only the very first line can carry it, so a single prefix strip is enough.
  let content = if content.has_prefix("\u{FEFF}") {
    content[1:].to_owned()
  } else {
    content
  }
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
            // R259: 行尾注释先剥（`W_X: error  # note` 是合法写法）。
            let level = cfg_strip_comment(t[p + 1:])
            if key.is_empty() {
              return Err(
                "E_RUN_CONFIG: lint override needs a code before the colon: " +
                t.to_owned(),
              )
            }
            // R259: 拼错的 level 一律 fail-closed。旧实现静默丢弃整条覆盖，
            // 于是 `W_DANGEROUS: Error`（大小写错）看起来升级了 severity，
            // 实际门禁仍是 warning —— 假绿（与 BUG-48 同族）。
            if !(level == "error" || level == "warning") {
              return Err(
                "E_RUN_CONFIG: lint override for " +
                key +
                " must be `error` or `warning`, got: " +
                level,
              )
            }
            lint_severity.push((key, level))
          }
          None =>
            return Err(
              "E_RUN_CONFIG: malformed lint override line (expected `CODE: error|warning`): " +
              t.to_owned(),
            )
        }
      }
      if in_dialects {
        // 缩进层级区分:2 空格 = 方言名;更深 = 该方言的字段明细。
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
              if name == "default" {
                // R268: `dialects: default: <name>` selects the dialect for a
                // plain `@run` — it is NOT a registered dialect.
                let v = cfg_strip_comment(t[p + 1:])
                if v.is_empty() {
                  return Err(
                    "E_RUN_CONFIG: 'dialects.default' needs a dialect name",
                  )
                }
                default_dialect = v
                cur_dialect = ""
              } else if !name.is_empty() {
                cfg_push_unique(dialects, name)
                cur_dialect = name
              }
            }
            None =>
              // nested detail without a colon (e.g. stray text): ignore —
              // field details under a registered dialect carry no semantics.
              ()
          }
        } else {
          // 字段明细（>2 空格缩进）：T0r2.4.3——`*_ref` 凭据引用收进
          // credential_refs，值必须 env:/file: 前缀（§13 凭据只引用，
          // 明文或其他前缀一律 E_RUN_CONFIG fail-closed）。
          match t.find(":") {
            Some(p) => {
              let key = t[0:p].trim().to_owned()
              let value = cfg_strip_comment(t[p + 1:])
              if key.has_suffix("_ref") {
                let ok = if value.has_prefix("env:") {
                  let n = value[4:].trim().to_owned()
                  n.length() > 0
                } else if value.has_prefix("file:") {
                  let fp = value[5:].trim().to_owned()
                  fp.length() > 0
                } else {
                  false
                }
                if !ok {
                  // G5：收集而非首停——多凭据配置全错时一次点名全部（clip
                  // MissingConfigException「点名所有缺失项」对账）。非法 ref 不进
                  // credential_refs（fail-closed 语义保持：错误项不被消费）。
                  cfg_problems.push(
                    "E_RUN_CONFIG: credential ref for " +
                    cur_dialect +
                    " must be `env:NAME` or `file:path`: " +
                    key +
                    ": " +
                    value,
                  )
                } else {
                  credential_refs.push((cur_dialect + "." + key, value))
                }
              }
            }
            None => ()
          }
        }
      }
      continue
    }
    // top-level line
    in_dialects = false
    in_lint = false
    match t.find(":") {
      Some(p) => {
        let key = t[0:p].trim().to_owned()
        let value = cfg_strip_comment(t[p + 1:])
        // R257: section heads are recognized by key + empty value, not by an
        // exact whole-line match. `dialects:\t`, `dialects :` (YAML allows a
        // space before the colon) and `dialects:  # registry` all used to
        // fall through to "unknown top-level key, ignored", so every indented
        // entry below was dropped and `resolve_run_dialect` later rejected a
        // dialect the file *did* register (misleading E_RUN_CONFIG).
        // A non-empty value on a section head is outside the schema: ignoring
        // it is a false green (`dialects: pg` looks registered but registers
        // nothing), so it is fail-closed like the other malformed lines.
        if key == "dialects" {
          if value.is_empty() {
            in_dialects = true
            in_lint = false
            continue
          }
          return Err(
            "E_RUN_CONFIG: 'dialects' must be a block of indented entries, got value: " +
            value,
          )
        }
        if key == "lint" {
          if value.is_empty() {
            in_lint = true
            in_dialects = false
            continue
          }
          return Err(
            "E_RUN_CONFIG: 'lint' must be a block of indented overrides, got value: " +
            value,
          )
        }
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
  // G5：收集到的 credential_refs 问题一次报全（clip MissingConfigException
  // 「点名所有缺失项」+ contract.validate「返回全部断链问题」同口径）。
  // 空则 Ok（正常路径）；非空则 Err（join 全部问题，调用方一次修全）。
  if !cfg_problems.is_empty() {
    return Err(cfg_join_problems(cfg_problems))
  }
  Ok({ dialect: d, dialects, lint_severity, credential_refs, default_dialect, })
}

///|
/// G5：credential_refs 问题数组 join 为单条 Err 文本——每条带换行分隔，
/// 首行带「N 处凭据引用问题」计数头（clip MissingConfigException missing 列表对账）。
fn cfg_join_problems(problems : Array[String]) -> String {
  let head = "E_RUN_CONFIG: " +
    problems.length().to_string() +
    " credential ref problem(s):"
  let mut out = head
  for p in problems {
    out = out + "\n  - " + p
  }
  out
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
/// `dialects.default` when that is declared, else to the built-in default
/// `sqlite` (R268); `@run_<X>` resolves to its explicit suffix dialect `X`;
/// a dialect not registered in project.yaml is `E_RUN_CONFIG` (fail-closed,
/// no silent fallback). Static validation only — evaluation happens at
/// render/run time or in a runtime (R1: this never executes anything).
pub fn resolve_run_dialect(
  config : VsqlConfig,
  entry_dialect : String,
) -> Result[String, String] {
  let target = if !entry_dialect.is_empty() {
    entry_dialect
  } else if !config.default_dialect.is_empty() {
    config.default_dialect
  } else {
    "sqlite"
  }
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
