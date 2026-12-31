import vsql.runtime.JdbcExec;
import java.sql.Connection;

public class MysqlAcceptance {
  public static void main(String[] a) throws Exception {
    // 部署侧可覆写 URL: VSQL_MYSQL_URL；缺省沿用便携版 3307 约定
    String url = System.getenv("VSQL_MYSQL_URL");
    if (url == null || url.isEmpty()) {
      url = "jdbc:mysql://localhost:3307/?user=root&useSSL=false&allowPublicKeyRetrieval=true";
    }
    Connection c = JdbcExec.open("mysql", url);
    try (var st = c.createStatement()) {
      st.execute("CREATE DATABASE IF NOT EXISTS vsql_accept");
      st.execute("USE vsql_accept");
      st.execute("DROP TABLE IF EXISTS vsql_accept");
      st.execute("CREATE TABLE vsql_accept(id int, note varchar(64))");
    }
    try (var st = c.createStatement()) {
      int n = st.executeUpdate("INSERT INTO vsql_accept VALUES (42, 'acceptance')");
      if (n != 1) throw new IllegalStateException("insert rows=" + n);
    }
    String v = JdbcExec.eval(c, "SELECT id FROM vsql_accept WHERE id = 42");
    if (!"42".equals(v)) throw new IllegalStateException("eval=" + v);
    System.out.println("eval-value=" + v);
    System.out.println("MYSQL_ACCEPTANCE_OK (3 cases: DDL/DML/eval)");
  }
}
