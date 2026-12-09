import vsql.runtime.JsonMini;
import java.util.List;
import java.util.Map;

/**
 * JsonMini zero-dependency JSON parser boundary test (main = assertions).
 *
 * <p>Covers: unicode escape / nested objects / arrays / number forms /
 * boolean+null / whitespace tolerance / string escapes / empty object /
 * illegal input throwing.</p>
 */
public class JsonMiniTest {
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

  @SuppressWarnings("unchecked")
  public static void main(String[] args) {
    // 1. basic object
    Map<String, Object> o1 = JsonMini.parseObject("{\"a\":1,\"b\":\"x\"}");
    check(o1.get("a") instanceof Double, "basic number type");
    check(((Double) o1.get("a")) == 1.0, "basic number value");
    check("x".equals(o1.get("b"), "basic string");

    // 2. unicode escape
    Map<String, Object> o2 = JsonMini.parseObject("{\"s\":\"\u4f60\u597d\"}");
    check("你好".equals(o2.get("s"), "unicode escape");

    // 3. nested
    Map<String, Object> o3 = JsonMini.parseObject("{\"a\":{\"b\":[1,2,{\"c\":true}]}}");
    List<Object> arr = (List<Object>) o3.get("a");
    Map<String, Object> inner = (Map<String, Object>) arr.get(2);
    check(Boolean.TRUE.equals(inner.get("c"), "nested bool");

    // 4. number forms: negative / fraction / exponent
    Map<String, Object> o4 = JsonMini.parseObject("{\"n\":-1,\"f\":1.5,\"e\":1e2}");
    check(((Double) o4.get("n")) == -1.0, "negative");
    check(((Double) o4.get("f")) == 1.5, "fraction");
    check(((Double) o4.get("e")) == 100.0, "exponent");

    // 5. boolean / null
    Map<String, Object> o5 = JsonMini.parseObject("{\"t\":true,\"f\":false,\"n\":null}");
    check(Boolean.TRUE.equals(o5.get("t"), "bool true");
    check(Boolean.FALSE.equals(o5.get("f"), "bool false");
    check(o5.get("n") == null, "null");

    // 6. whitespace tolerance
    Map<String, Object> o6 = JsonMini.parseObject("  { \"a\" : 1 }  \n");
    check(o6.containsKey("a"), "whitespace tolerance");

    // 7. string escapes
    Map<String, Object> o7 = JsonMini.parseObject("{\"s\":\"line\nbreak\ttab\"}");
    check("line\nbreak\ttab".equals(o7.get("s"), "escaped chars");

    // 8. empty object
    Map<String, Object> o8 = JsonMini.parseObject("{}");
    check(o8.isEmpty(), "empty object");

    // 9. illegal input throws
    try {
      JsonMini.parseObject("{");
      check(false, "illegal throws");
    } catch (Exception e) {
      check(true, "illegal throws");
    }

    System.out.println("JsonMiniTest: pass=" + pass + " fail=" + fail);
    System.exit(fail == 0 ? 0 : 1);
  }
}
