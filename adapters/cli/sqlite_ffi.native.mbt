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
///
/// R274: the §2.2 read-only whitelist is applied **here**, on the only path
/// that really executes SQL. `@core.run_query_allowed` existed (and was
/// tested) since W6 but had no caller — this comment used to say "already
/// whitelisted" while nothing whitelisted anything, so a template could carry
/// `@run_sqlite 'PRAGMA journal_mode = WAL'` (measured: executed, rc=0) or
/// `DELETE … RETURNING` (writes rows and returns one column, so it slipped
/// past the old "no columns → reject" accident) into the user's database.
/// Denial is `E_RUN_DENIED` (a policy rejection, not a config/FFI failure).
///
/// FFI failures keep `E_RUN_CONFIG` with the bridge's per-code reason:
/// -1 open / -2 step / -3 prepare / -4 no columns / -5 buffer too small /
/// -6 multi-column result (docs §2.2: `@run` must select exactly one column).
pub fn sqlite_eval(
  db_path : String,
  sql : String,
  line : Int32,
) -> Result[String, @core.VsqlError] {
  if !@core.run_query_allowed(sql) {
    return Err(
      @core.VsqlError(
        "E_RUN_DENIED", line, "only a single read-only SELECT/WITH statement is allowed in @run",
      ),
    )
  }
  let cap : Int32 = 65536
  let out : FixedArray[Byte] = FixedArray::make(cap.to_int(), b'\x00')
  let n = vsql_sqlite_eval(to_c_bytes(db_path), to_c_bytes(sql), out, cap)
  if n < 0 {
    return Err(@core.VsqlError("E_RUN_CONFIG", line, sqlite_error_message(n)))
  }
  let sb = StringBuilder()
  for i in 0..<n {
    sb.write_char(out[i].to_char())
  }
  Ok(sb.to_string())
}

///|
/// R274: human-readable reason for a bridge error code (the old single
/// "sqlite eval failed (code N)" gave the caller nothing to act on).
fn sqlite_error_message(code : Int32) -> String {
  match code {
    -1 => "sqlite eval failed: cannot open the database"
    -2 => "sqlite eval failed: step failed"
    -3 => "sqlite eval failed: invalid SQL (prepare failed)"
    -4 => "sqlite eval failed: the query returned no columns"
    -5 => "sqlite eval failed: result exceeds the output buffer"
    -6 =>
      "sqlite eval failed: multi-column result; @run must select exactly one column"
    _ => "sqlite eval failed (code \{code})"
  }
}

///|
#borrow(path, sql, out)
extern "C" fn vsql_sqlite_eval(
  path : Bytes,
  sql : Bytes,
  out : FixedArray[Byte],
  out_cap : Int32,
) -> Int32 = "vsql_sqlite_eval"
