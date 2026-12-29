// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: per-segment `--@dialect` rendering wiring (W6).

///|
/// Render with per-segment `--@dialect` wiring (W6): the normalized
/// dialect name selects the renderer (`select_dialect`) whose
/// `transform_statement` is applied to each body part; the `--@dialect`
/// line itself is dropped. Unsupported names (no renderer shipped) keep
/// verbatim pass-through — lint flags them as `W_DIALECT_UNSUPPORTED`.
/// Without any `--@dialect` the behavior matches `@core.render()`.
///
/// Both shipped renderers handle statement-level transforms per segment
/// (`--@dialect` wiring). Unlike `render()`, a body part goes through the
/// selected renderer, so dialect transforms apply per segment automatically.
pub fn render_dialect(
  doc : @core.Document,
  resolve_fragment : (String) -> Result[String, String],
) -> Result[String, @core.VsqlError] {
  let parts : Array[String] = []
  let mut renderer_name = ""
  let mut has_renderer = false
  // R282: `--@dialect` 是**段修饰符**,绑定紧随其后的那一段 SQL,用完即清空
  // (SYNTAX §4 前言 / USAGE §9:「三个段修饰注解只作用于紧随其后的那一段
  // SQL(吸附后清空)」)。旧实现把 has_renderer/renderer_name 一路带到文档
  // 结尾,于是第 2 段起全部被当成同一方言渲染 —— `--@dialect pg` 后跟两条
  // `INSERT OVERWRITE TABLE`,两条都被改写成 DELETE+INSERT,而 plan.json 的
  // `segments[].dialect` 只给第一段记了 pg:`--@dialect` 的声明面与执行面
  // 各说各话。作用域因此按「一个逻辑段」计:`--@block` / `--@loop` 整块是
  // 一个节点(体内多行同属一段),深度归零才算这一段结束。
  let mut region_depth : Int32 = 0
  let segs = doc.segments
  let mut i = 0
  while i < segs.length() {
    match segs[i] {
      Dialect(name, _, _) => {
        has_renderer = false
        renderer_name = ""
        match @core.parse_dialect_spec(name, 0) {
          Ok(normalized) =>
            match select_dialect(normalized) {
              Ok(_) => {
                renderer_name = normalized
                has_renderer = true
              }
              // 无渲染器(oracle 等):合法但 verbatim 透传,
              // lint 另报 W_DIALECT_UNSUPPORTED。
              Err(_) => ()
            }
          // 非法名字:scan 层已报 E_DIALECT_SYNTAX,这里忽略并透传。
          Err(_) => ()
        }
      }
      seg => {
        // Var/Save 行与 core render 一致被消费不输出。
        match seg {
          Var(_, _, _, _) => {
            i = i + 1
            continue
          }
          Save(_, _, _) => {
            i = i + 1
            continue
          }
          Render(_, _, _) => {
            i = i + 1
            continue
          }
          _ => ()
        }
        // 身体段:变量替换后过当前段方言的 transform_statement。
        let vars : Array[(String, @core.VarDef)] = []
        for v in doc.vars {
          vars.push(v)
        }
        let mut body_line : Int32 = 1
        let substituted = match seg {
          Sql(path, line, _) => {
            body_line = line
            let content = match resolve_fragment(path) {
              Err(msg) =>
                return Err(
                  @core.VsqlError(
                    "E_SQL_NO_FILE",
                    line,
                    "fragment not found: " + msg,
                  ),
                )
              Ok(c) => c
            }
            match @core.substitute_vars(strip_nl(content), vars, line) {
              Err(e) => return Err(e)
              Ok(c) => c
            }
          }
          Include(path, line, _) => {
            // 片段内联(A2):与 Sql 片段臂同语义,经当前段方言改写。
            body_line = line
            let content = match resolve_fragment(path) {
              Err(msg) =>
                return Err(
                  @core.VsqlError(
                    "E_SQL_NO_FILE",
                    line,
                    "fragment not found: " + msg,
                  ),
                )
              Ok(c) => c
            }
            match @core.substitute_vars(strip_nl(content), vars, line) {
              Err(e) => return Err(e)
              Ok(c) => c
            }
          }
          Raw(text, line) => {
            body_line = line
            match @core.substitute_vars(text, vars, line) {
              Err(e) => return Err(e)
              Ok(c) => c
            }
          }
          LoopStart(_, _, _, _, raw) => {
            // 循环头开启一个区块:体内的多行同属**一个**节点(AGENTS §4),
            // 段修饰符要覆盖整块,故区块不闭合前不清空。
            region_depth = region_depth + 1
            raw
          }
          LoopEnd(raw, _) => {
            if region_depth > 0 {
              region_depth = region_depth - 1
            }
            raw
          }
          Check(_, _, raw) => raw
          After(_, _, raw) => raw
          BlockStart(_, _, raw) => {
            region_depth = region_depth + 1
            raw
          }
          BlockEnd(raw, _) => {
            if region_depth > 0 {
              region_depth = region_depth - 1
            }
            raw
          }
          Transform(_, _, raw) => raw
          Sink(_, _, raw) => raw
          Var(_, _, _, _) => ""
          Save(_, _, _) => ""
          Dialect(_, _, _) => ""
          Render(_, _, _) => ""
        }
        if has_renderer {
          match select_dialect(renderer_name) {
            // R251: a segment may hold several top-level statements — rewrite
            // each one instead of only the first.
            //
            // R284: checked form — a dynamic Spark partition cannot become a
            // static DELETE; the old unchecked `transform_document` swallowed
            // the error and passed the Spark syntax through under `--@dialect pg`
            // (exit 0, no diagnostic), unlike CLI/MCP/playground (R277).
            Ok(d) =>
              match transform_document_checked(d, substituted) {
                Ok(sql) => parts.push(sql)
                Err(message) =>
                  return Err(
                    @core.VsqlError("E_DIALECT_PARTITION", body_line, message),
                  )
              }
            Err(_) => parts.push(substituted)
          }
        } else {
          parts.push(substituted)
        }
        // R282: 这一段用完了 —— 段修饰符的吸附作用域到此结束
        // (区块内 region_depth > 0,整块渲染完才清空)。
        if region_depth == 0 {
          has_renderer = false
          renderer_name = ""
        }
      }
    }
    i = i + 1
  }
  let body = join_parts(parts)
  if doc.ends_with_newline && !body.has_suffix("\n") {
    Ok(body + "\n")
  } else {
    Ok(body)
  }
}

///|
/// Joins rendered parts with newlines (包内等价于 core 的 join_by,
/// 跨包不可见故本地复制).
fn join_parts(parts : Array[String]) -> String {
  let sb = StringBuilder()
  let mut first = true
  for p in parts {
    if first {
      first = false
    } else {
      sb.write_string("\n")
    }
    sb.write_string(p)
  }
  sb.to_string()
}

///|
/// Strips trailing newlines (包内等价于 core 的 strip_trailing_newlines,
/// 跨包不可见故本地复制).
fn strip_nl(s : String) -> String {
  let mut t = s
  while t.has_suffix("\n") {
    t = t[0:t.length() - 1].to_owned()
  }
  t
}
