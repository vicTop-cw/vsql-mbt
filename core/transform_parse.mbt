// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: `--@transform` spec structured parsing (P1, S3).
//
// Grammar (Clip-aligned, 2026-12-02):
//   py:<module>.<func>        module/func are non-empty identifier chains
//   col=<name> type=<dtype>   `type` and `as` are mutually exclusive
//   col=<name> as=<new_name>
//
// Validation only — nothing is imported or executed (R1: 纯静态).

///|
/// Structured result of a `--@transform` spec. `form` is `"py"` or `"col"`;
/// the py-form fields (`module`/`func`) or col-form fields (`col`/`dtype`/
/// `as_name`) are filled respectively, the others stay empty.
pub struct TransformParsed {
  form : String
  mod_path : String
  func : String
  col : String
  dtype : String
  as_name : String
}

///|
/// True when every dot-separated part of `chain` is a non-empty identifier.
fn is_ident_chain(chain : String) -> Bool {
  if chain.is_empty() {
    return false
  }
  for part in chain.split(".") {
    if !is_ident(part.trim().to_owned()) {
      return false
    }
  }
  true
}

///|
/// Parses one `--@transform` spec (S3). Unknown keys are
/// `E_TRANSFORM_PARAM`; a missing `col` is `E_TRANSFORM_VALUE`.
pub fn parse_transform_spec(
  spec : String,
  line : Int32,
) -> Result[TransformParsed, VsqlError] {
  if spec.has_prefix("py:") {
    let body = spec[3:].trim().to_owned()
    // module.func: split at the LAST dot.
    let mut dot = -1
    let mut i = 0
    while i < body.length() {
      if body[i] == 0x2E {
        dot = i
      }
      i = i + 1
    }
    if dot < 0 {
      return Err(
        VsqlError(
          "E_TRANSFORM_PARAM",
          line,
          "--@transform py form requires `py:<module>.<func>`: " + spec,
        ),
      )
    }
    let mod_path = body[0:dot].trim().to_owned()
    let func = body[dot + 1:].trim().to_owned()
    if !is_ident_chain(mod_path) || !is_ident_chain(func) {
      return Err(
        VsqlError(
          "E_TRANSFORM_PARAM",
          line,
          "--@transform py module/func must be identifier chains: " + spec,
        ),
      )
    }
    return Ok(
      {
        form: "py",
        mod_path,
        func,
        col: "",
        dtype: "",
        as_name: "",
      },
    )
  }
  // key=value form: col= (required), type= / as= (mutually exclusive).
  let mut col = ""
  let mut dtype = ""
  let mut as_name = ""
  for tok in spec.split(" ") {
    let t = tok.trim().to_owned()
    if t.is_empty() {
      continue
    }
    match t.find("=") {
      None =>
        return Err(
          VsqlError(
            "E_TRANSFORM_PARAM",
            line,
            "--@transform expects `key=value` tokens: " + t,
          ),
        )
      Some(p) => {
        let key = t[0:p].trim().to_owned()
        let value = t[p + 1:].trim().to_owned()
        if key == "col" {
          if value.is_empty() {
            return Err(
              VsqlError(
                "E_TRANSFORM_VALUE",
                line,
                "--@transform col requires a non-empty column name",
              ),
            )
          }
          col = value
        } else if key == "type" {
          if !dtype.is_empty() || !as_name.is_empty() {
            return Err(
              VsqlError(
                "E_TRANSFORM_PARAM",
                line,
                "--@transform `type` and `as` are mutually exclusive",
              ),
            )
          }
          if value.is_empty() {
            return Err(
              VsqlError(
                "E_TRANSFORM_VALUE",
                line,
                "--@transform type requires a non-empty dtype",
              ),
            )
          }
          dtype = value
        } else if key == "as" {
          if !dtype.is_empty() || !as_name.is_empty() {
            return Err(
              VsqlError(
                "E_TRANSFORM_PARAM",
                line,
                "--@transform `type` and `as` are mutually exclusive",
              ),
            )
          }
          if value.is_empty() {
            return Err(
              VsqlError(
                "E_TRANSFORM_VALUE",
                line,
                "--@transform as requires a non-empty name",
              ),
            )
          }
          as_name = value
        } else {
          return Err(
            VsqlError(
              "E_TRANSFORM_PARAM",
              line,
              "--@transform unknown key: " + key,
            ),
          )
        }
      }
    }
  }
  if col.is_empty() {
    return Err(
      VsqlError(
        "E_TRANSFORM_VALUE",
        line,
        "--@transform col form requires `col=<name>`: " + spec,
      ),
    )
  }
  Ok(
    {
      form: "col",
      mod_path: "",
      func: "",
      col,
      dtype,
      as_name,
    },
  )
}
