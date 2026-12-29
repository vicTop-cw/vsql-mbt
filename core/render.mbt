// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: render (variable substitution + pass-through).

///|
/// Renders a scanned document into target SQL text.
///
/// - `Var` / `Save` segments are consumed (compiler directives); the
///   lines are removed from the output entirely.
/// - `Check` segments are emitted verbatim (pass-through rendering:
///   downstream runtimes still see the check comment).
/// - `Sql` segments are replaced by the fragment content (loaded via
///   `resolve_fragment`), with `${name}` substitution applied to it.
/// - `Raw` segments are emitted after `${name}` substitution (blank
///   lines and indentation preserved byte-for-byte).
///
/// `resolve_fragment` is the only IO escape hatch; core itself is pure.
/// Errors carry the 1-based line of the offending segment.

///|
/// Rendering strictness, selected per call layer (两阶段渲染):
/// upper layers pre-render leniently (unbound placeholders pass through),
/// the execution layer renders strictly (unbound = error).
#derive(Debug, Eq)
pub enum RenderMode {
  Lenient
  StrictExecute
}

///|
/// Convenience constructor for external callers/tests (strict execution
/// layer rendering).
pub fn strict_mode() -> RenderMode {
  StrictExecute
}

///|
/// Convenience constructor for external callers/tests (lenient upper-layer
/// rendering, the default).
pub fn lenient_mode() -> RenderMode {
  Lenient
}

///|
pub fn render(
  doc : Document,
  resolve_fragment : (String) -> Result[String, String],
  mode~ : RenderMode = Lenient,
  base~ : String? = None,
) -> Result[String, VsqlError] {
  render_doc_with(doc, doc.vars, resolve_fragment, mode~, base~)
}

///|
/// Render with explicit variable bindings (§13/W8): `run`-kind vars
/// carry executor-supplied values via `vars` — the build path never
/// evaluates (R1).
fn render_doc_with(
  doc : Document,
  vars : Array[(String, VarDef)],
  resolve_fragment : (String) -> Result[String, String],
  mode~ : RenderMode = Lenient,
  base~ : String? = None,
) -> Result[String, VsqlError] {
  // 渲染守卫(Clip --@render): 段级断言——每个声明了 render 的逻辑段,
  // 用该段行范围内的 refs 校验。守卫只加断言, 不改替换行为。
  for ds in doc.doc_segs {
    if ds.render_decl != "" {
      let refs = collect_refs_range(doc, ds.line, ds.end_line)
      match check_render_declaration(ds.render_decl, refs) {
        Err(e) => return Err(e)
        Ok(_) => ()
      }
    }
  }
  let parts : Array[String] = []
  for seg in doc.segments {
    match seg {
      Var(_, _, _, _) => ()
      Save(_, _, _) => ()
      Render(_, _, _) => ()
      LoopStart(_, _, _, _, raw) => parts.push(raw)
      LoopEnd(raw, _) => parts.push(raw)
      Check(_, _, raw) => parts.push(raw)
      After(_, _, raw) => parts.push(raw)
      BlockStart(_, _, raw) => parts.push(raw)
      BlockEnd(raw, _) => parts.push(raw)
      Transform(_, _, raw) => parts.push(raw)
      Sink(_, _, raw) => parts.push(raw)
      Dialect(_, _, raw) => parts.push(raw)
      Sql(_, _, raw) => parts.push(raw)
      Include(path, line, _) =>
        match resolve_fragment(path) {
          Err(msg) =>
            return Err(
              VsqlError("E_SQL_NO_FILE", line, "fragment not found: " + msg),
            )
          Ok(content) =>
            match
              substitute_vars(
                strip_trailing_newlines(content),
                vars,
                line,
                mode~,
                base~,
              ) {
              Err(e) => return Err(e)
              Ok(c) => parts.push(c)
            }
        }
      Raw(text, line) =>
        match substitute_vars(text, vars, line, mode~, base~) {
          Err(e) => return Err(e)
          Ok(c) => parts.push(c)
        }
    }
  }
  let body = join_by(parts, "\n")
  if doc.ends_with_newline && !body.has_suffix("\n") {
    Ok(body + "\n")
  } else {
    Ok(body)
  }
}

///|
/// Substitutes `${name}` occurrences in `text` using `vars`.
///
/// - `${name}` with a defined name -> replaced by its value.
/// - `${...}` with an invalid name -> `E_VAR_BAD_NAME`.
/// - `${name}` for an unbound name -> kept literal (passes through to
///   the executor; lint reports `W_VAR_UNBOUND`).
/// - A `$` not opening `${...}` and an unterminated `${` are kept
///   literal (pass-through principle).
/// - Escapes (§4 占位符转义, escape-wins): `$$` -> `$` (so `$${X}`
///   renders as the literal `${X}`), `{{X}}` -> `{X}`; unmatched `{{`
///   without a closing `}}` stays literal. Escape checks precede
///   substitution at every position.
pub fn substitute_vars(
  text : String,
  vars : Array[(String, VarDef)],
  line : Int32,
  mode~ : RenderMode = Lenient,
  base~ : String? = None,
) -> Result[String, VsqlError] {
  let sb = StringBuilder()
  let mut rest : StringView = text
  while rest.length() > 0 {
    match rest.find("$") {
      None => {
        match write_brace_escaped(sb, rest, mode~, base~, vars~, line~) {
          Err(e) => return Err(e)
          Ok(_) => ()
        }
        break
      }
      Some(p) => {
        match write_brace_escaped(sb, rest[0:p], mode~, base~, vars~, line~) {
          Err(e) => return Err(e)
          Ok(_) => ()
        }
        rest = rest[p:]
        // rest 以 `$` 开头:依次判 `$$`(转义)、`${`(替换)、裸 `$`(字面量)。
        if rest.length() >= 2 && rest[1:2].to_owned() == "$" {
          sb.write_string("$")
          rest = rest[2:]
          // escape-wins:`$$` 后紧跟的 {…} 原样输出,不参与日期/变量计算
          if rest.length() >= 2 && rest[0:1].to_owned() == "{" {
            match rest.find("}") {
              Some(j) => {
                sb.write_stringview(rest[0:j + 1])
                rest = rest[j + 1:]
              }
              None => {
                sb.write_stringview(rest)
                break
              }
            }
          }
        } else if rest.length() >= 2 && rest[1:2].to_owned() == "{" {
          let after = rest[2:]
          match after.find("}") {
            None => {
              sb.write_stringview(rest)
              break
            }
            Some(j) => {
              let name = after[0:j].to_owned()
              if find_var(vars, name) is Some(def) {
                // R237: kind=expr 变量（字符串函数调用）bind 期求值——
                // 不再用 contains("(") 判定（嵌套调用 upper(trim(...)) 会漏），
                // 直接尝试求值，失败回退透传（lenient）。
                let rendered_val = if def.kind == "expr" {
                  match eval_str_func_expr(def.value, vars) {
                    Ok(v) => v
                    Err(_) => def.value.to_string() // 求值失败回退透传
                  }
                } else {
                  def.value.to_string()
                }
                // 引用绑定(run_date <- run_date): 输出基准日——对齐 vools
                // formatEx 用 ctx 值计算 {run_date}; base 缺省时保留字面透传。
                if rendered_val == name && looks_like_date_expr(name) {
                  match base {
                    Some(b) => sb.write_string(b)
                    None => sb.write_stringview(def.value)
                  }
                } else {
                  sb.write_string(rendered_val)
                }
              } else if looks_like_date_expr(name) {
                // 日期表达式先于 is_ident(run_date-1 非标识符)。
                // strict 日期接管:run_date* 必须显式 run_date <- run_date。
                if mode is StrictExecute &&
                  date_expr_base_name(name) == "run_date" &&
                  find_var(vars, "run_date") is None {
                  return Err(
                    VsqlError(
                      "E_DATE_UNBOUND", line, "run_date* used without explicit binding; add `run_date <- run_date ;`",
                    ),
                  )
                }
                match eval_date_expr(name, base) {
                  Ok(v) => sb.write_string(v)
                  Err(MissingBase) =>
                    if mode is StrictExecute {
                      return Err(
                        VsqlError(
                          "E_DATE_UNBOUND",
                          line,
                          "date expression requires --date base: " + name,
                        ),
                      )
                    } else {
                      // lenient:原样保留,留给执行层渲染
                      write_placeholder(sb, name)
                    }
                  Err(InvalidExpr) =>
                    if mode is StrictExecute {
                      return Err(
                        VsqlError(
                          "E_DATE_EXPR",
                          line,
                          "invalid date expression: " + name,
                        ),
                      )
                    } else {
                      write_placeholder(sb, name)
                    }
                }
              } else if !is_ident(name) {
                return Err(
                  VsqlError(
                    "E_VAR_BAD_NAME",
                    line,
                    "invalid variable name in substitution: " + name,
                  ),
                )
              } else {
                // 未绑定变量:lenient 原样透传(双 ctx:base_ctx 归执行器);
                // strict 与 Clip MissingVar 对齐,报错禁止静默透传。
                if mode is StrictExecute {
                  return Err(
                    VsqlError(
                      "E_VAR_UNDEFINED",
                      line,
                      "variable " + name + " is not bound by any --@var",
                    ),
                  )
                }
                write_placeholder(sb, name)
              }
              rest = after[j + 1:]
            }
          }
        } else {
          sb.write_string("$")
          rest = rest[1:]
        }
      }
    }
  }
  Ok(sb.to_string())
}

///|
/// Writes `view` to `sb`, unescaping `{{...}}` -> `{...}` (§4 占位符
/// 转义); an unmatched `{{` or a missing closing `}}` stays literal.
/// Single `{...}` braces holding a date expression are evaluated per
/// `mode`/`base` (formatEx 兼容); other single braces stay literal.
/// Called on chunks that contain no `$`, so `${...}` substitution is
/// never affected.
fn write_brace_escaped(
  sb : StringBuilder,
  view : StringView,
  mode~ : RenderMode = Lenient,
  base~ : String? = None,
  vars~ : Array[(String, VarDef)] = [],
  line~ : Int32 = 0,
) -> Result[Unit, VsqlError] {
  let mut rest = view
  while rest.length() > 0 {
    match rest.find("{") {
      None => {
        sb.write_stringview(rest)
        break
      }
      Some(p) => {
        sb.write_stringview(rest[0:p])
        rest = rest[p:]
        // {{ ... }} 转义优先(§4):{{X}} -> {X},内部不做日期计算
        if rest.length() >= 2 && rest[1:2].to_owned() == "{" {
          match rest[2:].find("}}") {
            None => {
              sb.write_stringview(rest)
              break
            }
            Some(j) => {
              sb.write_string("{")
              sb.write_stringview(rest[2:2 + j])
              sb.write_string("}")
              rest = rest[2 + j + 2:]
            }
          }
        } else {
          // 单 { ... }:仅日期表达式按 mode 计算(formatEx 兼容),其余原样
          match rest.find("}") {
            None => {
              sb.write_stringview(rest)
              break
            }
            Some(j) => {
              let name = rest[1:j].to_owned()
              if is_date_expr(name) {
                if mode is StrictExecute &&
                  date_expr_base_name(name) == "run_date" &&
                  find_var(vars, "run_date") is None {
                  return Err(
                    VsqlError(
                      "E_DATE_UNBOUND", line, "run_date* used without explicit binding; add `run_date <- run_date ;`",
                    ),
                  )
                }
                match eval_date_expr(name, base) {
                  Ok(v) => {
                    sb.write_string(v)
                    rest = rest[j + 1:]
                  }
                  Err(MissingBase) =>
                    if mode is StrictExecute {
                      return Err(
                        VsqlError(
                          "E_DATE_UNBOUND",
                          line,
                          "date expression requires --date base: " + name,
                        ),
                      )
                    } else {
                      sb.write_stringview(rest[0:j + 1])
                      rest = rest[j + 1:]
                    }
                  Err(InvalidExpr) =>
                    if mode is StrictExecute {
                      return Err(
                        VsqlError(
                          "E_DATE_EXPR",
                          line,
                          "invalid date expression: " + name,
                        ),
                      )
                    } else {
                      sb.write_stringview(rest[0:j + 1])
                      rest = rest[j + 1:]
                    }
                }
              } else {
                sb.write_stringview(rest[0:j + 1])
                rest = rest[j + 1:]
              }
            }
          }
        }
      }
    }
  }
  Ok(())
}

///|
/// Renders only the pass-through lines without variable substitution.
///
/// Used by lint when the full render fails (e.g. an undefined variable):
/// consumed `Var` / `Save` lines are dropped, everything else — SQL,
/// `--@check` / `--@sql` / loop lines, comments — is kept verbatim.
pub fn pass_through_text(doc : Document) -> String {
  let parts : Array[String] = []
  for seg in doc.segments {
    match seg {
      Var(_, _, _, _) => ()
      Save(_, _, _) => ()
      Render(_, _, _) => ()
      Check(_, _, raw) => parts.push(raw)
      After(_, _, raw) => parts.push(raw)
      BlockStart(_, _, raw) => parts.push(raw)
      BlockEnd(raw, _) => parts.push(raw)
      LoopStart(_, _, _, _, raw) => parts.push(raw)
      LoopEnd(raw, _) => parts.push(raw)
      Sql(_, _, raw) => parts.push(raw)
      Include(_, _, raw) =>
        // pass-through 语义:逐字保真(lint 降级路径,无错误通道)。
        parts.push(raw)
      Transform(_, _, raw) => parts.push(raw)
      Sink(_, _, raw) => parts.push(raw)
      Dialect(_, _, raw) => parts.push(raw)
      Raw(text, _) => parts.push(text)
    }
  }
  let body = join_by(parts, "\n")
  if doc.ends_with_newline && !body.has_suffix("\n") {
    body + "\n"
  } else {
    body
  }
}

///|
/// Drops trailing newline characters (fragment inlining must not add
/// blank lines between segments).
fn strip_trailing_newlines(s : String) -> String {
  let mut t = s
  while t.has_suffix("\n") {
    t = t[0:t.length() - 1].to_owned()
  }
  t
}

///|
fn join_by(parts : Array[String], sep : String) -> String {
  let sb = StringBuilder()
  let mut first = true
  for p in parts {
    if !first {
      sb.write_stringview(sep)
    }
    sb.write_stringview(p)
    first = false
  }
  sb.to_string()
}

///|
/// Renders a single segment, appending to `parts`. `vars` carries the
/// effective variable bindings (doc vars plus an optional loop-variable
/// binding during static expansion).
fn render_seg_into(
  seg : Segment,
  doc : Document,
  resolve_fragment : (String) -> Result[String, String],
  extra_name : String,
  extra_value : String,
  parts : Array[String],
  mode~ : RenderMode = Lenient,
  base~ : String? = None,
) -> Result[Unit, VsqlError] {
  let vars : Array[(String, VarDef)] = []
  for v in doc.vars {
    vars.push(v)
  }
  if extra_name != "" {
    vars.push((extra_name, VarDef(extra_name, extra_value, 0)))
  }
  match seg {
    Var(_, _, _, _) => ()
    Save(_, _, _) => ()
    Render(_, _, _) => ()
    LoopStart(_, _, _, _, raw) => parts.push(raw)
    LoopEnd(raw, _) => parts.push(raw)
    Check(_, _, raw) => parts.push(raw)
    After(_, _, raw) => parts.push(raw)
    BlockStart(_, _, raw) => parts.push(raw)
    BlockEnd(raw, _) => parts.push(raw)
    Transform(_, _, raw) => parts.push(raw)
    Sink(_, _, raw) => parts.push(raw)
    Dialect(_, _, raw) => parts.push(raw)
    Sql(_, _, raw) => parts.push(raw)
    Include(path, line, _) =>
      match resolve_fragment(path) {
        Err(msg) =>
          return Err(
            VsqlError("E_SQL_NO_FILE", line, "fragment not found: " + msg),
          )
        Ok(content) =>
          match
            substitute_vars(
              strip_trailing_newlines(content),
              vars,
              line,
              mode~,
              base~,
            ) {
            Err(e) => return Err(e)
            Ok(c) => parts.push(c)
          }
      }
    Raw(text, line) =>
      match substitute_vars(text, vars, line, mode~, base~) {
        Err(e) => return Err(e)
        Ok(c) => parts.push(c)
      }
  }
  Ok(())
}

///|
/// Looks up the loop expansion mode by name (§2.2); a name without a
/// matching `LoopSpec` is treated as dynamic.
fn loop_mode_of(doc : Document, name : String) -> String {
  for lp in doc.loops {
    if lp.name == name {
      return lp.mode
    }
  }
  "dynamic"
}

///|
/// Render with static loop expansion (§2.2): `mode=static` loops
/// (literal range, ≤100) repeat their body once per iteration with the
/// loop variable bound (`${name}` -> iteration value); the `--@loop` /
/// `--@endloop` lines are dropped. `mode=dynamic` loops (non-literal or
/// >100 auto-downgrade) keep the current verbatim pass-through behavior,
/// including the `--@loop` / `--@endloop` lines. `render()` itself is
/// unchanged; the executor/dag layer opts into expansion explicitly.
pub fn expand_loops(
  doc : Document,
  resolve_fragment : (String) -> Result[String, String],
  mode~ : RenderMode = Lenient,
  base~ : String? = None,
) -> Result[String, VsqlError] {
  let parts : Array[String] = []
  let segs = doc.segments
  let mut i = 0
  while i < segs.length() {
    match segs[i] {
      LoopStart(name, _start, _end, line, _) => {
        // 配对 --@endloop(不允许嵌套,§C)。
        let mut j = i + 1
        let mut found = false
        while j < segs.length() {
          match segs[j] {
            LoopEnd(_, _) => {
              found = true
              break
            }
            _ => j = j + 1
          }
        }
        if !found {
          return Err(
            VsqlError(
              "E_LOOP_UNCLOSED", line, "loop is not closed with --@endloop",
            ),
          )
        }
        if loop_mode_of(doc, name) == "static" {
          // 静态展开:逐迭代绑定循环变量(声明序),头尾行丢弃。
          let mut k = 1
          let mut iterated = false
          for lp in doc.loops {
            if lp.name == name {
              match (parse_int_lit(lp.start), parse_int_lit(lp.end)) {
                (Some(sv), Some(ev)) => {
                  k = sv
                  while k <= ev {
                    let mut m = i + 1
                    while m < j {
                      // R258: 迭代体必须继承调用层的 mode/base。旧实现只传
                      // 前六个位置参数(默认值 Lenient/None),于是静态展开的
                      // 循环体里 `--date` 基准被丢弃(`{run_date}` 原样透传)、
                      // `--render-mode strict` 也不再报未绑定变量——同一份文件
                      // 的循环内/外渲染口径分叉。
                      match
                        render_seg_into(
                          segs[m],
                          doc,
                          resolve_fragment,
                          name,
                          k.to_string(),
                          parts,
                          mode~,
                          base~,
                        ) {
                        Err(e) => return Err(e)
                        Ok(_) => ()
                      }
                      m = m + 1
                    }
                    k = k + 1
                  }
                  iterated = true
                }
                _ => ()
              }
            }
          }
          if !iterated {
            // 非字面量却标 static:按 dynamic 透传兜底(不应发生)。
            let mut m = i
            while m <= j {
              match
                render_seg_into(
                  segs[m],
                  doc,
                  resolve_fragment,
                  "",
                  "",
                  parts,
                  mode~,
                  base~,
                ) {
                Err(e) => return Err(e)
                Ok(_) => ()
              }
              m = m + 1
            }
          }
        } else {
          // dynamic:verbatim 透传(--@loop 行与 body 原样)。
          let mut m = i
          while m <= j {
            match
              render_seg_into(
                segs[m],
                doc,
                resolve_fragment,
                "",
                "",
                parts,
                mode~,
                base~,
              ) {
              Err(e) => return Err(e)
              Ok(_) => ()
            }
            m = m + 1
          }
        }
        i = j + 1
      }
      _ => {
        match
          render_seg_into(
            segs[i],
            doc,
            resolve_fragment,
            "",
            "",
            parts,
            mode~,
            base~,
          ) {
          Err(e) => return Err(e)
          Ok(_) => ()
        }
        i = i + 1
      }
    }
  }
  let body = join_by(parts, "\n")
  if doc.ends_with_newline && !body.has_suffix("\n") {
    Ok(body + "\n")
  } else {
    Ok(body)
  }
}

///|
/// R278: `dir:` 形态的 `--@save` 需要「每段一个文件」——本函数把文档渲染成
/// `(文件名主干, 渲染结果)` 数组，供 CLI 落盘。命名口径（SYNTAX §4.7）：
///
/// - 普通逻辑段（`--@sql <名>` / `--@block <名>` / 裸 SQL）：`<段名>.sql`，
///   无名段用 `seg<doc_seg 序号>`；
/// - 静态展开的 `@loop`：每迭代一个文件 `<循环名>_<循环变量>=<值>.sql`。
///
/// `mode=dynamic` 的 loop（非字面量区间或 >100）无法在编译期枚举迭代值，
/// 故 fail-closed 报 `E_SAVE_DIR_LOOP`——不猜一个名字出来（猜出来的名字
/// 会被下一次迭代覆盖，正是 `dir:` 要防的事）。循环内想按迭代落盘请用
/// 引号全路径形态 `--@save 'out/m_${m}.sql'`（lint 已有 E_SAVE_LOOP_FIXED 守护）。
pub fn render_segments_named(
  doc : Document,
  resolve_fragment : (String) -> Result[String, String],
  mode~ : RenderMode = Lenient,
  base~ : String? = None,
) -> Result[Array[(String, String)], VsqlError] {
  let out : Array[(String, String)] = []
  let all = doc.segments
  let mut si = 0
  for ds in doc.doc_segs {
    // 段归组：段内所有行 <= 该 doc_seg 的 end_line 即属于它（注解行在
    // body 之前，行号也落在同一区间内，故 `--@include` 等不会漏到别段）。
    let group : Array[Segment] = []
    while si < all.length() && seg_line_of(all[si]) <= ds.end_line {
      group.push(all[si])
      si = si + 1
    }
    if ds.kind == "loop" {
      if loop_mode_of(doc, ds.name) != "static" {
        return Err(
          VsqlError(
            "E_SAVE_DIR_LOOP",
            ds.line,
            "save dir form inside dynamic loop `" +
            ds.name +
            "` has no compile-time iteration value; use the quoted full-path form with the loop variable instead",
          ),
        )
      }
      let mut start = ""
      let mut end = ""
      let mut bound = ds.name
      for lp in doc.loops {
        if lp.name == ds.name {
          start = lp.start
          end = lp.end
          if !lp.loop_var.is_empty() {
            bound = lp.loop_var
          }
        }
      }
      match (parse_int_lit(start), parse_int_lit(end)) {
        (Some(sv), Some(ev)) => {
          let mut k = sv
          while k <= ev {
            let parts : Array[String] = []
            for seg in group {
              match seg {
                LoopStart(_, _, _, _, _) => ()
                LoopEnd(_, _) => ()
                _ =>
                  match
                    render_seg_into(
                      seg,
                      doc,
                      resolve_fragment,
                      bound,
                      k.to_string(),
                      parts,
                      mode~,
                      base~,
                    ) {
                    Err(e) => return Err(e)
                    Ok(_) => ()
                  }
              }
            }
            let name = if bound == ds.name {
              ds.name + "=" + k.to_string()
            } else {
              ds.name + "_" + bound + "=" + k.to_string()
            }
            out.push((name, join_by(parts, "\n")))
            k = k + 1
          }
        }
        _ =>
          return Err(
            VsqlError(
              "E_SAVE_DIR_LOOP",
              ds.line,
              "save dir form inside loop `" +
              ds.name +
              "` needs a literal iteration range to name the files",
            ),
          )
      }
    } else {
      let parts : Array[String] = []
      for seg in group {
        match
          render_seg_into(
            seg,
            doc,
            resolve_fragment,
            "",
            "",
            parts,
            mode~,
            base~,
          ) {
          Err(e) => return Err(e)
          Ok(_) => ()
        }
      }
      let name = if ds.name.is_empty() {
        "seg" + ds.idx.to_string()
      } else {
        ds.name
      }
      out.push((name, join_by(parts, "\n")))
    }
  }
  Ok(out)
}

///|
/// R278: the source line a segment was scanned from (used to bucket segments
/// into `doc_segs` for `dir:` saves).
fn seg_line_of(seg : Segment) -> Int32 {
  match seg {
    Var(_, _, line, _) => line
    Check(_, line, _) => line
    Sql(_, line, _) => line
    Include(_, line, _) => line
    Save(_, line, _) => line
    LoopStart(_, _, _, line, _) => line
    LoopEnd(_, line) => line
    Raw(_, line) => line
    After(_, line, _) => line
    BlockStart(_, line, _) => line
    BlockEnd(_, line) => line
    Transform(_, line, _) => line
    Sink(_, line, _) => line
    Dialect(_, line, _) => line
    Render(_, line, _) => line
  }
}

///|
/// Render with `@run` evaluation (§13, W8): run-kind vars get their
/// values via the `run_eval` callback supplied by the executor (embedded
/// sqlite; the §2.2 whitelist is enforced by the callback side). The
/// build path (`render`) never evaluates — R1. Non-run vars behave
/// exactly like `render`.
pub fn render_run(
  doc : Document,
  resolve_fragment : (String) -> Result[String, String],
  run_eval : (VarDef) -> Result[String, VsqlError],
  mode~ : RenderMode = Lenient,
  base~ : String? = None,
) -> Result[String, VsqlError] {
  let vars : Array[(String, VarDef)] = []
  for (name, v) in doc.vars {
    if v.kind == "run" {
      match run_eval(v) {
        Err(e) => return Err(e)
        Ok(value) => vars.push((name, VarDef(name, value, v.line)))
      }
    } else {
      vars.push((name, v))
    }
  }
  render_doc_with(doc, vars, resolve_fragment, mode~, base~)
}

///|
/// Run-value whitelist (§2.2 取值规则): a `@run` query must be a single
/// read-only statement — its **first token** is `SELECT` or `WITH`
/// (case-insensitive) and it is one statement (`;` inside data regions does
/// not split).
///
/// R274: two defects closed here.
/// (a) the check used to look at the raw text's prefix, so a perfectly legal
/// read statement that opens with a comment (`/* nightly */ SELECT 1`) was
/// rejected — the same "comments are not code" rule that `deps`/`run_query_
/// allowed`'s statement counter already follow (R271/BUG-104 family);
/// (b) it was a bare prefix test, so `selectx 1` passed the whitelist and only
/// failed later inside sqlite — judge a **word** (`SELECT` followed by a
/// non-identifier char), not a prefix.
/// Enforced by the executor side of `render_run` before hitting sqlite
/// (`adapters/cli/sqlite_ffi.native.mbt::sqlite_eval`).

///|
/// `$` 字符(Int 36 转 Char, 避开 JS 后端对 "${" 字面量的模板插值误解析)。
fn dollar_char() -> Char {
  let c = 36
  c.to_char().unwrap_or('$')
}

///|
/// 占位符回写: "${" + name + "}"(lenient 透传/日期表达式 lenient 保留)。
/// 用 Int→Char 构造 "$", 不写字面量 "${"(JS 后端会误解析为模板插值)。
fn write_placeholder(sb : StringBuilder, name : String) -> Unit {
  sb.write_char(dollar_char())
  sb.write_string("{")
  sb.write_string(name)
  sb.write_string("}")
}

///|
pub fn run_query_allowed(sql : String) -> Bool {
  let t = sql.trim().to_owned()
  // R271: 分号判定必须走**数据区间**裁定(§AB/§AC 的同一条教训): 旧实现用
  // `t.contains(";")`, 于是字符串字面量/注释里的分号也把合法单句判成多句 ——
  // `SELECT ';' AS sep`、`SELECT 1 -- a; b` 一律被拒(合法 @run 取不到值)。
  // 现在用 `split_statements`(唯一真源: 引号/注释/美元引用/反引号内的 `;` 不
  // 切分)数语句块, 并忽略**只有注释**的尾块(`SELECT 1; -- done` 仍是一句)。
  let mut count : Int32 = 0
  for s in split_statements(t) {
    let mut st = SqlScanState::initial()
    let code = StringBuilder()
    for line in s.split("\n") {
      let (c, next) = scan_sql_line(line.to_owned(), st)
      st = next
      code.write_string(c)
    }
    if !code.to_string().trim().is_empty() {
      count = count + 1
    }
  }
  if count != 1 {
    return false
  }
  // R274: 首词判定落在**代码区间**且要求词边界 —— 前导注释/空白不是代码,
  // `selectx` 不是 SELECT(旧实现按原始文本前缀判, 两条都判错)。
  starts_with_word_after_comments(t, "select") ||
  starts_with_word_after_comments(t, "with")
}

///|
/// R274: true when the first **code** token of `sql` is `word` (ASCII
/// case-insensitive) followed by a non-identifier char. Leading whitespace and
/// leading `--` / `/* */` comments are skipped (they are data, not structure);
/// an unterminated block comment leaves no code at all.
fn starts_with_word_after_comments(sql : String, word : String) -> Bool {
  let n = sql.length()
  let mut i = 0
  let mut progressed = true
  while progressed {
    progressed = false
    while i < n {
      let c = sql[i].to_int()
      if c == 32 || c == 9 || c == 10 || c == 13 {
        i = i + 1
        progressed = true
      } else {
        break
      }
    }
    if i + 1 < n && sql[i].to_int() == 45 && sql[i + 1].to_int() == 45 {
      // `--` line comment: runs to (not including) the newline.
      while i < n && sql[i].to_int() != 10 {
        i = i + 1
      }
      progressed = true
    } else if i + 1 < n && sql[i].to_int() == 47 && sql[i + 1].to_int() == 42 {
      // `/* ... */` block comment: skip through the closing `*/`.
      let mut j = i + 2
      let mut closed = false
      while j + 1 < n {
        if sql[j].to_int() == 42 && sql[j + 1].to_int() == 47 {
          j = j + 2
          closed = true
          break
        }
        j = j + 1
      }
      if !closed {
        return false
      }
      i = j
      progressed = true
    }
  }
  let wl = word.length()
  if i + wl > n {
    return false
  }
  if !starts_with_ci(sql[i:n].to_owned(), word) {
    return false
  }
  let k = i + wl
  if k >= n {
    return true
  }
  // Word boundary: `selectx` / `withhold` are not the keywords.
  let b = sql[k].to_int()
  let is_ident = b == 95 ||
    (b >= 48 && b <= 57) ||
    (b >= 65 && b <= 90) ||
    (b >= 97 && b <= 122)
  !is_ident
}

///|
/// ASCII case-insensitive prefix test.
fn starts_with_ci(s : String, prefix : String) -> Bool {
  if s.length() < prefix.length() {
    return false
  }
  let mut i = 0
  while i < prefix.length() {
    let c = s[i].to_int()
    let p = prefix[i].to_int()
    let cl = if c >= 0x41 && c <= 0x5A { c + 0x20 } else { c }
    let pl = if p >= 0x41 && p <= 0x5A { p + 0x20 } else { p }
    if cl != pl {
      return false
    }
    i = i + 1
  }
  true
}
