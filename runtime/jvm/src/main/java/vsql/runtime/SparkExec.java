package vsql.runtime;

import java.sql.Connection;
import java.util.ArrayList;
import java.util.List;
import java.util.Properties;

/**
 * Spark 方言执行核（第四发行，规划）——SparkSession 嵌入式执行，非 JDBC。
 *
 * <p>对拍 Clip 生产实现（{@code vsql_runtime.run_pipeline}）：
 * {@code dialect=spark} → {@code run_sql_dialect(sql, "spark")} → SparkSession df API。
 * 部署形态：jvm-runtime 跑在 Spark 集群 driver 端（classpath 含 spark-sql），
 * 与 JdbcExec 的 {@code DriverManager} 连接形态并行——plan 契约完全相同，
 * 仅执行核接口不同（R2：不连数据库服务，spark 由部署侧宿主会话提供）。</p>
 *
 * <p>骨架：接口与契约定义；真实执行需部署侧 spark-sql 依赖
 * （与 {@link JdbcExec} 的"驱动由部署侧提供"策略一致）。</p>
 */
public final class SparkExec {

    /** Row cap aligned with the sqlite bridge / JdbcExec contract. */
    private static final int LIMIT_ROWS = 1000;

    /** spark-sql CLI path (subprocess execution path); null = Java SparkSession path. */
    private static String sparkCli = null;

    private SparkExec() {
    }

    /**
     * Evaluates a spark-dialect statement via the host SparkSession.
     *
     * <p>契约：单列取值/NULL 跳过/limit 1000/逗号拼接，与 {@link JdbcExec#eval}
     * 同契约。真实执行路径：{@code sparkCli} 非空时走 spark-sql CLI 子进程
     * （{@code spark-sql -e <sql>}，WSL/部署侧提供）；否则抛 skeleton 异常。</p>
     */
    public static String eval(Object sparkSession, String sql) {
        if (sql == null || sql.isEmpty()) {
            throw new IllegalArgumentException("sql is required");
        }
        // 真实路径: spark-sql CLI 子进程(sparkCli 非空时)
        if (sparkCli != null && !sparkCli.isEmpty()) {
            return evalViaCli(sql);
        }
        if (sparkSession == null) {
            throw new IllegalArgumentException("sparkSession or sparkCli is required");
        }
        // TODO(W8): Java SparkSession 路径(spark.sql(sql).showNumRows(LIMIT_ROWS))
        // 需部署侧 classpath 含 spark-sql; 当前 WSL 验收走 sparkCli 子进程路径。
        throw new UnsupportedOperationException(
            "SparkExec Java-SparkSession path: deploy-side spark-sql classpath required (W8 pending); "
            + "use sparkCli for the CLI subprocess path");
    }

    /**
     * Sets the spark-sql CLI path for the subprocess execution path.
     * Null/empty = Java SparkSession path (W8 pending).
     */
    public static void setSparkCli(String cli) {
        sparkCli = cli;
    }

    /** Internal: run one statement through {@code spark-sql -f <script>}. */
    private static String evalViaCli(String sql) {
        try {
            // 用 -f 脚本文件(非 -e/stdin): 消除 REPL 提示符污染, 输出纯净
            java.io.File script = java.io.File.createTempFile("vsql-spark-", ".sql");
            script.deleteOnExit();
            java.nio.file.Files.writeString(script.toPath(), sql + "\n");
            Process p = new ProcessBuilder(
                sparkCli, "-f", script.getAbsolutePath()
            ).redirectErrorStream(false).start();
            String out = new String(p.getInputStream().readAllBytes());
            int code = p.waitFor();
            if (code != 0) {
                String err = new String(p.getErrorStream().readAllBytes());
                throw new RuntimeException("spark-sql exit=" + code + ": " + err.trim());
            }
            return parseSparkOutput(out);
        } catch (java.io.IOException e) {
            throw new RuntimeException("spark-sql launch failed: " + e.getMessage(), e);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new RuntimeException("spark-sql interrupted", e);
        }
    }

    /**
     * Parse spark-sql CLI output to the JdbcExec.eval contract:
     * single-column value, NULL skipped, comma-joined, limit 1000.
     *
     * <p>spark-sql CLI 输出形态（-f 脚本模式，无 REPL 提示符）：
     * <ul>
     *   <li>DDL/DML（无 SELECT）：无数据行输出 → 返回空串</li>
     *   <li>SELECT：裸值行（如 {@code 42}），NULL 行输出空</li>
     *   <li>噪音行（spark-sql 横幅/日志）以非数字开头，跳过</li>
     * </ul>
     * 判定规则：行 trim 后非空、非 {@code NULL}、首字符为数字或负号 → 数据行。</p>
     */
    static String parseSparkOutput(String out) {
        String[] lines = out.split("\n");
        StringBuilder sb = new StringBuilder();
        int dataRows = 0;
        for (String raw : lines) {
            String line = raw.trim();
            if (line.isEmpty()) {
                continue;
            }
            // NULL 行: spark-sql 输出 "NULL" 或空
            if (line.equals("NULL")) {
                continue; // NULL skipped (JdbcExec contract)
            }
            // 数据行判定: 首字符为数字或负号(排除横幅/日志/REPL 提示)
            char first = line.charAt(0);
            if (!Character.isDigit(first) && first != '-') {
                continue; // 噪音行
            }
            if (dataRows >= LIMIT_ROWS) {
                break; // limit 1000
            }
            if (dataRows > 0) {
                sb.append(',');
            }
            sb.append(line);
            dataRows++;
        }
        return sb.toString();
    }

    /**
     * Evaluates a parsed plan document in plan order (= execution order).
     *
     * <p>契约（Clip 对拍）：plan order 即执行序；每条语句经宿主 SparkSession
     * 执行，取值语义与 {@link JdbcExec#eval(Connection, String)} 同契约
     * （单列/NULL 跳过/limit 1000/逗号拼接）。骨架：真实执行待部署侧
     * spark-sql。</p>
     */
    public static List<String> evalPlan(Object sparkSession, PlanJson.PlanDocument doc) {
        List<String> out = new ArrayList<>();
        for (PlanJson.Stmt s : doc.statements) {
            out.add(eval(sparkSession, s.text));
        }
        return out;
    }

    /** Row cap aligned with the sqlite bridge / JdbcExec contract. */
    public static int limitRows() {
        return LIMIT_ROWS;
    }
}
