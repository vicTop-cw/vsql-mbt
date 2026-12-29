// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: lint v0 (W2) — annotation / dependency diagnostics.
//
// Rules (each finding carries a 1-based line and a human-readable reason):
// - E_LOOP_UNCLOSED      a `--@loop` with no matching `--@endloop` (error)
// - E_LOOP_DANGLING      an `--@endloop` with no open `--@loop` (error)
// - E_VAR_UNDEFINED      `${name}` used on a rendered line but no `--@var` (error)
// - W_DANGEROUS          dangerous DDL/DML in the rendered SQL (warning)
// - W_FULL_TABLE_SCAN    a read statement filters no partition-like column (warning)
// - W_MISSING_ANNOTATION the document has SQL but no vsql annotations (warning)
// - W_DANGLING_AFTER     a `--@after` that attaches to no segment (warning)
//
// Lint is advisory for W2: the `lint` subcommand exits non-zero only on
// errors. Pure analysis: no IO, no execution, no dialect.

///|
/// One lint finding.
pub struct LintFinding {
  code : String
  level : String // "error" | "warning"
  line : Int32
  message : String
}

///|
pub fn LintFinding::LintFinding(
  code : String,
  level : String,
  line : Int32,
  message : String,
) -> LintFinding {
  { code, level, line, message, }
}

///|
/// The full lint report for a scanned document + its rendered SQL.
pub struct LintReport {
  findings : Array[LintFinding]
  errors : Int32
  warnings : Int32
}

///|
pub fn LintReport::LintReport(
  findings : Array[LintFinding],
  errors : Int32,
  warnings : Int32,
) -> LintReport {
  { findings, errors, warnings, }
}

///|
/// True when the lint passed (no error-level findings).
pub fn LintReport::ok(self : LintReport) -> Bool {
  self.errors == 0
}

///|
/// Runs all lint rules over a scanned document and its rendered SQL.
pub fn lint(doc : @core.Document, rendered : String) -> LintReport {
  let findings : Array[LintFinding] = []
  let f1 = loop_findings(doc)
  let f2 = var_findings(doc)
  let f3 = dangerous_findings(rendered)
  let f4 = full_scan_findings(rendered)
  let f5 = missing_annotation_findings(doc, rendered)
  let f6 = dangling_after_findings(doc)
  append_all(findings, f1)
  append_all(findings, f2)
  append_all(findings, f3)
  append_all(findings, f4)
  append_all(findings, f5)
  append_all(findings, f6)
  append_all(findings, ann_findings(doc))
  append_all(findings, order_dep_findings(doc, rendered))
  append_all(findings, loop_save_findings(doc, rendered))
  // T0r3（2026-12-20）：金样已全部迁移为块式 `--@var { ... --}`，
  // W_VAR_LINE_DEPRECATED 正式接线——此后行式 `--@var name value` 一律判 warning。
  // （417_preflight_scan_error 是故意构造的行式缺值场景：scan 失败无 lint 阶段，不受影响。）
  append_all(findings, var_line_findings(doc))
  append_all(findings, check_spec_findings(doc))
  append_all(findings, no_segment_findings(doc))
  let mut errors : Int32 = 0
  let mut warnings : Int32 = 0
  for f in findings {
    if f.level == "error" {
      errors = errors + 1
    } else {
      warnings = warnings + 1
    }
  }
  LintReport(findings, errors, warnings)
}

///|
/// W_NO_SEGMENT (M4 / 矩阵 §15 缺口 3): the document produces **zero**
/// segments — only `--@var` / annotations, no SQL body and no block/loop.
/// Python treats this as a hard parse error (`E_NO_NODE`, vsql.py:1134);
/// vsql-mbt deliberately stays more permissive at the compile-time front end
/// (producing an empty plan is legitimate for a header-only template), but the
/// condition must be **visible** instead of silently passing. Warning level.
///
/// `doc.doc_segs` empty ⇔ no sql/block/loop segment was produced, which is
/// exactly "only annotations, no node".
fn no_segment_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  if doc.doc_segs.length() == 0 {
    out.push(
      LintFinding(
        "W_NO_SEGMENT", "warning", 1, "document produces no SQL segment (only annotations) — plan will be empty (Python E_NO_NODE counterpart)",
      ),
    )
  }
  out
}

///|
/// Deprecated line-form `--@var name value` (T0r2.2): the v2 grammar is the
/// block form `--@var { NAME <- 'value' --}`.
fn var_line_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for line in doc.var_line_deprecated {
    out.push(
      LintFinding(
        "W_VAR_LINE_DEPRECATED", "warning", line, "--@var line form is deprecated; use the block form `--@var { NAME <- 'value' --}`",
      ),
    )
  }
  out
}

///|
/// Surfaces the `--@check` spec parse codes (`E_CHECK_PARAM` /
/// `E_CHECK_INT` / `E_CHECK_CONFLICT`) as error findings (R257).
///
/// `core.parse_check_spec` has always recorded these codes on `CheckSpec`
/// and its module docs promise they are "surfaced by @analyze.lint /
/// @analyze.preflight" -- but nothing consumed them, so a typo'd gate
/// (`--@check need=... min=abc`, an unknown `k=v`, incompatible options)
/// passed every gate silently. Scanning still never fails on check content
/// (that contract is unchanged); lint/preflight report it.
fn check_spec_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for c in doc.checks {
    for code in c.codes {
      let msg = if code == @core.E_CHECK_PARAM {
        "--@check option is not recognized (only `k=v` options and `skip` are allowed): " +
        c.spec
      } else if code == @core.E_CHECK_INT {
        "--@check `min` / `max` / `wait.interval` / `wait.timeout` must be non-negative integers: " +
        c.spec
      } else if code == @core.E_CHECK_CONFLICT {
        "--@check has incompatible options: " + c.spec
      } else {
        "--@check spec is invalid (" + code + "): " + c.spec
      }
      out.push(LintFinding(code, "error", c.line, msg))
    }
  }
  out
}

///|
/// `--@after` entries that never attached to a segment (W6 裁定②): the
/// annotation sits after the last segment, or the file has no segment at all.
/// Dangling entries stay on `doc.afters`, so the graph builder would silently
/// ignore them — hence this warning.
fn dangling_after_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for a in doc.afters {
    let mut attached : Bool = false
    for s in doc.doc_segs {
      for sa in s.afters {
        if sa.line == a.line && sa.file == a.file {
          attached = true
        }
      }
    }
    if !attached {
      out.push(
        LintFinding(
          "W_DANGLING_AFTER",
          "warning",
          a.line,
          "--@after " + a.file + " attaches to no segment (dangling)",
        ),
      )
    }
  }
  out
}

///|
/// Unclosed and dangling loop findings.
fn loop_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let mut open : Int32 = 0
  for seg in doc.segments {
    match seg {
      @core.LoopStart(name, _start, _end, line, _raw) => {
        open = open + 1
        let _ = name
        let _ = line
      }
      @core.LoopEnd(_raw, line) =>
        if open > 0 {
          open = open - 1
        } else {
          out.push(
            LintFinding(
              "E_LOOP_DANGLING", "error", line, "--@endloop has no matching --@loop",
            ),
          )
        }
      _ => ()
    }
  }
  for l in doc.loops {
    if l.end_line == -1 {
      out.push(
        LintFinding(
          "E_LOOP_UNCLOSED",
          "error",
          l.line,
          "loop `" +
          l.name +
          "` opened at line " +
          l.line.to_string() +
          " is not closed with --@endloop",
        ),
      )
    }
  }
  out
}

///|
/// The (text, line) pairs a reference scan should read: for a `Raw` segment the
/// line's **code + quoted-literal** text via `@core.scan_sql_line` (comments
/// and dollar-quoted bodies removed, single/double/backtick literal contents
/// kept — a template placeholder inside `'…'` is still a real reference);
/// for `--@…` annotation segments the raw text (they are semantic, not
/// comments). Lexical state carries across `Raw` lines so a multi-line block
/// comment / literal cannot leak its body into the scan.
fn code_lines_of(doc : @core.Document) -> Array[(String, Int32)] {
  let out : Array[(String, Int32)] = []
  let mut st = @core.SqlScanState::initial()
  for seg in doc.segments {
    match seg {
      @core.Raw(t, l) => {
        let code = @core.scan_sql_line(t, st)
        st = code.1
        out.push((code.0, l))
      }
      @core.Check(_spec, l, t) => out.push((t, l))
      @core.LoopStart(_n, _s, _e, l, t) => out.push((t, l))
      @core.LoopEnd(t, l) => out.push((t, l))
      _ => ()
    }
  }
  out
}

///|
/// `${name}` references on rendered lines that no `--@var` defines.
///
/// R276: the reference scan runs on the line's **code + quoted literals**
/// (`@core.scan_sql_line`, the same lexer deps/lint already share), never on
/// raw text. A documentation comment that merely *mentions* `${OTHER_BIZ_DATE}`
/// used to report `W_VAR_UNBOUND` for a variable nobody referenced — the
/// comment body was read as code. This is the same 数据区间 口径 R273 applied
/// to `W_DANGEROUS`; `--@…` annotation lines are semantic (not comments) and
/// keep their raw text.
fn var_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for pair in code_lines_of(doc) {
    let (text, line) = pair
    for name in each_subst_ref(text) {
      let defined = @core.find_var(doc.vars, name)
      let mut is_loop_var = false
      for lp in doc.loops {
        if lp.name == name || (lp.loop_var != "" && lp.loop_var == name) {
          is_loop_var = true
        }
      }
      match defined {
        Some(_) => ()
        None =>
          if is_loop_var {
            ()
          } else if @core.is_date_expr(name) {
            // run_date* 表达式:执行层要求显式 run_date <- run_date 绑定;
            // 绑定存在(或非 run_date 系表达式)则不告警。
            if @core.date_expr_base_name(name) == "run_date" &&
              @core.find_var(doc.vars, "run_date") is None {
              out.push(
                LintFinding(
                  "W_DATE_WITHOUT_BIND", "warning", line, "run_date* expression without explicit `run_date <- run_date ;` binding; upper-layer pre-render may ignore, execution layer will reject",
                ),
              )
            }
          } else if @core.is_ident(name) {
            out.push(
              LintFinding(
                "W_VAR_UNBOUND",
                "warning",
                line,
                "variable `" +
                name +
                "` is not bound by --@var (passes through to executor)",
              ),
            )
          } else {
            // 非标识符且非日期表达式:渲染层 E_VAR_BAD_NAME,lint 忽略
            ()
          }
      }
    }
  }
  out
}

///|
/// Dangerous DDL/DML findings on the rendered SQL.
///
/// R273: the word scan runs on each line's **code** (`@core.scan_sql_line`,
/// the same lexer statement splitting uses), not on its raw text. A per-line
/// scan has no cross-line state, so a multi-line `/* ... */` block comment (or
/// a multi-line string literal) that merely mentions `drop table` reported a
/// phantom `W_DANGEROUS` — the comment body was read as code. Reusing the
/// shared lexer keeps this warning on the same 数据区间 口径 as every other
/// structural judgement in deps/lint.
fn dangerous_findings(rendered : String) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let lines = split_sql_lines(rendered)
  let mut st = @core.SqlScanState::initial()
  for l in lines {
    // R273: a line that continues a data region opened on an earlier line
    // (multi-line literal / dollar-quoted body / block comment) is data.
    let in_data = st.in_data_region()
    let (code, next) = @core.scan_sql_line(l.text, st)
    st = next
    if in_data {
      continue
    }
    if line_has_word(code, "DROP") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: DROP at line " + l.line.to_string(),
        ),
      )
    }
    if line_has_word(code, "TRUNCATE") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: TRUNCATE at line " + l.line.to_string(),
        ),
      )
    }
    if line_has_word(code, "DELETE") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: DELETE at line " + l.line.to_string(),
        ),
      )
    }
    if line_has_word(code, "ALTER") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: ALTER at line " + l.line.to_string(),
        ),
      )
    }
  }
  out
}

///|
/// Read statements that filter no partition-like column.
fn full_scan_findings(rendered : String) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let r = extract_deps(rendered)
  for s in r.statements {
    if s.full_table_scan {
      out.push(
        LintFinding(
          "W_FULL_TABLE_SCAN",
          "warning",
          s.start_line,
          "statement reads a table without a partition-like predicate (dt/ds/pt)",
        ),
      )
    }
    // G1：动态表名占位——`{X}`/`${X}` 渲染前无法解析真实表，依赖图可能漏边，
    // 点名供人工核对（warning 级，不拒发；clip vkit SqlParser dynamic=true 同口径）。
    for d in s.dynamic_reads {
      out.push(
        LintFinding(
          "W_DYNAMIC_TABLE",
          "warning",
          s.start_line,
          "dynamic table placeholder " +
          d +
          " — dependency graph may miss edges (render before deps)",
        ),
      )
    }
  }
  out
}

///|
/// Warn when the document has SQL but no vsql annotations at all.
fn missing_annotation_findings(
  doc : @core.Document,
  rendered : String,
) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let v0 = doc.vars.length() == 0
  let v1 = doc.checks.length() == 0
  let v2 = doc.includes.length() == 0
  let v3 = doc.saves.length() == 0
  let v4 = doc.loops.length() == 0
  // `--@after` counts as a vsql annotation too (W6): a file whose only
  // annotation is a file-level dependency is not "plain SQL".
  let v5 = doc.afters.length() == 0
  // transform/sink/dialect 同理(transform/sink/dialect 对齐 S8)。
  let v6 = doc.transforms.length() == 0
  let v7 = doc.sinks.length() == 0
  let v8 = doc.dialects.length() == 0
  // R259: `--@block` 与 `--@render` 同属 vsql 注解。旧实现只认前八类，
  // 于是「整份文件就是一个 --@block」这种 v2 核心写法被判成「没有任何注解，
  // 当作 plain SQL」，警告前提直接是假的（`--@render auto` 单独出现同理）。
  let v9 = doc.render_decls.length() == 0
  let mut has_block = false
  for seg in doc.doc_segs {
    if seg.kind == "block" {
      has_block = true
    }
  }
  // R199: `--@sql` 命名段也是注解——只有命名段(prepoan_v5_init 等)的文件
  // 不应报 W_MISSING_ANNOTATION（p3 真机误报）。
  let mut has_sql_seg = false
  for seg in doc.segments {
    match seg {
      Sql(_, _, _) => has_sql_seg = true
      _ => ()
    }
  }
  let none = v0 &&
    v1 &&
    v2 &&
    v3 &&
    v4 &&
    v5 &&
    v6 &&
    v7 &&
    v8 &&
    v9 &&
    !has_block &&
    !has_sql_seg
  if !none {
    return out
  }
  let lines = split_sql_lines(rendered)
  let mut has_sql = false
  // R273: same 数据区间 口径 — a document whose only content is a comment
  // mentioning `SELECT` is not "plain SQL with no annotations".
  let mut st = @core.SqlScanState::initial()
  for l in lines {
    let (code, next) = @core.scan_sql_line(l.text, st)
    st = next
    if line_has_word(code, "SELECT") {
      has_sql = true
    }
    if line_has_word(code, "INSERT") {
      has_sql = true
    }
    if line_has_word(code, "CREATE") {
      has_sql = true
    }
    if line_has_word(code, "WITH") {
      has_sql = true
    }
  }
  if has_sql {
    out.push(
      LintFinding(
        "W_MISSING_ANNOTATION", "warning", 1, "no vsql annotations (--@var/--@check/--@sql/--@save/--@loop/--@after/--@block/--@sink/--@transform/--@render) found; the document is treated as plain SQL",
      ),
    )
  }
  out
}

///|
/// Renders the report for the `lint` CLI subcommand and golden files.
/// One finding per line: `E:<line> <CODE> <message>` / `W:<line> <CODE> <message>`.
/// An empty report renders as `ok`.
pub fn render_lint_text(r : LintReport) -> String {
  if r.findings.length() == 0 {
    return "ok"
  }
  let sb = StringBuilder()
  for f in r.findings {
    let prefix = if f.level == "error" { "E" } else { "W" }
    sb.write_stringview(
      prefix + ":" + f.line.to_string() + " " + f.code + " " + f.message + "\n",
    )
  }
  sb.to_string()
}

///|
/// All `${name}` identifiers referenced in `text` (undefined or defined).
fn each_subst_ref(text : String) -> Array[String] {
  let out : Array[String] = []
  let n = text.length()
  let mut i = 0
  while i < n {
    let c = text[i].to_int()
    if c == 0x24 {
      // $ 形态
      if i + 1 >= n {
        i = i + 1
        continue
      }
      let c1 = text[i + 1].to_int()
      if c1 == 0x24 {
        // $$ 转义: 吞 2 字符
        i = i + 2
        // R270: escape-wins —— `$${X}` 渲染后是字面量 `${X}`(render.mbt 连
        // 紧跟 `$$` 的整个 `{…}` 一起吞掉、不做替换)，因此 `X` 不是引用。
        // 旧实现只吞 `$$`，接下来把 `{X}` 当单花括号形态提取，于是对一段
        // 渲染器根本不会替换的文本报 W_VAR_UNBOUND / W_DATE_WITHOUT_BIND。
        if i < n && text[i].to_int() == 0x7B {
          let mut m = i + 1
          while m < n && text[m].to_int() != 0x7D {
            m = m + 1
          }
          i = if m < n { m + 1 } else { n }
        }
        continue
      }
      if c1 == 0x7B {
        // ${...} 形态: 提取 name, 吞整段
        let mut j = i + 2
        while j < n && text[j].to_int() != 0x7D {
          j = j + 1
        }
        if j >= n {
          // 未闭合: 吞剩余
          i = n
          continue
        }
        let name = slice_str(text, i + 2, j)
        // 日期表达式(run_date-1 等)不是标识符,也必须提上来,
        // 否则 W_DATE_WITHOUT_BIND 永远不会触发。
        out.push(name)
        i = j + 1
        continue
      }
      // $X 裸标识符形态
      let mut j = i + 1
      while j < n && is_ident_code(text[j].to_int()) {
        j = j + 1
      }
      if j > i + 1 {
        // R265: `$tag$ … $tag$` 是 pg 美元引用(字符串字面量), 不是变量。
        // 旧实现把开标记的 tag 当标识符提取, 于是 `SELECT $tag$ hi $tag$;`
        // 报两条一模一样 W_VAR_UNBOUND "tag"(一个字符串字面量被判成两个未绑定
        // 变量)。找到配对的闭标记就整段吞掉、不产生 ref; 找不到则按字面量
        // 过度(仍不报——它不是变量名, 语法错由 SQL 层发现)。
        if j < n && text[j].to_int() == 0x24 {
          let delim = slice_str(text, i, j + 1)
          let tail = slice_str(text, j + 1, n)
          match tail.find(delim) {
            Some(p) => {
              i = j + 1 + p + delim.length()
              continue
            }
            None => {
              i = j + 1
              continue
            }
          }
        }
        out.push(slice_str(text, i + 1, j))
        i = j
        continue
      }
      // $ 后非标识符(如 $, 或标点): 吞 1 字符
      i = i + 1
      continue
    }
    if c == 0x7B {
      // { 形态
      if i + 1 >= n {
        i = i + 1
        continue
      }
      let c1 = text[i + 1].to_int()
      if c1 == 0x7B {
        // {{ 转义: 吞 2 字符
        i = i + 2
        continue
      }
      // {X} 形态: 找 }
      let mut j = i + 1
      while j < n && text[j].to_int() != 0x7D {
        j = j + 1
      }
      if j >= n {
        // 未闭合: 吞剩余
        i = n
        continue
      }
      let name = slice_str(text, i + 1, j).trim().to_owned()
      // 只提取标识符形态的 {X}(数字/引号字面量不算)。
      // R258: 单花括号日期算术(`{run_date-1}`)不是标识符,却是渲染层会真求值、
      // 严格层会 E_DATE_UNBOUND 拒绝的表达式；旧条件只看 is_ident,于是
      // `${run_date-1}` 报 W_DATE_WITHOUT_BIND 而 `{run_date-1}` 静默放过。
      if @core.is_ident(name) || @core.is_date_expr(name) {
        out.push(name)
      }
      i = j + 1
      continue
    }
    i = i + 1
  }
  out
}

///|
/// ASCII identifier char code check (single-pass scan helper).
fn is_ident_code(code : Int32) -> Bool {
  (code >= 0x41 && code <= 0x5A) ||
  (code >= 0x61 && code <= 0x7A) ||
  (code >= 0x30 && code <= 0x39) ||
  code == 0x5F
}

///|
/// Slice a StringView range to owned String (index-based).
fn slice_str(sv : String, start : Int32, end : Int32) -> String {
  sv[start:end].to_owned()
}

///|
fn line_has_word(text : String, w : String) -> Bool {
  find_word(text, w) != None
}

///|
fn append_all(list : Array[LintFinding], more : Array[LintFinding]) -> Unit {
  for m in more {
    list.push(m)
  }
}

///|
/// transform/sink/dialect rules (alignment S8): per-annotation validation
/// via the P1 parsers (`E_TRANSFORM_PARAM/VALUE`, `E_SINK_UNKNOWN/MODE`,
/// `E_DIALECT_UNKNOWN`), plus `W_DIALECT_UNSUPPORTED` (valid name but no
/// renderer in this repo), `E_DANGLING_MODIFIER` (§5: annotation attaches
/// to no segment — 文件/块尾只有修饰符没有 SQL) and `W_MULTI_DIALECT`
/// (several `--@dialect` on one segment).
fn ann_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for t in doc.transforms {
    match @core.parse_transform_spec(t.spec, t.line) {
      Ok(_) => ()
      Err(e) => out.push(LintFinding(e.code, "error", e.line, e.message))
    }
  }
  for s in doc.sinks {
    match @core.parse_sink_spec(s.spec, s.line) {
      Ok(_) => ()
      Err(e) => out.push(LintFinding(e.code, "error", e.line, e.message))
    }
  }
  for seg in doc.segments {
    match seg {
      @core.Dialect(name, line, _) =>
        match @core.parse_dialect_spec(name, line) {
          Ok(normalized) =>
            if !(normalized == "spark" || normalized == "pg") {
              out.push(
                LintFinding(
                  "W_DIALECT_UNSUPPORTED",
                  "warning",
                  line,
                  "--@dialect " +
                  normalized +
                  " has no renderer in this repo (Clip-side only)",
                ),
              )
            }
          Err(e) => out.push(LintFinding(e.code, "error", e.line, e.message))
        }
      _ => ()
    }
  }
  // 悬挂/重复:声明量 vs 附着量。
  let mut t_attached = 0
  let mut s_attached = 0
  let mut d_attached = 0
  for seg in doc.doc_segs {
    t_attached = t_attached + seg.transforms.length()
    s_attached = s_attached + seg.sinks.length()
    if seg.dialect != "" {
      d_attached = d_attached + 1
    }
  }
  if doc.transforms.length() > t_attached || doc.sinks.length() > s_attached {
    out.push(
      LintFinding(
        "E_DANGLING_MODIFIER", "error", 0, "transform/sink annotations attach to no segment",
      ),
    )
  }
  if doc.dialects.length() > d_attached {
    if d_attached == 0 {
      out.push(
        LintFinding(
          "E_DANGLING_MODIFIER", "error", 0, "--@dialect attaches to no segment",
        ),
      )
    } else {
      out.push(
        LintFinding(
          "W_MULTI_DIALECT", "warning", 0, "multiple --@dialect on one segment",
        ),
      )
    }
  }
  out
}

///|
/// True when `table` is already present in `tables`.
fn dep_in(tables : Array[String], table : String) -> Bool {
  for t in tables {
    if t == table {
      return true
    }
  }
  false
}

///|
/// W7 rules (PLAN_DAG_MODES §5): `E_ORDER_CONFLICT` — same-file
/// read-then-write inversion (segment k reads T while segment k+1 writes
/// T; the forward self-read of segment k+1 is legal and not reported,
/// §15.4.2) — and `W_UNCOVERED_DEP` — a table read here, written neither
/// here nor covered by any `--@after` chain (no afters at all means
/// uncovered; precise cross-file coverage belongs to `build_dag`).

///|

///|
/// How many dependency statements this segment consumes from the flat
/// `extract_deps` list.
///
/// `DocSeg.stmts` is the plain-SQL statement count (`@core.count_stmt_blocks`,
/// R267 — same lexer and blank-line rule as the splitter, so it cannot drift).
/// A `block` segment is ONE rendered statement for deps (the `--@block … --}`
/// region collapses), but its `stmts` field reports the statements **inside**
/// the block. Taking that number here made the block segment swallow the next
/// segment's statement: `x3` read after a two-statement block was reported on
/// the block's line (R267 / BUG-85). An empty block contributes no statement
/// (its rendered text is directive-only and gets dropped).
fn deps_stmts_of(seg : @core.DocSeg) -> Int32 {
  if seg.kind == "block" {
    if seg.stmts > 0 {
      1
    } else {
      0
    }
  } else {
    seg.stmts
  }
}

///|
/// Per-segment read/write table sets, attributed by the `deps_stmts_of`
/// count cursor (渲染后行号会因注解行折叠而漂移,顺序归属不受影响,§B1).
fn seg_reads_writes(
  doc : @core.Document,
  rendered : String,
) -> (Array[Array[String]], Array[Array[String]]) {
  let deps = extract_deps(rendered)
  let seg_reads : Array[Array[String]] = []
  let seg_writes : Array[Array[String]] = []
  let mut cursor = 0
  for seg in doc.doc_segs {
    let reads : Array[String] = []
    let writes : Array[String] = []
    let mut c = 0
    let want = deps_stmts_of(seg)
    while c < want && cursor < deps.statements.length() {
      let st = deps.statements[cursor]
      for e in st.reads {
        if !dep_in(reads, e.table) {
          reads.push(e.table)
        }
      }
      for e in st.writes {
        if !dep_in(writes, e.table) {
          writes.push(e.table)
        }
      }
      cursor = cursor + 1
      c = c + 1
    }
    seg_reads.push(reads)
    seg_writes.push(writes)
  }
  (seg_reads, seg_writes)
}

///|
/// W7 rules (PLAN_DAG_MODES §5): `E_ORDER_CONFLICT` — same-file
/// read-then-write inversion (segment k reads T while segment k+1 writes
/// T; the forward self-read of segment k+1 is legal and not reported,
/// §15.4.2) — and `W_UNCOVERED_DEP` — a table read here, written neither
/// here nor covered by any `--@after` chain (no afters at all means
/// uncovered; precise cross-file coverage belongs to `build_dag`).
fn order_dep_findings(
  doc : @core.Document,
  rendered : String,
) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let (seg_reads, seg_writes) = seg_reads_writes(doc, rendered)
  // E_ORDER_CONFLICT:段 k 读 T 而段 k+1 写 T(数据倒挂);正向自读合法。
  let n = seg_reads.length()
  let mut k = 0
  while k + 1 < n {
    for t in seg_reads[k] {
      if dep_in(seg_writes[k + 1], t) {
        out.push(
          LintFinding(
            "E_ORDER_CONFLICT",
            "error",
            doc.doc_segs[k].line,
            "table read at segment " +
            (k + 1).to_string() +
            " but written at segment " +
            (k + 2).to_string() +
            ": " +
            t,
          ),
        )
      }
    }
    k = k + 1
  }
  // W_UNCOVERED_DEP:文件内无任何 --@after 时,本地不产出的读表视为未覆盖;
  // 有 after 链则假定覆盖,精确跨文件判定属 build_dag(§3)。
  if doc.afters.length() == 0 {
    let all_writes : Array[String] = []
    for w in seg_writes {
      for t in w {
        if !dep_in(all_writes, t) {
          all_writes.push(t)
        }
      }
    }
    let reported : Array[String] = []
    let mut si = 0
    for reads in seg_reads {
      for t in reads {
        if !dep_in(all_writes, t) && !dep_in(reported, t) {
          reported.push(t)
          out.push(
            LintFinding(
              "W_UNCOVERED_DEP",
              "warning",
              doc.doc_segs[si].line,
              "table read but not covered by --@after chain: " + t,
            ),
          )
        }
      }
      si = si + 1
    }
  }
  out
}

///|
/// The identifier a loop body binds on each iteration: the paren canonical
/// form's loop variable (`--@loop months(m)` -> `m`), otherwise the loop name
/// the range form uses (`--@loop i in 1..9` -> `i`).
///
/// R259: `E_SAVE_LOOP_FIXED` must test the BINDING, not the loop name. The old
/// rule built `${<name>}`, so `--@loop months(m)` + `--@save out/m_${m}.parquet`
/// (correct: each iteration writes its own file) was rejected as an error,
/// while `${months}` (no per-iteration binding -> every iteration overwrites
/// the same file) sailed through. Same-name loops resolve to the first
/// declaration, matching `loop_mode_of` in core/render.
fn loop_binding_var(doc : @core.Document, name : String) -> String {
  for lp in doc.loops {
    if lp.name == name {
      if !lp.loop_var.is_empty() {
        return lp.loop_var
      }
      return lp.name
    }
  }
  name
}

///|
/// W7 rules (PLAN_DAG_MODES §5): `E_SQL_DUP` — duplicate `@sql` segment
/// names; `E_LOOP_LIMIT` — literal loop range exceeds the 5000-instance
/// dynamic cap; `E_PARALLEL_VAR` — `parallel_work_id` references an
/// undefined variable; `E_SAVE_NO_WRITE` — `@save` attached to a block
/// whose body has no write statement.
fn loop_save_findings(
  doc : @core.Document,
  rendered : String,
) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let named : Array[String] = []
  for seg in doc.doc_segs {
    if seg.kind == "sql" && !seg.name.is_empty() {
      if dep_in(named, seg.name) {
        out.push(
          LintFinding(
            "E_SQL_DUP",
            "error",
            seg.line,
            "duplicate @sql name: " + seg.name,
          ),
        )
      } else {
        named.push(seg.name)
      }
    }
  }
  for lp in doc.loops {
    // E_LOOP_LIMIT:字面量范围展开数 > 5000(§2.2 上限);>100 自动降级
    // dynamic 不报错(loops.mode 落库属后续切片)。
    // R242:旧实现用只收数字的 Int32 解析器,负下界(`-1..1000000`)直接
    // 跳过判定、溢出字面量(`0..4294967296`)回绕成 1 ⇒ 上限形同虚设。
    // 现按整数形状 + Int64 实例数判定;形状是整数但位数超 18 位时计数
    // 必然远超上限,同样报错。
    if @core.is_loop_bound_literal(lp.start) &&
      @core.is_loop_bound_literal(lp.end) {
      let over = match @core.loop_instance_count(lp.start, lp.end) {
        Some(c) => c > 5000L
        None => true
      }
      if over {
        out.push(
          LintFinding(
            "E_LOOP_LIMIT",
            "error",
            lp.line,
            "loop instances exceed the 5000 dynamic cap: " +
            lp.start +
            ".." +
            lp.end,
          ),
        )
      }
    }
    // E_PARALLEL_VAR:parallel_work_id 引用未定义变量(§2.2 / SYNTAX 错误码表)。
    // R275: 判据必须是**渲染真源**(`@core.render_sites`)而不是「整串恰好等于
    // ${X}」的字面形态。旧实现要求 `pw[0..2] == "${"` 且末字符是 `}`，于是拼接
    // 形态 `parallel_work_id="job-${nope}"`(常见写法：固定前缀 + 变量)整段不
    // 匹配判据 → **一个未定义引用静默通过**，而同一个名字写成 `${nope}` 才报
    // E_PARALLEL_VAR；调用方因此拿不到 §2.2 承诺的 error，串行钉定在渲染期才
    // 炸。render_sites 同时给出 escape-wins 口径(`$${nope}` 渲染后是字面量，
    // 不是引用，不得报错)与内嵌引用，与 each_subst_ref / 渲染守卫同源。
    // 日期表达式(`{run_date-1}`)仍归 W_DATE_WITHOUT_BIND 的 warning 口径，
    // 不在本 error 规则里判(避免把 advisory 升级成 error)。
    let reported : Array[String] = []
    for r in @core.render_sites(lp.parallel_work_id) {
      let ref_name = r.trim().to_owned()
      if !@core.is_ident(ref_name) || dep_in(reported, ref_name) {
        continue
      }
      let mut defined = false
      for (vn, _v) in doc.vars {
        if vn == ref_name {
          defined = true
        }
      }
      if !defined {
        reported.push(ref_name)
        out.push(
          LintFinding(
            "E_PARALLEL_VAR",
            "error",
            lp.line,
            "parallel_work_id references undefined variable: " + ref_name,
          ),
        )
      }
    }
  }
  // E_SAVE_NO_WRITE:@save 前置 block,块内无写表语句(§1.2)。
  let (_seg_reads, seg_writes) = seg_reads_writes(doc, rendered)
  let mut prev_end : Int32 = 0
  let mut idx = 0
  for seg in doc.doc_segs {
    if seg.kind == "block" {
      for sv in doc.saves {
        if sv.line > prev_end &&
          sv.line < seg.line &&
          seg_writes[idx].length() == 0 {
          out.push(
            LintFinding(
              "E_SAVE_NO_WRITE",
              "error",
              sv.line,
              "--@save attached to a block with no write statement: " + sv.path,
            ),
          )
        }
      }
    }
    // E_SAVE_LOOP_FIXED:loop 内 @save 路径不含循环变量(§2.3)——按
    // `${<绑定变量>}` 占位符引用判定,子串包含对单字母变量误放行(如 "fixed")。
    // R259: 绑定变量 = paren 款的 loop_var / range 款的 loop 名(旧实现恒取
    // loop 名,`--@loop months(m)` 下正确写法 `out/m_${m}.parquet` 反被报错)。
    // R278: `dir:` 形态的路径是**目录**，文件名由段名 + 迭代值自动生成，
    // 因此不该要求路径里出现循环变量；此时改判「能否在编译期枚举迭代值」——
    // dynamic loop 无法命名（CLI 侧 fail-closed E_SAVE_DIR_LOOP），在 lint 期
    // 就报出来，别让代码跑到写盘才炸。
    if seg.kind == "loop" && seg.name != "" {
      let dollar_i = 36
      let dollar = dollar_i.to_char().unwrap_or('$')
      let bound = loop_binding_var(doc, seg.name)
      let placeholder = dollar.to_string() + "{" + bound + "}"
      let mut loop_mode = ""
      for lp in doc.loops {
        if lp.name == seg.name {
          loop_mode = lp.mode
        }
      }
      for sv in doc.saves {
        if sv.line >= seg.line && sv.line <= seg.end_line {
          if sv.kind == "dir" {
            if loop_mode != "static" {
              out.push(
                LintFinding(
                  "E_SAVE_DIR_LOOP",
                  "error",
                  sv.line,
                  "save dir form inside dynamic loop `" +
                  seg.name +
                  "` has no compile-time iteration value; use the quoted full-path form with `" +
                  bound +
                  "` instead",
                ),
              )
            }
          } else if !sv.path.contains(placeholder) {
            out.push(
              LintFinding(
                "E_SAVE_LOOP_FIXED",
                "error",
                sv.line,
                "--@save inside loop `" +
                seg.name +
                "` must reference its iteration variable `" +
                bound +
                "` in the path: " +
                sv.path,
              ),
            )
          }
        }
      }
    }
    prev_end = seg.end_line
    idx = idx + 1
  }
  out
}

///|
/// Runs all lint rules with severity overrides (§5 lint config): findings
/// whose code appears in `severity` get the configured level and the
/// error/warning counters are recomputed. `lint()` is the default (no
/// overrides).
pub fn lint_with_severity(
  doc : @core.Document,
  rendered : String,
  severity : Array[(String, String)],
) -> LintReport {
  let report = lint(doc, rendered)
  if severity.length() == 0 {
    return report
  }
  let findings : Array[LintFinding] = []
  let mut errors = 0
  for f in report.findings {
    let mut level = f.level
    for pair in severity {
      if pair.0 == f.code {
        level = pair.1
      }
    }
    if level == "error" {
      errors = errors + 1
    }
    findings.push(LintFinding(f.code, level, f.line, f.message))
  }
  LintReport::LintReport(findings, errors, findings.length() - errors)
}
