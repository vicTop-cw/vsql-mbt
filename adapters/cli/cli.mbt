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
const CLI_VERSION = "0.1.7"

///|

///|
/// R198: 退出码契约——诊断 error=1、usage=2、IO/环境=3；不再 abort/SIGABRT。
fn[T] die_diag(msg : String) -> T {
  eprintln(msg)
  @env.exit(1)
}

///|
fn[T] die_usage(msg : String) -> T {
  eprintln(msg)
  @env.exit(2)
}

///|
fn[T] die_io(msg : String) -> T {
  eprintln(msg)
  @env.exit(3)
}

///|

///|
/// R205/R275: JSON 字符串转义（反斜杠/引号/控制字符）。
///
/// R275: 与 `adapters/mcp` 的 `json_escape` 同源之前只对齐了「引号/反斜杠/
/// `\n`/`\r`/`\t`」，**其余 C0 控制字符（0x00–0x1F）原样写出**——JSON 规范
/// 要求字符串内不得出现裸控制字符，于是 `lint --json` / `preflight --json`
/// 在诊断消息携带控制字符时（注解 spec 里带 `\u0007` 之类，是**用户输入**：
/// `EG_SINK` 的消息回显整条 spec）产出**非法 JSON**：`JSON.parse` 直接
/// 抛 `Bad control character in string literal`，runner 的整个结构化诊断
/// 通道失效。这是「同一条转义判据两处实现、只在一处收口」的经典形态
/// （mcp 侧 R248 已补 C0，CLI 侧漏了），现按 `\u00XX` 补齐。
fn json_escape(s : String) -> String {
  let sb = StringBuilder()
  for ch in s {
    let c = ch.to_int()
    if c == 92 {
      sb.write_string("\\\\")
    } else if c == 34 {
      sb.write_string("\\\"")
    } else if c == 10 {
      sb.write_string("\\n")
    } else if c == 13 {
      sb.write_string("\\r")
    } else if c == 9 {
      sb.write_string("\\t")
    } else if c < 0x20 {
      let code = c.to_string(radix=16)
      sb.write_string("\\u00")
      if code.length() < 2 {
        sb.write_string("0")
      }
      sb.write_string(code)
    } else {
      sb.write_char(ch)
    }
  }
  sb.to_string()
}

///|
/// R206: 解析 `--ignore-warn <A,B,...>` 规则列表（按 finding code 过滤）
fn warn_ignore_rules(rest : Array[String]) -> Array[String] {
  let out : Array[String] = []
  let mut i : Int32 = 0
  while i < rest.length() {
    if rest[i] == "--ignore-warn" {
      if i + 1 < rest.length() {
        for g in rest[i + 1].split(",") {
          out.push(g.trim().to_owned())
        }
      }
    }
    i = i + 1
  }
  out
}

///|
/// R206: 按 `--ignore-warn` 规则过滤 lint report 的 warning 级 findings
fn filter_lint_report(
  r : @analyze.LintReport,
  ignored : Array[String],
) -> @analyze.LintReport {
  if ignored.length() == 0 {
    return r
  }
  let findings : Array[@analyze.LintFinding] = []
  let mut dropped = 0
  for f in r.findings {
    let mut hit = false
    if f.level == "warning" {
      for g in ignored {
        if f.code == g {
          hit = true
        }
      }
    }
    if hit {
      dropped = dropped + 1
    } else {
      findings.push(f)
    }
  }
  @analyze.LintReport::LintReport(findings, r.errors, r.warnings - dropped)
}

///|
/// R206: 按 `--ignore-warn` 规则过滤 preflight report 的 warning 级 findings
fn filter_preflight_report(
  r : @analyze.PreflightReport,
  ignored : Array[String],
) -> @analyze.PreflightReport {
  if ignored.length() == 0 {
    return r
  }
  let findings : Array[@analyze.PreflightFinding] = []
  let mut dropped = 0
  for f in r.findings {
    let mut hit = false
    if f.level == "warning" {
      for g in ignored {
        if f.code == g {
          hit = true
        }
      }
    }
    if hit {
      dropped = dropped + 1
    } else {
      findings.push(f)
    }
  }
  @analyze.PreflightReport::PreflightReport(
    r.ok,
    r.scan_error,
    findings,
    r.errors,
    r.warnings - dropped,
    r.deps,
    r.sinks,
    r.transforms,
    r.dialects,
  )
}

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
  let usage = "usage: vsql <emit-sql|emit-plan|deps|graph|lint|dialect|dialect-diff|preflight|run> <template.vsql> [-o out] [--dialect spark|postgres]  (default: emit-sql)"
  // R263: --help / --version used to be honoured only when they were the sole
  // argument (`args.length() == 1`). Handed to a subcommand they were accepted
  // by `flag_honored`'s command-agnostic branch and then never read:
  // `emit-sql --help t.vsql` rendered the template and exited 0 instead of
  // printing help (same "accepted but never read" fake-green class R260/R262
  // closed for the other flags).
  if wants_help(args) {
    println(usage)
    return
  }
  if wants_version(args) {
    println("vsql " + CLI_VERSION)
    return
  }
  // R146: doctor — 黑盒自检，无需模板参数（在 locate_template 之前分流）
  if cmd == "doctor" {
    let ok = doctor_main()
    if ok {
      println("  all checks passed")
    } else {
      // R262: one line only (the per-check rows above already say what failed).
      die_diag("  doctor FAILED")
    }
    return
  }
  // R198 usage 门：首参既不是已知子命令、也不是 `.vsql` 路径或 `-` 开头
  // 的选项时，判为子命令拼写错误并退出 2——此前这种输入会被静默当成
  // emit-sql（如 `lnt x.vsql` 反而 rc=0 输出 SQL），CI 里的错别字因此
  // 拿到假绿。
  if args.length() > 0 {
    let a0 = args[0]
    if !is_known_command(a0) && !a0.has_suffix(".vsql") && !a0.has_prefix("-") {
      die_usage("unknown subcommand: " + a0 + "\n" + usage)
    }
  }
  // R247: unknown flags / malformed flag values are usage errors, not
  // silently ignored (see `cli_flag_error`).
  //
  // R260: the same rule now covers flags that this subcommand does not honour
  // (`emit-plan --expand-loops`, `emit-sql --db`, `deps --json`, ...). They
  // used to be accepted and dropped, so the invocation looked like it took
  // effect while the output was unchanged — the fake-green class R247 already
  // closed for unknown flags.
  match cli_flag_error(cmd, rest) {
    Some(msg) => die_usage(msg + "\n" + usage)
    None => ()
  }
  // R263: a second positional `.vsql` path used to be dropped — `emit-sql a.vsql
  // b.vsql` rendered `a` and exited 0, so a caller that meant `b` got a
  // plausible-but-wrong artifact with no diagnostic.
  match extra_template_error(rest) {
    Some(msg) => die_usage(msg + "\n" + usage)
    None => ()
  }
  let (template_path, out_path) = locate_template(rest)
  if template_path == None {
    die_usage(usage)
  }
  let template_path = match template_path {
    Some(p) => p
    None => die_usage("unreachable")
  }

  // R263: normalize at the read boundary (BOM / CRLF) so every subcommand —
  // including the ones that consume the raw text instead of a `Document`
  // (`dialect-diff` embeds the template verbatim) — sees the same bytes that
  // `core.scan` sees. `core.scan` normalizes again; the call is idempotent.
  let template_text = @core.normalize_source(read_or_die(template_path))

  match cmd {
    "emit-sql" => {
      let doc = scan_or_die(template_text)
      let render = render_with_flags(
        doc,
        template_path,
        rest,
        expand=rest.contains("--expand-loops"),
      )
      let sql = emit_sql_with_dialect(render, dialect_flag(rest))
      for save in doc.saves {
        write_save(doc, save, template_path, rest, sql)
      }
      match out_path {
        Some(p) => write_or_die(p, sql)
        None => println(sql)
      }
    }
    "run" => {
      // R1:run 期入口。--db 给出时 run-kind 变量真执行(sqlite 内嵌);
      // 缺省输出执行就绪产物(白名单 SQL 原文内联,零执行)。
      let doc = scan_or_die(template_text)
      let db_path = db_flag(rest)
      let frags = resolve_fragments(doc, template_path)
      let resolve = fn(path : String) {
        match find_frag(frags, path) {
          Some(c) => Ok(c)
          None => Err("no such fragment: " + path)
        }
      }
      let eval = fn(v : @core.VarDef) {
        match db_path {
          Some(db) => run_eval(v, db)
          None => Ok(v.value)
        }
      }
      let render = match
        @core.render_run(
          doc,
          resolve,
          eval,
          mode=render_mode_flag(rest),
          base=date_flag(rest),
        ) {
        Err(e) =>
          die_diag(diag_at_line("render error", e.line, e.code, e.message))
        Ok(s) => s
      }
      match out_path {
        Some(p) => write_or_die(p, render)
        None => println(render)
      }
    }
    "dialect" => {
      let doc = scan_or_die(template_text)
      // R260: this used to render with the defaults, so `dialect --date …` and
      // `dialect --render-mode strict` were accepted and dropped. USAGE §
      // promises `emit-sql --dialect X` and `dialect --dialect X` produce the
      // same output; with `--date` they diverged (`${run_date}` stayed
      // unrendered) and strict mode reported nothing.
      let render = render_with_flags(doc, template_path, rest)
      let sql = emit_sql_with_dialect(render, dialect_flag(rest))
      match out_path {
        Some(p) => write_or_die(p, sql)
        None => println(sql)
      }
    }
    "dialect-diff" => {
      // R161: 校验 --dialect（未知方言显式报错，不静默忽略）
      match normalize_dialect_name(dialect_flag(rest)) {
        Ok(_) => ()
        Err(message) => die_diag(message)
      }
      let report = @dialect.render_diff_report(template_text)
      match out_path {
        Some(p) => write_or_die(p, report)
        None => println(report)
      }
    }
    "preflight" => {
      // R160: 校验 --dialect 与 emit-sql 对齐（未知方言必须报错，不得静默通过）
      match normalize_dialect_name(dialect_flag(rest)) {
        Ok(_) => ()
        Err(message) => die_diag(message)
      }
      // R198: reports scan errors structurally (no abort on scan), so it runs
      // on the raw text; the gate is exit 1 on error-level findings only.
      // W7 (T0.3.2): severity overrides from the project.yaml next to the
      // template (same load as the lint subcommand); empty table = plain gate.
      let sev = load_project_severity(template_path)
      let report = filter_preflight_report(
        @analyze.preflight_with_severity(template_text, sev),
        warn_ignore_rules(rest),
      )
      let ok = report.ok()
      // R205: --json 输出结构化诊断（供 runner 解析）
      let text = if rest.contains("--json") {
        let sb = StringBuilder()
        sb.write_string("{\n  \"ok\": ")
        sb.write_string(if ok { "true" } else { "false" })
        sb.write_string(
          ",\n  \"errors\": \{report.errors},\n  \"warnings\": \{report.warnings},\n  \"findings\": [",
        )
        let mut i = 0
        for f in report.findings {
          if i > 0 {
            sb.write_string(",")
          }
          sb.write_string(
            "\n    {\"code\": \"\{json_escape(f.code)}\", \"level\": \"\{f.level}\", \"line\": \{f.line}, \"message\": \"\{json_escape(f.message)}\"}",
          )
          i = i + 1
        }
        sb.write_string("\n  ]\n}")
        sb.to_string()
      } else {
        @analyze.render_preflight_text(report)
      }
      match out_path {
        Some(p) => write_or_die(p, text)
        None => println(text)
      }
      if !ok {
        die_diag("preflight: " + report.errors.to_string() + " error(s) found")
      }
    }
    "emit-plan" => {
      let doc = scan_or_die(template_text)
      let render = render_with_flags(doc, template_path, rest)
      let plan = @emit.build_plan(doc, render, template_path)
      match out_path {
        Some(p) => write_or_die(p, @emit.emit_plan(plan))
        None => println(@emit.emit_plan(plan))
      }
    }
    "emit-plan-db" => {
      // W7（T0.3.1）：plan 同内容 sqlite 视图（§2 输出契约——apply 本脚本即得 plan.db）。
      let doc = scan_or_die(template_text)
      let render = render_with_flags(doc, template_path, rest)
      let plan = @emit.build_plan(doc, render, template_path)
      let sql = @emit.plan_to_sql(plan)
      match out_path {
        Some(p) => write_or_die(p, sql)
        None => println(sql)
      }
    }
    "deps" => {
      let doc = scan_or_die(template_text)
      let render = render_with_flags(doc, template_path, rest)
      let deps = @analyze.extract_deps(render)
      let text = @analyze.render_deps_text(deps)
      match out_path {
        Some(p) => write_or_die(p, text)
        None => println(text)
      }
    }
    "graph" => {
      let doc = scan_or_die(template_text)
      let render = render_with_flags(doc, template_path, rest)
      let deps = @analyze.extract_deps(render)
      let text = @emit.emit_mermaid(deps)
      match out_path {
        Some(p) => write_or_die(p, text)
        None => println(text)
      }
    }
    "lint" => {
      let doc = scan_or_die(template_text)
      let render_for_lint = render_best_effort(
        doc,
        template_path,
        mode=render_mode_flag(rest),
        base=date_flag(rest),
      )
      // W7（T0.3.1）：同目录 project.yaml 的 lint 块 severity 覆盖（§5 配置校验 fail-closed）。
      let sev = load_project_severity(template_path)
      let report = filter_lint_report(
        @analyze.lint_with_severity(doc, render_for_lint, sev),
        warn_ignore_rules(rest),
      )
      // R205: --json 结构化诊断输出（错误码+行号+级别，供 runner 解析）
      let text = if rest.contains("--json") {
        let sb = StringBuilder()
        sb.write_string("{\n  \"ok\": ")
        sb.write_string(if report.ok() { "true" } else { "false" })
        sb.write_string(
          ",\n  \"errors\": \{report.errors},\n  \"warnings\": \{report.warnings},\n  \"findings\": [",
        )
        let mut i = 0
        for f in report.findings {
          if i > 0 {
            sb.write_string(",")
          }
          sb.write_string(
            "\n    {\"code\": \"\{json_escape(f.code)}\", \"level\": \"\{f.level}\", \"line\": \{f.line}, \"message\": \"\{json_escape(f.message)}\"}",
          )
          i = i + 1
        }
        sb.write_string("\n  ]\n}")
        sb.to_string()
      } else {
        @analyze.render_lint_text(report)
      }
      match out_path {
        Some(p) => write_or_die(p, text)
        None => println(text)
      }
      if !report.ok() {
        die_diag("lint: " + report.errors.to_string() + " error(s) found")
      }
    }
    _ => die_usage(usage)
  }
}

///|
/// R263: `--help` / `-h` / bare `help` are honoured in ANY position. Before
/// this they only worked as the single argument; `emit-sql --help t.vsql`
/// rendered the template instead (the flag was accepted and ignored).
fn wants_help(args : Array[String]) -> Bool {
  if args.contains("--help") || args.contains("-h") {
    return true
  }
  args.length() == 1 && args[0] == "help"
}

///|
/// R263: `--version` is honoured in any position (same fix as `wants_help`).
fn wants_version(args : Array[String]) -> Bool {
  args.contains("--version")
}

///|
/// R263: true when `rest` carries more than one positional `.vsql` path.
/// `locate_template` keeps the FIRST one and silently skipped the rest, so
/// `emit-sql a.vsql b.vsql` produced a's output with exit 0 — a caller that
/// meant `b` got a wrong artifact and no diagnostic. Values consumed by a
/// flag (`-o out.vsql`, `--date 20260101`) are not template paths.
fn extra_template_error(rest : Array[String]) -> String? {
  let mut seen : Int32 = 0
  let mut first = ""
  let mut second = ""
  let mut i : Int32 = 0
  while i < rest.length() {
    let a = rest[i]
    if a == "-o" ||
      a == "--date" ||
      a == "--db" ||
      a == "--dialect" ||
      a == "--render-mode" {
      i = i + 2
      continue
    }
    if a.has_suffix(".vsql") {
      if seen == 0 {
        first = a
      } else if seen == 1 {
        second = a
      }
      seen = seen + 1
    }
    i = i + 1
  }
  if seen > 1 {
    Some(
      "more than one template path: " +
      first +
      ", " +
      second +
      " (pass exactly one)",
    )
  } else {
    None
  }
}

///|
/// True for the eleven supported subcommands (single source for the R198 usage
/// gate and `split_command`).
fn is_known_command(a : String) -> Bool {
  a == "emit-sql" ||
  a == "emit-plan" ||
  a == "emit-plan-db" ||
  a == "deps" ||
  a == "graph" ||
  a == "lint" ||
  a == "dialect" ||
  a == "dialect-diff" ||
  a == "preflight" ||
  a == "doctor" ||
  a == "run"
}

///|
/// Splits argv into (command, rest). A leading `.vsql` path defaults the
/// command to `emit-sql` (W1 compatibility).
fn split_command(args : Array[String]) -> (String, Array[String]) {
  if args.length() > 0 {
    let a = args[0]
    if is_known_command(a) {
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
/// Reads `--dialect <name>` from any argument position. Defaults to "spark".
fn dialect_flag(rest : Array[String]) -> String {
  let mut i : Int32 = 0
  while i < rest.length() {
    if rest[i] == "--dialect" {
      if i + 1 >= rest.length() {
        die_usage("--dialect requires a value: spark|postgres")
      }
      return rest[i + 1]
    }
    i = i + 1
  }
  "spark"
}

///|
/// W7 (T0.3.1): loads the `lint:` severity block from the project.yaml next
/// to the template. Missing/unreadable file yields an empty table (severity
/// overrides are optional); a malformed config is a usage error (fail-closed
/// per §13). Pure read + parse: no other IO.
fn load_project_severity(template_path : String) -> Array[(String, String)] {
  let cfg_path = join_path(dirname_of(template_path), "project.yaml")
  let content = @xfs.read_file_to_string(cfg_path) catch { _ => [] }
  match @core.parse_config(content) {
    Err(m) => die_diag("project.yaml: " + m)
    Ok(cfg) => cfg.lint_severity
  }
}

///|
/// Extracts the optional `--db <path>` flag (sqlite database for the `run`
/// subcommand); None keeps the zero-execution passthrough behaviour.
///
/// Scans from index 0: `rest` is the argv after the subcommand, so the flag
/// may be the very first argument (`run --db x.db t.vsql`). Starting at 1
/// silently dropped a leading flag (R244).
fn db_flag(rest : Array[String]) -> String? {
  let mut i : Int32 = 0
  while i < rest.length() - 1 {
    if rest[i] == "--db" {
      return Some(rest[i + 1])
    }
    i = i + 1
  }
  None
}

///|
/// Extracts the optional `--date YYYYMMDD` flag (explicit base date for
/// date-expression evaluation; two-phase render, D3).
///
/// Scans from index 0 (see `db_flag`): `emit-sql --date 20261203 t.vsql`
/// must honor the base instead of silently passing date expressions through.
fn date_flag(rest : Array[String]) -> String? {
  let mut i : Int32 = 0
  while i < rest.length() - 1 {
    if rest[i] == "--date" {
      return Some(rest[i + 1])
    }
    i = i + 1
  }
  None
}

///|
/// Extracts the optional `--render-mode lenient|strict` flag (two-phase
/// render, D3); default is lenient. Scans from index 0 (see `db_flag`).
fn render_mode_flag(rest : Array[String]) -> @core.RenderMode {
  let mut i : Int32 = 0
  while i < rest.length() - 1 {
    if rest[i] == "--render-mode" && rest[i + 1] == "strict" {
      return @core.strict_mode()
    }
    i = i + 1
  }
  @core.lenient_mode()
}

///|
/// Applies the selected compiler dialect. Unknown names fail explicitly;
/// silently falling back to Spark would make `--dialect mysql` look successful.
fn normalize_dialect_name(name : String) -> Result[String, String] {
  match name {
    "spark" => Ok("spark")
    "postgres" | "pg" => Ok("pg")
    "mysql" => Ok("mysql")
    _ =>
      Err(
        "E_DIALECT_UNSUPPORTED: no compiler renderer for '" +
        name +
        "'; supported: spark, postgres/pg, mysql",
      )
  }
}

///|
fn emit_sql_with_dialect(rendered : String, name : String) -> String {
  let normalized = match normalize_dialect_name(name) {
    Ok(n) => n
    Err(message) => die_diag(message)
  }
  match normalized {
    "spark" =>
      (@dialect.SparkDialect() as &@dialect.Dialect).transform_statement(
        rendered,
      )
    "pg" =>
      // R250: the rewrite is statement-level, but the whole rendered document
      // was handed to it at once — only the FIRST `INSERT OVERWRITE` matched
      // the prefix, so any later one passed through as invalid PostgreSQL
      // syntax. R251 moved the split+rewrite logic into
      // `@dialect.transform_document`; R255 routes the CLI here too so a
      // document with nothing to rewrite stays byte-identical (the local
      // split/re-join used to drop the blank lines between statements and
      // normalize the separator to a single `\n`).
      //
      // R277: the checked form — a dynamic PartitionSpec could not be turned
      // into a static DELETE and used to emit `DELETE FROM t WHERE dt` (invalid
      // PostgreSQL, exit 0). Now it is a diagnostic + exit 1.
      match
        @dialect.transform_document_checked(
          @dialect.PostgresDialect() as &@dialect.Dialect,
          rendered,
        ) {
        Ok(sql) => sql
        Err(message) => die_diag(message)
      }
    "mysql" =>
      (@dialect.MysqlDialect() as &@dialect.Dialect).transform_statement(
        rendered,
      )
    _ => die_diag("unreachable dialect normalization: " + normalized)
  }
}

///|
/// Locates the template path and `-o <path>` in `rest`, skipping flags
/// (`--dialect <name>`) so flag order does not matter.
fn locate_template(rest : Array[String]) -> (String?, String?) {
  let mut tmpl : String? = None
  let mut out : String? = None
  let mut i : Int32 = 0
  while i < rest.length() {
    match rest[i] {
      "-o" =>
        if i + 1 < rest.length() {
          out = Some(rest[i + 1])
          i = i + 2
        } else {
          i = i + 1
        }
      "--dialect" => i = i + 2 // skip flag + value
      a if a.has_suffix(".vsql") =>
        match tmpl {
          Some(_) => i = i + 1
          None => {
            tmpl = Some(a)
            i = i + 1
          }
        }
      _ => i = i + 1
    }
  }
  (tmpl, out)
}

///|
/// True when `flag` actually changes `cmd`'s behaviour. R260: every accepted
/// flag must be honoured by the subcommand it is passed to; a flag that is
/// parsed but never read makes the invocation look effective while the output
/// stays identical (the fake-green class behind R247's unknown-flag gate).
fn flag_honored(cmd : String, flag : String) -> Bool {
  match flag {
    // R262: `--dialect` was in the `_ => true` catch-all, so every subcommand
    // that never reads it accepted the flag silently: `emit-plan --dialect pg`
    // (and even `--dialect bogus`) exited 0 with byte-identical output, the
    // same fake-green class R260 closed for the other flags. Only the four
    // subcommands that actually consume it (two rewrite, two validate) are
    // allowed.
    "--dialect" =>
      cmd == "emit-sql" ||
      cmd == "dialect" ||
      cmd == "dialect-diff" ||
      cmd == "preflight"
    "--date" | "--render-mode" =>
      cmd == "emit-sql" ||
      cmd == "run" ||
      cmd == "dialect" ||
      cmd == "emit-plan" ||
      cmd == "emit-plan-db" ||
      cmd == "deps" ||
      cmd == "graph" ||
      cmd == "lint"
    "--expand-loops" => cmd == "emit-sql"
    "--db" => cmd == "run"
    "--json" | "--ignore-warn" => cmd == "lint" || cmd == "preflight"
    _ => true // -o / -h / --help / --version are command-agnostic
  }
}

///|
/// R262: composes the ONE stderr line for a scan/render failure.
///
/// Every diagnostic path used to print its detail and then call `die_*`, which
/// printed the same failure a second time (in the shorter form) — `scan error
/// at line 1: [E_VAR_ENTRY] …` immediately followed by `scan error:
/// [E_VAR_ENTRY] …`, and two identical `usage:` copies for every usage error.
/// One failure must produce one line (the R198/BUG-2 contract: a clean stderr
/// line + a deterministic exit code), so the detail is composed here and the
/// caller hands it to `die_*` exactly once.
fn diag_at_line(
  kind : String,
  line : Int32,
  code : String,
  message : String,
) -> String {
  kind + " at line " + line.to_string() + ": [" + code + "] " + message
}

///|
/// Validates the flags in `rest` (argv after the subcommand) for `cmd` and
/// returns a usage error message, or `None` when every flag is understood.
///
/// R247: flags used to be read opportunistically (`dialect_flag`,
/// `date_flag`, `rest.contains("--expand-loops")`), so anything unrecognized
/// was silently dropped — `emit-sql --dtae 20260101 t.vsql` emitted the
/// unrendered template with exit 0, and `--render-mode strcit` fell back to
/// lenient. That is the same fake-green class as the R198 unknown-subcommand
/// gate, so it gets the same treatment: exit 2 instead of proceeding.
///
/// R260: the gate is now command-aware — a known flag handed to a subcommand
/// that never reads it is rejected the same way.
fn cli_flag_error(cmd : String, rest : Array[String]) -> String? {
  let mut i : Int32 = 0
  while i < rest.length() {
    let a = rest[i]
    if !a.has_prefix("-") {
      i = i + 1
      continue
    }
    if !flag_honored(cmd, a) {
      return Some("option " + a + " is not supported by '" + cmd + "'")
    }
    if a == "-o" ||
      a == "--date" ||
      a == "--db" ||
      a == "--dialect" ||
      a == "--render-mode" {
      if i + 1 >= rest.length() {
        return Some("missing value for " + a)
      }
      let v = rest[i + 1]
      if a == "--date" && !@core.is_valid_base_date(v) {
        return Some(
          "invalid --date base: " + v + " (expected yyyyMMdd or yyyy-MM-dd)",
        )
      }
      if a == "--render-mode" && v != "strict" && v != "lenient" {
        return Some("invalid --render-mode: " + v + " (strict|lenient)")
      }
      i = i + 2
    } else if a == "--expand-loops" ||
      a == "--json" ||
      a == "--ignore-warn" ||
      a == "-h" ||
      a == "--help" ||
      a == "--version" {
      i = i + 1
    } else {
      return Some("unknown option: " + a)
    }
  }
  None
}

///|
fn read_or_die(path : String) -> String {
  @xfs.read_file_to_string(path) catch {
    _ => die_io("cannot read template: " + path)
  }
}

///|
fn scan_or_die(text : String) -> @core.Document {
  match @core.scan(text) {
    Err(e) => die_diag(diag_at_line("scan error", e.line, e.code, e.message))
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
      _ => die_diag("fragment not found: " + full)
    }
    frags.push((inc.path, content))
  }
  frags
}

///|
/// Renders for lint: full render when possible, otherwise the pass-through
/// text (so structural warnings still work when a variable is undefined).
fn render_best_effort(
  doc : @core.Document,
  template_path : String,
  mode~ : @core.RenderMode = @core.lenient_mode(),
  base~ : String? = None,
) -> String {
  let frags = resolve_fragments(doc, template_path)
  let resolve = fn(path : String) {
    match find_frag(frags, path) {
      Some(c) => Ok(c)
      None => Err("no such fragment: " + path)
    }
  }
  match @core.render(doc, resolve, mode~, base~) {
    Ok(s) => s
    Err(_) => @core.pass_through_text(doc)
  }
}

///|
/// Renders a template with the CLI's `--date` / `--render-mode` flags applied
/// (R260): one shared call site for every subcommand that renders, so
/// `emit-sql`, `dialect`, `emit-plan(-db)`, `deps` and `graph` cannot drift
/// apart on how a flag is honoured.
fn render_with_flags(
  doc : @core.Document,
  template_path : String,
  rest : Array[String],
  expand~ : Bool = false,
) -> String {
  render_or_die(
    doc,
    template_path,
    mode=render_mode_flag(rest),
    base=date_flag(rest),
    expand~,
  )
}

///|
fn render_or_die(
  doc : @core.Document,
  template_path : String,
  mode~ : @core.RenderMode = @core.lenient_mode(),
  base~ : String? = None,
  expand~ : Bool = false,
) -> String {
  let frags = resolve_fragments(doc, template_path)
  let resolve = fn(path : String) {
    match find_frag(frags, path) {
      Some(c) => Ok(c)
      None => Err("no such fragment: " + path)
    }
  }
  // R203: --expand-loops 时走 executor/dag 层的静态展开（§2.2），
  // 默认保持 render() 透传行为（文档与实现一致）。
  let rendered = if expand {
    @core.expand_loops(doc, resolve, mode~, base~)
  } else {
    @core.render(doc, resolve, mode~, base~)
  }
  match rendered {
    Err(e) => die_diag(diag_at_line("render error", e.line, e.code, e.message))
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
/// R278: 落盘一条 `--@save`。
///
/// - `kind=file`（默认 / 引号全路径 / 裸路径）：整段渲染结果写到该路径（存量行为）；
/// - `kind=dir`：按段落盘，每个逻辑段一个文件，名由 `@core.render_segments_named`
///   给出（`<段名>.sql`，静态展开的循环加 `_<循环变量>=<值>`）。
///
/// 旧实现把 `dir:'out'` 原样当路径写，于是 rc=3 且一个文件都产不出——文档承诺的
/// canonical 形态在 CLI 侧从来不可用。
fn write_save(
  doc : @core.Document,
  save : @core.SaveSpec,
  template_path : String,
  rest : Array[String],
  whole_sql : String,
) -> Unit {
  if save.kind != "dir" {
    write_or_die(save.path, whole_sql)
    return
  }
  let frags = resolve_fragments(doc, template_path)
  let resolve = fn(path : String) {
    match find_frag(frags, path) {
      Some(c) => Ok(c)
      None => Err("no such fragment: " + path)
    }
  }
  let named = match
    @core.render_segments_named(
      doc,
      resolve,
      mode=render_mode_flag(rest),
      base=date_flag(rest),
    ) {
    Err(e) => die_diag(diag_at_line("render error", e.line, e.code, e.message))
    Ok(v) => v
  }
  for (name, text) in named {
    let body = if text.has_suffix("\n") || text.is_empty() {
      text
    } else {
      text + "\n"
    }
    write_or_die(join_path(save.path, name + ".sql"), body)
  }
}

///|
fn write_or_die(path : String, text : String) -> Unit {
  ensure_parent(path)
  @xfs.write_string_to_file(path, text) catch {
    _ => die_io("cannot write " + path)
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
/// Returns the directory part of `path`.
///
/// Treats **both** `/` (0x2F) and `\` (0x5C) as separators so that Windows
/// paths are accepted verbatim — the W5 fix for the reported defect
/// (`vsql emit-sql E:\...\daily_etl.vsql` used to resolve fragments against
/// an empty base and abort with `fragment not found`). POSIX paths are
/// unaffected: they only ever contain `/`.
fn dirname_of(path : String) -> String {
  let n = path.length()
  let mut last : Int32? = None
  let mut j : Int32 = 0
  while j < n {
    let c = path[j]
    if c == 0x2F || c == 0x5C {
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
/// Joins `base` and `rel` with `/` (plan-side paths stay POSIX-shaped; Windows
/// accepts the mixed form). Two boundary behaviours are pinned here:
///   * empty base -> the relative path is returned unchanged (no leading `/`);
///   * base already ending in a separator -> no doubled separator.
fn join_path(base : String, rel : String) -> String {
  if base.is_empty() {
    rel
  } else if base.has_suffix("/") || base.has_suffix("\\") {
    base + rel
  } else {
    base + "/" + rel
  }
}

///|
/// R146/R147: doctor — black-box self-check without MoonBit or file IO.
/// The sample exercises exact Spark/PG output, plan JSON and the lint gate.
/// It deliberately does not create or delete files in the caller's directory.
fn doctor_main() -> Bool {
  println("vsql doctor")
  println("  version: " + CLI_VERSION)
  println("  dialects: spark, postgres, mysql")
  let sample = "--@var {\n  dt <- '2026-11-28' ;\n--}\n" +
    "INSERT OVERWRITE TABLE dwd.orders_daily PARTITION (dt='${dt}')\n" +
    "SELECT id, amount FROM ods.orders WHERE dt = '${dt}';"
  let doc = match @core.scan(sample) {
    Ok(d) => d
    Err(e) => {
      println("  [FAIL] scan sample: " + e.code)
      return false
    }
  }
  let missing_fragment = fn(path : String) {
    Err("doctor sample has no fragments: " + path)
  }
  let rendered = match @core.render(doc, missing_fragment) {
    Ok(sql) => sql
    Err(e) => {
      println("  [FAIL] render sample: " + e.code)
      return false
    }
  }
  let expected_pg = "DELETE FROM dwd.orders_daily WHERE dt='2026-11-28';" +
    "\nINSERT INTO dwd.orders_daily SELECT id, amount FROM ods.orders " +
    "WHERE dt = '2026-11-28';"
  let mut ok = true
  let spark_sql = emit_sql_with_dialect(rendered, "spark")
  if spark_sql == rendered {
    println("  [OK] emit-sql via spark (exact passthrough)")
  } else {
    println("  [FAIL] emit-sql via spark changed the statement")
    ok = false
  }
  let pg_sql = emit_sql_with_dialect(rendered, "postgres")
  if pg_sql == expected_pg {
    println("  [OK] emit-sql via postgres (exact DELETE+INSERT rewrite)")
  } else {
    println("  [FAIL] emit-sql via postgres mismatch")
    println("    expected: " + expected_pg)
    println("    actual:   " + pg_sql)
    ok = false
  }

  let plan_text = @emit.emit_plan(
    @emit.build_plan(doc, rendered, "doctor.vsql"),
  )
  let parsed_plan = @json.parse(plan_text) catch { _ => @json.null }
  let plan_ok = match parsed_plan {
    @json.Object(fields) =>
      match fields.get("version") {
        Some(@json.Number(v, ..)) => v == 1.0
        _ => false
      }
    _ => false
  }
  if plan_ok {
    println("  [OK] emit-plan JSON (version=1)")
  } else {
    println("  [FAIL] emit-plan JSON or version")
    ok = false
  }

  let plan_db_sql = @emit.plan_to_sql(
    @emit.build_plan(doc, rendered, "doctor.vsql"),
  )
  if plan_db_sql.has_prefix("CREATE TABLE __plan_meta") &&
    plan_db_sql.contains("INSERT INTO vars") &&
    plan_db_sql.contains("CREATE TABLE segments") {
    println("  [OK] emit-plan-db SQL (meta+vars+segments)")
  } else {
    println("  [FAIL] emit-plan-db SQL shape")
    ok = false
  }

  let sample2 = "--@sql s1\nSELECT 1;\n--@save out/agg.csv\n"
  match @core.scan(sample2) {
    Ok(_) => println("  [OK] annotations scan (@sql/@save)")
    Err(e) => {
      println("  [FAIL] annotations scan sample2: " + e.code)
      ok = false
    }
  }

  let bad = "--@loop i in 1..3\nSELECT 1;\n"
  match @core.scan(bad) {
    Ok(bad_doc) => {
      let report = @analyze.lint(bad_doc, @core.pass_through_text(bad_doc))
      let lint_text = @analyze.render_lint_text(report)
      if !report.ok() && lint_text.contains("E_LOOP_UNCLOSED") {
        println("  [OK] lint error gate (E_LOOP_UNCLOSED)")
      } else {
        println("  [FAIL] lint did not report E_LOOP_UNCLOSED")
        ok = false
      }
    }
    Err(e) => {
      println("  [FAIL] lint sample scan: " + e.code)
      ok = false
    }
  }
  ok
}
