// sqlite3 stub for the wasm-gc backend: the FFI binding is native-only.
// Mirrors `sqlite_ffi.wasm.mbt` — wasm-gc has no sqlite3 FFI binding, so
// `@run` sqlite evaluation reports a diagnosable error instead of pretending
// to work. (Capability gap, not a bypass.)

///|
/// wasm-gc backend has no sqlite3 FFI binding yet.
pub fn run_eval(
  v : @core.VarDef,
  db_path : String,
) -> Result[String, @core.VsqlError] {
  let _ = db_path
  Err(
    @core.VsqlError(
      "E_RUN_CONFIG",
      v.line,
      "sqlite eval requires the native build (moon build --target native)",
    ),
  )
}

///|
/// wasm-gc backend has no sqlite3 FFI binding yet.
pub fn sqlite_eval(
  db_path : String,
  sql : String,
  line : Int32,
) -> Result[String, @core.VsqlError] {
  // keep the shared helper alive on non-native targets (no FFI here)
  let _ = to_c_bytes(sql)
  let _ = db_path
  Err(
    @core.VsqlError(
      "E_RUN_CONFIG", line, "sqlite eval requires the native build (moon build --target native)",
    ),
  )
}
