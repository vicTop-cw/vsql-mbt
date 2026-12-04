package vsql.runtime;

import java.nio.file.Files;
import java.nio.file.Path;

/**
 * vsql jvm-runtime entry point: consumes the plan contract emitted by the
 * vsql compiler ({@code vsql emit-plan}). This module never compiles
 * vsql — the compiler ships as the embedded musl mbt CLI; the runtime only
 * reads its plan.json and drives the JDBC execution core (R1/R2).
 *
 * <p>Skeleton (W8, incremental): the JSON parsing and the JDBC core land in
 * follow-up increments; this entry currently loads the plan file and reports
 * basic statistics.</p>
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

    /** CLI entry: {@code java -jar vsql-runtime.jar --plan plan.json}. */
    public static void main(String[] args) throws Exception {
        Path plan = null;
        for (int i = 0; i < args.length - 1; i++) {
            if ("--plan".equals(args[i])) {
                plan = Path.of(args[i + 1]);
            }
        }
        if (plan == null || !Files.exists(plan)) {
            System.err.println("usage: vsql-runtime --plan plan.json");
            System.exit(2);
        }
        String text = Files.readString(plan);
        System.out.println("plan loaded: " + plan + " (" + text.length() + " bytes)");
        System.out.println("segments (by line markers): " + count(text, "\"line\""));
        System.out.println("dialect keys: " + count(text, "\"dialect\""));
        System.out.println("NOTE: execution core is a skeleton — pending increments:");
        for (String p : PENDING) {
            System.out.println("  - " + p);
        }
    }

    private static int count(String haystack, String needle) {
        int n = 0;
        int at = 0;
        while ((at = haystack.indexOf(needle, at)) >= 0) {
            n++;
            at += needle.length();
        }
        return n;
    }
}
