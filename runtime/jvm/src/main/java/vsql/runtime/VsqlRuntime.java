package vsql.runtime;

import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.util.Map;

/**
 * vsql jvm-runtime entry point: consumes the plan contract emitted by the
 * vsql compiler ({@code vsql emit-plan}). This module never compiles
 * vsql — the compiler ships as the embedded musl mbt CLI; the runtime only
 * reads its plan.json and drives the JDBC execution core (R1/R2).
 *
 * <p>Skeleton (W8, incremental): the JSON parsing and the JDBC core land in
 * follow-up increments; this entry currently loads the plan file and reports
 * basic statistics via {@link PlanStats}.</p>
 */
public final class VsqlRuntime {

    /** Planned increments before the W8 acceptance (3 cases per dialect). */
    private static final String[] PENDING = {
        "plan.json minimal parse (segments / statements / deps)",
        "JDBC execution core (pg / mysql / oracle one-core-three-distributions)",
        "embedded musl mbt CLI subprocess wiring",
        "3 golden cases per dialect",
    };

    private VsqlRuntime() {
    }

    /** CLI entry: {@code java -jar vsql-runtime.jar --cli <vsql-cli> --file t.vsql}. */
    public static void main(String[] args) throws Exception {
        Path plan = null;
        Path cli = null;
        Path template = null;
        String execUrl = null;
        for (int i = 0; i < args.length - 1; i++) {
            if ("--plan".equals(args[i])) {
                plan = Path.of(args[i + 1]);
            } else if ("--cli".equals(args[i])) {
                cli = Path.of(args[i + 1]);
            } else if ("--file".equals(args[i])) {
                template = Path.of(args[i + 1]);
            } else if ("--exec-url".equals(args[i])) {
                execUrl = args[i + 1];
            }
        }
        // end-to-end path: emit the plan first, then load its stats
        if (plan == null && cli != null && template != null) {
            Path out = template.resolveSibling("plan.json");
            int code = PlanEmitter.emit(cli, template, out);
            if (code != 0) {
                System.err.println("emit-plan failed, exit=" + code);
                System.exit(code);
            }
            plan = out;
        }
        if (plan == null || !Files.exists(plan)) {
            System.err.println("usage: vsql-runtime (--plan plan.json | --cli <vsql-cli> --file t.vsql)");
            System.exit(2);
        }
        String text = Files.readString(plan);
        System.out.println("plan loaded: " + plan + " (" + text.length() + " bytes)");
        Map<String, String> stats = PlanStats.stats(text);
        System.out.println("version:  " + stats.get("version"));
        System.out.println("template: " + stats.get("template"));
        System.out.println("dialects: " + stats.get("dialects"));
        java.util.List<String> stmts = PlanStats.statements(text);
        System.out.println("statements: " + stmts.size());
        for (String s : stmts) {
            System.out.println("  SQL> " + s);
        }
        Map<String, String> vars = PlanStats.vars(text);
        System.out.println("vars: " + vars.size());
        for (Map.Entry<String, String> e : vars.entrySet()) {
            System.out.println("  var " + e.getKey() + " = " + e.getValue());
        }
        java.util.List<String> deps = PlanStats.deps(text);
        System.out.println("deps: " + deps.size());
        for (String d : deps) {
            System.out.println("  lineage> " + d);
        }
        System.out.println("dependency tree (plan order):");
        for (String t : PlanStats.dependencyTree(text)) {
            System.out.println("  └ " + t);
        }
        java.util.List<String> segs = PlanStats.segments(text);
        System.out.println("segments: " + segs.size());
        for (String s : segs) {
            System.out.println("  seg> " + s);
        }
        java.util.List<String> saves = PlanStats.saves(text);
        System.out.println("saves: " + saves.size());
        for (String sv : saves) {
            System.out.println("  save> " + sv);
        }
        if (execUrl != null && !execUrl.isEmpty()) {
            // execution mode: run each statement through the JDBC core.
            // 方言路由: 取 plan 首个非空 segment dialect(缺省 pg)。
            String dialect = "pg";
            PlanJson.PlanDocument pd = PlanJson.parse(text);
            for (PlanJson.Seg sg : pd.segments) {
                if (sg.dialect != null && !sg.dialect.isEmpty()) {
                    dialect = sg.dialect;
                    break;
                }
            }
            System.out.println("exec dialect: " + dialect);
            Connection conn = JdbcExec.open(dialect, execUrl);
            int n = 0;
            for (String s : stmts) {
                String r = JdbcExec.eval(conn, s);
                n++;
                System.out.println("  exec[" + n + "]> " + r);
            }
            conn.close();
            System.out.println("exec done: " + n + " statement(s)");
            return;
        }
        System.out.println("jdbc dialect coverage (doctor):");
        for (Map.Entry<String, String> e : DialectUrls.coverage().entrySet()) {
            System.out.println("  " + e.getKey() + " -> " + e.getValue());
        }
        System.out.println("NOTE: execution core is a skeleton — pending increments:");
        for (String p : PENDING) {
            System.out.println("  - " + p);
        }
    }
}
