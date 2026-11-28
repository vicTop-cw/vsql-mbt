// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: the Dialect trait.

///|
/// A SQL dialect: identifier quoting and statement-level transforms.
///
/// Implementations must be pure (no IO, no global state) so the dialect
/// layer stays portable across js and native backends. Adding a dialect
/// means adding one implementation of this trait.
pub trait Dialect {
  /// Stable dialect name, e.g. `"spark"`.
  fn name(Self) -> String

  /// Quotes an identifier for this dialect (e.g. backticks for Spark).
  fn escape_ident(Self, id : String) -> String

  /// Transforms rendered SQL text for this dialect.
  ///
  /// W1: applied to the whole rendered document; per-statement
  /// transforms arrive with statement splitting in W2.
  fn transform_statement(Self, stmt : String) -> String
}
