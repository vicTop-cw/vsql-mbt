import vsql.runtime.JdbcExec;
import java.sql.Connection;

public class PgAcceptance {
  public static void main(String[] a) throws Exception {
    Connection c = JdbcExec.open("pg", "jdbc:postgresql://localhost:5433/postgres?user=postgres&password=postgres");
    // 用例1 DDL
    try (var st = c.createStatement()) {
      st.execute("CREATE TABLE IF NOT EXISTS vsql_accept(id int, note text)");
    }
    // 用例2 DML
    try (var st = c.createStatement()) {
      int n = st.executeUpdate("INSERT INTO vsql_accept VALUES (42, 'acceptance')");
      if (n != 1) throw new IllegalStateException("insert rows=" + n);
    }
    // 用例3 查询取值(JdbcExec 契约: 单列/NULL 跳过/limit 1000/逗号拼接)
    String v = JdbcExec.eval(c, "SELECT id FROM vsql_accept WHERE id = 42");
    String multi = JdbcExec.eval(c, "SELECT id FROM vsql_accept ORDER BY id");
    if (!"42".equals(v)) throw new IllegalStateException("eval=" + v);
    System.out.println("eval-value=" + v + " multi=" + multi);
    System.out.println("PG_ACCEPTANCE_OK (3 cases: DDL/DML/eval)");
  }
}
