// SPDX-License-Identifier: Apache-2.0
// vsql-mbt tests: 行尾归一助手（LF）与金样读取入口（跨测试文件共享）。
//
// 为什么需要（2026-12-11 实测证据）：
// GitHub windows-latest runner 的检出配置是 core.autocrlf=true，会把仓库里
// LF 行尾的期望文件检出成 CRLF。金样比对是逐字节的，每行多出来的 '\r' 都
// 让整组用例变红。本地复现：正常检出 337/337 通过；用
// `git -c core.autocrlf=true checkout-index` 模拟 CRLF 检出后 68/337 全红，
// 报 "golden mismatch for ..." / "lint golden mismatch" / "preflight golden
// mismatch"，diff 形态就是 `"...\r\n" != "...\n"`。
//
// 为什么不只靠 .gitattributes：
// 评审与用户的本地 git 配置不可控（core.autocrlf 可能是 true / input /
// false，也有人直接下载 zip 源码包）。按 AGENTS.md §7.3「CRLF/LF 会漂
// plan_hash 与逐字节比对 → 统一 LF 归一后再哈希/比对」，这里在**读取侧**
// 统一归一：无论检出成什么样，读进来的都是同一份内容。
// .gitattributes 只作为第一道防线（让新检出直接就是 LF），不是唯一依赖。
//
// 归一范围：只把 CRLF 归一成 LF。孤立的 '\r'（老 Mac 行尾）保持原样——
// 它不是本仓生成的行终止符，擅自改会掩盖真实内容差异。

///|
/// CRLF → LF 归一。已是 LF 的输入原样返回（逐行扫描，不动其它内容）。
fn normalize_lf(s : String) -> String {
  let out = StringBuilder()
  let mut first = true
  for part in s.split("\n") {
    let mut line = part.to_owned()
    while line.has_suffix("\r") {
      line = line[0:line.length() - 1].to_owned()
    }
    if !first {
      out.write_stringview("\n")
    }
    first = false
    out.write_stringview(line)
  }
  out.to_string()
}

///|
/// 读文件并把行尾归一成 LF。读不到直接 abort（带上路径，便于定位）。
fn read_text_lf(p : String) -> String {
  let raw = @xfs.read_file_to_string(p) catch {
    _ => abort("cannot read golden file: " + p)
  }
  normalize_lf(raw)
}

///|
/// 读文件并把行尾归一成 LF。读不到返回 Err，**不 abort**——片段解析器要把
/// "片段缺失"作为渲染错误上报（与 CLI 行为一致），不能让测试直接崩掉。
fn try_read_text_lf(p : String) -> Result[String, String] {
  let raw = @xfs.read_file_to_string(p) catch {
    _ => return Err("cannot read file: " + p)
  }
  Ok(normalize_lf(raw))
}

///|
test "eol normalize_lf: CRLF 归一，孤立 CR 保留，LF 原样" {
  assert_eq(normalize_lf("a\r\nb\r\n"), "a\nb\n")
  assert_eq(normalize_lf("a\nb\n"), "a\nb\n")
  assert_eq(normalize_lf("a\rb"), "a\rb")
  assert_eq(normalize_lf(""), "")
  assert_eq(normalize_lf("\r\n"), "\n")
}
