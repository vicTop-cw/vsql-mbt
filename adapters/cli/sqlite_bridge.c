/*
 * sqlite bridge (native-stub): minimal @run sqlite evaluation.
 *
 * vsql_sqlite_eval executes the (already whitelisted) SQL against the db
 * at `path` and writes the single-column result rows joined by "," into
 * `out` (NULL rows skipped, capped at out_cap-1 bytes, NUL-terminated).
 * Returns the written length, or a negative error code:
 *   -1 open failed   -2 step failed   -3 prepare failed
 *   -4 no columns    -5 buffer too small
 */

typedef struct sqlite3 sqlite3;
typedef struct sqlite3_stmt sqlite3_stmt;

extern int sqlite3_open(const char *path, sqlite3 **db);
extern int sqlite3_prepare_v2(
  sqlite3 *db,
  const char *sql,
  int n,
  sqlite3_stmt **st,
  const char **tail
);
extern int sqlite3_step(sqlite3_stmt *st);
extern int sqlite3_column_count(sqlite3_stmt *st);
extern const unsigned char *sqlite3_column_text(sqlite3_stmt *st, int i);
extern int sqlite3_finalize(sqlite3_stmt *st);
extern int sqlite3_close(sqlite3 *db);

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
  if (rc != 101 /* SQLITE_DONE */) {
    sqlite3_finalize(st);
    sqlite3_close(db);
    return -2;
  }
  out[n] = 0;
  sqlite3_finalize(st);
  sqlite3_close(db);
  return n;
}
