/*
 * sqlite bridge (native-stub): minimal @run sqlite evaluation.
 *
 * vsql_sqlite_eval executes the (already whitelisted, see the R274 gate in
 * sqlite_ffi.native.mbt::sqlite_eval) SQL against the db at `path` and writes
 * the single-column result rows joined by "," into `out` (NULL rows skipped,
 * capped at out_cap-1 bytes, NUL-terminated).
 *
 * The result must be exactly one column (§2.2 "必须单列"): `sqlite3_prepare_v2`
 * does not execute anything, so rejecting a multi-column statement here costs
 * no side effects (before R274 a `SELECT a, b` silently returned column a).
 *
 * Returns the written length, or a negative error code:
 *   -1 open failed   -2 step failed   -3 prepare failed
 *   -4 no columns    -5 buffer too small   -6 multi-column result
 */

#include <stdint.h>
#include "sqlite3.h"

int32_t vsql_buf_get(char *buf, int32_t i) {
  return (int32_t)(unsigned char)buf[i];
}

int32_t vsql_sqlite_eval(
  char *path,
  char *sql,
  char *out,
  int32_t out_cap
) {
  sqlite3 *db = 0;
  if (sqlite3_open(path, &db) != 0) {
    sqlite3_close(db);
    return -1;
  }
  sqlite3_stmt *st = 0;
  if (sqlite3_prepare_v2(db, sql, -1, &st, 0) != 0) {
    sqlite3_close(db);
    return -3;
  }
  if (sqlite3_column_count(st) < 1) {
    sqlite3_finalize(st);
    sqlite3_close(db);
    return -4;
  }
  /* §2.2: @run must select exactly one column — reject multi-column instead of
   * silently reading column 0. Nothing has been stepped yet, so no side effect. */
  if (sqlite3_column_count(st) > 1) {
    sqlite3_finalize(st);
    sqlite3_close(db);
    return -6;
  }
  int n = 0;
  int first = 1;
  int rc = sqlite3_step(st);
  int rows = 0;
  while (rc == 100 /* SQLITE_ROW */ && rows < 1000 /* limit 1000 */) {
    const unsigned char *t = sqlite3_column_text(st, 0);
    if (t != 0) {
      int len = 0;
      while (t[len] != 0) len++;
      if (!first && n < out_cap - 1) out[n++] = ',';
      for (int i = 0; i < len && n < out_cap - 1; i++) out[n++] = (char)t[i];
      first = 0;
    }
    rows++;
    rc = sqlite3_step(st);
  }
  /* rc==100 here means the 1000-row limit was hit: a legitimate truncation,
   * not an error. Any other non-DONE rc is a real failure. */
  if (rc != 101 /* SQLITE_DONE */ && rc != 100) {
    sqlite3_finalize(st);
    sqlite3_close(db);
    return -2;
  }
  out[n] = 0;
  sqlite3_finalize(st);
  sqlite3_close(db);
  return n;
}
