// SPDX-License-Identifier: Apache-2.0
// vsql-mbt adapters/mcp_stdio: stdio JSON-RPC transport bridge (thin IO layer).
//
// The MCP protocol + tool dispatch is pure and dual-backend (see `@mcp`);
// this package only bridges IO. The stdio loop uses `moonbitlang/async/stdio`,
// which is available on the native and wasm backends only, so the real loop is
// target-gated:
//   - native / wasm: full stdio JSON-RPC loop (read a line -> handle_line ->
//     write the response frame, newline-terminated; exits on EOF).
//   - js / wasm-gc : an honest stub (async/stdio exposes no stdin/stdout there;
//     it only carries an `unimplemented` marker). The protocol itself is still
//     usable and tested via the `@mcp` package on every backend.
//
// MoonBit 1.0rc semantics: async functions run under the automatic task model
// — no `await` keyword; effects are handled with `catch`.

///|
#cfg(any(target="native", target="wasm"))
/// Writes one response frame (newline-terminated) to stdout, swallowing IO
/// errors (a broken pipe ends the loop anyway).
async fn write_frame(text : String) -> Unit {
  let stdout = @stdio.stdout
  let _ = stdout.write(text) catch { _ => () }
  let _ = stdout.write("\n") catch { _ => () }
}

///|
#cfg(any(target="native", target="wasm"))
/// Reads one line from stdin; `None` on EOF (loop ends).
async fn read_line() -> String? {
  @stdio.stdin.read_until("\n") catch {
    _ => None
  }
}

///|
#cfg(any(target="native", target="wasm"))
async fn main {
  let mut line_opt : String? = Some("init")
  while line_opt != None {
    let resp = match line_opt {
      None => ""
      Some(line) => @mcp.handle_line(line)
    }
    if !resp.is_empty() {
      write_frame(resp)
    }
    line_opt = read_line()
  }
}

///|
#cfg(not(any(target="native", target="wasm")))
/// Stub entry for targets where `moonbitlang/async/stdio` has no stdin/stdout
/// (js / wasm-gc). References `@stdio.unimplemented` (the marker the stdio
/// package exposes on those targets) so the import is live, and reports the
/// real transport location. The pure protocol in `@mcp` is unaffected and is
/// covered by unit tests on every backend; a stdio transport needs native or
/// wasm.
fn main {
  let _ = @stdio.unimplemented
  eprintln(
    "vsql-mbt mcp_stdio (\{@mcp.SERVER_NAME}): the stdio transport requires the native or wasm backend (moonbitlang/async/stdio exposes no stdin/stdout on this target). The MCP protocol and the vsql_emit / vsql_plan / vsql_deps / vsql_lint tools are pure and live in the `adapters/mcp` package.",
  )
}
