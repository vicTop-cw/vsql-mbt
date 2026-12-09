import java.sql.DriverManager;
import java.sql.Connection;

/**
 * SQL Server JDBC 3 用例验收(与 pg/mysql/oracle 同款: DDL/DML/查询取值)。
 *
 * 用法: java SqlServerAcceptance <sa密码>
 * url: jdbc:sqlserver://localhost:1433(encrypt=false, Express 默认实例 MSSQLSERVER)。
 */
public class SqlServerAcceptance {
  public static void main(String[] a) throws Exception {
    // Windows 认证(integratedSecurity): 当前用户为 SQLEXPRESS Basic 安装时的 sysadmin。
    // sqljdbc_auth.dll 由 -Djava.library.path 指向 acceptance/lib。
    String url = "jdbc:sqlserver://localhost:1433;encrypt=false;databaseName=master;integratedSecurity=true;authenticationScheme=NativeAuthentication";
    Connection c = DriverManager.getConnection(url);
    // 用例1 DDL(先删旧表保证幂等)
    try (var st = c.createStatement()) {
      try {
        st.execute("DROP TABLE vsql_accept");
      } catch (Exception ignored) {
        // 首跑时表不存在
      }
      st.execute("CREATE TABLE vsql_accept (id int, note varchar(64))");
    }
    // 用例2 DML
    try (var st = c.createStatement()) {
      int n = st.executeUpdate("INSERT INTO vsql_accept VALUES (42, 'acceptance')");
      if (n != 1) throw new IllegalStateException("insert rows=" + n);
    }
    // 用例3 查询取值(JdbcExec 契约: 单列/NULL 跳过/limit 1000/逗号拼接)
    String v = vsql.runtime.JdbcExec.eval(c, "SELECT id FROM vsql_accept WHERE id = 42");
    String multi = vsql.runtime.JdbcExec.eval(c, "SELECT id FROM vsql_accept ORDER BY id");
    if (!"42".equals(v)) throw new IllegalStateException("eval=" + v);
    System.out.println("eval-value=" + v + " multi=" + multi);
    System.out.println("SQLSERVER_ACCEPTANCE_OK (3 cases: DDL/DML/eval)");
  }
}
