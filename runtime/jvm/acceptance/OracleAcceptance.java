import vsql.runtime.JdbcExec;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Properties;

class OracleAcceptance {
  public static void main(String[] a) throws Exception {
    // 密码可参数化: java OracleAcceptance <system密码>
    // (os-dba 仅在 ORA_DBA OS 认证可用时生效; 否则传 FREE 安装时设置的 system 密码)
    String sysPassword = a.length > 0 ? a[0] : "os-dba";
    java.util.Properties props = new java.util.Properties();
    props.put("user", "sys");
    props.put("password", sysPassword);
    props.put("internal_logon", "SYSDBA");
    // 部署侧可覆写 URL: VSQL_ORACLE_URL；缺省沿用本机 FREEPDB1 约定
    String url = System.getenv("VSQL_ORACLE_URL");
    if (url == null || url.isEmpty()) {
      url = "jdbc:oracle:thin:@//localhost:1521/FREEPDB1";
    }
    Connection c = DriverManager.getConnection(url, props);
    // 用例1 DDL(先删旧表保证幂等)
    try (var st = c.createStatement()) {
      try {
        st.execute("DROP TABLE vsql_accept");
      } catch (Exception ignored) {
        // 首跑时表不存在
      }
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
    System.out.println("ORACLE_ACCEPTANCE_OK (3 cases: DDL/DML/eval)");
  }
}
