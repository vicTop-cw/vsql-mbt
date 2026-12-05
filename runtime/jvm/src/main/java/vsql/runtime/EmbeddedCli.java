package vsql.runtime;

import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.attribute.PosixFilePermission;
import java.nio.file.attribute.PosixFilePermissions;
import java.util.Set;

/**
 * Extracts the embedded musl CLI binary from the jar to a temp file and
 * marks it executable, so {@link PlanEmitter} can invoke it as a subprocess.
 *
 * <p>Resource layout inside the jar: {@code vsql/<binary>} (see pom.xml
 * resources). On Windows dev hosts the POSIX chmod step is skipped.</p>
 */
public final class EmbeddedCli {

    private EmbeddedCli() {
    }

    /** Extracts {@code vsql/<name>} from the classpath into a temp file. */
    public static Path extract(String name) throws Exception {
        String resource = "vsql/" + name;
        try (InputStream in = EmbeddedCli.class.getResourceAsStream("/" + resource)) {
            if (in == null) {
                throw new IllegalStateException("embedded CLI not found in jar: " + resource);
            }
            Path out = Files.createTempFile("vsql-cli-", ".bin");
            Files.copy(in, out, java.nio.file.StandardCopyOption.REPLACE_EXISTING);
            markExecutable(out);
            return out;
        }
    }

    private static void markExecutable(Path p) {
        try {
            Set<PosixFilePermission> perms = PosixFilePermissions.fromString("rwxr-xr-x");
            Files.setPosixFilePermissions(p, perms);
        } catch (UnsupportedOperationException | java.io.IOException e) {
            // Non-POSIX filesystem (e.g. Windows dev host): the subprocess
            // path is only exercised on the Linux deployment target.
        }
    }
}
