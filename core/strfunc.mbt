// SPDX-License-Identifier: Apache-2.0
// vsql-mbt core: `--@var` bind-期字符串函数求值器（R233/R234）。
//
// 语法（R232 裁定，docs/var_string_funcs_plan_20261216.md）：
//   NAME <- func(arg, arg...)  // func 为已知字符串函数，args 为字面量/已绑定变量
// R233 核心：upper/lower/trim/ltrim/rtrim/length/replace/split
// R234 格式化：concat/format/sprintf/join/pad/pad_left/pad_right/repeat/substr
// 未识别函数名 → UnknownFunc（对齐防漂移处置原则）。
// 纯函数实现，无 IO，js/native/wasm 三后端可测。

///|
/// R270: 绑定期字符串函数输出的字符上限。`repeat('ab','2147483647')` 与
/// `pad('x','2147483647')` 旧实现按次数/宽度逐字符物化 —— 2^31 次循环让
/// `emit-sql` 直接挂死(实测 8s 无返回)、内存爆掉，而这类绑定期变量
/// 本来只承载日期/标识/分隔符等元数据。超过该长度的「结果」必是笔误，
/// 按 `BadArg` 拒绝(lenient 调用方回退原样透传，不阻断)。
/// 注意：这里约束的是**输出规模**，不是语法上限——合法的小规模调用不受影响。
const MAX_STRFUNC_OUTPUT : Int32 = 1000000

///|
/// 字符串函数求值错误。
pub enum StrFuncError {
  /// 未识别的函数名
  UnknownFunc(String)
  /// 参数数量不匹配
  ArgCount(String, Int32)
  /// 参数非法（如 split 分隔符为空）
  BadArg(String, String)
}

///|
/// 一级核心 + 二级格式化拼接函数。
/// split/join 返回逗号拼接（对齐 vlist 语义）。
pub fn eval_str_func(
  name : String,
  args : Array[String],
) -> Result[String, StrFuncError] {
  match name {
    "upper" => {
      if args.length() != 1 {
        return Err(ArgCount(name, 1))
      }
      let r = args[0].to_upper()
      return Ok(r)
    }
    "lower" => {
      if args.length() != 1 {
        return Err(ArgCount(name, 1))
      }
      let r = args[0].to_lower()
      return Ok(r)
    }
    "trim" => {
      if args.length() != 1 {
        return Err(ArgCount(name, 1))
      }
      let r = String::from_array(
        trim_chars(args[0].to_array(), true, true).exact_view(),
      ).to_string()
      return Ok(r)
    }
    "ltrim" => {
      if args.length() != 1 {
        return Err(ArgCount(name, 1))
      }
      let r = String::from_array(
        trim_chars(args[0].to_array(), true, false).exact_view(),
      ).to_string()
      return Ok(r)
    }
    "rtrim" => {
      if args.length() != 1 {
        return Err(ArgCount(name, 1))
      }
      let r = String::from_array(
        trim_chars(args[0].to_array(), false, true).exact_view(),
      ).to_string()
      return Ok(r)
    }
    "length" => {
      if args.length() != 1 {
        return Err(ArgCount(name, 1))
      }
      // R249: 文档裁定的语义是「字符长度」(码点数)，旧实现取 UTF-16 码元数
      // (`length('😀')` = 2)。与 substr/indexof 改按码点后保持同一坐标系。
      let r = args[0].char_length().to_string()
      return Ok(r)
    }
    "replace" => {
      if args.length() != 3 {
        return Err(ArgCount(name, 3))
      }
      let r = args[0].replace_all(old=args[1], new=args[2])
      return Ok(r)
    }
    "split" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      if args[1].is_empty() {
        return Err(BadArg("split", "separator must not be empty"))
      }
      let parts = split_by(args[0], args[1])
      let r = join_with(parts, ",")
      return Ok(r)
    }
    // === R234: 格式化与拼接 ===
    "concat" => {
      if args.length() < 1 {
        return Err(ArgCount(name, 1))
      }
      let sb = StringBuilder()
      for a in args {
        sb.write_string(a)
      }
      let r = sb.to_string()
      return Ok(r)
    }
    "format" | "sprintf" => {
      if args.length() < 1 {
        return Err(ArgCount(name, 1))
      }
      // 模板填充：{0}/{1} 位号替换（对齐 vools formatEx 简化版）
      // R243: 模板文本按整段复制——旧实现逐字符 `tmpl[i:i+1]` 重建，
      // 非 BMP 字符（emoji）会被拆成孤立码元后静默丢失
      // （`format('😀{0}','x')` 只输出 `x`）。
      let tmpl = args[0]
      let sb = StringBuilder()
      let mut i = 0
      let mut seg = 0
      let len = tmpl.length()
      while i < len {
        let c = tmpl[i].to_int()
        if c == 123 { // '{'
          if i > seg {
            sb.write_stringview(tmpl[seg:i])
          }
          let mut j = i + 1
          while j < len && tmpl[j].to_int() != 125 {
            j = j + 1
          }
          if j < len {
            let idx_str = tmpl[i + 1:j].to_owned()
            let idx = str_parse_int(idx_str)
            match idx {
              Some(k) if k >= 0 && k < args.length() - 1 =>
                sb.write_string(args[k + 1])
              _ => sb.write_string("{" + idx_str + "}")
            }
            i = j + 1
            seg = i
          } else {
            // 未闭合 `{`：其余文本原样保留（含非 BMP）。
            sb.write_stringview(tmpl[i:])
            i = len
            seg = len
          }
        } else {
          i = i + 1
        }
      }
      if seg < len {
        sb.write_stringview(tmpl[seg:])
      }
      let r = sb.to_string()
      return Ok(r)
    }
    "join" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      // args[0] 是 `split` 产出的逗号分隔列表，args[1] 是目标分隔符：
      // `join('a,b', ';')` → `a;b`。旧实现把两参数用反（按 args[1] 切分、
      // 再用逗号拼回），任何分隔符都被静默还原成逗号（R243）。
      let parts = split_by(args[0], ",")
      let r = join_with(parts, args[1])
      return Ok(r)
    }
    "pad" | "pad_left" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      let pw = str_parse_int(args[1])
      let w = match pw {
        Some(v) => v
        None => return Err(BadArg(name, "width must be an integer"))
      }
      // R270: 宽度直接决定补零次数(逐字符物化)，必须先于循环判域，
      // 否则 `pad('x','2147483647')` 会挂死(见 MAX_STRFUNC_OUTPUT)。
      if w > MAX_STRFUNC_OUTPUT {
        return Err(
          BadArg(name, "width exceeds the 1000000-character output limit"),
        )
      }
      let s = args[0]
      // R249: 宽度按字符(码点)计，与 length 同坐标系；码元数会让 emoji 多占宽度。
      let sl = s.char_length()
      if sl >= w {
        return Ok(s)
      } else {
        let fill = w - sl
        let sb = StringBuilder()
        let mut i = 0
        while i < fill {
          sb.write_char('0')
          i = i + 1
        }
        sb.write_string(s)
        let r = sb.to_string()
        return Ok(r)
      }
    }
    "pad_right" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      let pw = str_parse_int(args[1])
      let w = match pw {
        Some(v) => v
        None => return Err(BadArg(name, "width must be an integer"))
      }
      // R270: 同 pad —— 宽度先判域再物化。
      if w > MAX_STRFUNC_OUTPUT {
        return Err(
          BadArg(name, "width exceeds the 1000000-character output limit"),
        )
      }
      let s = args[0]
      // R249: 宽度按字符(码点)计，见 pad 分支。
      let sl = s.char_length()
      if sl >= w {
        return Ok(s)
      } else {
        let fill = w - sl
        let sb = StringBuilder()
        sb.write_string(s)
        let mut i = 0
        while i < fill {
          sb.write_char('0')
          i = i + 1
        }
        let r = sb.to_string()
        return Ok(r)
      }
    }
    "repeat" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      let pn = str_parse_int(args[1])
      let n = match pn {
        Some(v) => v
        None => return Err(BadArg(name, "count must be an integer"))
      }
      let s = args[0]
      // R270: 输出规模 = 字符数 × 次数，必须先用 Int64 判域再进循环：
      // 旧实现直接 `while i < n` 写满 n 遍，`repeat('ab','2147483647')`
      // 挂死(见 MAX_STRFUNC_OUTPUT)。负次数保持原语义(空串)。
      if n > 0 &&
        s.char_length().to_int64() * n.to_int64() >
        MAX_STRFUNC_OUTPUT.to_int64() {
        return Err(
          BadArg(
            name, "repeated length exceeds the 1000000-character output limit",
          ),
        )
      }
      let sb = StringBuilder()
      let mut i = 0
      while i < n {
        sb.write_string(s)
        i = i + 1
      }
      let r = sb.to_string()
      return Ok(r)
    }
    "substr" => {
      if args.length() < 2 {
        return Err(ArgCount(name, 2))
      }
      let s = args[0]
      // R249: start/length 以字符(码点)为坐标。旧实现按 UTF-16 码元切片，
      // `substr('😀abc','0','1')` 切出孤立高代理项后被静默丢弃（返回空串），
      // `substr('😀abc','1')` 也拿到半个代理项；非 BMP 数据被无声截断。
      let cps = s.to_array()
      let sl = cps.length()
      let ps = str_parse_int(args[1])
      let start = match ps {
        Some(v) => v
        None => return Err(BadArg(name, "start must be an integer"))
      }
      // R238: 负长度显式拒绝，防切片端点倒置（native 可能 panic）。
      let n = if args.length() > 2 {
        match str_parse_int(args[2]) {
          Some(v) if v >= 0 => v
          Some(_) => return Err(BadArg(name, "length must be non-negative"))
          None => return Err(BadArg(name, "length must be an integer"))
        }
      } else {
        -1 // 缺省长度，下面按有效起点算到串尾
      }
      let st = if start < 0 { sl + start } else { start }
      // R238 回归锁：起点越界（far-negative 或超出串尾）→ 空串；
      // 不做钳制（钳 0 会把 far-negative 变成整串，native/js 行为分叉）。
      if st < 0 || st > sl {
        let r = ""
        return Ok(r)
      }
      // 缺省长度以「有效起点」为基准，旧实现用原始 start，起点越界时算出负长。
      let n = if n < 0 { sl - st } else { n }
      // R243: 先把长度钳到「起点到串尾」的余量再求和——`st + n` 在 n 取
      // Int32 最大值（2147483647）时会回绕成负数，越界终点判定失效，
      // `substr('abc','1','2147483647')` 静默返回空串而非 "bc"。
      let remaining = sl - st
      let n = if n > remaining { remaining } else { n }
      let en = st + n
      let sb = StringBuilder()
      let mut k = st
      while k < en {
        sb.write_char(cps[k])
        k = k + 1
      }
      let r = sb.to_string()
      return Ok(r)
    }
    // === R235: 提取与判断（返回 "true"/"false" 或计数） ===
    "contains" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      let r = if args[0].contains(args[1]) { "true" } else { "false" }
      return Ok(r)
    }
    "startswith" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      let s = args[0]
      let p = args[1]
      let r = if s.length() >= p.length() && s[0:p.length()] == p {
        "true"
      } else {
        "false"
      }
      return Ok(r)
    }
    "endswith" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      let s = args[0]
      let p = args[1]
      let sl = s.length()
      let pl = p.length()
      let r = if sl >= pl && s[sl - pl:] == p { "true" } else { "false" }
      return Ok(r)
    }
    "indexof" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      let idx = args[0].find(args[1])
      let r = match idx {
        // R249: `find` 返回 UTF-16 码元偏移；对外统一为字符(码点)下标，
        // 与 length/substr 同坐标系（`indexof('😀a','a')` = 1，不是 2）。
        Some(v) => args[0][0:v].char_length().to_string()
        None => "-1"
      }
      return Ok(r)
    }
    "count" => {
      if args.length() != 2 {
        return Err(ArgCount(name, 2))
      }
      let s = args[0]
      let sub = args[1]
      let sl = sub.length()
      let mut cnt = 0
      if sl > 0 {
        let len = s.length()
        let mut i = 0
        while i <= len - sl {
          if s[i:i + sl] == sub {
            cnt = cnt + 1
            i = i + sl
          } else {
            i = i + 1
          }
        }
      }
      let r = cnt.to_string()
      return Ok(r)
    }
    _ => return Err(UnknownFunc(name))
  }
}

///|
/// 修剪空白字符（left/right 分别控制）
fn trim_chars(chars : Array[Char], left : Bool, right : Bool) -> Array[Char] {
  let mut l = 0
  let mut r = chars.length()
  if left {
    while l < r {
      let c = chars[l].to_int()
      if c == 32 || c == 9 || c == 10 || c == 13 {
        l = l + 1
      } else {
        break
      }
    }
  }
  if right {
    while r > l {
      let c = chars[r - 1].to_int()
      if c == 32 || c == 9 || c == 10 || c == 13 {
        r = r - 1
      } else {
        break
      }
    }
  }
  let out : Array[Char] = []
  let mut i = l
  while i < r {
    out.push(chars[i])
    i = i + 1
  }
  out
}

///|
/// 拼接数组为字符串（指定分隔符）
fn join_with(parts : Array[String], sep : String) -> String {
  let sb = StringBuilder()
  let mut i = 0
  for p in parts {
    if i > 0 {
      sb.write_string(sep)
    }
    sb.write_string(p)
    i = i + 1
  }
  sb.to_string()
}

///|
/// 解析整数字符串（支持负号，失败或越界返回 None）。
/// R239：加 Int32 越界判定——旧实现直接累乘，`4294967297` 会回绕成 1，
/// 于是 `repeat('ab','4294967297')` 静默产出 `ab`（错值且无告警）。
fn str_parse_int(s : String) -> Int32? {
  let len = s.length()
  if len == 0 {
    return None
  }
  let mut i = 0
  let mut neg = false
  if s[0].to_int() == 45 { // '-'
    neg = true
    i = 1
  }
  let mut val = 0
  let mut has_digit = false
  // 幅值上限取 Int32 正向边界（负号侧同样按幅值判，`-2147483648` 这类
  // 边界本身对宽度/计数无意义，一并按越界拒绝，避免回绕成负值）。
  let limit = 2147483647
  while i < len {
    let c = s[i].to_int()
    if c >= 48 && c <= 57 {
      let d = c - 48
      // val * 10 + d > limit ⇒ 越界（先比再乘，避免自身回绕）。
      if val > (limit - d) / 10 {
        return None
      }
      val = val * 10 + d
      has_digit = true
    } else {
      return None
    }
    i = i + 1
  }
  if !has_digit {
    return None
  }
  Some(if neg { -val } else { val })
}

///|
/// R236: 顶层逗号切分（引号内逗号不切，用于函数参数列表）
fn split_top_commas(s : String) -> Array[String] {
  let out : Array[String] = []
  let len = s.length()
  let mut start = 0
  let mut depth = 0
  let mut in_quote = false
  let mut i = 0
  while i < len {
    let c = s[i].to_int()
    if in_quote {
      if c == 39 { // '
        in_quote = false
      }
    } else if c == 39 {
      in_quote = true
    } else if c == 40 { // (
      depth = depth + 1
    } else if c == 41 { // )
      depth = depth - 1
    } else if c == 44 && depth == 0 { // ,
      out.push(s[start:i].trim().to_owned())
      start = i + 1
    }
    i = i + 1
  }
  out.push(s[start:].trim().to_owned())
  out
}

///|
/// R236: 嵌套调用求值（`upper(trim(' x '))` 形态）
/// args 为原始字符串数组（可能含嵌套函数调用），逐参求值后调 eval_str_func。
fn eval_str_func_nested(
  name : String,
  raw_args : Array[String],
  vars : Array[(String, VarDef)],
  depth : Int32,
) -> Result[String, StrFuncError] {
  // 先按顶层逗号切分原始参数字符串
  let resolved : Array[String] = []
  for ra in raw_args {
    let t = ra.trim().to_owned()
    let quoted = t.length() >= 2 && t[0] == 39 && t[t.length() - 1] == 39
    if quoted {
      // 引号字面量：去引号（先于嵌套判定——'abc)' 这类以 ) 结尾的字面量）
      resolved.push(t[1:t.length() - 1].to_owned())
    } else if t.length() >= 3 && t[t.length() - 1] == 0x29 && t.contains("(") {
      // 嵌套函数调用：整个参数是完整调用表达式，递归求值
      // （勿切内层——内层可能是字面量，如 trim(' x ') 的 ' x '）
      match eval_str_func_expr(t, vars, depth=depth + 1) {
        Ok(v) => resolved.push(v)
        Err(e) => return Err(e)
      }
    } else if is_ident(t) && find_var(vars, t) is Some(def) {
      // 嵌套变量引用：递归求值（防循环，深度限 5）
      // R238: 深度必须真递增——旧实现每次传 0（自引用 A <- upper(A) 无限递归）。
      resolved.push(resolve_var_value(def, vars, depth + 1))
    } else {
      resolved.push(t)
    }
  }
  eval_str_func(name, resolved)
}

///|
/// R237: 变量值递归求值（嵌套引用防循环，深度限 5）
fn resolve_var_value(
  def : VarDef,
  vars : Array[(String, VarDef)],
  depth : Int32,
) -> String {
  if depth > 5 {
    return def.value.to_string()
  }
  if def.kind == "expr" &&
    def.value.contains("(") &&
    def.value[def.value.length() - 1:] == ")" {
    match eval_str_func_expr(def.value, vars, depth=depth + 1) {
      Ok(v) => v
      Err(_) => def.value.to_string()
    }
  } else {
    def.value.to_string()
  }
}

///|
/// R236: 解析 `func(args)` 表达式字符串并求值（嵌套支持）。
/// `depth` 为变量引用求值深度（R238：自引用防死循环），外部调用可缺省 0。
fn eval_str_func_expr(
  expr : String,
  vars : Array[(String, VarDef)],
  depth~ : Int32 = 0,
) -> Result[String, StrFuncError] {
  let e = expr.trim().to_owned()
  // R238: 从左往右找顶层（引号外、深度 0）的首个 '(' —— 即函数名后的开括号。
  // 旧实现从右往左纯数括号、不避引号，`concat('abc)', 'x')` 的引号内 ')' 会被
  // 误计入深度，导致配对失败（回归锁：strfunc_wbtest.mbt 引号内右括号用例）。
  let len = e.length()
  if len < 2 || e[len - 1] != 0x29 {
    return Err(BadArg("expr", "not a function call: " + e))
  }
  let mut p = -1
  let mut in_quote = false
  let mut k = 0
  while k < len {
    let c = e[k].to_int()
    if in_quote {
      if c == 39 { // '
        in_quote = false
      }
    } else if c == 39 {
      in_quote = true
    } else if c == 40 { // (
      p = k
      break
    }
    k += 1
  }
  if p < 0 {
    return Err(BadArg("expr", "unbalanced parens: " + e))
  }
  let name = e[0:p].trim().to_owned()
  let args_str = e[p + 1:len - 1].to_owned()
  let args = if args_str.trim().is_empty() {
    []
  } else {
    split_top_commas(args_str)
  }
  eval_str_func_nested(name, args, vars, depth)
}

///|
/// 按分隔符切分（无正则，字面匹配）
fn split_by(s : String, sep : String) -> Array[String] {
  let out : Array[String] = []
  let sl = sep.length()
  if sl == 0 {
    out.push(s)
    return out
  }
  let mut start = 0
  let len = s.length()
  let mut i = 0
  while i <= len - sl {
    if s[i:i + sl] == sep {
      out.push(s[start:i].to_owned())
      start = i + sl
      i = i + sl
    } else {
      i = i + 1
    }
  }
  out.push(s[start:].to_owned())
  out
}
