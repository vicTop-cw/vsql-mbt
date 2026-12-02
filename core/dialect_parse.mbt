// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: `--@dialect` name normalization (P1, S5).
//
// Aliases: sparksql -> spark, postgres|postgresql -> pg; everything else
// is kept as-is (lowercased). Valid set: spark|pg|sqlite|mysql|oracle
// (Clip-aligned). No availability checks — runtime probing is out of
// scope for this repo (纯静态).

///|
/// Parses one `--@dialect` name (S5): alias normalization + valid-set
/// check. Unknown names are `E_DIALECT_UNKNOWN`.
pub fn parse_dialect_spec(
  name : String,
  line : Int32,
) -> Result[String, VsqlError] {
  let n = name.trim().to_lower().to_owned()
  let normalized = if n == "sparksql" {
    "spark"
  } else if n == "postgres" || n == "postgresql" {
    "pg"
  } else {
    n
  }
  if normalized == "spark" ||
    normalized == "pg" ||
    normalized == "sqlite" ||
    normalized == "mysql" ||
    normalized == "oracle" {
    return Ok(normalized)
  }
  Err(
    VsqlError(
      "E_DIALECT_UNKNOWN",
      line,
      "--@dialect must be spark|pg|sqlite|mysql|oracle: " + name,
    ),
  )
}
