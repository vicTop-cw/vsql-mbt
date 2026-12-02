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
      if !(endpoint == "hive" || endpoint == "pg" || endpoint == "mail" || endpoint == "parquet") {
        return Err(
          VsqlError(
            "E_SINK_UNKNOWN",
            line,
            "--@sink endpoint must be hive|pg|mail|parquet: " + endpoint,
          ),
        )
      }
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
      match rest.find(" ") {
        Some(sp) => {
          target = rest[0:sp].trim().to_owned()
          params = rest[sp + 1:].trim().to_owned()
        }
        None => ()
      }
      let mut mode = ""
      let mut algo = ""
      let mut name = ""
      for tok in params.split(" ") {
        let t = tok.trim().to_owned()
        if t.is_empty() {
          continue
        }
        match t.find("=") {
          None =>
            return Err(
              VsqlError(
                "E_SINK_UNKNOWN",
                line,
                "--@sink expects `key=value` parameters: " + t,
              ),
            )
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
                    "E_SINK_UNKNOWN",
                    line,
                    "--@sink name requires a non-empty value",
                  ),
                )
              }
              name = value
            } else {
              return Err(
                VsqlError(
                  "E_SINK_UNKNOWN",
                  line,
                  "--@sink unknown parameter for " + endpoint + ": " + key,
                ),
              )
            }
          }
        }
      }
      // 端点参数合法性(§3 语法表):hive/pg 仅 mode;mail 仅 algo/name;
      // parquet 仅路径,无参数。
      if (endpoint == "hive" || endpoint == "pg") && (!algo.is_empty() || !name.is_empty()) {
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
            "E_SINK_UNKNOWN",
            line,
            "--@sink mail takes only algo=/name= parameters",
          ),
        )
      }
      if endpoint == "parquet" && (!mode.is_empty() || !algo.is_empty() || !name.is_empty()) {
        return Err(
          VsqlError(
            "E_SINK_UNKNOWN",
            line,
            "--@sink parquet takes a bare path, no parameters",
          ),
        )
      }
      if endpoint == "mail" && name.is_empty() {
        return Err(
          VsqlError(
            "E_SINK_UNKNOWN",
            line,
            "--@sink mail requires name=<file.csv>",
          ),
        )
      }
      Ok({ endpoint, target, mode, algo, name })
    }
  }
}
