package vsql.runtime;

import java.nio.file.Files;
import java.nio.file.Path;

/**
 * Emits a plan.json by invoking the vsql CLI (the embedded musl mbt CLI in
 * production; a locally built CLI binary for development runs).
 *
 * <p>End-to-end smoke path: template.vsql -> CLI emit-plan -> plan.json ->
 * {@link PlanStats}.</p>
 */
final class PlanEmitter {

    private PlanEmitter() {
    }

    /**
     * Runs {@code <cli> emit-plan <template> -o <out>} and returns the CLI
     * exit code (0 = success, negative = local failure before the CLI ran).
     */
    static int emit(Path cli, Path template, Path out) throws Exception {
        if (!Files.exists(cli)) {
            System.err.println("vsql CLI not found: " + cli.toAbsolutePath());
            return -1;
        }
        Process p;
        try {
            p = new ProcessBuilder(
                cli.toAbsolutePath().toString(),
                "emit-plan",
                template.toAbsolutePath().toString(),
                "-o",
                out.toAbsolutePath().toString()
            ).inheritIO().start();
        } catch (java.io.IOException e) {
            System.err.println("failed to launch vsql CLI: " + e.getMessage());
            return -2;
        }
        return p.waitFor();
    }
}
