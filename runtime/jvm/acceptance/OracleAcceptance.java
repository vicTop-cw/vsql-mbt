import vsql.runtime.JdbcExec;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Properties;

class OracleAcceptance {
  public static void main(String[] a) throws Exception {
    java.util.Properties props = new java.util.Properties();
    props.put("user", "sys");
    props.put("password", "os-dba");
    props.put("internal_logon", "SYSDBA");
    Connection c = DriverManager.getConnection("jdbc:oracle:thin:@//localhost:1521/FREEPDB1", props);
    // 用例1 DDL
    try (var st = c.createStatement()) {
      st.execute("CREATE TABLE vsql_accept (id NUMBER(9), note VARCHAR2(64))");
    }
    // 用例2 DML
    try (var st = c.createStatement()) {
      int n = st.executeUpdate("INSERT INTO vsql_accept VALUES (42, 'acceptance')");
      if (n != 1) throw new IllegalStateException("insert rows=" + n);
    }
    // 用例3 查询取值(JdbcExec 契约: 单列/NULL 跳过/limit/逗号拼接)
    String v = JdbcExec.eval(c, "SELECT id FROM vsql_accept WHERE id = 42");
    if (!"42".equals(v)) throw new IllegalStateException("eval=" + v);
    System.out.println("eval-value=" + v);
    c.commit();
    System.out.println("ORACLE_ACCEPTANCE_OK (3 cases: DDL/DML/eval)");
  }
}
