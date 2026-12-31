import java.sql.DriverManager;
import java.sql.Connection;

/**
 * SQL Server JDBC 3 用例验收(与 pg/mysql/oracle 同款: DDL/DML/查询取值)。
 *
 * 用法: java SqlServerAcceptance [sa密码]
 * url: jdbc:sqlserver://localhost:1433(encrypt=false, Express 默认实例 MSSQLSERVER)。
 * 认证: 传密码 → SQL 认证(sa/密码, 跨平台可跑); 不传 → Windows 认证(integratedSecurity,
 *       需 Windows 主机 + sqljdbc_auth.dll 在 -Djava.library.path)。
 * 可用环境变量 VSQL_SQLSERVER_URL 整体覆写 URL(部署侧配置)。
 */
public class SqlServerAcceptance {
  public static void main(String[] a) throws Exception {
    String url = System.getenv("VSQL_SQLSERVER_URL");
    if (url == null || url.isEmpty()) {
      if (a.length > 0 && a[0] != null && !a[0].isEmpty()) {
        // SQL 认证路径: 与 run_all.ps1 -SqlServerPassword 对齐(旧实现忽略该参数, 恒走 Windows 认证)
        url = "jdbc:sqlserver://localhost:1433;encrypt=false;trustServerCertificate=true;databaseName=master;user=sa;password=" + a[0];
      } else {
        // Windows 认证(integratedSecurity): Basic 安装时当前用户默认 sysadmin。
        // sqljdbc_auth.dll 由 -Djava.library.path 指向 acceptance/lib。
        url = "jdbc:sqlserver://localhost:1433;encrypt=false;databaseName=master;integratedSecurity=true;authenticationScheme=NativeAuthentication";
      }
    }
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
