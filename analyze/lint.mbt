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
  // NOTE (T0r2.2): `var_line_findings` (W_VAR_LINE_DEPRECATED) is implemented
  // but intentionally NOT wired in yet — the 71 existing golden fixtures still
  // use the line form, so wiring it now would turn every lint/preflight
  // expectation red. It is enabled together with the fixture migration leaf.
  let _ = var_line_findings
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
/// `${name}` references on rendered lines that no `--@var` defines.
fn var_findings(doc : @core.Document) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  for seg in doc.segments {
    let (text, line) = match seg {
      @core.Raw(t, l) => (t, l)
      @core.Check(_spec, l, t) => (t, l)
      @core.LoopStart(_n, _s, _e, l, t) => (t, l)
      @core.LoopEnd(t, l) => (t, l)
      _ => continue
    }
    let _ = text
    let _ = line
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
fn dangerous_findings(rendered : String) -> Array[LintFinding] {
  let out : Array[LintFinding] = []
  let lines = split_sql_lines(rendered)
  for l in lines {
    if line_has_word(l.text, "DROP") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: DROP at line " + l.line.to_string(),
        ),
      )
    }
    if line_has_word(l.text, "TRUNCATE") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: TRUNCATE at line " + l.line.to_string(),
        ),
      )
    }
    if line_has_word(l.text, "DELETE") {
      out.push(
        LintFinding(
          "W_DANGEROUS",
          "warning",
          l.line,
          "dangerous statement: DELETE at line " + l.line.to_string(),
        ),
      )
    }
    if line_has_word(l.text, "ALTER") {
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
  let none = v0 && v1 && v2 && v3 && v4 && v5 && v6 && v7 && v8
  if !none {
    return out
  }
  let lines = split_sql_lines(rendered)
  let mut has_sql = false
  for l in lines {
    if line_has_word(l.text, "SELECT") {
      has_sql = true
    }
    if line_has_word(l.text, "INSERT") {
      has_sql = true
    }
    if line_has_word(l.text, "CREATE") {
      has_sql = true
    }
    if line_has_word(l.text, "WITH") {
      has_sql = true
    }
  }
  if has_sql {
    out.push(
      LintFinding(
        "W_MISSING_ANNOTATION", "warning", 1, "no vsql annotations (--@var/--@check/--@sql/--@save/--@loop) found; the document is treated as plain SQL",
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
      // 只提取标识符形态的 {X}(数字/引号字面量不算)
      if @core.is_ident(name) {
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
/// Per-segment read/write table sets, attributed by the `DocSeg.stmts`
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
    while c < seg.stmts && cursor < deps.statements.length() {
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
    match (int_of(lp.start), int_of(lp.end)) {
      (Some(sv), Some(ev)) =>
        if ev - sv + 1 > 5000 {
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
      _ => ()
    }
    // E_PARALLEL_VAR:parallel_work_id 引用未定义变量(§2.2)。
    let pw = lp.parallel_work_id
    let c_dollar_i = 36
    let c_lbrace_i = 0x7B
    let c_rbrace_i = 0x7D
    let c_dollar = c_dollar_i.to_char().unwrap()
    let c_lbrace = c_lbrace_i.to_char().unwrap()
    let c_rbrace = c_rbrace_i.to_char().unwrap()
    if pw.length() >= 3 && pw[0].to_int() == c_dollar.to_int() && pw[1].to_int() == c_lbrace.to_int() && pw[pw.length() - 1].to_int() == c_rbrace.to_int() {
      let ref_name = pw[2:pw.length() - 1].trim().to_owned()
      let mut defined = false
      for (vn, _v) in doc.vars {
        if vn == ref_name {
          defined = true
        }
      }
      if !defined {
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
    // `${name}` 占位符引用判定,子串包含对单字母变量误放行(如 "fixed")。
    if seg.kind == "loop" && seg.name != "" {
      let dollar_i = 36
      let dollar = dollar_i.to_char().unwrap()
      let placeholder = dollar.to_string() + "{" + seg.name + "}"
      for sv in doc.saves {
        if sv.line >= seg.line &&
          sv.line <= seg.end_line &&
          !sv.path.contains(placeholder) {
          out.push(
            LintFinding(
              "E_SAVE_LOOP_FIXED",
              "error",
              sv.line,
              "--@save inside loop `" +
              seg.name +
              "` must reference the loop variable in its path: " +
              sv.path,
            ),
          )
        }
      }
    }
    prev_end = seg.end_line
    idx = idx + 1
  }
  out
}

///|
/// Parses a non-negative decimal integer literal; `None` otherwise.
fn int_of(s : String) -> Int32? {
  if s.is_empty() {
    return None
  }
  let mut n = 0
  let mut i = 0
  while i < s.length() {
    let c = s[i].to_int()
    if c < 0x30 || c > 0x39 {
      return None
    }
    n = n * 10 + (c - 0x30)
    i = i + 1
  }
  Some(n)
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
