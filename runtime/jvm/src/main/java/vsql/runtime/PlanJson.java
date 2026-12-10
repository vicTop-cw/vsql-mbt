package vsql.runtime;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Typed access to the plan.json contract (schema v1, see core/plan.mbt
 * {@code plan_to_json} for the authoritative key names).
 *
 * <p>Zero dependency: built on {@link JsonMini}. Keys per the serializer:
 * top level {@code version/template/vars/loops/checks/statements/saves/segments};
 * statements hold {@code line/deps[{kind,table,line}]/partitions/full_table_scan/text};
 * segments hold {@code key/transforms/sinks/dialect}.</p>
 */
public final class PlanJson {

    private PlanJson() {
    }

    /** One extracted table dependency ({@code deps[]} entry). */
    public static class Dep {
        public String kind;
        public String table;
        public int line;
    }

    /** One statement of the plan ({@code statements[]} entry). */
    public static class Stmt {
        public String text;
        public int line;
        public boolean fullTableScan;
        public List<Dep> deps = new ArrayList<>();
    }

    /** One per-segment annotation block ({@code segments[]} entry). */
    public static class Seg {
        public String key;
        public String dialect;
        public List<String> transforms = new ArrayList<>();
        public List<String> sinks = new ArrayList<>();
    }

    /** The full parsed plan document. */
    public static class PlanDocument {
        public int version;
        public String template = "";
        public List<Map<String, String>> vars = new ArrayList<>();
        public List<Stmt> statements = new ArrayList<>();
        public List<Seg> segments = new ArrayList<>();
        public List<Save> saves = new ArrayList<>();
    }

    /** One {@code --@save <path>} target ({@code saves[]} entry). */
    public static class Save {
        public String path;
        public int line;
    }

    /** Parses raw plan.json text into the typed document. */
    @SuppressWarnings("unchecked")
    public static PlanDocument parse(String json) {
        Map<String, Object> root = JsonMini.parseObject(json);
        PlanDocument d = new PlanDocument();
        Object version = root.get("version");
        if (version instanceof Double) {
            d.version = (int) Math.round((Double) version);
        }
        Object template = root.get("template");
        if (template instanceof String) {
            d.template = (String) template;
        }
        Object vars = root.get("vars");
        if (vars instanceof List) {
            for (Object v : (List<Object>) vars) {
                Map<String, Object> m = (Map<String, Object>) v;
                Map<String, String> e = new LinkedHashMap<>();
                e.put("name", str(m.get("name")));
                e.put("value", str(m.get("value")));
                d.vars.add(e);
            }
        }
        Object stmts = root.get("statements");
        if (stmts instanceof List) {
            for (Object s : (List<Object>) stmts) {
                Map<String, Object> m = (Map<String, Object>) s;
                Stmt st = new Stmt();
                st.text = str(m.get("text"));
                st.line = intOf(m.get("line"));
                st.fullTableScan = Boolean.TRUE.equals(m.get("full_table_scan"));
                Object deps = m.get("deps");
                if (deps instanceof List) {
                    for (Object dv : (List<Object>) deps) {
                        Map<String, Object> dm = (Map<String, Object>) dv;
                        Dep dep = new Dep();
                        dep.kind = str(dm.get("kind"));
                        dep.table = str(dm.get("table"));
                        dep.line = intOf(dm.get("line"));
                        st.deps.add(dep);
                    }
                }
                d.statements.add(st);
            }
        }
        Object segs = root.get("segments");
        if (segs instanceof List) {
            for (Object s : (List<Object>) segs) {
                Map<String, Object> m = (Map<String, Object>) s;
                Seg seg = new Seg();
                seg.key = str(m.get("key"));
                seg.dialect = str(m.get("dialect"));
                strList(m.get("transforms"), seg.transforms);
                strList(m.get("sinks"), seg.sinks);
                d.segments.add(seg);
            }
        }
        Object saves = root.get("saves");
        if (saves instanceof List) {
            for (Object sv : (List<Object>) saves) {
                Map<String, Object> m = (Map<String, Object>) sv;
                Save save = new Save();
                save.path = str(m.get("path"));
                save.line = intOf(m.get("line"));
                d.saves.add(save);
            }
        }
        return d;
    }

    private static String str(Object v) {
        return v instanceof String ? (String) v : "";
    }

    private static int intOf(Object v) {
        return v instanceof Double ? (int) Math.round((Double) v) : 0;
    }

    private static void strList(Object v, List<String> out) {
        if (v instanceof List) {
            for (Object x : (List<Object>) v) {
                if (x instanceof String) {
                    out.add((String) x);
                }
            }
        }
    }
}
