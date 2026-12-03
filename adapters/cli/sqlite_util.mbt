// Shared helper: converts a MoonBit String into a NUL-terminated UTF-8
// `Bytes` for the sqlite FFI bridge. Compiled for all targets so the
// package-level `@encoding` import is not flagged unused on wasm/js.

///|
/// Copies `s` into a NUL-terminated UTF-8 `Bytes` suitable for FFI.
fn to_c_bytes(s : String) -> Bytes {
  let buf : Array[Byte] = []
  for ch in s {
    let e = @encoding.to_utf8_bytes(ch)
    for b in e {
      buf.push(b)
    }
  }
  buf.push(b'\x00')
  Bytes::from_iter(buf.iter())
}
