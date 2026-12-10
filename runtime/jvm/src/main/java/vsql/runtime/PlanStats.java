package vsql.runtime;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Typed access to plan.json statistics — built on {@link PlanJson}
 * (full contract parse, replaces the earlier string-level probes).
 *
 * <p>Keys extracted: {@code version}, {@code template}, {@code dialects}
 * distribution, per-statement SQL text, (name, value) variable pairs,
 * lineage edges ({@code kind -> table}) and per-segment keys with dialect.</p>
 */
final class PlanStats {

    private PlanStats() {
    }

    /** Extracts stats from raw plan.json text. */
    static Map<String, String> stats(String json) {
        PlanJson.PlanDocument d = PlanJson.parse(json);
        Map<String, String> out = new LinkedHashMap<>();
        out.put("version", String.valueOf(d.version));
        out.put("template", d.template == null ? "" : d.template);

        Map<String, Integer> dialects = new LinkedHashMap<>();
        for (PlanJson.Seg s : d.segments) {
            String key = s.dialect == null || s.dialect.isEmpty() ? "(default)" : s.dialect;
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
    static List<String> statements(String json) {
        PlanJson.PlanDocument d = PlanJson.parse(json);
        List<String> out = new java.util.ArrayList<>();
        for (PlanJson.Stmt s : d.statements) {
            out.add(s.text);
        }
        return out;
    }

    /** Extracts the (name, value) pairs of plan variables, in plan order. */
    static Map<String, String> vars(String json) {
        PlanJson.PlanDocument d = PlanJson.parse(json);
        Map<String, String> out = new LinkedHashMap<>();
        for (Map<String, String> v : d.vars) {
            out.put(v.get("name"), v.get("value"));
        }
        return out;
    }

    /** Extracts lineage edges (kind -> table) from all deps arrays, in plan order. */
    static List<String> deps(String json) {
        PlanJson.PlanDocument d = PlanJson.parse(json);
        List<String> out = new java.util.ArrayList<>();
        for (PlanJson.Stmt s : d.statements) {
            for (PlanJson.Dep dep : s.deps) {
                out.add(dep.table + " (" + dep.kind + ")");
            }
        }
        return out;
    }

    /** Extracts segment keys with their dialect, in plan order. */
    static List<String> segments(String json) {
        PlanJson.PlanDocument d = PlanJson.parse(json);
        List<String> out = new java.util.ArrayList<>();
        for (PlanJson.Seg s : d.segments) {
            String dia = s.dialect == null || s.dialect.isEmpty() ? "(default)" : s.dialect;
            out.add(s.key + " [" + dia + "]");
        }
        return out;
    }

    /** Extracts save targets (path @ line), in plan order. */
    static List<String> saves(String json) {
        PlanJson.PlanDocument d = PlanJson.parse(json);
        List<String> out = new java.util.ArrayList<>();
        for (PlanJson.Save sv : d.saves) {
            out.add(sv.path + " @L" + sv.line);
        }
        return out;
    }

    /**
     * Builds the dependency tree: one line per statement with its table deps,
     * in plan order (= execution order). This is the ordered view the JDBC
     * execution core walks.
     */
    static List<String> dependencyTree(String json) {
        PlanJson.PlanDocument d = PlanJson.parse(json);
        List<String> out = new java.util.ArrayList<>();
        for (PlanJson.Stmt s : d.statements) {
            StringBuilder line = new StringBuilder();
            if (s.deps.isEmpty()) {
                line.append("(no deps)");
            } else {
                for (PlanJson.Dep dep : s.deps) {
                    if (line.length() > 0) {
                        line.append(", ");
                    }
                    line.append(dep.kind).append(" ").append(dep.table);
                }
            }
            out.add(line.toString());
        }
        return out;
    }
}
