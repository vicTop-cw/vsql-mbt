// sqlite3 FFI binding (native-only): minimal @run sqlite evaluation.
// R1: execution happens in the run phase only, never in `build`.

///|
/// Evaluates a run-kind variable against the given sqlite db, enforcing the
/// dialect guard: only `@run` (default) / `@run_sqlite` runs locally; other
/// dialects map to `E_RUN_CONFIG` (their executor lives elsewhere).
pub fn run_eval(
  v : @core.VarDef,
  db_path : String,
) -> Result[String, @core.VsqlError] {
  if v.dialect == "" || v.dialect == "sqlite" {
    sqlite_eval(db_path, v.value, v.line)
  } else {
    Err(
      @core.VsqlError(
        "E_RUN_CONFIG",
        v.line,
        "dialect '" +
        v.dialect +
        "' requires its own executor; only sqlite is embedded",
      ),
    )
  }
}

///|
/// Executes `sql` against the sqlite database at `db_path` and returns the
/// single-column rows joined by "," (NULL rows skipped, limit 1000).
/// Failure maps to `E_RUN_CONFIG`.
pub fn sqlite_eval(
  db_path : String,
  sql : String,
  line : Int32,
) -> Result[String, @core.VsqlError] {
  let cap : Int32 = 65536
  let out : FixedArray[Byte] = FixedArray::make(cap.to_int(), b'\x00')
  let n = vsql_sqlite_eval(to_c_bytes(db_path), to_c_bytes(sql), out, cap)
  if n < 0 {
    return Err(
      @core.VsqlError("E_RUN_CONFIG", line, "sqlite eval failed (code \{n})"),
    )
  }
  let sb = StringBuilder()
  for i in 0..<n {
    sb.write_char(out[i].to_char())
  }
  Ok(sb.to_string())
}

///|
#borrow(path, sql, out)
extern "C" fn vsql_sqlite_eval(
  path : Bytes,
  sql : Bytes,
  out : FixedArray[Byte],
  out_cap : Int32,
) -> Int32 = "vsql_sqlite_eval"
