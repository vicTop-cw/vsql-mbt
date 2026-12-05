package vsql.runtime;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Dependency-free extraction of plan.json statistics (W8 increment).
 *
 * <p>Deliberately a thin, string-level probe — the full contract parse lands
 * with the JDBC execution core. Keys extracted:
 * {@code version} (int), {@code template} (string) and the distribution of
 * {@code "dialect": "..."} values across segments/statements.</p>
 */
final class PlanStats {

    private PlanStats() {
    }

    /** Extracts stats from raw plan.json text. */
    static Map<String, String> stats(String json) {
        Map<String, String> out = new LinkedHashMap<>();
        out.put("version", match(json, "\"version\"\\s*:\\s*([0-9]+)"));
        out.put("template", match(json, "\"template\"\\s*:\\s*\"([^\"]*)\""));

        Map<String, Integer> dialects = new LinkedHashMap<>();
        Matcher m = Pattern.compile("\"dialect\"\\s*:\\s*\"([^\"]*)\"").matcher(json);
        while (m.find()) {
            String key = m.group(1).isEmpty() ? "(default)" : m.group(1);
            dialects.merge(key, 1, Integer::sum);
        }
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, Integer> e : dialects.entrySet()) {
            if (sb.length() > 0) {
                sb.append(", ");
            }
            sb.append(e.getKey()).append("=").append(e.getValue());
        }
        out.put("dialects", sb.toString());
        return out;
    }

    /** Extracts the rendered SQL text of each statement, in plan order. */
    static java.util.List<String> statements(String json) {
        java.util.List<String> out = new java.util.ArrayList<>();
        Matcher m = Pattern.compile("\"text\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"").matcher(json);
        while (m.find()) {
            out.add(m.group(1).replace("\\\\", "\u0000").replace("\\\"", "\"").replace("\\n", "\n").replace("\u0000", "\\"));
        }
        return out;
    }

    /** Extracts the (name, value) pairs of plan variables, in plan order. */
    static Map<String, String> vars(String json) {
        Map<String, String> out = new LinkedHashMap<>();
        Matcher m = Pattern.compile("\"name\"\\s*:\\s*\"([^\"]*)\"\\s*,\\s*\"value\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"").matcher(json);
        while (m.find()) {
            out.put(m.group(1), m.group(2));
        }
        return out;
    }

    /** Extracts lineage edges (kind -> table) from all deps arrays, in plan order. */
    static java.util.List<String> deps(String json) {
        java.util.List<String> out = new java.util.ArrayList<>();
        Matcher m = Pattern.compile("\"kind\"\\s*:\\s*\"([^\"]*)\"\\s*,\\s*\"table\"\\s*:\\s*\"([^\"]*)\"").matcher(json);
        while (m.find()) {
            out.add(m.group(2) + " (" + m.group(1) + ")");
        }
        return out;
    }

    /** Extracts segment keys with their dialect, in plan order. */
    static java.util.List<String> segments(String json) {
        java.util.List<String> out = new java.util.ArrayList<>();
        Matcher keys = Pattern.compile("\"key\"\\s*:\\s*\"([^\"]*)\"").matcher(json);
        Matcher dias = Pattern.compile("\"dialect\"\\s*:\\s*\"([^\"]*)\"").matcher(json);
        java.util.List<String> ks = new java.util.ArrayList<>();
        while (keys.find()) {
            ks.add(keys.group(1));
        }
        java.util.List<String> ds = new java.util.ArrayList<>();
        while (dias.find()) {
            ds.add(dias.group(1));
        }
        for (int i = 0; i < ks.size(); i++) {
            String d = i < ds.size() ? ds.get(i) : "";
            out.add(ks.get(i) + " [" + (d.isEmpty() ? "(default)" : d) + "]");
        }
        return out;
    }

    private static String match(String json, String regex) {
        Matcher m = Pattern.compile(regex).matcher(json);
        return m.find() ? m.group(1) : "";
    }
}
