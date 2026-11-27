// SPDX-License-Identifier: Apache-2.0
// vsql-mbt adapters: the emit-sql CLI (JS backend, node-runnable).

///|
/// `emit-sql <template.vsql> [-o out.sql]`
///
/// Reads the annotated template, inlines `--@sql` fragments (resolved
/// relative to the template file's directory), substitutes `--@var`
/// values, and writes the rendered SQL to `out.sql` or stdout.
/// `--@save` targets are written too (relative to the CWD).
///
/// Exits non-zero (abort) on read/render/usage errors.
fn main {
  // argv[0] is the runtime/program; on the JS backend argv[1] is the
  // built script (…/cli.js) and must be skipped as well.
  let all = @env.args()
  let mut skip: Int = 1
  if all.length() > 1 && (all[1].has_suffix(".js") || all[1].has_suffix(".mjs")) {
    skip = 2
  }
  let args: Array[String] = []
  for a in all[skip:] {
    args.push(a)
  }

  if args.length() < 1 {
    eprintln("usage: emit-sql <template.vsql> [-o out.sql]")
    abort("usage: emit-sql <template.vsql> [-o out.sql]")
  }
  let template_path = args[0]
  let mut out_path: Option[String] = None
  if args.length() >= 3 && args[1] == "-o" {
    out_path = Some(args[2])
  }

  let template_text = @xfs.read_file_to_string(template_path) catch {
    _ => {
      eprintln("error: cannot read template: " + template_path)
      abort("cannot read template: " + template_path)
    }
  }

  match @core.scan(template_text) {
    Err(e) => {
      eprintln("scan error at line " + e.line.to_string() + ": [" + e.code + "] " + e.message)
      abort("scan error: [" + e.code + "] " + e.message)
    }
    Ok(doc) => {
      let frag_base = dirname_of(template_path)
      let frag_contents: Array[(String, String)] = []
      for inc in doc.includes {
        let full = join_path(frag_base, inc.path)
        let content = @xfs.read_file_to_string(full) catch {
          _ => {
            eprintln("error: fragment not found: " + full)
            abort("fragment not found: " + full)
          }
        }
        frag_contents.push((inc.path, content))
      }

      let resolve = fn(path: String) {
        match find_frag(frag_contents, path) {
          Some(c) => Ok(c)
          None => Err("no such fragment: " + path)
        }
      }

      let dialect = @dialect.SparkDialect() as &@dialect.Dialect
      match @emit.emit_sql(doc, dialect, resolve) {
        Err(e) => {
          eprintln("render error at line " + e.line.to_string() + ": [" + e.code + "] " + e.message)
          abort("render error: [" + e.code + "] " + e.message)
        }
        Ok(result) => {
          for save in result.saves {
            ensure_parent(save.path)
            @xfs.write_string_to_file(save.path, result.sql) catch {
              _ => {
                eprintln("error: cannot write save target: " + save.path)
                abort("cannot write save target: " + save.path)
              }
            }
          }
          match out_path {
            Some(p) => {
              ensure_parent(p)
              @xfs.write_string_to_file(p, result.sql) catch {
                _ => {
                  eprintln("error: cannot write output: " + p)
                  abort("cannot write output: " + p)
                }
              }
            }
            None => println(result.sql)
          }
        }
      }
    }
  }
}

///|
fn find_frag(frags: Array[(String, String)], path: String) -> Option[String] {
  for (p, c) in frags {
    if p == path {
      return Some(c)
    }
  }
  None
}

///|
/// Creates the parent directory of `path` (single level; an existing
/// directory is fine).
fn ensure_parent(path: String) -> Unit {
  let d = dirname_of(path)
  if !d.is_empty() {
    @xfs.create_dir(d) catch {
      _ => ()
    }
  }
}

///|
/// Directory part of a `/`-separated path ("" when no separator).
fn dirname_of(path: String) -> String {
  let n = path.length()
  let mut last: Option[Int] = None
  let mut j: Int = 0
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
fn join_path(base: String, rel: String) -> String {
  if base.is_empty() {
    rel
  } else {
    base + "/" + rel
  }
}
