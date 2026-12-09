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

    private SparkExec() {
    }

    /**
     * Evaluates a spark-dialect statement via the host SparkSession.
     *
     * <p>骨架方法：spark-sql 由部署侧提供后，此方法以
     * {@code spark.sql(sql).showNumRows(LIMIT_ROWS)} 语义实现；当前版本只做
     * 契约声明与参数校验，真实执行由部署侧注入的 {@code SparkSession} 完成时
     * 再补齐（W8 后续增量）。</p>
     */
    public static String eval(Object sparkSession, String sql) {
        if (sparkSession == null) {
            throw new IllegalArgumentException("sparkSession is required (deploy-side SparkSession)");
        }
        if (sql == null || sql.isEmpty()) {
            throw new IllegalArgumentException("sql is required");
        }
        // TODO(W8): spark.sql(sql).showNumRows(LIMIT_ROWS) 契约——
        // 单列取值/NULL 跳过/逗号拼接与 JdbcExec.eval 同契约。
        throw new UnsupportedOperationException(
            "SparkExec is a skeleton: deploy-side spark-sql required (W8 pending)");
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
