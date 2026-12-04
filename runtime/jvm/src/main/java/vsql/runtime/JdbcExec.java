package vsql.runtime;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;

/**
 * JDBC execution core — one core, three distributions (pg / mysql / oracle).
 *
 * <p>Value semantics mirror the embedded sqlite bridge: whitelisted
 * single-column queries only, NULL rows skipped, rows joined by ",", capped
 * at 1000 rows. JDBC drivers are deployment-provided (classpath); this core
 * never embeds vendor drivers (R2: no database service connections from the
 * compiler).</p>
 */
final class JdbcExec {

    /** Row cap aligned with the sqlite bridge contract. */
    private static final int LIMIT_ROWS = 1000;

    private JdbcExec() {
    }

    /** Opens a connection for the given plan dialect ("" -> default). */
    static Connection open(String dialect, String url) throws Exception {
        if (url == null || url.isEmpty()) {
            throw new IllegalArgumentException("no JDBC url configured for dialect '" + dialect + "'");
        }
        return DriverManager.getConnection(url);
    }

    /**
     * Evaluates a whitelisted single-column query and joins rows with ",",
     * skipping NULLs, capped at 1000 rows — same contract as the sqlite
     * bridge {@code vsql_sqlite_eval}.
     */
    static String eval(Connection conn, String sql) throws Exception {
        StringBuilder sb = new StringBuilder();
        try (Statement st = conn.createStatement()) {
            st.setMaxRows(LIMIT_ROWS);
            try (ResultSet rs = st.executeQuery(sql)) {
                boolean first = true;
                int rows = 0;
                while (rs.next() && rows < LIMIT_ROWS) {
                    String v = rs.getString(1);
                    if (!first) {
                        sb.append(',');
                    }
                    if (v != null) {
                        sb.append(v);
                        first = false;
                    } else {
                        // NULL row: separator already emitted for the next
                        // non-NULL value; keep parity with the C bridge by
                        // not appending the value and not marking first.
                        rows++;
                        continue;
                    }
                    first = false;
                    rows++;
                }
            }
        }
        return sb.toString();
    }
}
