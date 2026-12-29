// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: line-level annotation scanner.

///|
/// Scans annotated SQL text into a line-level document.
///
/// Recognized annotations (after optional leading whitespace):
/// - `--@var <name> <value>` — variable definition
/// - `--@check <spec>`       — check spec (pass-through rendered);
///                             bare `--@check` is the default depgate
/// - `--@depgate [<spec>]`   — dependency gate (= `--@check dep <spec>`)
/// - `--@resgate [<spec>]`   — result gate    (= `--@check result <spec>`)
/// - `--@sql <name>`         — segment name (unique in file, not a path)
/// - `--@include <path>`     — inline SQL fragment (relative to template)
/// - `--@loop ...`           — single-level loop, closed by `--@endloop` or `--}`
/// - `--@save <path>`        — save rendered output to path
///
/// Everything else — SQL, comments, blank lines, unknown `--@x` —
/// becomes a `Raw` pass-through segment, kept verbatim. Scanning is
/// pure text processing: no IO, no execution.

///|
pub fn scan(text : String) -> Result[Document, VsqlError] {
  let text = normalize_source(text)
  let ends_nl = text.has_suffix("\n")
  let mut lines : Array[String] = []
  for v in text.split("\n") {
    lines.push(v.to_owned())
  }
  // A trailing newline produces one extra empty element; drop it so the
  // line numbers match what a human sees.
  if ends_nl && lines.length() > 0 && lines[lines.length() - 1].is_empty() {
    let dropped : Array[String] = []
    let mut k : Int32 = 0
    while k < lines.length() - 1 {
      dropped.push(lines[k])
      k = k + 1
    }
    lines = dropped
  }

  let segments : Array[Segment] = []
  let vars : Array[(String, VarDef)] = []
  let checks : Array[CheckSpec] = []
  let includes : Array[SqlInclude] = []
  let saves : Array[SaveSpec] = []
  let loops : Array[LoopSpec] = []
  let afters : Array[AfterDep] = []
  let transforms : Array[TransformSpec] = []
  let sinks : Array[SinkSpec] = []
  let dialects : Array[String] = []
  let renders : Array[String] = []
  let var_line_deprecated : Array[Int32] = []
  // `--@block` state (single level; nesting is rejected).
  let mut block_open : Bool = false
  let mut block_line : Int32 = 0
  let mut var_block_seen : Bool = false
  // Lines already consumed by a multi-line `--@var { … --}` block: the outer
  // loop is a `for` over all lines, so it must skip them explicitly (their
  // text is variable definitions, NOT SQL, and the terminator is already
  // handled by the block scanner).
  let mut skip_until : Int32 = 0

  let mut i : Int32 = 0
  let open_stack : Array[Int32] = []
  for line in lines {
    let line_no : Int32 = i + 1
    if line_no <= skip_until {
      i = i + 1
      continue
    }
    let trimmed = line.trim().to_owned()
    if is_annotation(trimmed, "--@block") {
      // W6: atomic multi-statement block `--@block <name> { … --}`.
      // Rules: name required; no nesting; not inside a loop body; the body
      // must not contain `--@loop`.
      let rest = trimmed[8:].trim().to_owned()
      match rest.find("{") {
        None =>
          return Err(
            VsqlError(
              "E_BLOCK_SYNTAX", line_no, "--@block requires `<name> { ... --}`",
            ),
          )
        Some(brace) => {
          let name = rest[0:brace].trim().to_owned()
          if name.is_empty() {
            return Err(
              VsqlError("E_BLOCK_NAME", line_no, "--@block requires a name"),
            )
          }
          if !is_ident(name) {
            return Err(
              VsqlError("E_BLOCK_NAME", line_no, "invalid block name: " + name),
            )
          }
          if block_open {
            return Err(
              VsqlError(
                "E_BLOCK_NESTED",
                line_no,
                "--@block cannot nest (previous block opened at line " +
                block_line.to_string() +
                ")",
              ),
            )
          }
          if open_stack.length() > 0 {
            return Err(
              VsqlError(
                "E_BLOCK_IN_LOOP", line_no, "--@block is not allowed inside a loop body",
              ),
            )
          }
          if trimmed.has_suffix("--}") {
            // Inline form: `--@block name { stmt; stmt --}`.
            //
            // R254: `brace` indexes `rest` (= `trimmed[8:]`), so the body must
            // be sliced from `rest` too. Slicing `trimmed` at `brace + 1`
            // dropped the 8-char `--@block` prefix and rendered garbage
            // (`lock b1 { SET x = 1;`) as SQL — plan got 3 ghost statements
            // and a duplicated source line. The region is also normalized to
            // header / body / `--}` so render emits each piece once.
            let body = rest[brace + 1:rest.length() - 3].trim().to_owned()
            let header = match line.find("{") {
              Some(p) => line[0:p + 1].to_owned()
              None => trimmed[0:8 + brace + 1].to_owned()
            }
            segments.push(BlockStart(name, line_no, header))
            if !body.is_empty() {
              segments.push(Raw(body, line_no))
            }
            segments.push(BlockEnd("--}", line_no))
          } else {
            segments.push(BlockStart(name, line_no, line))
            block_open = true
            block_line = line_no
          }
        }
      }
    } else if is_annotation(trimmed, "--@loop") ||
      trimmed.has_prefix("--@loop(") {
      if block_open {
        return Err(
          VsqlError(
            "E_BLOCK_LOOP",
            line_no,
            "--@loop is not allowed inside --@block (opened at line " +
            block_line.to_string() +
            ")",
          ),
        )
      }
      // R254: inline body form `--@loop … { stmt; … --}`. Without this the
      // body was folded into `end` (`2 { SELECT …; --}`) — a literal range
      // was misread as non-literal (mode=dynamic), `end_line` stayed -1, and
      // the loop never got a loop segment at all. Mirror the inline
      // `--@block` normalization: header / body / `--}`, one node.
      let mut inline_body = ""
      let mut header = trimmed
      if trimmed.has_suffix("--}") {
        // R270: the body brace must be found OUTSIDE the quoted separator.
        // `trimmed.find("{")` hit a `{` inside `<sep>` (`--@loop l(x, '{') { … --}`)
        // and sliced the header there; the header then lost its `)` and the
        // whole line died as E_LOOP_SYNTAX for a legal inline loop.
        let bp = find_unquoted_char(trimmed, 0x7B)
        if bp >= 0 {
          inline_body = trimmed[bp + 1:trimmed.length() - 3].trim().to_owned()
          header = trimmed[0:bp + 1].to_owned()
        }
      }
      let inline_loop = header.length() < trimmed.length()
      let rest_raw = header[7:].trim().to_owned()
      // v2 块式头部（`--@loop ... {`，由统一的 `--}` 收尾）里的 `{` 只是
      // 块开启符，不属于范围/参数文本——先剥掉，否则 `1..2 {` 会被当成
      // 非字面量 end 而误降级为 dynamic（`--expand-loops` 因此失效）。
      let rest = if rest_raw.has_suffix("{") {
        rest_raw[0:rest_raw.length() - 1].trim().to_owned()
      } else {
        rest_raw
      }
      // 形态分流(§F5):含 "(" → paren canonical(三方规范);否则 range(mbt 私有扩展)。
      if rest.contains("(") {
        // paren canonical 形态:--@loop [名](<var>[, '<sep>']) [parallel_work_id="X"]
        let p = match rest.find("(") {
          Some(p) => p
          None =>
            return Err(
              VsqlError(
                "E_LOOP_SYNTAX", line_no, "loop syntax: `--@loop <name>(<var>[, '<sep>'])` or `--@loop <name> in <start>..<end>`",
              ),
            )
        }
        let name = rest[0:p].trim().to_owned()
        let after = rest[p + 1:]
        // R268: the closing `)` must be found OUTSIDE the quoted separator.
        // `after.find(")")` closed the head at a `)` inside the separator, so
        // `--@loop l(x, ')')` (a legal `<sep>` shape) died as E_LOOP_SYNTAX.
        let close = find_close_paren(after[:], 0)
        if close < 0 {
          return Err(
            VsqlError(
              "E_LOOP_SYNTAX", line_no, "loop syntax: `--@loop <name>(<var>[, '<sep>'])` or `--@loop <name> in <start>..<end>`",
            ),
          )
        }
        let inner = after[0:close].to_owned()
        let tail = after[close + 1:].trim().to_owned()
        let (var_part, sep_part) = split_once_str(inner, ",")
        let var_name = var_part.trim().to_owned()
        if !is_ident(var_name) {
          return Err(
            VsqlError(
              "E_LOOP_NAME",
              line_no,
              "invalid loop variable: " + var_name,
            ),
          )
        }
        let mut sep = ","
        let sp = sep_part.trim().to_owned()
        if sp != "" {
          if sp.length() >= 2 && sp.has_prefix("'") && sp.has_suffix("'") {
            // R268: `''` inside the separator is one quote (same rule every
            // other single-quoted literal in this repo follows).
            sep = unquote_single(sp[1:sp.length() - 1].to_owned())
          } else {
            return Err(
              VsqlError(
                "E_LOOP_SYNTAX", line_no, "loop separator must be quoted: '<sep>'",
              ),
            )
          }
        }
        let mut pwid = ""
        if tail != "" {
          pwid = match parse_loop_tail_param(tail, line_no) {
            Ok(v) => v
            Err(e) => return Err(e)
          }
        }
        // 名可省 → loopN(loopN 计数取当前 loop 序)。
        let final_name = if name.is_empty() {
          "loop" + (loops.length() + 1).to_string()
        } else {
          name
        }
        if !is_ident(final_name) {
          return Err(
            VsqlError(
              "E_LOOP_NAME",
              line_no,
              "invalid loop name: " + final_name,
            ),
          )
        }
        if open_stack.length() > 0 {
          return Err(
            VsqlError(
              "E_LOOP_NESTED",
              line_no,
              "--@loop cannot nest (previous loop opened at line " +
              loops[open_stack[open_stack.length() - 1]].line.to_string() +
              ")",
            ),
          )
        }
        if !inline_loop {
          open_stack.push(loops.length())
        }
        // paren 款无字面量范围 → mode=dynamic(§2.2)。
        loops.push(
          LoopSpec(
            final_name,
            "",
            "",
            line_no,
            if inline_loop {
              line_no
            } else {
              -1
            },
            pwid,
            "dynamic",
            var_name,
            sep,
          ),
        )
        if inline_loop {
          segments.push(LoopStart(final_name, "", "", line_no, header))
          if !inline_body.is_empty() {
            segments.push(Raw(inline_body, line_no))
          }
          segments.push(LoopEnd("--}", line_no))
        } else {
          segments.push(LoopStart(final_name, "", "", line_no, line))
        }
      } else {
        // range 形态:mbt 私有扩展(非三方规范,§4 速查)。
        let (name, range_full) = split_once_str(rest, " in ")
        // 段尾参数(可省;未知参数 → E_LOOP_PARAM)。两种写法都收:
        // `parallel_work_id="X"`(SYNTAX 4.2 canonical)与 `[parallel_work_id="X"]`
        // (R264 之前唯一被接受的形态,金样 319/320 仍用它)。
        //
        // R264: 旧实现只在 `" ["` 处切参数,于是裸写的
        // `--@loop r1 in 1..2 parallel_work_id="w2" {` 被整段吞进 `end`
        // (plan 里 `end` = `2 parallel_work_id="w2"`、mode 从 static 静默
        // 降成 dynamic、pwid 丢失,rc=0 无任何诊断)。现在先按首个空白切出
        // 参数段,再交给同一个尾部参数解析器——范围里多出来的东西一律报错。
        let mut pwid = ""
        let (range, params) = split_first_ws(range_full)
        let pt = params.trim().to_owned()
        if pt != "" {
          pwid = match parse_loop_tail_param(pt, line_no) {
            Ok(v) => v
            Err(e) => return Err(e)
          }
        }
        let (start, end) = split_once_str(range, "..")
        if name.is_empty() || range.is_empty() {
          return Err(
            VsqlError(
              "E_LOOP_SYNTAX", line_no, "loop syntax: `--@loop <name>(<var>[, '<sep>'])` or `--@loop <name> in <start>..<end>`",
            ),
          )
        }
        if !is_ident(name) {
          return Err(
            VsqlError("E_LOOP_NAME", line_no, "invalid loop name: " + name),
          )
        }
        if start.is_empty() || end.is_empty() {
          return Err(
            VsqlError(
              "E_LOOP_RANGE",
              line_no,
              "loop range must be `<start>..<end>`: " + range,
            ),
          )
        }
        if open_stack.length() > 0 {
          return Err(
            VsqlError(
              "E_LOOP_NESTED",
              line_no,
              "--@loop cannot nest (previous loop opened at line " +
              loops[open_stack[open_stack.length() - 1]].line.to_string() +
              ")",
            ),
          )
        }
        if !inline_loop {
          open_stack.push(loops.length())
        }
        loops.push(
          LoopSpec(
            name,
            start,
            end,
            line_no,
            if inline_loop {
              line_no
            } else {
              -1
            },
            pwid,
            loop_mode(start, end),
            "",
            "",
          ),
        )
        if inline_loop {
          segments.push(LoopStart(name, start, end, line_no, header))
          if !inline_body.is_empty() {
            segments.push(Raw(inline_body, line_no))
          }
          segments.push(LoopEnd("--}", line_no))
        } else {
          segments.push(LoopStart(name, start, end, line_no, line))
        }
      }
    } else if is_annotation(trimmed, "--@endloop") {
      if open_stack.length() > 0 {
        let idx : Int32 = open_stack[open_stack.length() - 1]
        let _ = open_stack.pop()
        let l = loops[idx]
        loops[idx] = LoopSpec(
          l.name,
          l.start,
          l.end,
          l.line,
          line_no,
          l.parallel_work_id,
          l.mode,
          l.loop_var,
          l.sep,
        )
      }
      segments.push(LoopEnd(line, line_no))
    } else if is_annotation(trimmed, "--@var") {
      let rest = trimmed[6:].trim().to_owned()
      if rest.has_prefix("{") {
        // v2 block form (T0r2.2): `--@var { … --}`, at most one, at the top.
        if has_non_var_segment(segments) {
          return Err(
            VsqlError(
              "E_VAR_POS", line_no, "--@var block must appear before any SQL / annotation",
            ),
          )
        }
        if var_block_seen {
          return Err(
            VsqlError("E_VAR_DUP", line_no, "at most one --@var block per file"),
          )
        }
        var_block_seen = true
        let mut j = i + 1
        let mut closed : Bool = false
        if trimmed.has_suffix("--}") {
          // inline form: `--@var { NAME <- 'x' --}`
          let brace = rest.find("{")
          match brace {
            Some(b) => {
              let body = rest[b + 1:rest.length() - 3].trim().to_owned()
              match apply_var_entries(body, line_no, vars, segments) {
                Err(e) => return Err(e)
                Ok(_) => ()
              }
            }
            None => ()
          }
          closed = true
        } else {
          // R263: the opener line may already carry entries (`--@var { x <- 'a' ;`
          // with `--}` on a later line). Those used to be dropped silently: the
          // block scan started at the NEXT line, so the opener-line body vanished,
          // the variable stayed unbound, and in lenient mode every `${x}` passed
          // through unrendered with exit 0 — the fake-green class this round
          // closes elsewhere (R247/R260/R262). Only the text after `{` is taken;
          // an opener with nothing after the brace is a no-op.
          match rest.find("{") {
            Some(b) => {
              let head = rest[b + 1:rest.length()].trim().to_owned()
              if !head.is_empty() {
                match apply_var_entries(head, line_no, vars, segments) {
                  Err(e) => return Err(e)
                  Ok(_) => ()
                }
              }
            }
            None => ()
          }
          while j < lines.length() {
            let raw_j = lines[j]
            let t = raw_j.trim().to_owned()
            let ln_j : Int32 = j + 1
            if t.has_suffix("--}") {
              let body = t[0:t.length() - 3].trim().to_owned()
              if !body.is_empty() {
                match apply_var_entries(body, ln_j, vars, segments) {
                  Err(e) => return Err(e)
                  Ok(_) => ()
                }
              }
              closed = true
              j = j + 1
              break
            }
            if !t.is_empty() {
              match apply_var_entries(t, ln_j, vars, segments) {
                Err(e) => return Err(e)
                Ok(_) => ()
              }
            }
            j = j + 1
          }
        }
        if !closed {
          return Err(
            VsqlError(
              "E_VAR_BLOCK_UNCLOSED", line_no, "--@var { is never closed with `--}`",
            ),
          )
        }
        // Lines [start+1 .. j] were consumed by the block scanner; the outer
        // `for` still walks them, so mark the range to skip. Do NOT touch `i`
        // here: it tracks line numbers for the remaining lines.
        skip_until = j
      } else {
        // Deprecated line form (v0/v1): kept for compatibility so existing
        // templates keep working; a lint warning points at the block form.
        // 引用绑定/文件绑定(`<-`/`<~`)仅块式 `--@var { ... --}` 支持
        // (parse_var_entry); 行式静默误解析为字面量值, 此处显式报错引导。
        // 注意: 行式 `NAME <- expr` 的 `<-` 在 name 之后(非前缀), 须用包含判定;
        // 字面量值(如 `a 'x y'`)不含 `<-`/`<~`, 不受影响。
        let rest_t = rest.trim().to_owned()
        if rest_t.contains("<-") || rest_t.contains("<~") {
          return Err(
            VsqlError(
              "E_VAR_ENTRY",
              line_no,
              "line-form `--@var` does not support `<-`/`<~` binding; use block form `--@var { NAME <- expr --}`: " +
              rest,
            ),
          )
        }
        let (name, value) = split_once_space(rest)
        if name.is_empty() || value.is_empty() {
          return Err(
            VsqlError(
              "E_VAR_MISSING", line_no, "--@var requires `name` and `value`",
            ),
          )
        }
        if !is_ident(name) {
          return Err(
            VsqlError("E_VAR_NAME", line_no, "invalid variable name: " + name),
          )
        }
        match find_var(vars, name) {
          Some(prev) =>
            return Err(
              VsqlError(
                "E_VAR_REDEFINE",
                line_no,
                "variable " +
                name +
                " redefined (first defined at line " +
                prev.line.to_string() +
                ")",
              ),
            )
          None => ()
        }
        vars.push((name, VarDef(name, value, line_no)))
        segments.push(Var(name, value, line_no, line))
        var_line_deprecated.push(line_no)
      }
    } else if is_annotation(trimmed, "--@check") ||
      is_annotation(trimmed, "--@depgate") ||
      is_annotation(trimmed, "--@resgate") {
      // `--@check` / `--@depgate` / `--@resgate` share one grammar
      // (Clip `_parse_check`, 2026-11-28): the latter two are equivalent to
      // `--@check dep <rest>` / `--@check result <rest>`. Bare `--@check`
      // is the default depgate (Clip: mode defaults to meta/dep), so a
      // missing spec is no longer an error. The normalized form is stored
      // on `CheckSpec` (via `parse_check_spec`); `raw` keeps the original
      // line for byte-for-byte pass-through.
      let tag : String = if is_annotation(trimmed, "--@depgate") {
        "--@depgate"
      } else if is_annotation(trimmed, "--@resgate") {
        "--@resgate"
      } else {
        "--@check"
      }
      let len : Int32 = tag.length()
      let rest = trimmed[len:].trim().to_owned()
      let spec = check_spec(tag, rest)
      let parsed = parse_check_spec(spec, line_no)
      checks.push(parsed)
      segments.push(Check(spec, line_no, line))
    } else if is_annotation(trimmed, "--@after") {
      // W6: file-level dependency. Grammar: `--@after <target>[, <target>]*`
      // with `target := file | file#N | file#[N,...] | file#<name>`.
      // Parsing only — resolution against the target file and edge building
      // happen in the project-level slice.
      let rest = trimmed[8:].trim().to_owned()
      match parse_after(rest, line_no, line) {
        Err(e) => return Err(e)
        Ok(deps) =>
          for d in deps {
            afters.push(d)
          }
      }
      segments.push(After(rest, line_no, line))
    } else if is_annotation(trimmed, "--@sql") {
      // 段命名(A2,PLAN_ALIGN_GRAMMAR):--@sql <名>,名须合法标识符、文件内
      // 唯一(E_SQL_DUP 归 lint);片段内联已另立 --@include,不再兼任。
      let name = trimmed[6:].trim().to_owned()
      if name.is_empty() {
        return Err(VsqlError("E_SQL_EMPTY", line_no, "--@sql requires a name"))
      }
      if !is_ident(name) {
        return Err(
          VsqlError("E_SQL_NAME", line_no, "invalid @sql segment name: " + name),
        )
      }
      segments.push(Sql(name, line_no, line))
    } else if is_annotation(trimmed, "--@include") {
      // 片段内联(新增工程级构件,A2):--@include <path>,仅负责 includes,
      // 不兼任段名;render 期 resolve_fragment 内联(R1 不执行)。
      let path = trimmed[10:].trim().to_owned()
      if path.is_empty() {
        return Err(
          VsqlError("E_INCLUDE_EMPTY", line_no, "--@include requires a path"),
        )
      }
      includes.push(SqlInclude(path, line_no))
      segments.push(Include(path, line_no, line))
    } else if is_annotation(trimmed, "--@save") {
      let path = trimmed[7:].trim().to_owned()
      if path.is_empty() {
        return Err(
          VsqlError("E_SAVE_EMPTY", line_no, "--@save requires a path"),
        )
      }
      // G3（PLAN_CLIP_FEATURE_GAP_20261223）：mode= 写模式解析——SaveMode 4 态
      // （clip vkit DataFrameApi.saveMode 对账）：overwrite（默认）/append/ignore/error。
      // R278：`mode=` 只在**空白分隔的尾 token** 上才当写模式。旧实现用
      // `path.find("mode=")` 任意位置匹配，于是合法路径 `out/mode=1.sql` 被
      // 当成 mode token 拒掉（E_SAVE_MODE，rc=1）——路径里有 `mode=` 这三个
      // 字符并不等于作者在声明写模式。
      let mut save_mode = "overwrite"
      let mut bare_path = path
      match split_trailing_mode_token(path) {
        Some((head, mv)) => {
          if !is_valid_save_mode(mv) {
            return Err(
              VsqlError(
                "E_SAVE_MODE",
                line_no,
                "--@save mode must be overwrite/append/ignore/error (got: " +
                mv +
                ")",
              ),
            )
          }
          save_mode = mv
          bare_path = head
          if bare_path.is_empty() {
            return Err(
              VsqlError("E_SAVE_EMPTY", line_no, "--@save requires a path"),
            )
          }
        }
        None => ()
      }
      // canonical 两形态(A3):`dir:'目录'` / `'…sql'`(引号);
      // 裸路径保留为兼容形态(映射 file),不破坏存量语料。
      // R278：引号形态剥引号后存储,save 路径对消费者保持干净——`dir:` 形态
      // 也一并剥掉前缀与引号（旧实现只校验引号、把 `dir:'out'` 原样存下来,
      // 于是 plan.json 出现一个不是路径的 path、CLI 写盘 rc=3）。
      let mut store = bare_path
      let mut save_kind = "file"
      if bare_path.has_prefix("dir:") {
        let d = bare_path[4:].trim().to_owned()
        if !(d.length() >= 2 && d.has_prefix("'") && d.has_suffix("'")) {
          return Err(
            VsqlError(
              "E_SAVE_SYNTAX", line_no, "save dir form must be quoted: dir:'<dir>'",
            ),
          )
        }
        store = d[1:d.length() - 1].to_owned()
        if store.trim().is_empty() {
          return Err(
            VsqlError("E_SAVE_EMPTY", line_no, "--@save requires a path"),
          )
        }
        save_kind = "dir"
      } else if bare_path.length() >= 2 &&
        bare_path.has_prefix("'") &&
        bare_path.has_suffix("'") {
        store = bare_path[1:bare_path.length() - 1].to_owned()
      }
      saves.push(SaveSpec(store, line_no, save_mode, save_kind))
      segments.push(Save(store, line_no, line))
    } else if is_annotation(trimmed, "--@transform") {
      let rest = trimmed[12:].trim().to_owned()
      if rest.is_empty() {
        return Err(
          VsqlError(
            "E_TRANSFORM_EMPTY", line_no, "--@transform requires a spec",
          ),
        )
      }
      transforms.push(TransformSpec(rest, line_no))
      segments.push(Transform(rest, line_no, line))
    } else if is_annotation(trimmed, "--@sink") {
      let rest = trimmed[7:].trim().to_owned()
      if rest.is_empty() {
        return Err(
          VsqlError("E_SINK_EMPTY", line_no, "--@sink requires a spec"),
        )
      }
      sinks.push(SinkSpec(rest, line_no))
      segments.push(Sink(rest, line_no, line))
    } else if is_annotation(trimmed, "--@dialect") {
      let rest = trimmed[10:].trim().to_owned()
      if rest.is_empty() || !is_ident(rest) {
        return Err(
          VsqlError(
            "E_DIALECT_SYNTAX",
            line_no,
            "--@dialect requires a single dialect name: " + rest,
          ),
        )
      }
      dialects.push(rest)
      segments.push(Dialect(rest, line_no, line))
    } else if is_annotation(trimmed, "--@render") {
      // Clip parity (vsql.py L677-690): --@render auto | none | vars=a,b
      let rd = trimmed[9:].trim().to_owned()
      let low = ascii_lower(rd)
      let decl = if low == "auto" {
        "auto"
      } else if low == "none" {
        "none"
      } else if low.has_prefix("vars=") {
        let parts = low["vars=".length():].split(",")
        let names = StringBuilder()
        let mut first = true
        let mut ok = true
        for p in parts {
          let x = p.trim().to_owned()
          if !is_ident(x) {
            ok = false
            break
          }
          if !first {
            names.write_char(',')
          }
          names.write_string(x)
          first = false
        }
        if !ok {
          return Err(
            VsqlError(
              "E_RENDER_SYNTAX",
              line_no,
              "--@render 只支持 auto | none | vars=a,b：" + rd,
            ),
          )
        }
        "vars=" + names.to_string()
      } else {
        return Err(
          VsqlError(
            "E_RENDER_SYNTAX",
            line_no,
            "--@render 只支持 auto | none | vars=a,b：" + rd,
          ),
        )
      }
      // 同段重复: 相邻两个声明(中间无正文段)即重复(Clip L689 语义)
      if segments.length() > 0 {
        match segments[segments.length() - 1] {
          Render(_, _, _) =>
            return Err(
              VsqlError("E_RENDER_SYNTAX", line_no, "同一段重复 --@render"),
            )
          _ => ()
        }
      }
      renders.push(decl)
      segments.push(Render(decl, line_no, line))
    } else if trimmed.has_suffix("--}") {
      // Unified block terminator (W6): closes the open `--@block`, else the
      // open `--@loop` (both `--@endloop` and `--}` are accepted for loops).
      let body = trimmed[0:trimmed.length() - 3].trim().to_owned()
      let has_body = !body.is_empty()
      if has_body {
        segments.push(Raw(body, line_no))
      }
      // R254: SQL before the terminator (`SELECT 2; --}`) is pushed as its own
      // Raw, so the terminator segment must carry only `--}`. Using the whole
      // source line here rendered the SQL twice — the statement ran twice
      // downstream.
      let term_raw = if has_body { "--}" } else { line }
      if block_open {
        segments.push(BlockEnd(term_raw, line_no))
        block_open = false
      } else if open_stack.length() > 0 {
        let idx : Int32 = open_stack[open_stack.length() - 1]
        let _ = open_stack.pop()
        let l = loops[idx]
        loops[idx] = LoopSpec(
          l.name,
          l.start,
          l.end,
          l.line,
          line_no,
          l.parallel_work_id,
          l.mode,
          l.loop_var,
          l.sep,
        )
        segments.push(LoopEnd(term_raw, line_no))
      } else {
        return Err(
          VsqlError(
            "E_BLOCK_UNMATCHED", line_no, "--} has no matching --@block / --@loop",
          ),
        )
      }
    } else {
      segments.push(Raw(line, line_no))
    }
    i = i + 1
  }

  if block_open {
    return Err(
      VsqlError(
        "E_BLOCK_UNCLOSED", block_line, "--@block opened here is never closed with `--}`",
      ),
    )
  }

  // M4（PY_MBT_VSQL_SYNC_20261223 / 矩阵 §15 缺口 1-2）：`--@sink` /
  // `--@transform` / `--@dialect` 都挂在「单条语句」上，而 `--@block` 是
  // 多语句原子段（段内顶层 `;` 切出多条语句）——把端点/变换/方言挂到多语句段
  // 语义不明。Python 真源在这里抛错（vsql.py:549/551），旧实现静默放行
  // （fail-open，R275 BUG-112 同族）。裁决：**拒**（与 Python 一致，也避免
  // 「文档承诺拒而实现静默过」的假 GREEN）。判据在 segments 平面流上按
  // group_segments 的 pending 吸附规则重放（修饰符只在「真产出段」时被清空）。
  match block_modifier_error(segments) {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  let doc_segs = group_segments(segments, afters)
  Ok(
    Document(
      segments, vars, checks, includes, saves, loops, ends_nl, afters, doc_segs,
      var_line_deprecated, transforms, sinks, dialects, renders,
    ),
  )
}

///|
/// Rejects a per-statement modifier (`--@sink` / `--@transform` / `--@dialect`)
/// that would attach to a `--@block` (a multi-statement atomic segment).
///
/// Replays `group_segments`'s pending rules on the flat segment stream: a
/// modifier stays pending until a real segment is produced (a flushed SQL
/// body, a block, or a loop); a block is produced *with* whatever modifiers
/// are pending at that moment, so any pending modifier at a `BlockStart` is
/// the ambiguity we refuse.
///
/// Code per modifier kind: `E_SINK_BLOCK` / `E_TRANSFORM_BLOCK` /
/// `E_DIALECT_BLOCK` (Python parity: `vsql.py:549/551`).
fn block_modifier_error(segs : Array[Segment]) -> Result[Unit, VsqlError] {
  // 第一个待吸附修饰符的 (code, line)；空 = 无待吸附修饰符。
  let mut pend_code : String = ""
  let mut pend_line : Int32 = 0
  let mut body_has_text : Bool = false
  let mut i : Int32 = 0
  while i < segs.length() {
    let s = segs[i]
    match s {
      Raw(t, _ln) => {
        if !t.trim().is_empty() {
          body_has_text = true
        }
        i = i + 1
        continue
      }
      _ => ()
    }
    // 一个「真产出段」到来了：先按 group_segments 的口径清空 body，再判
    // 段类型。SQL body 有内容 ⇒ 修饰符被该 sql 段消费掉。
    if body_has_text {
      pend_code = ""
      pend_line = 0
      body_has_text = false
    }
    match s {
      BlockStart(_name, line, _raw) =>
        if pend_code != "" {
          let whose = if pend_code == "E_SINK_BLOCK" {
            "--@sink"
          } else if pend_code == "E_TRANSFORM_BLOCK" {
            "--@transform"
          } else {
            "--@dialect"
          }
          return Err(
            VsqlError(
              pend_code,
              line,
              whose +
              " (line " +
              pend_line.to_string() +
              ") does not support --@block (multi-statement segment): attach it to a single statement",
            ),
          )
        }
      LoopStart(_n, _st, _en, _ln, _raw) => {
        pend_code = ""
        pend_line = 0
      }
      Transform(_, line, _raw) =>
        if pend_code == "" {
          pend_code = "E_TRANSFORM_BLOCK"
          pend_line = line
        }
      Sink(_, line, _raw) =>
        if pend_code == "" {
          pend_code = "E_SINK_BLOCK"
          pend_line = line
        }
      Dialect(_, line, _raw) =>
        if pend_code == "" {
          pend_code = "E_DIALECT_BLOCK"
          pend_line = line
        }
      _ => ()
    }
    i = i + 1
  }
  Ok(())
}

///|
/// ASCII lowercase for `--@render` three-state parsing (Clip `rd.lower()`).
fn ascii_lower(s : String) -> String {
  let sb = StringBuilder()
  for ch in s {
    let code = ch.to_int()
    if code >= 65 && code <= 90 {
      sb.write_char((code + 32).to_char().unwrap_or(ch))
    } else {
      sb.write_char(ch)
    }
  }
  sb.to_string()
}

///|
/// True when the segment stream already contains anything other than `Var`
/// segments (used to enforce "the `--@var` block sits at the top").
fn has_non_var_segment(segs : Array[Segment]) -> Bool {
  for s in segs {
    match s {
      Var(_, _, _, _) => ()
      // 注释/空行(Raw 且 trim 后为空或 -- 开头)不计入位置约束——
      // var 块前允许文件头注释(场景2 实战暴露: 模板头注释误触发 E_VAR_POS)。
      Raw(text, _) => {
        let t = text.trim().to_owned()
        if t.is_empty() || t.has_prefix("--") {
          ()
        } else {
          return true
        }
      }
      // 文件级 --@after 依赖声明允许置于 var 前(p3 真实模板暴露:
      // nql_final 等节点在文件头声明跨文件依赖后再写 var 块)。
      After(_, _, _) => ()
      _ => return true
    }
  }
  false
}

///|
/// Splits on top-level `;` — used for the one-line `--@var { a <- 'x'; b <- 'y' --}`
/// form and for multi-line block bodies.
///
/// R242: `;` inside a single-quoted literal does NOT split (`A <- 'x;y'` stays
/// one entry), and the pieces are cut as whole substrings. The old
/// per-character rebuild (`s[i:i + 1]`) split surrogate pairs, so non-BMP
/// characters (emoji, rare CJK) were silently dropped from `--@var` values.
fn split_semis(s : String) -> Array[String] {
  let out : Array[String] = []
  let len = s.length()
  let mut start = 0
  let mut in_quote = false
  let mut i = 0
  while i < len {
    let c = s[i].to_int()
    if in_quote {
      if c == 0x27 { // '
        in_quote = false
      }
    } else if c == 0x27 {
      in_quote = true
    } else if c == 0x3B { // ;
      out.push(s[start:i].to_owned())
      start = i + 1
    }
    i = i + 1
  }
  out.push(s[start:].to_owned())
  out
}

///|
/// Parses one `--@var` block entry.
///
/// Grammar: `NAME <- 'text'` (str) / `NAME <- expr` (expr) /
/// `NAME <~ 'path'` (file), with the run family as a right-value prefix
/// (Clip 形态,无括号):`NAME <- @run 'sql'` / `NAME <- @run_pg 'sql'`
/// (kind = run; dialect = the suffix, empty for plain `@run` = configured
/// default).
fn parse_var_entry(
  t : String,
  line_no : Int32,
) -> Result[(String, String, String, String, String), VsqlError] {
  let lt = t.find("<-")
  let lf = t.find("<~")
  let op : String = match (lt, lf) {
    (Some(a), Some(b)) => if a < b { "<-" } else { "<~" }
    (Some(_), None) => "<-"
    (None, Some(_)) => "<~"
    (None, None) =>
      return Err(
        VsqlError(
          "E_VAR_ENTRY",
          line_no,
          "--@var entry must be `NAME <- 'value'` / `NAME <- expr` / `NAME <~ 'path'`: " +
          t,
        ),
      )
  }
  let (name0, value0) = if op == "<-" {
    match t.find("<-") {
      Some(p) => (t[0:p], t[p + 2:])
      None => (t, "")
    }
  } else {
    match t.find("<~") {
      Some(p) => (t[0:p], t[p + 2:])
      None => (t, "")
    }
  }
  let name = name0.trim().to_owned()
  if name.is_empty() || !is_ident(name) {
    return Err(
      VsqlError("E_VAR_NAME", line_no, "invalid variable name: " + name),
    )
  }
  // 右值 @run 家族(Clip 形态):NAME <- @run[方言] 'sql';无括号形态。
  let mut run = false
  let mut dialect = ""
  let mut raw = value0.trim().to_owned()
  if raw.has_prefix("@run") {
    run = true
    let mut after = raw[4:].trim().to_owned()
    let suffixes : Array[String] = [
      "_sqlite", "_pg", "_mysql", "_oracle", "_spark",
    ]
    let mut matched = ""
    for suf in suffixes {
      if after.has_prefix(suf) {
        matched = suf
      }
    }
    if matched != "" {
      dialect = matched[1:matched.length()].to_owned()
      after = after[matched.length():].trim().to_owned()
    } else if after != "" && !after.has_prefix("'") {
      let token = match split_once_space(after) {
        (head, _rest) => head
      }
      return Err(
        VsqlError(
          "E_RUN_DIALECT",
          line_no,
          "--@run suffix is not a known dialect (sqlite|pg|mysql|oracle|spark): " +
          token,
        ),
      )
    }
    raw = after
  }
  if raw.is_empty() {
    return Err(
      VsqlError("E_VAR_ENTRY", line_no, "missing value for variable " + name),
    )
  }
  // R263: the run family's right value is a single-quoted SQL literal
  // (`NAME <- @run_pg 'SELECT ...'`). A double-quoted value used to slip
  // through `quoted` (which only knows `'`), so the quote characters stayed
  // part of the bound value and `run` / `emit-sql` emitted broken SQL
  // (`SELECT '"SELECT max(dt) FROM t"'`) with exit 0. Fail closed and point at
  // the supported form instead of inventing a second quoting style.
  if run && raw.has_prefix("\"") {
    return Err(
      VsqlError(
        "E_VAR_ENTRY",
        line_no,
        "--@run SQL must be single-quoted ('SELECT ...'); a double-quoted value keeps the quote characters in the bound value: " +
        raw,
      ),
    )
  }
  let quoted = raw.length() >= 2 &&
    raw[0] == 0x27 &&
    raw[raw.length() - 1] == 0x27
  let value = if quoted { raw[1:raw.length() - 1].to_owned() } else { raw }
  let run_form : String = if op == "<~" { "file" } else { "sql" }
  let kind : String = if run {
    "run"
  } else if op == "<~" {
    "file"
  } else if quoted {
    "str"
  } else {
    "expr"
  }
  Ok((name, value, kind, dialect, run_form))
}

///|
/// Applies one `--@var` block body chunk: splits on `;` and pushes the
/// resulting variable definitions (errors on duplicate names).
fn apply_var_entries(
  body : String,
  line_no : Int32,
  vars : Array[(String, VarDef)],
  segments : Array[Segment],
) -> Result[Unit, VsqlError] {
  for part in split_semis(body) {
    let t = part.trim().to_owned()
    if t.is_empty() {
      continue
    }
    match parse_var_entry(t, line_no) {
      Err(e) => return Err(e)
      Ok((name, value, kind, dialect, run_form)) => {
        match find_var(vars, name) {
          Some(prev) =>
            return Err(
              VsqlError(
                "E_VAR_REDEFINE",
                line_no,
                "variable " +
                name +
                " redefined (first defined at line " +
                prev.line.to_string() +
                ")",
              ),
            )
          None => ()
        }
        vars.push(
          (
            name,
            VarDef::with_kind(name, value, line_no, kind, dialect, run_form),
          ),
        )
        segments.push(Var(name, value, line_no, t))
      }
    }
  }
  Ok(())
}

///|
/// Splits `s` on every **top-level** `,` (commas inside `[...]` belong to a
/// segment list and are kept; no trimming — callers trim). Required for
/// `--@after c.vsql#[1,3,5]`.
///
/// R248: runs between separators are copied as whole substrings. The old
/// per-unit rebuild (`write_stringview(s[i:i + 1])`) split surrogate pairs, so
/// `--@after 表😀.vsql#1` lost the emoji and resolved to `表.vsql` — a silent
/// cross-file dependency pointing at a file that does not exist.
fn split_comma(s : String) -> Array[String] {
  let out : Array[String] = []
  let mut sb = StringBuilder()
  let mut depth : Int32 = 0
  let mut seg : Int32 = 0
  let n = s.length()
  let mut i : Int32 = 0
  while i < n {
    let c = s[i]
    if c == 0x5B {
      depth = depth + 1
    } else if c == 0x5D {
      if depth > 0 {
        depth = depth - 1
      }
    } else if c == 0x2C && depth == 0 {
      if i > seg {
        sb.write_stringview(s[seg:i])
      }
      out.push(sb.to_string())
      sb = StringBuilder()
      seg = i + 1
    }
    i = i + 1
  }
  if n > seg {
    sb.write_stringview(s[seg:])
  }
  out.push(sb.to_string())
  out
}

///|
/// Index of the first `ch` in `s` that is NOT inside a single-quoted literal
/// (`''` escapes one quote); `-1` when there is none.
///
/// R270: the inline loop form locates its body brace with this — a plain
/// `find("{")` matched a `{` inside the quoted `<sep>` and truncated the head.
fn find_unquoted_char(s : String, ch : Int32) -> Int32 {
  let n = s.length()
  let mut in_squote = false
  let mut i = 0
  while i < n {
    let c = s[i].to_int()
    if in_squote {
      if c == 0x27 {
        if i + 1 < n && s[i + 1].to_int() == 0x27 {
          i = i + 2
          continue
        }
        in_squote = false
      }
    } else if c == 0x27 {
      in_squote = true
    } else if c == ch {
      return i
    }
    i = i + 1
  }
  -1
}

///|
/// True for a 1-based segment number: digits only, no leading zero, not "0".
/// (`--@after file#0` / `#01` are rejected as `E_AFTER_SEG`.)
fn is_seq_num(s : String) -> Bool {
  if s.is_empty() || (s[0] == 0x30 && s.length() > 1) {
    return false
  }
  for i = 0; i < s.length(); i = i + 1 {
    if s[i] < 0x30 || s[i] > 0x39 {
      return false
    }
  }
  s != "0"
}

///|
/// Validates one segment reference (`N` or `<name>`) from `--@after`.
///
/// Returns `Ok(true)` when the ref is a segment number, `Ok(false)` for a
/// name ref; `E_AFTER_SEG` for a malformed number (`0`, `01`);
/// `E_AFTER_SYNTAX` for a name containing a space, bracket or `#`.
fn check_seg_ref(
  item : String,
  line_no : Int32,
  t : String,
) -> Result[Bool, VsqlError] {
  if item.is_empty() {
    return Err(
      VsqlError(
        "E_AFTER_SYNTAX",
        line_no,
        "--@after has an empty segment ref: " + t,
      ),
    )
  }
  let has_bad = item.find(" ") is Some(_) ||
    item.find("[") is Some(_) ||
    item.find("]") is Some(_) ||
    item.find("#") is Some(_)
  if has_bad {
    return Err(
      VsqlError(
        "E_AFTER_SYNTAX",
        line_no,
        "--@after segment ref is malformed: " + item,
      ),
    )
  }
  if item[0] == 0x2D || item[0] == 0x2B {
    return Err(
      VsqlError(
        "E_AFTER_SEG",
        line_no,
        "--@after segment number must be >= 1 (sign not allowed): " + item,
      ),
    )
  }
  // digits-only (or leading zero) => must be a 1-based segment number
  let starts_digit = item[0] >= 0x30 && item[0] <= 0x39
  if starts_digit {
    if is_seq_num(item) {
      return Ok(true)
    }
    return Err(
      VsqlError(
        "E_AFTER_SEG",
        line_no,
        "--@after segment number must be >= 1 and have no leading zero: " + item,
      ),
    )
  }
  Ok(false)
}

///|
/// Parses one `--@after` annotation into its targets (W6).
///
/// `E_AFTER_SYNTAX` for malformed targets (empty target, dangling `#`,
/// empty segment ref, space in the file part); `E_AFTER_OUTSIDE` when the
/// target is not project-relative (leading `/` / `\` or a drive letter).
fn parse_after(
  rest : String,
  line_no : Int32,
  raw : String,
) -> Result[Array[AfterDep], VsqlError] {
  let out : Array[AfterDep] = []
  if rest.is_empty() {
    return Err(
      VsqlError("E_AFTER_SYNTAX", line_no, "--@after requires a target"),
    )
  }
  for t0 in split_comma(rest) {
    let t = t0.trim().to_owned()
    if t.is_empty() {
      return Err(
        VsqlError("E_AFTER_SYNTAX", line_no, "--@after has an empty target"),
      )
    }
    let hash = t.find("#")
    let (file, seg_ref) = match hash {
      None => (t, "")
      Some(p) => (t[0:p].trim().to_owned(), t[p + 1:].trim().to_owned())
    }
    if file.is_empty() {
      return Err(
        VsqlError(
          "E_AFTER_SYNTAX",
          line_no,
          "--@after target needs a file: " + t,
        ),
      )
    }
    if file[0] == 0x2F ||
      file[0] == 0x5C ||
      (file.length() > 1 && file[1] == 0x3A) {
      return Err(
        VsqlError(
          "E_AFTER_OUTSIDE",
          line_no,
          "--@after target must be project-relative: " + file,
        ),
      )
    }
    match file.find(" ") {
      Some(_) =>
        return Err(
          VsqlError(
            "E_AFTER_SYNTAX",
            line_no,
            "--@after file must not contain a space: " + t,
          ),
        )
      None => ()
    }
    let segs : Array[String] = []
    match hash {
      None => ()
      Some(_) => {
        if seg_ref.is_empty() {
          return Err(
            VsqlError(
              "E_AFTER_SYNTAX",
              line_no,
              "--@after `#` needs a segment ref: " + t,
            ),
          )
        }
        if seg_ref[0] == 0x5B {
          if !seg_ref.has_suffix("]") {
            return Err(
              VsqlError(
                "E_AFTER_SYNTAX",
                line_no,
                "--@after segment list must end with `]`: " + t,
              ),
            )
          }
          let inner = seg_ref[1:seg_ref.length() - 1].to_owned()
          for item in split_comma(inner) {
            let it = item.trim().to_owned()
            match check_seg_ref(it, line_no, t) {
              Err(e) => return Err(e)
              Ok(_) => segs.push(it)
            }
          }
        } else {
          match check_seg_ref(seg_ref, line_no, t) {
            Err(e) => return Err(e)
            Ok(_) => segs.push(seg_ref)
          }
        }
      }
    }
    out.push(AfterDep(file, segs, line_no, raw))
  }
  Ok(out)
}

///|
/// Counts the **inner** statements of a `--@block` body: top-level `;` across
/// the given lines, where `;` inside single/double/backtick-quoted strings,
/// dollar-quoted literals, `--` line comments and `/* */` block comments is
/// not counted. SQL's `''` escape is honoured.
///
/// Only the block segment uses this: a block is ONE node in the plan (its
/// rendered region is one statement) but its `stmts` field reports how many
/// statements live inside, which lint reduces to 1 when attributing deps
/// (R267). Plain SQL segments use `count_stmt_blocks` instead — the count must
/// equal what the statement splitter produces.
fn count_top_semis(lines : Array[String]) -> Int32 {
  let mut n : Int32 = 0
  let mut sq : Bool = false // '...'
  let mut dq : Bool = false // "..."
  let mut bq : Bool = false // `...`
  let mut blk : Bool = false // /* ... */
  let mut dtag : String = "" // $tag$ ... $tag$ (may span lines)
  for l in lines {
    let mut lc : Bool = false // -- ... (ends at EOL)
    let len = l.length()
    let mut i : Int32 = 0
    while i < len {
      let c = l[i]
      if dtag != "" {
        // 美元引用体内全是数据:找到闭合定界符之前一个 `;` 都不算。
        match l.find(dtag) {
          Some(p) => {
            i = p + dtag.length()
            dtag = ""
          }
          None => i = len
        }
        continue
      }
      if lc {
        i = len
        continue
      }
      if blk {
        if c == 0x2A && i + 1 < len && l[i + 1] == 0x2F {
          blk = false
          i = i + 2
        } else {
          i = i + 1
        }
        continue
      }
      if sq {
        if c == 0x27 {
          if i + 1 < len && l[i + 1] == 0x27 {
            i = i + 2
            continue
          }
          sq = false
        }
        i = i + 1
        continue
      }
      if dq {
        if c == 0x22 {
          dq = false
        }
        i = i + 1
        continue
      }
      if bq {
        if c == 0x60 {
          bq = false
        }
        i = i + 1
        continue
      }
      if c == 0x2D && i + 1 < len && l[i + 1] == 0x2D {
        lc = true
        i = len
        continue
      }
      if c == 0x2F && i + 1 < len && l[i + 1] == 0x2A {
        blk = true
        i = i + 2
        continue
      }
      if c == 0x27 {
        sq = true
        i = i + 1
        continue
      }
      if c == 0x22 {
        dq = true
        i = i + 1
        continue
      }
      if c == 0x60 {
        bq = true
        i = i + 1
        continue
      }
      if c == 0x24 {
        // 美元引用整体是数据(R267):同处闭合则整段越过,跨行则记下定界符。
        match dollar_quote_open(l[:], i) {
          Some(tag) => {
            let after = i + tag.length()
            match l[after:len].to_owned().find(tag) {
              Some(rel) => i = after + rel + tag.length()
              None => {
                dtag = tag
                i = len
              }
            }
            continue
          }
          None => ()
        }
      }
      if c == 0x3B {
        n = n + 1
      }
      i = i + 1
    }
  }
  n
}

///|
/// Builds the v2 segment list from the line-level segment stream (W6).
///
/// Rules: consecutive body lines (`Raw`) form one `sql` segment; a whole
/// `@loop` … `--@endloop` block is one atomic `loop` segment; `--@after`
/// entries attach to the **next** segment (stacked entries merge); other
/// annotations (`@var` / `@check` / `@save` / `@sql` include) are
/// modifiers and do not create segments themselves.
fn group_segments(
  segs : Array[Segment],
  afters : Array[AfterDep],
) -> Array[DocSeg] {
  let out : Array[DocSeg] = []
  let mut pending : Array[AfterDep] = []
  // 段修饰 pending(transform/sink/dialect):吸附紧随段,用完即清空。
  let mut pending_t : Array[String] = []
  let mut pending_s : Array[String] = []
  let mut pending_d : Array[String] = []
  let mut pending_r : Array[String] = []
  // 段内 --@dialect 重复由 lint 报 W_MULTI_DIALECT;DocSeg 只留首个。
  fn first_dialect(arr : Array[String]) -> String {
    if arr.length() > 0 {
      arr[0]
    } else {
      ""
    }
  }
  fn first_render(arr : Array[String]) -> String {
    if arr.length() > 0 {
      arr[0]
    } else {
      ""
    }
  }
  let mut body : Array[String] = []
  let mut body_line : Int32 = 0
  let mut body_end : Int32 = 0
  // A segment only exists when the region carries at least one non-blank
  // line (an empty / blank file yields zero segments).
  let mut body_has_text : Bool = false
  // Segment name carried by a preceding `--@sql <name>` (W6 裁定①:
  // `@sql` 兼任段命名；include 语义不变，段名取该注解的 path 文本).
  let mut pending_name : String = ""
  let mut i : Int32 = 0
  while i < segs.length() {
    let s = segs[i]
    let kind = match s {
      Raw(_, _) => 0
      After(_, _, _) => 1
      LoopStart(_, _, _, _, _) => 2
      BlockStart(_, _, _) => 3
      _ => 4
    }
    if kind == 0 {
      match s {
        Raw(t, line) => {
          if body.length() == 0 {
            body_line = line
          }
          if !t.trim().is_empty() {
            body_has_text = true
          }
          body.push(t)
          body_end = line
        }
        _ => ()
      }
      i = i + 1
      continue
    }
    // flush the accumulated sql segment
    if body_has_text {
      out.push(
        DocSeg(
          out.length() + 1,
          "sql",
          pending_name,
          body_line,
          body_end,
          count_stmt_blocks(body),
          pending,
          pending_t,
          pending_s,
          first_dialect(pending_d),
          first_render(pending_r),
        ),
      )
      pending = []
      pending_name = ""
      pending_t = []
      pending_s = []
      pending_d = []
      pending_r = []
    }
    if body.length() > 0 {
      body = []
      body_has_text = false
    }
    match s {
      After(_, line, _) =>
        for a in afters {
          if a.line == line {
            // 堆叠去重（PLAN_DAG_MODES §3.2）：同一段前多行（或单行内）
            // 重复出现的同一目标只保留一份。
            let mut dup = false
            for p in pending {
              if p.file == a.file && p.segs == a.segs {
                dup = true
              }
            }
            if !dup {
              pending.push(a)
            }
          }
        }
      Sql(path, _sline, _sraw) =>
        // `--@sql <name>`: segment name only (fragment inlining is `--@include`).
        pending_name = path
      Transform(spec, _line, _raw) => pending_t.push(spec)
      Sink(spec, _line, _raw) => pending_s.push(spec)
      Dialect(name, _line, _raw) => pending_d.push(name)
      Render(decl, _line, _raw) => pending_r.push(decl)
      BlockStart(name, line, _braw) => {
        // A whole `--@block … --}` region is one atomic segment.
        let body : Array[String] = []
        let mut j = i + 1
        let mut end_line = line
        let mut next_i = segs.length()
        while j < segs.length() {
          match segs[j] {
            BlockEnd(_r, ln) => {
              end_line = ln
              next_i = j + 1
              j = segs.length()
            }
            Raw(t, _ln) => body.push(t)
            _ => ()
          }
          j = j + 1
        }
        out.push(
          DocSeg(
            out.length() + 1,
            "block",
            name,
            line,
            end_line,
            count_top_semis(body),
            pending,
            pending_t,
            pending_s,
            first_dialect(pending_d),
            first_render(pending_r),
          ),
        )
        pending = []
        pending_t = []
        pending_s = []
        pending_d = []
        pending_r = []
        // R268: `--@sql <name>` names the segment that follows it. A block
        // carries its own name, so the pending name is CONSUMED here — it
        // used to survive onto the next plain SQL segment, so
        // `--@after f#<name>` silently addressed a different node.
        pending_name = ""
        i = next_i
        continue
      }
      LoopStart(name, _st, _en, line, _raw) => {
        let mut j = i + 1
        let mut depth : Int32 = 0
        let mut end_line = line
        // Index to resume from: just past the matching `--@endloop`
        // (defaults to EOF when the block is unclosed).
        let mut next_i = segs.length()
        while j < segs.length() {
          match segs[j] {
            LoopStart(_, _, _, _, _) => depth = depth + 1
            LoopEnd(_l, ln) =>
              if depth == 0 {
                end_line = ln
                next_i = j + 1
                j = segs.length()
              } else {
                depth = depth - 1
              }
            // R204: 循环体内的段级注解也要归属到 loop 段（此前被
            // `_ => ()` 忽略，导致 plan.segments[].sinks=[] 悬空）。
            Sink(spec, _line, _raw) => pending_s.push(spec)
            Transform(spec, _line, _raw) => pending_t.push(spec)
            Dialect(name, _line, _raw) => pending_d.push(name)
            Render(decl, _line, _raw) => pending_r.push(decl)
            _ => ()
          }
          j = j + 1
        }
        out.push(
          DocSeg(
            out.length() + 1,
            "loop",
            name,
            line,
            end_line,
            1,
            pending,
            pending_t,
            pending_s,
            first_dialect(pending_d),
            first_render(pending_r),
          ),
        )
        pending = []
        pending_t = []
        pending_s = []
        pending_d = []
        pending_r = []
        // R268: same consume rule as the block branch above (a loop segment
        // names itself; the pending `--@sql` name must not leak forward).
        pending_name = ""
        i = next_i
        continue
      }
      _ => ()
    }
    i = i + 1
  }
  if body_has_text {
    out.push(
      DocSeg(
        out.length() + 1,
        "sql",
        pending_name,
        body_line,
        body_end,
        count_stmt_blocks(body),
        pending,
        pending_t,
        pending_s,
        first_dialect(pending_d),
        first_render(pending_r),
      ),
    )
  }
  out
}

///|
/// 1-based index of the first segment carrying `name` (W6; `--@after`
/// `#<段名>` addressing). `None` when no segment has that name.
pub fn Document::seg_idx_of_name(self : Document, name : String) -> Int32? {
  for s in self.doc_segs {
    if s.name == name && !name.is_empty() {
      return Some(s.idx)
    }
  }
  None
}

///|
/// Splits `s` on the first occurrence of `sep` into (before, after).
fn split_once_str(s : String, sep : String) -> (String, String) {
  match s.find(sep) {
    None => (s, "")
    Some(p) => (s[0:p].to_owned(), s[p + sep.length():].to_owned())
  }
}

///|
/// R278: 从 `--@save` 的载荷里切出**尾部的写模式 token**。
///
/// 只有「最后一个空白分隔的 token 恰好以 `mode=` 开头」才算写模式声明；
/// 返回 `(head, mode)`，否则 `None`（整个载荷都是路径）。旧实现用
/// `path.find("mode=")` 任意位置匹配，`--@save out/mode=1.sql` 因此被当成
/// `mode=1.sql` 而拒掉——路径里出现 `mode=` 不代表作者在声明写模式。
/// 引号内的空白不算分隔（`dir:'a b'` 是同一个 token）。
fn split_trailing_mode_token(path : String) -> (String, String)? {
  let n = path.length()
  let mut in_quote = false
  let mut last_ws : Int32 = -1
  let mut i = 0
  while i < n {
    let c = path[i]
    if c == 0x27 {
      in_quote = !in_quote
    } else if !in_quote && (c == 0x20 || c == 0x09) {
      last_ws = i
    }
    i = i + 1
  }
  if last_ws < 0 {
    return None
  }
  let tail = path[last_ws + 1:].trim().to_owned()
  if !tail.has_prefix("mode=") {
    return None
  }
  Some((path[0:last_ws].trim().to_owned(), tail[5:].trim().to_owned()))
}

///|
/// True when `trimmed` (already left-trimmed) is the annotation `tag`
/// followed by end-of-line or whitespace: `--@var` matches, `--@varx` does not.
fn is_annotation(trimmed : String, tag : String) -> Bool {
  if !trimmed.has_prefix(tag) {
    return false
  }
  let rest = trimmed[tag.length():]
  rest.is_empty() || rest.has_prefix(" ") || rest.has_prefix("\t")
}

///|
/// Splits on the first space: (head, trimmed tail); no space -> (whole, "").
fn split_once_space(s : String) -> (String, String) {
  match s.find(" ") {
    Some(p) => (s[0:p].to_owned(), s[p + 1:].trim().to_owned())
    None => (s, "")
  }
}

///|
/// Splits at the first whitespace (space or tab): (head, trimmed tail).
///
/// SYNTAX §1 spells the annotation shape as `--@<名> [参数…]` and
/// `is_annotation` already accepts a `<TAB>` after the tag, so every spec
/// splitter must treat tab as whitespace too. R264: the loop-header tail and
/// the `--@sink` / `--@transform` parameter lists split on `" "` only, so a
/// tab-separated spec kept its parameters glued to the head token (the
/// `--@loop … in 1..2<TAB>parallel_work_id="w2"` tail landed inside `end`,
/// and `--@sink pg:t<TAB>mode=bogus` kept `mode` inside the target, skipping
/// `E_SINK_MODE`).
fn split_first_ws(s : String) -> (String, String) {
  let n = s.length()
  let mut i = 0
  while i < n {
    if s[i] == 0x20 || s[i] == 0x09 {
      return (s[0:i].to_owned(), s[i + 1:].trim().to_owned())
    }
    i = i + 1
  }
  (s, "")
}

///|
/// Strips one level of single-quote escaping: `''` → `'`.
///
/// R268: the `--@loop` separator is written `'<sep>'`; a `''` escape inside it
/// used to be kept verbatim, so the emitted glue carried two quotes where the
/// author meant one.
fn unquote_single(s : String) -> String {
  if !s.contains("''") {
    return s
  }
  let sb = StringBuilder()
  let n = s.length()
  let mut i = 0
  let mut seg = 0
  while i < n {
    if s[i] == 0x27 && i + 1 < n && s[i + 1] == 0x27 {
      if i > seg {
        sb.write_stringview(s[seg:i])
      }
      sb.write_string("'")
      i = i + 2
      seg = i
      continue
    }
    i = i + 1
  }
  if n > seg {
    sb.write_stringview(s[seg:])
  }
  sb.to_string()
}

///|
/// Index of the first `)` in `s` at or after `from` that is NOT inside a
/// single-quoted literal (`''` escapes one quote); `-1` when there is none.
///
/// R268: the `--@loop [名](<var>[, '<sep>'])` head used a plain `find(")")`,
/// so a separator that itself carries `)` (`--@loop l(x, ')')`) closed the
/// head at the wrong place and the line died as `E_LOOP_SYNTAX` — a `<sep>`
/// the grammar allows was simply unexpressible.
fn find_close_paren(s : StringView, from : Int32) -> Int32 {
  let n = s.length()
  let mut i = from
  let mut in_squote = false
  while i < n {
    let c = s[i]
    if in_squote {
      if c == 0x27 {
        if i + 1 < n && s[i + 1] == 0x27 {
          i = i + 2
          continue
        }
        in_squote = false
      }
    } else if c == 0x27 {
      in_squote = true
    } else if c == 0x29 {
      return i
    }
    i = i + 1
  }
  -1
}

///|
/// Parses the optional `parallel_work_id="X"` header parameter of a `--@loop`
/// line (SYNTAX §4.2). `tail` is everything after the loop head, already
/// trimmed; empty means "no parameter".
///
/// The bracket shape `[parallel_work_id="X"]` is accepted as well: SYNTAX
/// writes the group as `[parallel_work_id="…"]` where the brackets mark it
/// **optional** (same convention as `[名]` / `[, '<sep>']`), and the pre-R264
/// parser took them literally — so the canonical spelling (no brackets) died
/// with `E_LOOP_PARAM` while the bracketed one (which the range goldens 319 /
/// 320 use) passed. Both shapes now resolve through this one function.
fn parse_loop_tail_param(
  tail : String,
  line_no : Int32,
) -> Result[String, VsqlError] {
  let mut t = tail.trim().to_owned()
  if t == "" {
    return Ok("")
  }
  if t.has_prefix("[") && t.has_suffix("]") {
    t = t[1:t.length() - 1].trim().to_owned()
  }
  let (key, value) = split_once_str(t, "=")
  let k = key.trim().to_owned()
  if k != "parallel_work_id" {
    return Err(
      VsqlError("E_LOOP_PARAM", line_no, "unknown loop parameter: " + k),
    )
  }
  let v = value.trim().to_owned()
  if v.length() >= 2 && v.has_prefix("\"") && v.has_suffix("\"") {
    return Ok(v[1:v.length() - 1].to_owned())
  }
  // 裸值(`parallel_work_id=w1`)照旧接受,但不许带空白/引号残留——
  // 否则 `parallel_work_id="w1" extra` 会被静默当成 id。
  if v == "" || v.contains(" ") || v.contains("\t") || v.contains("\"") {
    return Err(
      VsqlError("E_LOOP_PARAM", line_no, "unknown loop parameter tail: " + t),
    )
  }
  Ok(v)
}

///|
/// Finds a variable by name (definition order).
pub fn find_var(vars : Array[(String, VarDef)], name : String) -> VarDef? {
  for (n, def) in vars {
    if n == name {
      return Some(def)
    }
  }
  None
}

///|
/// True for a valid variable name: [A-Za-z_][A-Za-z0-9]* (ASCII).
pub fn is_ident(s : String) -> Bool {
  if s.is_empty() {
    return false
  }
  let n = s.length()
  let mut i : Int32 = 0
  while i < n {
    let c = s[i]
    let alpha = (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A)
    let digit = c >= 0x30 && c <= 0x39
    let ok = if i == 0 {
      alpha || c == 0x5F
    } else {
      alpha || digit || c == 0x5F
    }
    if !ok {
      return false
    }
    i = i + 1
  }
  true
}

///|
/// Loop expansion strategy (§2.2): a literal range of ≤100 instances is
/// static; >100 auto-downgrades to dynamic without an error; non-literal
/// ranges are dynamic by definition.
///
/// R242: the instance count is computed in Int64. The old Int32 arithmetic
/// wrapped — `0..4294967296` counted as 1 instance and was marked `static`,
/// so `--expand-loops` would try to expand ~4.3 billion iterations. Static
/// expansion also requires both bounds to fit Int32 (the iterator is Int32).
fn loop_mode(start : String, end : String) -> String {
  let fits_int32 = parse_int_lit(start) is Some(_) &&
    parse_int_lit(end) is Some(_)
  match loop_instance_count(start, end) {
    Some(c) => if fits_int32 && c <= 100L { "static" } else { "dynamic" }
    None => "dynamic"
  }
}

///|
/// Number of instances of a literal `start..end` range (`end - start + 1`),
/// computed in Int64 so literal bounds up to ±10^18 cannot wrap. Returns
/// `None` when either bound is not a decimal integer literal or has more
/// than 18 digits (callers must then fall back to `dynamic`, and lint must
/// treat the range as over the cap).
pub fn loop_instance_count(start : String, end : String) -> Int64? {
  match (parse_loop_bound(start), parse_loop_bound(end)) {
    (Some(s), Some(e)) => Some(e - s + 1L)
    _ => None
  }
}

///|
/// True when `s` has decimal integer literal shape: an optional leading `-`
/// followed by at least one digit and nothing else.
pub fn is_loop_bound_literal(s : String) -> Bool {
  let n = s.length()
  if n == 0 {
    return false
  }
  let mut i = 0
  if s[0] == 0x2D { // '-'
    if n == 1 {
      return false
    }
    i = 1
  }
  while i < n {
    let c = s[i].to_int()
    if c < 0x30 || c > 0x39 {
      return false
    }
    i = i + 1
  }
  true
}

///|
/// Overflow-safe decimal parse to Int64 (optional `-`). More than 18 digits
/// returns `None` — 10^18 < 2^63, so accepted values can never wrap in the
/// `end - start + 1` arithmetic done by `loop_instance_count`.
fn parse_loop_bound(s : String) -> Int64? {
  if !is_loop_bound_literal(s) {
    return None
  }
  let mut i = 0
  let mut neg = false
  if s[0] == 0x2D {
    neg = true
    i = 1
  }
  if s.length() - i > 18 {
    return None
  }
  let mut v = 0L
  while i < s.length() {
    v = v * 10L + (s[i].to_int() - 0x30).to_int64()
    i = i + 1
  }
  Some(if neg { -v } else { v })
}

///|
/// Parses a non-negative decimal integer literal that fits Int32; `None`
/// otherwise.
///
/// R244: the old body accumulated into Int32 without an overflow check, so a
/// long literal wrapped (`4294967297` -> `1`). `loop_mode` then saw a
/// "fits Int32" bound and marked the range `static`, and `expand_loops`
/// iterated the wrapped value — `--@loop i in 4294967297..4294967297
/// --expand-loops` silently emitted `1` instead of downgrading to dynamic.
fn parse_int_lit(s : String) -> Int32? {
  if s.is_empty() {
    return None
  }
  let mut n = 0
  let mut i = 0
  let limit = 2147483647
  while i < s.length() {
    let c = s[i].to_int()
    if c < 0x30 || c > 0x39 {
      return None
    }
    let d = c - 0x30
    // Compare before multiplying so the accumulator itself never wraps.
    if n > (limit - d) / 10 {
      return None
    }
    n = n * 10 + d
    i = i + 1
  }
  Some(n)
}

///|
/// Normalizes template source before any consumer reads it (R260/R262/R263).
///
/// Two editor preconditions must never reach the output:
///
/// * a leading **UTF-8 BOM** (`\u{FEFF}`) — PowerShell 5.1 / Notepad write it
///   by default, `trim()` does not remove it, and it used to ride inside the
///   first `Raw` segment: `emit-sql` printed a document starting with EF BB BF
///   (many DB clients reject that as a syntax error) and `plan.json` carried it
///   inside `statements[].text` / `plan.db`. Only the very first unit can be a
///   BOM — a U+FEFF elsewhere is content — so a single prefix strip is the
///   whole rule (same shape as R261 for `project.yaml`);
/// * **CRLF** line endings — the `\r` used to ride along inside `Raw` / SQL
///   segments, so a CRLF template produced plan bytes (`statements[].text`,
///   emitted SQL) that differ from the same template with LF, the cross-OS
///   drift AGENTS §7.3 rules out (`plan_hash` / golden comparison are LF-only).
///   Only `\r\n` pairs are folded; a lone `\r` inside a line is untouched.
///
/// R263: this is a public single source so paths that consume the **raw**
/// template text (not a `Document`) — the CLI read boundary, the dialect diff
/// report — normalize exactly like `scan` does instead of embedding the BOM /
/// CRLF verbatim. Idempotent: normalizing twice changes nothing.
pub fn normalize_source(text : String) -> String {
  let stripped = if text.has_prefix("\u{FEFF}") {
    text[1:].to_owned()
  } else {
    text
  }
  let sb = StringBuilder()
  let mut first = true
  for part in stripped.split("\n") {
    if !first {
      sb.write_string("\n")
    }
    first = false
    if part.has_suffix("\r") {
      sb.write_stringview(part[0:part.length() - 1])
    } else {
      sb.write_stringview(part)
    }
  }
  sb.to_string()
}
