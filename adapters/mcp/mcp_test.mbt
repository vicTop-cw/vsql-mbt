// SPDX-License-Identifier: Apache-2.0
// vsql-mbt adapters/mcp: protocol + tool-dispatch tests (MCP serialization).
//
// The stdio transport is a thin IO bridge; these tests lock the wire format
// (JSON-RPC 2.0 frames) and the four tools' serialization end-to-end:
// `handle_line` in, exact frame out. Tool content is composed from the same
// pure emit/analyze functions that the golden files already lock byte-for-byte,
// so the frame structure and escaping are asserted exactly.
// Runs on both js and native backends.

///|
fn has_sub(s : String, sub : String) -> Bool {
  s.find(sub) != None
}

///|
test "mcp initialize response frame" {
  let got = @mcp.initialize_response(1)
  let want = "{\"jsonrpc\":\"2.0\",\"id\":1,\"result\":{\"protocolVersion\":\"2024-11-05\"," +
    "\"capabilities\":{\"tools\":{\"listChanged\":false}}," +
    "\"serverInfo\":{\"name\":\"vsql-mbt\",\"version\":\"0.3.0\"}}}"
  assert_eq(got, want)
}

///|
test "mcp tools list advertises the four vsql tools" {
  let got = @mcp.tools_list_response(2)
  assert_true(
    got.has_prefix("{\"jsonrpc\":\"2.0\",\"id\":2,\"result\":{\"tools\":["),
  )
  for t in ["vsql_emit", "vsql_plan", "vsql_deps", "vsql_lint"] {
    assert_true(has_sub(got, "\"name\":\"" + t + "\""))
  }
  assert_true(has_sub(got, "\"required\":[\"template\"]"))
}

///|
test "mcp tools/call vsql_emit spark frame" {
  let params = "{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"--@var dt 2026-11-28\\nSELECT id FROM ods.orders WHERE dt = '${dt}';\\n\"}}"
  let got = @mcp.tools_call_response(3, params)
  let want = "{\"jsonrpc\":\"2.0\",\"id\":3,\"result\":{\"content\":[{\"type\":\"text\"," +
    "\"text\":\"SELECT id FROM ods.orders WHERE dt = '2026-11-28';\\n\"}]}}"
  assert_eq(got, want)
}

///|
test "mcp tools/call vsql_emit postgres frame (W3 identity transform)" {
  let params = "{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"SELECT 1;\\n\",\"dialect\":\"postgres\"}}"
  let got = @mcp.tools_call_response(4, params)
  let want = "{\"jsonrpc\":\"2.0\",\"id\":4,\"result\":{\"content\":[{\"type\":\"text\"," +
    "\"text\":\"SELECT 1;\\n\"}]}}"
  assert_eq(got, want)
}

///|
/// R272: `dialect` is normalized (same aliases as the CLI) and must resolve to
/// a shipped renderer. The old branch treated every value except the exact
/// string `"postgres"` as Spark, so `dialect:"pg"` silently emitted Spark (an
/// `INSERT OVERWRITE TABLE` left unrewritten) and a typo exited 0.
test "mcp vsql_emit dialect alias / unknown (R272)" {
  let tmpl = "INSERT OVERWRITE TABLE dwd.t SELECT * FROM ods.s;\\n"
  let pg = @mcp.tools_call_response(
    12,
    "{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"" +
    tmpl +
    "\",\"dialect\":\"pg\"}}",
  )
  assert_true(has_sub(pg, "DELETE FROM dwd.t;"))
  assert_true(has_sub(pg, "INSERT INTO dwd.t SELECT * FROM ods.s;"))
  assert_false(has_sub(pg, "INSERT OVERWRITE"))
  assert_false(has_sub(pg, "isError"))
  let pg_alias = @mcp.tools_call_response(
    13,
    "{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"" +
    tmpl +
    "\",\"dialect\":\"PostgreSQL\"}}",
  )
  assert_true(has_sub(pg_alias, "DELETE FROM dwd.t;"))
  let bad = @mcp.tools_call_response(
    14,
    "{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"" +
    tmpl +
    "\",\"dialect\":\"sprak\"}}",
  )
  assert_true(has_sub(bad, "isError\":true"))
  assert_true(has_sub(bad, "E_DIALECT_UNKNOWN"))
  assert_false(has_sub(bad, "DELETE FROM dwd.t;"))
}

///|
test "mcp tools/call vsql_emit inline fragments" {
  let params = "{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"--@var s ods\\n--@include f.sql\\nSELECT 2;\\n\"," +
    "\"fragments\":{\"f.sql\":\"SELECT 1 FROM ${s}.t;\\n\"}}}"
  let got = @mcp.tools_call_response(5, params)
  let want = "{\"jsonrpc\":\"2.0\",\"id\":5,\"result\":{\"content\":[{\"type\":\"text\"," +
    "\"text\":\"SELECT 1 FROM ods.t;\\nSELECT 2;\\n\"}]}}"
  assert_eq(got, want)
}

///|
test "mcp tools/call vsql_plan frame" {
  let params = "{\"name\":\"vsql_plan\",\"arguments\":{\"template\":\"--@var dt 2026-11-28\\nSELECT '${dt}';\\n\"}}"
  let got = @mcp.tools_call_response(6, params)
  let doc = match @core.scan(params_template()) {
    Err(_) => abort("test scan failed")
    Ok(d) => d
  }
  let rendered = match @core.render(doc, fn(_ : String) { Err("none") }) {
    Err(_) => abort("test render failed")
    Ok(s) => s
  }
  let plan_text = @emit.emit_plan(@emit.build_plan(doc, rendered, "<mcp>"))
  let want = "{\"jsonrpc\":\"2.0\",\"id\":6,\"result\":{\"content\":[{\"type\":\"text\"," +
    "\"text\":\"" +
    @mcp.json_escape(plan_text) +
    "\"}]}}"
  assert_eq(got, want)
}

///|
test "mcp tools/call vsql_deps frame" {
  let params = "{\"name\":\"vsql_deps\",\"arguments\":{\"template\":\"--@var dt 2026-11-28\\nINSERT OVERWRITE TABLE dwh.t1 PARTITION (dt='${dt}')\\nSELECT * FROM ods.t0 WHERE dt = '${dt}';\\n\"}}"
  let got = @mcp.tools_call_response(7, params)
  let deps_text = @analyze.render_deps_text(
    @analyze.extract_deps(
      "INSERT OVERWRITE TABLE dwh.t1 PARTITION (dt='2026-11-28')\n" +
      "SELECT * FROM ods.t0 WHERE dt = '2026-11-28';\n",
    ),
  )
  let want = "{\"jsonrpc\":\"2.0\",\"id\":7,\"result\":{\"content\":[{\"type\":\"text\"," +
    "\"text\":\"" +
    @mcp.json_escape(deps_text) +
    "\"}]}}"
  assert_eq(got, want)
  // The statement starts at line 1 of the rendered text (the --@var line
  // is consumed), so the label is S1.
  assert_true(has_sub(got, "S1 -> ods.t0 [read]"))
  assert_true(has_sub(got, "S1 -> dwh.t1 [write]"))
}

///|
test "mcp tools/call vsql_lint frame (ok report)" {
  let params = "{\"name\":\"vsql_lint\",\"arguments\":{\"template\":\"--@var {\\n  dt <- 2026-11-28;\\n--}\\nSELECT id FROM ods.orders WHERE dt = '${dt}';\\n\"}}"
  let got = @mcp.tools_call_response(8, params)
  // The fixture reads ods.orders without an --@after chain, so the lint
  // report carries W_UNCOVERED_DEP (S8); the frame omits `isError` when
  // the tool succeeds.
  let want = "{\"jsonrpc\":\"2.0\",\"id\":8,\"result\":{\"content\":[{\"type\":\"text\"," +
    "\"text\":\"W:4 W_UNCOVERED_DEP table read but not covered by --@after chain: ods.orders\\n\"}]}}"
  assert_eq(got, want)
}

///|
test "mcp tools/call vsql_lint frame (findings)" {
  let params = "{\"name\":\"vsql_lint\",\"arguments\":{\"template\":\"SELECT ${nope};\\n\"}}"
  let got = @mcp.tools_call_response(9, params)
  // Lint findings are advisory: the tool succeeds (no isError field) and the
  // findings ride in the text content, line-numbered.
  assert_true(has_sub(got, "W:1 W_VAR_UNBOUND"))
  assert_false(has_sub(got, "isError"))
}

///|
test "mcp tools/call missing template -> isError" {
  let got = @mcp.tools_call_response(10, "{\"name\":\"vsql_emit\"}")
  let want = "{\"jsonrpc\":\"2.0\",\"id\":10,\"result\":{\"content\":[{\"type\":\"text\"," +
    "\"text\":\"missing required argument: template\"}],\"isError\":true}}"
  assert_eq(got, want)
}

///|
test "mcp tools/call scan error -> isError with structured reason" {
  let params = "{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"--@var dt\\n\"}}"
  let got = @mcp.tools_call_response(11, params)
  assert_true(has_sub(got, "scan error at line 1: [E_VAR_MISSING]"))
  assert_true(has_sub(got, "isError\":true"))
}

///|
test "mcp tools/call unknown tool -> isError" {
  let got = @mcp.tools_call_response(
    12, "{\"name\":\"vsql_nope\",\"arguments\":{\"template\":\"SELECT 1;\\n\"}}",
  )
  assert_true(has_sub(got, "unknown tool: vsql_nope"))
  assert_true(has_sub(got, "isError\":true"))
}

///|
test "mcp handle_line initialize round trip" {
  let req = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"initialize\",\"params\":{\"protocolVersion\":\"2024-11-05\",\"capabilities\":{},\"clientInfo\":{\"name\":\"t\",\"version\":\"0\"}}}"
  let got = @mcp.handle_line(req)
  assert_eq(got, @mcp.initialize_response(1))
}

///|
test "mcp handle_line tools/list round trip" {
  let req = "{\"jsonrpc\":\"2.0\",\"id\":2,\"method\":\"tools/list\",\"params\":{}}"
  let got = @mcp.handle_line(req)
  assert_eq(got, @mcp.tools_list_response(2))
}

///|
test "mcp handle_line tools/call round trip" {
  let req = "{\"jsonrpc\":\"2.0\",\"id\":3,\"method\":\"tools/call\",\"params\":{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"SELECT 1;\\n\"}}}"
  let got = @mcp.handle_line(req)
  assert_eq(
    got,
    @mcp.tools_call_response(
      3, "{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"SELECT 1;\\n\"}}",
    ),
  )
}

///|
test "mcp handle_line notification yields no response" {
  let req = "{\"jsonrpc\":\"2.0\",\"method\":\"notifications/initialized\"}"
  assert_eq(@mcp.handle_line(req), "")
  assert_eq(@mcp.handle_line(""), "")
}

///|
test "mcp handle_line unknown method with id -> error frame" {
  let req = "{\"jsonrpc\":\"2.0\",\"id\":42,\"method\":\"resources/list\"}"
  let got = @mcp.handle_line(req)
  let want = "{\"jsonrpc\":\"2.0\",\"id\":42,\"error\":{\"code\":-32601,\"message\":\"method not found: resources/list\"}}"
  assert_eq(got, want)
}

///|
test "mcp json escape" {
  assert_eq(@mcp.json_escape("a\"b"), "a\\\"b")
  assert_eq(@mcp.json_escape("a\\b"), "a\\\\b")
  assert_eq(@mcp.json_escape("a\nb"), "a\\nb")
  assert_eq(@mcp.json_escape("a\tb"), "a\\tb")
  assert_eq(@mcp.json_escape("ok"), "ok")
}

///|
/// R248: non-BMP characters survive JSON escaping. The old unit-by-unit copy
/// dropped them (`json_escape("表😀x")` returned `表x`), corrupting any tool
/// result that carried an emoji identifier.
test "mcp json escape keeps non-BMP characters (R248)" {
  assert_eq(@mcp.json_escape("表😀x"), "表😀x")
  assert_eq(@mcp.json_escape("😀\"q\""), "😀\\\"q\\\"")
}

///|
test "mcp server constants" {
  assert_eq(@mcp.SERVER_NAME, "vsql-mbt")
  assert_eq(@mcp.PROTOCOL_VERSION, "2024-11-05")
}

///|
fn params_template() -> String {
  "--@var dt 2026-11-28\nSELECT '${dt}';\n"
}

///|
/// R277: JSON-RPC 2.0 / MCP allow a **String** request id. The old handler
/// matched only a Number id and mapped everything else to `None` — which is
/// the notification branch — so a string-id request produced **no response
/// frame at all**. Measured through the native stdio bridge:
/// `{"id":"abc-1","method":"tools/list"}` → zero bytes out, while the same
/// request with `{"id":1,...}` answered normally (the client waits forever).
test "mcp handle_line answers String-id requests (R277)" {
  // initialize
  let init = "{\"jsonrpc\":\"2.0\",\"id\":\"abc-1\",\"method\":\"initialize\",\"params\":{}}"
  assert_eq(@mcp.handle_line(init), @mcp.initialize_response_raw("\"abc-1\""))
  // tools/list
  let list = "{\"jsonrpc\":\"2.0\",\"id\":\"L-1\",\"method\":\"tools/list\",\"params\":{}}"
  assert_eq(@mcp.handle_line(list), @mcp.tools_list_response_raw("\"L-1\""))
  // tools/call (content frame, string id echoed verbatim)
  let params = "{\"name\":\"vsql_emit\",\"arguments\":{\"template\":\"SELECT 1;\\n\"}}"
  let call = "{\"jsonrpc\":\"2.0\",\"id\":\"c 1\",\"method\":\"tools/call\",\"params\":" +
    params +
    "}"
  let got = @mcp.handle_line(call)
  assert_eq(got, @mcp.tools_call_response_raw("\"c 1\"", params))
  assert_true(
    got.has_prefix("{\"jsonrpc\":\"2.0\",\"id\":\"c 1\",\"result\":{"),
  )
  // unknown method: an error frame, not silence
  let unknown = "{\"jsonrpc\":\"2.0\",\"id\":\"x-2\",\"method\":\"resources/list\"}"
  assert_eq(
    @mcp.handle_line(unknown),
    "{\"jsonrpc\":\"2.0\",\"id\":\"x-2\",\"error\":{\"code\":-32601,\"message\":\"method not found: resources/list\"}}",
  )
  // A String id needing escapes must stay a valid JSON string on the wire.
  let quoted = "{\"jsonrpc\":\"2.0\",\"id\":\"a\\\"b\",\"method\":\"tools/list\"}"
  assert_true(
    @mcp.handle_line(quoted).has_prefix(
      "{\"jsonrpc\":\"2.0\",\"id\":\"a\\\"b\",\"result\":{",
    ),
  )
  // Still no frame for a real notification (no id).
  assert_eq(
    @mcp.handle_line(
      "{\"jsonrpc\":\"2.0\",\"method\":\"notifications/initialized\"}",
    ),
    "",
  )
}

///|
/// R279: the response id must be the id that was **sent**, for every legal
/// id shape.
///
/// - `"id": null` is a request (JSON-RPC 2.0 §4: id MUST be a String, a
///   Number or NULL when included; the server MUST reply with the same value),
///   not a notification. The old handler had no `Null` branch, so it took the
///   notification path and wrote **zero bytes** — measured through the native
///   stdio bridge, the client waits forever (the R277 String-id symptom,
///   left open for `null`).
/// - a numeric id is echoed **verbatim**: the old `n.to_int()` saturated at
///   Int32, so `4294967297` came back as `2147483647` and `1.5` as `1`. A
///   frame was sent, but carrying an id the client never used, so the
///   response could not be matched to its request.
test "mcp handle_line echoes every legal id shape verbatim (R279)" {
  // null id -> a frame with "id":null, not silence
  let null_id = "{\"jsonrpc\":\"2.0\",\"id\":null,\"method\":\"tools/list\"}"
  let got = @mcp.handle_line(null_id)
  assert_eq(got, @mcp.tools_list_response_raw("null"))
  assert_true(got.has_prefix("{\"jsonrpc\":\"2.0\",\"id\":null,\"result\":{"))
  // 超出 Int32 的数字 id 原样回显
  let big = "{\"jsonrpc\":\"2.0\",\"id\":4294967297,\"method\":\"tools/list\"}"
  assert_true(
    @mcp.handle_line(big).has_prefix(
      "{\"jsonrpc\":\"2.0\",\"id\":4294967297,\"result\":{",
    ),
  )
  // 十六位以上整数同样不经 Double 截断
  let huge = "{\"jsonrpc\":\"2.0\",\"id\":9007199254740993,\"method\":\"tools/list\"}"
  assert_true(
    @mcp.handle_line(huge).has_prefix(
      "{\"jsonrpc\":\"2.0\",\"id\":9007199254740993,\"result\":{",
    ),
  )
  // 小数 id 也原样(JSON-RPC 不推荐,但不能改写成别的 id)
  let frac = "{\"jsonrpc\":\"2.0\",\"id\":1.5,\"method\":\"tools/list\"}"
  assert_true(
    @mcp.handle_line(frac).has_prefix(
      "{\"jsonrpc\":\"2.0\",\"id\":1.5,\"result\":{",
    ),
  )
  // 原始数字词形原样回显:1.50 不是 1.5、1e3 不是 1000(否则回执里的 id
  // 与请求方发出的词形不同,匹配只能靠数值巧合)。
  assert_true(
    @mcp.handle_line(
      "{\"jsonrpc\":\"2.0\",\"id\":1.50,\"method\":\"tools/list\"}",
    ).has_prefix("{\"jsonrpc\":\"2.0\",\"id\":1.50,\"result\":{"),
  )
  assert_true(
    @mcp.handle_line(
      "{\"jsonrpc\":\"2.0\",\"id\":1e3,\"method\":\"tools/list\"}",
    ).has_prefix("{\"jsonrpc\":\"2.0\",\"id\":1e3,\"result\":{"),
  )
  // 对照:真通知(无 id 成员)仍然一帧不发
  let note = "{\"jsonrpc\":\"2.0\",\"method\":\"notifications/initialized\"}"
  assert_eq(@mcp.handle_line(note), "")
  // 对照:普通数字 / 字符串 id 的回显不变
  let num = "{\"jsonrpc\":\"2.0\",\"id\":7,\"method\":\"tools/list\"}"
  assert_true(
    @mcp.handle_line(num).has_prefix(
      "{\"jsonrpc\":\"2.0\",\"id\":7,\"result\":{",
    ),
  )
  let str = "{\"jsonrpc\":\"2.0\",\"id\":\"abc-1\",\"method\":\"tools/list\"}"
  assert_true(
    @mcp.handle_line(str).has_prefix(
      "{\"jsonrpc\":\"2.0\",\"id\":\"abc-1\",\"result\":{",
    ),
  )
  // `null` id 上的未知方法也回错误帧(带 null id),照样不静默
  let unknown = "{\"jsonrpc\":\"2.0\",\"id\":null,\"method\":\"resources/list\"}"
  assert_eq(
    @mcp.handle_line(unknown),
    "{\"jsonrpc\":\"2.0\",\"id\":null,\"error\":{\"code\":-32601,\"message\":\"method not found: resources/list\"}}",
  )
}
