// SPDX-License-Identifier: Apache-2.0
// vsql-mbt analyze: pass-through reporting (W1).

///|
/// Pass-through statistics for a scanned document.
///
/// A pass-through line is any input line the scanner did not recognize
/// as a `--@var` / `--@check` / `--@sql` / `--@save` annotation: SQL,
/// comments, blank lines and unknown `--@x` annotations. They are
/// emitted verbatim; this report counts them and records their lines.
pub struct PassThroughReport {
  total_lines : Int32
  pass_through_lines : Int32
  lines : Array[Int32]
}

///|
pub fn PassThroughReport::PassThroughReport(
  total_lines : Int32,
  pass_through_lines : Int32,
  lines : Array[Int32],
) -> PassThroughReport {
  { total_lines, pass_through_lines, lines, }
}

///|
pub fn pass_through_report(doc : @core.Document) -> PassThroughReport {
  let lines : Array[Int32] = []
  for seg in doc.segments {
    match seg {
      @core.Raw(_, line) => lines.push(line)
      _ => ()
    }
  }
  PassThroughReport(doc.segments.length(), lines.length(), lines)
}
