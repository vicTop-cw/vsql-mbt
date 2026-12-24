// SPDX-License-Identifier: Apache-2.0
// vsql-mbt adapters/playground: browser JS API for the static playground (W4).
//
// Builds to a self-contained browser script (`moon build --target js`) that
// mounts the emit / plan / deps / graph / lint pipelines on `globalThis`.
// The static page `playground/index.html` loads this script and calls the
// functions directly — no bundler, no npm, no page-side build step.
//
// JS-only package: `supported_targets = "js"` in moon.pkg keeps this `extern
// "js"` glue out of the native / wasm backends (those builds skip this
// package entirely), so the dual-backend CI stays green.
//
// API (mounted on `globalThis`), all `(String, String) -> String`:
//   vsqlEmit(template, dialect) -> target-dialect SQL  (dialect: "spark"|"postgres")
//   vsqlPlan(template, _)       -> plan.json (schema v1)
//   vsqlDeps(template, _)       -> table-level dependency report
//   vsqlGraph(template, _)      -> mermaid dependency graph
//   vsqlLint(template, _)       -> lint diagnostics
//   vsqlVersion(_, _)           -> version string
//
// Self-contained templates only: `--@sql` fragments cannot be resolved in the
// browser (no filesystem), so templates that reference fragments report a
// render error. Pure frontend: no execution, no database, no network.

///|
pub const VERSION : String = "0.1.0"

///|
/// Mounts `f` on `globalThis[name]` (browser glue; JS-only).
extern "js" fn publish(name : String, f : (String, String) -> String) = "(name, f) => { globalThis[name] = f }"

///|
pub fn vsql_emit(template : String, dialect : String) -> String {
  let d = dialect_ref(dialect)
  match @core.scan(template) {
    Err(e) => scan_err(e)
    Ok(doc) =>
      match render_selfcontained(doc) {
        Err(e) => render_err(e)
        // R251: statement-sequence transform (every `INSERT OVERWRITE`).
        // R277: checked form — a dynamic PartitionSpec is not expressible as a
        // static DELETE, so the tab reports the diagnostic instead of printing
        // broken PostgreSQL (`DELETE FROM t WHERE dt`).
        Ok(r) =>
          match @dialect.transform_document_checked(d, r) {
            Ok(sql) => sql
            Err(message) => "dialect error: " + message
          }
      }
  }
}

///|
pub fn vsql_plan(template : String, _opt : String) -> String {
  match @core.scan(template) {
    Err(e) => scan_err(e)
    Ok(doc) =>
      match render_selfcontained(doc) {
        Err(e) => render_err(e)
        Ok(r) => @emit.emit_plan(@emit.build_plan(doc, r, "<playground>"))
      }
  }
}

///|
pub fn vsql_deps(template : String, _opt : String) -> String {
  match @core.scan(template) {
    Err(e) => scan_err(e)
    Ok(doc) =>
      match render_selfcontained(doc) {
        Err(e) => render_err(e)
        Ok(r) => @analyze.render_deps_text(@analyze.extract_deps(r))
      }
  }
}

///|
pub fn vsql_graph(template : String, _opt : String) -> String {
  match @core.scan(template) {
    Err(e) => scan_err(e)
    Ok(doc) =>
      match render_selfcontained(doc) {
        Err(e) => render_err(e)
        Ok(r) => @emit.emit_mermaid(@analyze.extract_deps(r))
      }
  }
}

///|
pub fn vsql_lint(template : String, _opt : String) -> String {
  match @core.scan(template) {
    Err(e) => scan_err(e)
    Ok(doc) =>
      match render_selfcontained(doc) {
        Ok(r) => @analyze.render_lint_text(@analyze.lint(doc, r))
        // Best-effort: fall back to pass-through text so structural warnings
        // still surface when a variable is undefined (mirrors the CLI lint).
        Err(_) =>
          @analyze.render_lint_text(
            @analyze.lint(doc, @core.pass_through_text(doc)),
          )
      }
  }
}

///|
pub fn vsql_version(_a : String, _b : String) -> String {
  VERSION
}

///|
fn main {
  publish("vsqlEmit", vsql_emit)
  publish("vsqlPlan", vsql_plan)
  publish("vsqlDeps", vsql_deps)
  publish("vsqlGraph", vsql_graph)
  publish("vsqlLint", vsql_lint)
  publish("vsqlVersion", vsql_version)
}

///|
/// Renders with a fragment resolver that always fails (no fs in the browser).
fn render_selfcontained(
  doc : @core.Document,
) -> Result[String, @core.VsqlError] {
  let resolve = fn(_ : String) {
    Err("no --@sql fragments in the playground (browser has no filesystem)")
  }
  @core.render(doc, resolve)
}

///|
fn dialect_ref(name : String) -> &@dialect.Dialect {
  if name == "postgres" {
    @dialect.PostgresDialect() as &@dialect.Dialect
  } else {
    @dialect.SparkDialect() as &@dialect.Dialect
  }
}

///|
fn scan_err(e : @core.VsqlError) -> String {
  "scan error at line " + e.line.to_string() + ": [" + e.code + "] " + e.message
}

///|
fn render_err(e : @core.VsqlError) -> String {
  "render error at line " +
  e.line.to_string() +
  ": [" +
  e.code +
  "] " +
  e.message
}
