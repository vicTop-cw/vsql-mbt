// SPDX-License-Identifier: Apache-2.0
// vsql-mbt adapters/mcp: stdio JSON-RPC MCP server — pure protocol + tool
// dispatch (W3).
//
// Design follows the mcp-watcher / FIST-Mbt reference shape: the protocol
// logic lives in PURE functions (frame builders + tool dispatch) so it is
// unit-testable on both js and native backends with no IO; the stdio IO
// loop in `main.mbt` is a thin bridge over `moonbitlang/async/stdio`.
//
// Exposed tools (MCP `tools/call`):
//   vsql_emit  {template, dialect?}        -> target-dialect SQL
//   vsql_plan  {template}                  -> plan.json (schema v1)
//   vsql_deps  {template}                  -> table-level dependency report
//   vsql_lint  {template}                  -> lint diagnostics
//
// `template` is the annotated-SQL text (self-contained: inline `--@sql`
// fragments may be supplied via the optional `fragments` object).
// `dialect` is "spark" (default) or "postgres".
//
// Pure: no IO, no execution, no database.

///|
/// The MCP protocol version this server speaks.
pub const PROTOCOL_VERSION : String = "2024-11-05"

///|
/// The server name reported in `initialize` / `tools/list`.
pub const SERVER_NAME : String = "vsql-mbt"

///|
/// The server version reported in `initialize` / `tools/list`.
pub const SERVER_VERSION : String = "0.3.0"

///|
/// Builds the `initialize` response frame (no id in the request -> the
/// response id is supplied by the caller).
pub fn initialize_response(id : Int32) -> String {
  initialize_response_raw(id.to_string())
}

///|
/// R277: same frame with the id already in **wire text** form (`1` /
/// `"abc-1"`). JSON-RPC 2.0 allows a String id; see `request_id_text`.
pub fn initialize_response_raw(id_text : String) -> String {
  let params = "{\"protocolVersion\":\"" +
    PROTOCOL_VERSION +
    "\",\"capabilities\":{\"tools\":{\"listChanged\":false}}," +
    "\"serverInfo\":{\"name\":\"" +
    SERVER_NAME +
    "\",\"version\":\"" +
    SERVER_VERSION +
    "\"}}"
  rpc_response_raw(id_text, params)
}

///|
/// Builds the `tools/list` response frame advertising the four vsql tools.
pub fn tools_list_response(id : Int32) -> String {
  tools_list_response_raw(id.to_string())
}

///|
/// R277: `tools/list` with a wire-text id (String ids are legal in JSON-RPC).
pub fn tools_list_response_raw(id_text : String) -> String {
  let tools = "[{\"name\":\"vsql_emit\"," +
    "\"description\":\"Render an annotated-SQL template to target-dialect SQL (spark default, postgres).\"," +
    "\"inputSchema\":{\"type\":\"object\",\"properties\":{\"template\":{\"type\":\"string\"},\"dialect\":{\"type\":\"string\"},\"fragments\":{\"type\":\"object\"}},\"required\":[\"template\"]}}," +
    "{\"name\":\"vsql_plan\"," +
    "\"description\":\"Build the plan.json (schema v1) for an annotated-SQL template.\"," +
    "\"inputSchema\":{\"type\":\"object\",\"properties\":{\"template\":{\"type\":\"string\"},\"fragments\":{\"type\":\"object\"}},\"required\":[\"template\"]}}," +
    "{\"name\":\"vsql_deps\"," +
    "\"description\":\"Extract table-level dependencies (reads/writes, partitions) from an annotated-SQL template.\"," +
    "\"inputSchema\":{\"type\":\"object\",\"properties\":{\"template\":{\"type\":\"string\"},\"fragments\":{\"type\":\"object\"}},\"required\":[\"template\"]}}," +
    "{\"name\":\"vsql_lint\"," +
    "\"description\":\"Lint an annotated-SQL template (annotation / dependency diagnostics, line numbers).\"," +
    "\"inputSchema\":{\"type\":\"object\",\"properties\":{\"template\":{\"type\":\"string\"},\"fragments\":{\"type\":\"object\"}},\"required\":[\"template\"]}}]"
  let params = "{\"tools\":" + tools + "}"
  rpc_response_raw(id_text, params)
}

///|
/// Dispatches a `tools/call` request and returns the response frame.
/// `id` is the request id; `params_json` is the raw `params` object text
/// (`{"name":"...","arguments":{...}}`).
pub fn tools_call_response(id : Int32, params_json : String) -> String {
  tools_call_response_raw(id.to_string(), params_json)
}

///|
/// R277: `tools/call` with a wire-text id (String ids are legal in JSON-RPC).
pub fn tools_call_response_raw(
  id_text : String,
  params_json : String,
) -> String {
  let (name, args) = parse_call_params(params_json)
  let (is_error, text) = run_tool(name, args)
  content_response_raw(id_text, is_error, text)
}

///|
/// Handles one JSON-RPC request line and returns the response frame (or an
/// empty string for notifications, which expect no response).
pub fn handle_line(line : String) -> String {
  let s = line.trim()
  if s.is_empty() {
    return ""
  }
  // R279: `preserve_number_repr` keeps the id's **wire text** (`4294967297`,
  // `1e3`, `1.50`) instead of round-tripping it through a Double. Without it
  // the numeric id had to be formatted from a 32-bit `Int`, so any id beyond
  // Int32 came back as a *different* id — the client could not match the
  // response to its request even though a frame was sent.
  let j = @json.parse(s, preserve_number_repr=true) catch { _ => return "" }
  // Extract the request id as its wire text (absent on notifications).
  //
  // R277: JSON-RPC 2.0 / MCP allow a **String** id (`{"id":"abc-1",…}`), but
  // the old match only accepted a Number and mapped everything else to `None`
  // — which is the notification branch, so the server wrote **no frame at
  // all** and the client waited forever (measured: `initialize` /
  // `tools/list` / `tools/call` with a string id → zero bytes out, while the
  // same requests with `1` answered normally). Echoing the id verbatim also
  // keeps a request/response pair matchable when the id does not fit Int32.
  let id : String? = request_id_text(j)
  // Extract the method.
  let m_name : String = match j {
    { "method": String(m), .. } => m
    _ => ""
  }
  // Extract the params object text (re-serialize to normalize).
  let params : @json.Json = match j {
    { "params": p, .. } => p
    _ => @json.null
  }
  match (m_name, id) {
    ("initialize", Some(i)) => initialize_response_raw(i)
    ("tools/list", Some(i)) => tools_list_response_raw(i)
    ("tools/call", Some(i)) =>
      tools_call_response_raw(i, params_to_text(params))
    _ => unknown_method_response(id, m_name)
  }
}

///|
/// The request id as its **wire text**: a number is echoed verbatim (its
/// original lexeme), a String id is re-emitted as a quoted, escaped JSON
/// string, and `null` is echoed as `null`. `None` = the request has **no**
/// `id` member = a notification (no response).
///
/// R277: JSON-RPC 2.0 / MCP allow a String id. The old match accepted only a
/// Number and mapped everything else to `None` — the notification branch — so
/// a string-id request got **no frame at all** and the client hung.
///
/// R279: two more facets of the same "the echo must be the id that was sent":
/// - **`"id": null` is a request, not a notification.** JSON-RPC 2.0 §4 says
///   the id MUST be a String, a Number or **NULL** when included, and the
///   server MUST reply with the same value. The old code had no `Null` branch
///   (it fell into `_ => None`) so `{"id":null,"method":"tools/list"}` emitted
///   zero bytes and the client waited forever — the exact symptom R277 fixed
///   for String ids, left open for `null`.
/// - **a numeric id must come back verbatim.** `n.to_int()` saturates at
///   Int32, so `{"id":4294967297,…}` was answered with `"id":2147483647` and
///   `{"id":1.5,…}` with `"id":1`: a frame *was* sent, but with an id the
///   client never used, so the response was unmatchable. The original lexeme
///   (`repr`) is echoed when available.
fn request_id_text(j : @json.Json) -> String? {
  match j {
    @json.Json::Object(m) =>
      match m.get("id") {
        None => None
        Some(@json.Json::Number(_, repr=Some(r))) => Some(r)
        Some(@json.Json::Number(n, ..)) => Some(n.to_string())
        Some(@json.Json::String(s)) => Some("\"" + json_escape(s) + "\"")
        // Present but not a legal id shape (object / array / bool): answer
        // anyway, with `null`, rather than silently swallowing the request.
        Some(_) => Some("null")
      }
    _ => None
  }
}

///|
/// Response for an unknown method: an error frame when the request carries
/// an id, none for notifications.
fn unknown_method_response(id : String?, m_name : String) -> String {
  match id {
    Some(i) => error_response_raw(i, -32601, "method not found: " + m_name)
    None => ""
  }
}

///|
/// Runs one vsql tool over its arguments and returns (is_error, text).
pub fn run_tool(name : String, args : @json.Json) -> (Bool, String) {
  let template = get_str(args, "template")
  match template {
    None => (true, "missing required argument: template")
    Some(t) =>
      match name {
        "vsql_emit" => {
          let raw = match get_str(args, "dialect") {
            Some(d) => d
            None => "spark"
          }
          match resolve_emit_dialect(raw) {
            Err(msg) => (true, msg)
            Ok(d) => run_emit(t, d, args)
          }
        }
        "vsql_plan" => run_plan(t, args)
        "vsql_deps" => run_deps(t, args)
        "vsql_lint" => run_lint(t, args)
        _ => (true, "unknown tool: " + name)
      }
  }
}

///|
/// vsql_emit: scan -> render (fragment-resolving) -> dialect transform.
fn run_emit(
  template : String,
  dialect : &@dialect.Dialect,
  args : @json.Json,
) -> (Bool, String) {
  let doc = scan_doc(template)
  match doc {
    Err(e) => (true, scan_error_text(e))
    Ok(d) =>
      match render_doc(d, args) {
        Err(e) => (true, render_error_text(e))
        // R251: statement-sequence transform — a multi-statement template
        // rewrites EVERY `INSERT OVERWRITE`, not just the first one.
        // R277: checked form — a dynamic PartitionSpec cannot be expressed as
        // a static DELETE (`DELETE FROM t WHERE dt` was invalid PostgreSQL),
        // so it is an explicit tool error instead of broken SQL.
        Ok(rendered) =>
          match @dialect.transform_document_checked(dialect, rendered) {
            Ok(sql) => (false, sql)
            Err(message) => (true, message)
          }
      }
  }
}

///|
/// vsql_plan: scan -> render -> build_plan -> emit_plan.
fn run_plan(template : String, args : @json.Json) -> (Bool, String) {
  let doc = scan_doc(template)
  match doc {
    Err(e) => (true, scan_error_text(e))
    Ok(d) =>
      match render_doc(d, args) {
        Err(e) => (true, render_error_text(e))
        Ok(rendered) => {
          let plan = @emit.build_plan(d, rendered, "<mcp>")
          (false, @emit.emit_plan(plan))
        }
      }
  }
}

///|
/// vsql_deps: scan -> render -> extract_deps -> text report.
fn run_deps(template : String, args : @json.Json) -> (Bool, String) {
  let doc = scan_doc(template)
  match doc {
    Err(e) => (true, scan_error_text(e))
    Ok(d) =>
      match render_doc(d, args) {
        Err(e) => (true, render_error_text(e))
        Ok(rendered) => {
          let deps = @analyze.extract_deps(rendered)
          (false, @analyze.render_deps_text(deps))
        }
      }
  }
}

///|
/// vsql_lint: scan -> best-effort render -> lint -> text report.
fn run_lint(template : String, args : @json.Json) -> (Bool, String) {
  match scan_doc(template) {
    Err(e) => (true, scan_error_text(e))
    Ok(d) => lint_doc(d, args)
  }
}

///|
/// Lints a scanned document (best-effort render, pass-through on render error).
fn lint_doc(doc : @core.Document, args : @json.Json) -> (Bool, String) {
  let rendered = match render_doc(doc, args) {
    Ok(s) => s
    Err(_) => @core.pass_through_text(doc)
  }
  let report = @analyze.lint(doc, rendered)
  (false, @analyze.render_lint_text(report))
}

///|
/// Scans a template into a document.
fn scan_doc(template : String) -> Result[@core.Document, @core.VsqlError] {
  @core.scan(template)
}

///|
/// Renders a document with the optional inline `fragments` object.
fn render_doc(
  doc : @core.Document,
  args : @json.Json,
) -> Result[String, @core.VsqlError] {
  let frags = fragments_of(args)
  let resolve = fn(path : String) {
    for (p, c) in frags {
      if p == path {
        return Ok(c)
      }
    }
    Err("no such fragment: " + path)
  }
  @core.render(doc, resolve)
}

///|
/// Resolves the `vsql_emit` `dialect` argument to a shipped renderer.
///
/// R272: the old branch treated **any** value other than the exact string
/// `"postgres"` as Spark — `dialect:"pg"` (the CLI's own alias),
/// `"postgresql"`, a mixed-case name or a typo all silently rendered Spark and
/// exited 0. That is the "accepted but not honoured" fake-green class: a
/// caller that asked for PostgreSQL got Spark syntax (an `INSERT OVERWRITE
/// TABLE` not rewritten to `DELETE` + `INSERT INTO`) with no diagnostic.
/// Normalize through the one dialect parser the rest of the repo uses, then
/// require a renderer; an unknown/unsupported name is an explicit tool error.
fn resolve_emit_dialect(raw : String) -> Result[&@dialect.Dialect, String] {
  let trimmed = raw.trim().to_lower().to_owned()
  let normalized = if trimmed.is_empty() {
    "spark"
  } else {
    match @core.parse_dialect_spec(trimmed, 0) {
      Ok(n) => n
      Err(e) => return Err(e.code + ": " + e.message)
    }
  }
  match @dialect.select_dialect(normalized) {
    Ok(d) => Ok(d)
    Err(msg) => Err(msg)
  }
}

///|
/// Extracts the inline `fragments` object as (path, content) pairs.
fn fragments_of(args : @json.Json) -> Array[(String, String)] {
  match args {
    @json.Json::Object(m) => fragments_map(m)
    _ => []
  }
}

///|
/// Walks an arguments object's `fragments` field into (path, content) pairs.
fn fragments_map(m : Map[String, @json.Json]) -> Array[(String, String)] {
  match m.get("fragments") {
    Some(@json.Json::Object(fm)) => fragments_pairs(fm)
    _ => []
  }
}

///|
/// Collects (key, string-value) pairs from a JSON object (non-strings skipped).
fn fragments_pairs(fm : Map[String, @json.Json]) -> Array[(String, String)] {
  let out : Array[(String, String)] = []
  for (k, v) in fm {
    match v {
      @json.Json::String(s) => out.push((k, s))
      _ => ()
    }
  }
  out
}

///|
/// Extracts a string field from a JSON object.
fn get_str(j : @json.Json, key : String) -> String? {
  match j {
    @json.Json::Object(m) =>
      match m.get(key) {
        Some(@json.Json::String(s)) => Some(s)
        _ => None
      }
    _ => None
  }
}

///|
/// Parses `{"name":"...","arguments":{...}}` into (tool name, arguments).
fn parse_call_params(params_json : String) -> (String, @json.Json) {
  let j = @json.parse(params_json) catch { _ => return ("", @json.null) }
  let name = match j {
    { "name": String(n), .. } => n
    _ => ""
  }
  let args = match j {
    { "arguments": a, .. } => a
    _ => @json.null
  }
  (name, args)
}

///|
/// Re-serializes a params Json object to its text form.
fn params_to_text(params : @json.Json) -> String {
  params.stringify()
}

///|
/// R277: response frame with the id already in wire text (`1` / `"abc-1"`).
fn rpc_response_raw(id_text : String, result_json : String) -> String {
  "{\"jsonrpc\":\"2.0\",\"id\":" + id_text + ",\"result\":" + result_json + "}"
}

///|
/// R277: `tools/call` result frame with the id in wire text.
fn content_response_raw(
  id_text : String,
  is_error : Bool,
  text : String,
) -> String {
  let esc = json_escape(text)
  let err_field = if is_error { ",\"isError\":true" } else { "" }
  let result = "{\"content\":[{\"type\":\"text\",\"text\":\"" +
    esc +
    "\"}]" +
    err_field +
    "}"
  rpc_response_raw(id_text, result)
}

///|
/// R277: error frame with the id in wire text.
fn error_response_raw(
  id_text : String,
  code : Int32,
  message : String,
) -> String {
  let esc = json_escape(message)
  "{\"jsonrpc\":\"2.0\",\"id\":" +
  id_text +
  ",\"error\":{\"code\":" +
  code.to_string() +
  ",\"message\":\"" +
  esc +
  "\"}}"
}

///|
/// Escapes a string for embedding inside a JSON string literal.
///
/// R248: iterate code points (`for ch in s`), not UTF-16 units. The old
/// `s[i:i + 1]` copy split surrogate pairs, so a tool result containing a
/// non-BMP character (e.g. an emoji table name) lost it on the way out:
/// `json_escape("表😀x")` returned `表x`. Same defect class as R245/R246.
pub fn json_escape(s : String) -> String {
  let out = StringBuilder()
  for ch in s {
    let c = ch.to_int()
    if c == 0x22 {
      out.write_stringview("\\\"")
    } else if c == 0x5C {
      out.write_stringview("\\\\")
    } else if c == 0x0A {
      out.write_stringview("\\n")
    } else if c == 0x0D {
      out.write_stringview("\\r")
    } else if c == 0x09 {
      out.write_stringview("\\t")
    } else if c < 0x20 {
      let code = c.to_string(radix=16)
      out.write_stringview("\\u00")
      if code.length() < 2 {
        out.write_stringview("0")
      }
      out.write_stringview(code)
    } else {
      out.write_char(ch)
    }
  }
  out.to_string()
}

///|
/// Formats a scan error into tool text.
fn scan_error_text(e : @core.VsqlError) -> String {
  "scan error at line " + e.line.to_string() + ": [" + e.code + "] " + e.message
}

///|
/// Formats a render error into tool text.
fn render_error_text(e : @core.VsqlError) -> String {
  "render error at line " +
  e.line.to_string() +
  ": [" +
  e.code +
  "] " +
  e.message
}
