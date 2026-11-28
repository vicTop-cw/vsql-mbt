// SPDX-License-Identifier: Apache-2.0
// vsql-mbt adapters: the vsql CLI (JS backend, node-runnable).
//
// Subcommands:
//   emit-sql  <template.vsql> [-o out.sql]   render to target-dialect SQL (W1)
//   emit-plan <template.vsql> [-o out.json]  render + build plan.json schema v1
//   deps      <template.vsql>                table-level dependency report
//   graph     <template.vsql>                mermaid dependency graph
//   lint      <template.vsql>                lint diagnostics (exit 1 on errors)
//
// `emit-sql` is also the default when the first argument is a `.vsql` path
// (W1 backward compatibility: `cli.js my.vsql` still renders).
//
// All subcommands share the pipeline: read template -> scan -> resolve
// `--@sql` fragments (relative to the template directory) -> render
// (variable substitution). `emit-sql` additionally applies the dialect
// transform; `emit-plan` / `deps` / `lint` run on the rendered text.
//
// Exits non-zero (abort) on read/scan/render/usage errors; `lint` also exits
// non-zero when error-level findings are present.

///|
fn main {
  let all = @env.args()
  let mut skip : Int32 = 1
  if all.length() > 1 && (all[1].has_suffix(".js") || all[1].has_suffix(".mjs")) {
    skip = 2
  }
  let args : Array[String] = []
  for a in all[skip:] {
    args.push(a)
  }

  let (cmd, rest) = split_command(args)
  let usage = "usage: vsql <emit-sql|emit-plan|deps|graph|lint> <template.vsql> [-o out]  (default: emit-sql)"
  if rest.length() < 1 {
    eprintln(usage)
    abort(usage)
  }
  let template_path = rest[0]
  let out_path = optional_out(rest)

  let template_text = read_or_die(template_path)
  let doc = scan_or_die(template_text)

  match cmd {
    "emit-sql" => {
      let render = render_or_die(doc, template_path)
      let dialect = @dialect.SparkDialect() as &@dialect.Dialect
      let sql = dialect.transform_statement(render)
      for save in doc.saves {
        ensure_parent(save.path)
        write_or_die(save.path, sql)
      }
      match out_path {
        Some(p) => write_or_die(p, sql)
        None => println(sql)
      }
    }
    "emit-plan" => {
      let render = render_or_die(doc, template_path)
      let plan = @emit.build_plan(doc, render, template_path)
      match out_path {
        Some(p) => write_or_die(p, @emit.emit_plan(plan))
        None => println(@emit.emit_plan(plan))
      }
    }
    "deps" => {
      let render = render_or_die(doc, template_path)
      let deps = @analyze.extract_deps(render)
      let text = @analyze.render_deps_text(deps)
      match out_path {
        Some(p) => write_or_die(p, text)
        None => println(text)
      }
    }
    "graph" => {
      let render = render_or_die(doc, template_path)
      let deps = @analyze.extract_deps(render)
      let text = @emit.emit_mermaid(deps)
      match out_path {
        Some(p) => write_or_die(p, text)
        None => println(text)
      }
    }
    "lint" => {
      let render_for_lint = render_best_effort(doc, template_path)
      let report = @analyze.lint(doc, render_for_lint)
      match out_path {
        Some(p) => write_or_die(p, @analyze.render_lint_text(report))
        None => println(@analyze.render_lint_text(report))
      }
      if !report.ok() {
        abort("lint: " + report.errors.to_string() + " error(s) found")
      }
    }
    _ => {
      eprintln(usage)
      abort(usage)
    }
  }
}

///|
/// Splits argv into (command, rest). A leading `.vsql` path defaults the
/// command to `emit-sql` (W1 compatibility).
fn split_command(args : Array[String]) -> (String, Array[String]) {
  if args.length() > 0 {
    let a = args[0]
    if a == "emit-sql" ||
      a == "emit-plan" ||
      a == "deps" ||
      a == "graph" ||
      a == "lint" {
      let rest : Array[String] = []
      let mut i : Int32 = 1
      while i < args.length() {
        rest.push(args[i])
        i = i + 1
      }
      return (a, rest)
    }
    if a.has_suffix(".vsql") {
      return ("emit-sql", args)
    }
  }
  ("emit-sql", args)
}

///|
/// Extracts `-o <path>` from rest (when present).
fn optional_out(rest : Array[String]) -> String? {
  let mut i : Int32 = 1
  while i < rest.length() - 1 {
    if rest[i] == "-o" {
      return Some(rest[i + 1])
    }
    i = i + 1
  }
  None
}

///|
fn read_or_die(path : String) -> String {
  @xfs.read_file_to_string(path) catch {
    _ => {
      eprintln("error: cannot read template: " + path)
      abort("cannot read template: " + path)
    }
  }
}

///|
fn scan_or_die(text : String) -> @core.Document {
  match @core.scan(text) {
    Err(e) => {
      eprintln(
        "scan error at line " +
        e.line.to_string() +
        ": [" +
        e.code +
        "] " +
        e.message,
      )
      abort("scan error: [" + e.code + "] " + e.message)
    }
    Ok(d) => d
  }
}

///|
fn resolve_fragments(
  doc : @core.Document,
  template_path : String,
) -> Array[(String, String)] {
  let frag_base = dirname_of(template_path)
  let frags : Array[(String, String)] = []
  for inc in doc.includes {
    let full = join_path(frag_base, inc.path)
    let content = @xfs.read_file_to_string(full) catch {
      _ => {
        eprintln("error: fragment not found: " + full)
        abort("fragment not found: " + full)
      }
    }
    frags.push((inc.path, content))
  }
  frags
}

///|
/// Renders for lint: full render when possible, otherwise the pass-through
/// text (so structural warnings still work when a variable is undefined).
fn render_best_effort(doc : @core.Document, template_path : String) -> String {
  let frags = resolve_fragments(doc, template_path)
  let resolve = fn(path : String) {
    match find_frag(frags, path) {
      Some(c) => Ok(c)
      None => Err("no such fragment: " + path)
    }
  }
  match @core.render(doc, resolve) {
    Ok(s) => s
    Err(_) => @core.pass_through_text(doc)
  }
}

///|
fn render_or_die(doc : @core.Document, template_path : String) -> String {
  let frags = resolve_fragments(doc, template_path)
  let resolve = fn(path : String) {
    match find_frag(frags, path) {
      Some(c) => Ok(c)
      None => Err("no such fragment: " + path)
    }
  }
  match @core.render(doc, resolve) {
    Err(e) => {
      eprintln(
        "render error at line " +
        e.line.to_string() +
        ": [" +
        e.code +
        "] " +
        e.message,
      )
      abort("render error: [" + e.code + "] " + e.message)
    }
    Ok(s) => s
  }
}

///|
fn find_frag(frags : Array[(String, String)], path : String) -> String? {
  for (p, c) in frags {
    if p == path {
      return Some(c)
    }
  }
  None
}

///|
fn write_or_die(path : String, text : String) -> Unit {
  ensure_parent(path)
  @xfs.write_string_to_file(path, text) catch {
    _ => {
      eprintln("error: cannot write " + path)
      abort("cannot write " + path)
    }
  }
}

///|
fn ensure_parent(path : String) -> Unit {
  let d = dirname_of(path)
  if !d.is_empty() {
    @xfs.create_dir(d) catch {
      _ => ()
    }
  }
}

///|
fn dirname_of(path : String) -> String {
  let n = path.length()
  let mut last : Int32? = None
  let mut j : Int32 = 0
  while j < n {
    if path[j] == 0x2F {
      last = Some(j)
    }
    j = j + 1
  }
  match last {
    Some(p) => path[0:p].to_owned()
    None => ""
  }
}

///|
fn join_path(base : String, rel : String) -> String {
  if base.is_empty() {
    rel
  } else {
    base + "/" + rel
  }
}
