// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: `--@sink` spec structured parsing (P1, S4).
//
// Grammar (Clip-aligned, 2026-12-02):
//   hive:<db.tb>
//   pg:<table> [mode=overwrite|append]
//   mail:<pg_table> [algo=lzma|gzip|bz2] [name=<file.csv>]
//   parquet:<path>
//
// Validation only — no connections, no file writes (R1: 纯静态).

///|
/// Structured result of a `--@sink` spec. `endpoint` is the normalized
/// sink kind; `mode` / `algo` / `name` hold parsed params (empty = unset).
pub struct SinkParsed {
  endpoint : String
  target : String
  mode : String
  algo : String
  name : String
  /// R197: Clip 扩展参数（task/batch/sheet/note/max_rows 等）结构化透传，
  /// 不再作为 E_SINK_UNKNOWN 拒绝——编译器保留执行元数据，由执行器消费。
  extras : Map[String, String]
}

///|
/// Parses one `--@sink` spec (S4). Unknown endpoint / target shape /
/// illegal param usage is `E_SINK_UNKNOWN`; a `mode` / `algo` value
/// outside its enum is `E_SINK_MODE`.
pub fn parse_sink_spec(
  spec : String,
  line : Int32,
) -> Result[SinkParsed, VsqlError] {
  match spec.find(":") {
    None =>
      return Err(
        VsqlError(
          "E_SINK_UNKNOWN",
          line,
          "--@sink requires `endpoint:target`: " + spec,
        ),
      )
    Some(p) => {
      let endpoint = spec[0:p].trim().to_lower().to_owned()
      let rest = spec[p + 1:].trim().to_owned()
      // R259: 空 endpoint (`--@sink :foo`) 一并拒绝——注释与文法都写死了
      // `endpoint:target` 两段式，但旧实现只判了 target 非空，`--@sink :foo`
      // 于是带着空 endpoint 静默通过 lint（plan 里 sink 端点为空，执行器
      // 拿到一条无从分派的 sink）。端点白名单本身仍是开放透传（R197）。
      if endpoint.is_empty() {
        return Err(
          VsqlError(
            "E_SINK_UNKNOWN",
            line,
            "--@sink requires `endpoint:target`: " + spec,
          ),
        )
      }
      // R197: endpoint 白名单放宽为结构化透传——hive|pg|mail|parquet 之外
      // 的扩展 endpoint（xlsx/task 等）由执行器消费，编译器只保留元数据。
      // 仅拒绝空 endpoint（缺 `endpoint:target` 形态在下方处理）。
      if rest.is_empty() {
        return Err(
          VsqlError(
            "E_SINK_UNKNOWN",
            line,
            "--@sink requires a non-empty target: " + spec,
          ),
        )
      }
      // target = first token; params follow whitespace-separated k=v.
      let mut target = rest
      let mut params = ""
      let (head, tail) = split_first_ws(rest)
      if tail != "" {
        target = head.trim().to_owned()
        params = tail
      }
      let mut mode = ""
      let mut algo = ""
      let mut name = ""
      let extras : Map[String, String] = Map([])
      for tok in split_ws_tokens(params) {
        let t = tok.trim().to_owned()
        if t.is_empty() {
          continue
        }
        match t.find("=") {
          None =>
            // R197: 裸 token（如 daily）作为标志位透传（extras 空值），
            // 由执行器消费，编译器不再拒绝。
            extras[t] = ""
          Some(p) => {
            let key = t[0:p].trim().to_owned()
            let value = t[p + 1:].trim().to_owned()
            if key == "mode" {
              if !(value == "overwrite" || value == "append") {
                return Err(
                  VsqlError(
                    "E_SINK_MODE",
                    line,
                    "--@sink mode must be overwrite|append: " + value,
                  ),
                )
              }
              mode = value
            } else if key == "algo" {
              if !(value == "lzma" || value == "gzip" || value == "bz2") {
                return Err(
                  VsqlError(
                    "E_SINK_MODE",
                    line,
                    "--@sink algo must be lzma|gzip|bz2: " + value,
                  ),
                )
              }
              algo = value
            } else if key == "name" {
              if value.is_empty() {
                return Err(
                  VsqlError(
                    "E_SINK_UNKNOWN", line, "--@sink name requires a non-empty value",
                  ),
                )
              }
              name = value
            } else {
              extras[key] = value
            }
          }
        }
      }
      // 端点参数合法性(§3 语法表):hive/pg 仅 mode;mail 仅 algo/name;
      // parquet 仅路径,无参数。
      if (endpoint == "hive" || endpoint == "pg") &&
        (!algo.is_empty() || !name.is_empty()) {
        return Err(
          VsqlError(
            "E_SINK_UNKNOWN",
            line,
            "--@sink " + endpoint + " takes only mode=overwrite|append",
          ),
        )
      }
      if endpoint == "mail" && !mode.is_empty() {
        return Err(
          VsqlError(
            "E_SINK_UNKNOWN", line, "--@sink mail takes only algo=/name= parameters",
          ),
        )
      }
      if endpoint == "parquet" &&
        (!mode.is_empty() || !algo.is_empty() || !name.is_empty()) {
        return Err(
          VsqlError(
            "E_SINK_UNKNOWN", line, "--@sink parquet takes a bare path, no parameters",
          ),
        )
      }
      if endpoint == "mail" && name.is_empty() {
        return Err(
          VsqlError(
            "E_SINK_UNKNOWN", line, "--@sink mail requires name=<file.csv>",
          ),
        )
      }
      Ok({ endpoint, target, mode, algo, name, extras, })
    }
  }
}

///|
/// Splits `s` on every whitespace run (space or tab), dropping empty tokens.
///
/// R264: `--@sink` / `--@transform` specs split their `k=v` parameter list on
/// `" "` only, while the annotation tag itself accepts `<TAB>`
/// (`is_annotation`). A tab-separated spec therefore glued its parameters to
/// the head token — `--@sink pg:t<TAB>mode=bogus` produced target
/// `t<TAB>mode=bogus` with `mode` unset and exited 0, silently skipping
/// `E_SINK_MODE`; the same input spelled with a space was rejected. One
/// splitter now serves both parsers.
fn split_ws_tokens(s : String) -> Array[String] {
  let out : Array[String] = []
  let n = s.length()
  let mut start = 0
  let mut i = 0
  while i < n {
    if s[i] == 0x20 || s[i] == 0x09 {
      if i > start {
        out.push(s[start:i].to_owned())
      }
      start = i + 1
    }
    i = i + 1
  }
  if n > start {
    out.push(s[start:].to_owned())
  }
  out
}
