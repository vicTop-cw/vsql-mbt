///|
/// 渲染守卫(Clip `--@render` 对拍): 段正文的实际渲染引用提取。
///
/// refs: 占位符引用(`${X}` / `$X` / `{X}` 三形态)去重列表, 顺序保留。
/// 转义(`$$` / `{{…}}`)与字面量(`{N}` 数字量词、引号型字面量)不计入,
/// 与 Clip `render_sites` 的 literals 语义一致。
pub fn render_sites(text : String) -> Array[String] {
  let refs : Array[String] = []
  let seen : Array[String] = []
  let n = text.length()
  let mut i = 0
  while i < n {
    let ch = text[i]
    if ch == '$' {
      if i + 1 < n && text[i + 1] == '$' {
        // $$ 转义: 跳过并吞掉紧跟的 {...} 字面量
        i += 2
        if i < n && text[i] == '{' {
          while i < n && text[i] != '}' {
            i += 1
          }
          i += 1
        }
        continue
      }
      if i + 1 < n && text[i + 1] == '{' {
        // ${X}
        let end = find_closing_brace(text, i + 1)
        if end < 0 {
          i += 1
          continue
        }
        push_ref(refs, seen, slice_text(text, i + 2, end))
        i = end + 1
        continue
      }
      // $X 裸标识符
      let mut end = i + 1
      while end < n && is_ident_char(text[end]) {
        end += 1
      }
      if end > i + 1 {
        push_ref(refs, seen, slice_text(text, i + 1, end))
        i = end
        continue
      }
      i += 1
      continue
    }
    if ch == '{' {
      // {X}: X 为标识符时是占位符; 数字/引号型为字面量(排除)
      let end = find_closing_brace(text, i)
      if end < 0 {
        i += 1
        continue
      }
      let inner = slice_text(text, i + 1, end)
      let t = inner.trim().to_owned()
      // 单花括号形态:标识符是占位符;日期算术(`{run_date-1}`)渲染层同样
      // 会求值(substitute_vars 的 is_date_expr 分支),故也必须计入——
      // 否则 `--@render none` 对「实际会被替换」的段静默通过(BUG-55)。
      if is_ident(t) || is_date_expr(t) {
        push_ref(refs, seen, t)
      }
      i = end + 1
      continue
    }
    i += 1
  }
  refs
}

///|
/// `--@render` 三态断言(Clip `check_render_declaration` 对拍):
/// - `auto`: 直接通过
/// - `none`: refs 非空 -> E_RENDER_GUARD
/// - `vars=a,b`: 双向白名单(missing / extra) -> E_RENDER_GUARD
pub fn check_render_declaration(
  decl : String,
  refs : Array[String],
) -> Result[Unit, VsqlError] {
  if decl == "auto" {
    return Ok(())
  }
  if decl == "none" {
    if refs.length() > 0 {
      return Err(
        VsqlError(
          "E_RENDER_GUARD",
          0,
          "--@render none 但段内存在渲染引用：" + join_refs(refs),
        ),
      )
    }
    return Ok(())
  }
  if decl.has_prefix("vars=") {
    let declared : Array[String] = []
    for x in decl["vars=".length():].split(",") {
      let x = x.trim().to_owned()
      if x != "" {
        declared.push(x)
      }
    }
    let missing : Array[String] = []
    for r in refs {
      if !contains_str(declared, r) {
        missing.push(r)
      }
    }
    let extra : Array[String] = []
    for d in declared {
      if !contains_str(refs, d) {
        extra.push(d)
      }
    }
    if missing.length() > 0 || extra.length() > 0 {
      let msg = StringBuilder()
      msg.write_string("--@render vars 与实际不一致：")
      let mut first = true
      if missing.length() > 0 {
        msg.write_string("未声明的实际引用=")
        msg.write_string(join_refs(missing))
        first = false
      }
      if extra.length() > 0 {
        if !first {
          msg.write_string("；")
        }
        msg.write_string("声明了但未出现=")
        msg.write_string(join_refs(extra))
      }
      return Err(VsqlError("E_RENDER_GUARD", 0, msg.to_string()))
    }
    return Ok(())
  }
  Err(VsqlError("E_RENDER_GUARD", 0, "非法 --@render 声明：" + decl))
}

///|
/// 文档级 refs 全集(Raw 段; fragment 内部的 refs 不计入——v1 披露)。
pub fn collect_refs(doc : Document) -> Array[String] {
  let refs : Array[String] = []
  for seg in doc.segments {
    match seg {
      Raw(text, _) =>
        for r in render_sites(text) {
          if !contains_str(refs, r) {
            refs.push(r)
          }
        }
      _ => ()
    }
  }
  refs
}

///|
/// 段级 refs(行范围 [start_line, end_line] 内的 Raw 行)——渲染守卫的
/// 段级作用域(Clip seg.render_decl 对拍)。
pub fn collect_refs_range(
  doc : Document,
  start_line : Int32,
  end_line : Int32,
) -> Array[String] {
  let refs : Array[String] = []
  for seg in doc.segments {
    match seg {
      Raw(text, line) =>
        if line >= start_line && line <= end_line {
          for r in render_sites(text) {
            if !contains_str(refs, r) {
              refs.push(r)
            }
          }
        }
      _ => ()
    }
  }
  refs
}

///|
fn push_ref(refs : Array[String], seen : Array[String], expr : String) -> Unit {
  if contains_str(seen, expr) {
    return
  }
  seen.push(expr)
  refs.push(expr)
}

///|
fn contains_str(arr : Array[String], v : String) -> Bool {
  for x in arr {
    if x == v {
      return true
    }
  }
  false
}

///|
fn join_refs(refs : Array[String]) -> String {
  let sb = StringBuilder()
  let mut first = true
  for r in refs {
    if !first {
      sb.write_char(',')
    }
    sb.write_string(r)
    first = false
  }
  sb.to_string()
}

///|
fn find_closing_brace(text : String, start : Int32) -> Int32 {
  let n = text.length()
  let mut i = start
  while i < n {
    if text[i] == '}' {
      return i
    }
    i += 1
  }
  -1
}

///|
fn slice_text(text : String, start : Int32, end : Int32) -> String {
  text[start:end].to_owned()
}

///|
fn is_ident_char(code : UInt16) -> Bool {
  let c = code.to_int()
  c == 95 ||
  (c >= 65 && c <= 90) ||
  (c >= 97 && c <= 122) ||
  (c >= 48 && c <= 57)
}
