// SPDX-License-Identifier: Apache-2.0
// vsql-mbt dialect: `--@dialect` renderer selection (P2, S7).

///|
/// Selects the renderer for a normalized `--@dialect` name (S7):
/// `spark` -> SparkDialect, `pg` -> PostgresDialect. Other valid names
/// (sqlite|mysql|oracle) are `E_DIALECT_UNSUPPORTED` — legal for the
/// Clip-side runtime, but this repo ships no renderer (lint flags them
/// as `W_DIALECT_UNSUPPORTED`).
///
/// W1 限制:现有 `transform_statement` 是整文档级;段级 `--@dialect` 的
/// 渲染生效依赖 W2 语句切分,本阶段只做选择与标注。
pub fn select_dialect(name : String) -> Result[&Dialect, String] {
  match name {
    "spark" => Ok(SparkDialect() as &Dialect)
    "pg" => Ok(PostgresDialect() as &Dialect)
    "mysql" => Ok(MysqlDialect() as &Dialect)
    _ => Err("E_DIALECT_UNSUPPORTED: no renderer for dialect: " + name)
  }
}
