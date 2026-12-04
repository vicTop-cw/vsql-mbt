package vsql.runtime;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Dialect-to-JDBC-URL builders for the one-core-three-distributions runtime.
 *
 * <p>Supported dialect keys match plan.json {@code "dialect"} values:
 * {@code pg} / {@code postgres} / {@code postgresql}, {@code mysql},
 * {@code oracle}. Unknown or empty dialects have no JDBC mapping here —
 * the embedded sqlite path handles those (R2: URLs come from deployment
 * config, never from the compiler).</p>
 */
final class DialectUrls {

    private DialectUrls() {
    }

    /** Builds a JDBC url for the dialect, or returns null when unmapped. */
    static String build(String dialect, String host, int port, String database) {
        String d = normalize(dialect);
        switch (d) {
            case "pg":
                return "jdbc:postgresql://" + host + ":" + port + "/" + database;
            case "mysql":
                return "jdbc:mysql://" + host + ":" + port + "/" + database;
            case "oracle":
                return "jdbc:oracle:thin:@" + host + ":" + port + "/" + database;
            default:
                return null;
        }
    }

    /** Snapshot of the dialect coverage, for doctor/diagnostics output. */
    static Map<String, String> coverage() {
        Map<String, String> m = new LinkedHashMap<>();
        m.put("pg", "jdbc:postgresql://host:port/db");
        m.put("mysql", "jdbc:mysql://host:port/db");
        m.put("oracle", "jdbc:oracle:thin:@host:port/db");
        return m;
    }

    private static String normalize(String dialect) {
        if (dialect == null) {
            return "";
        }
        switch (dialect) {
            case "postgres":
            case "postgresql":
                return "pg";
            default:
                return dialect;
        }
    }
}
