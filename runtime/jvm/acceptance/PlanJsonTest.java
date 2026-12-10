import vsql.runtime.PlanJson;

/**
 * PlanJson zero-dependency plan.json contract boundary test (main = assertions).
 */
public class PlanJsonTest {
  static int pass = 0;
  static int fail = 0;

  static void check(boolean cond, String name) {
    if (cond) {
      pass++;
    } else {
      fail++;
      System.out.println("FAIL: " + name);
    }
  }

  public static void main(String[] args) {
    // 1. complete plan
    String full = "{\"version\":1,\"template\":\"t.vsql\","
        + "\"vars\":[{\"name\":\"a\",\"value\":\"1\"}],"
        + "\"statements\":[{\"text\":\"SELECT 1\",\"line\":3,"
        + "\"deps\":[{\"kind\":\"From\",\"table\":\"t\",\"line\":3}],"
        + "\"full_table_scan\":false}],"
        + "\"segments\":[{\"key\":\"k1\",\"transforms\":[],\"sinks\":[],"
        + "\"dialect\":\"pg\"}]}";
    PlanJson.PlanDocument d1 = PlanJson.parse(full);
    check(d1.version == 1, "version");
    check("t.vsql".equals(d1.template), "template");
    check(d1.vars.size() == 1, "vars count");
    check("1".equals(d1.vars.get(0).get("value")), "vars value");
    check(d1.statements.size() == 1, "statements count");
    check("SELECT 1".equals(d1.statements.get(0).text), "stmt text");
    check(d1.statements.get(0).line == 3, "stmt line");
    check(d1.statements.get(0).deps.size() == 1, "deps count");
    check("t".equals(d1.statements.get(0).deps.get(0).table), "deps table");
    check(!d1.statements.get(0).fullTableScan, "full_table_scan false");
    check(d1.segments.size() == 1, "segments count");
    check("pg".equals(d1.segments.get(0).dialect), "segments dialect");

    // 2. missing keys -> defaults
    PlanJson.PlanDocument d2 = PlanJson.parse("{}");
    check(d2.version == 0, "missing version -> 0");
    check("".equals(d2.template), "missing template -> ''");
    check(d2.statements.isEmpty(), "missing statements -> []");
    check(d2.segments.isEmpty(), "missing segments -> []");
    check(d2.vars.isEmpty(), "missing vars -> []");

    // 3. null values and type mismatch
    String weird = "{\"version\":null,\"template\":123,"
        + "\"statements\":[{\"text\":null,\"line\":\"3\"}]}";
    PlanJson.PlanDocument d3 = PlanJson.parse(weird);
    check(d3.version == 0, "null version -> 0");
    check("".equals(d3.template), "int template -> ''");
    check("".equals(d3.statements.get(0).text), "null text -> ''");
    check(d3.statements.get(0).line == 0, "string line -> 0");

    // 4. empty arrays
    PlanJson.PlanDocument d4 = PlanJson.parse(
        "{\"vars\":[],\"statements\":[],\"segments\":[]}");
    check(d4.vars.isEmpty() && d4.statements.isEmpty() && d4.segments.isEmpty(),
        "empty arrays");

    // 5. saves 解析
    String withSave = "{\"version\":1,\"saves\":[{\"path\":\"out.sql\",\"line\":5}]}";
    PlanJson.PlanDocument d5 = PlanJson.parse(withSave);
    check(d5.saves.size() == 1, "saves count");
    check("out.sql".equals(d5.saves.get(0).path), "save path");
    check(d5.saves.get(0).line == 5, "save line");
    // 6. saves 缺失 -> 空
    PlanJson.PlanDocument d6 = PlanJson.parse("{\"version\":1}");
    check(d6.saves.isEmpty(), "missing saves -> []");

    System.out.println("PlanJsonTest: pass=" + pass + " fail=" + fail);
    System.exit(fail == 0 ? 0 : 1);
  }
}
