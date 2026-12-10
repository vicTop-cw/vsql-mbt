import vsql.runtime.SparkExec;

/**
 * Spark 方言 3 用例验收(spark-sql CLI 子进程路径, WSL 真跑)。
 *
 * <p>契约与 pg/mysql/oracle/sqlserver 同款: DDL/DML/查询取值。
 * 执行路径: spark-sql -e <sql>(WSL 侧 /usr/local/bin/spark-sql)。
 * 取值语义与 JdbcExec.eval 同契约(单列/NULL 跳过/limit 1000/逗号拼接)。</p>
 */
public class SparkAcceptance {
  public static void main(String[] args) throws Exception {
    // spark-sql CLI 路径(WSL 或部署侧提供)
    String cli = args.length > 0 ? args[0] : "spark-sql";
    SparkExec.setSparkCli(cli);
    // 用例1 DDL(幂等: 先 DROP 再建)
    SparkExec.eval(null, "DROP TABLE IF EXISTS vsql_spark_accept");
    SparkExec.eval(null, "CREATE TABLE vsql_spark_accept (id INT, note STRING)");
    // 用例2 DML
    SparkExec.eval(null, "INSERT INTO vsql_spark_accept VALUES (42, 'acceptance')");
    // 用例3 查询取值(JdbcExec 契约)
    String v = SparkExec.eval(null, "SELECT id FROM vsql_spark_accept WHERE id = 42");
    if (!"42".equals(v)) throw new IllegalStateException("eval=" + v);
    System.out.println("eval-value=" + v);
    System.out.println("SPARK_ACCEPTANCE_OK (3 cases: DDL/DML/eval)");
  }
}
