package vsql.runtime;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Dependency-free minimal JSON parser (recursive descent).
 *
 * <p>Returns the natural Java mapping: object → {@code Map<String, Object>},
 * array → {@code List<Object>}, string → {@code String}, number →
 * {@code Double}, boolean → {@code Boolean}, null → {@code null}.</p>
 */
public final class JsonMini {

    private final String s;
    private int i;

    private JsonMini(String s) {
        this.s = s;
    }

    /** Parses a JSON document; returns Map/List/String/Double/Boolean/null. */
    @SuppressWarnings("unchecked")
    public static Map<String, Object> parseObject(String text) {
        JsonMini p = new JsonMini(text);
        p.ws();
        Object v = p.value();
        return (Map<String, Object>) v;
    }

    private Object value() {
        ws();
        char c = peek();
        if (c == '{') {
            return obj();
        }
        if (c == '[') {
            return arr();
        }
        if (c == '"') {
            return str();
        }
        if (c == 't') {
            expect("true");
            return Boolean.TRUE;
        }
        if (c == 'f') {
            expect("false");
            return Boolean.FALSE;
        }
        if (c == 'n') {
            expect("null");
            return null;
        }
        return num();
    }

    private Map<String, Object> obj() {
        Map<String, Object> out = new LinkedHashMap<>();
        expect("{");
        ws();
        if (peek() == '}') {
            i++;
            return out;
        }
        while (true) {
            ws();
            String key = str();
            ws();
            expect(":");
            ws();
            out.put(key, value());
            ws();
            char c = peek();
            if (c == ',') {
                i++;
                continue;
            }
            expect("}");
            return out;
        }
    }

    private List<Object> arr() {
        List<Object> out = new ArrayList<>();
        expect("[");
        ws();
        if (peek() == ']') {
            i++;
            return out;
        }
        while (true) {
            ws();
            out.add(value());
            ws();
            char c = peek();
            if (c == ',') {
                i++;
                continue;
            }
            expect("]");
            return out;
        }
    }

    private String str() {
        expect("\"");
        StringBuilder sb = new StringBuilder();
        while (i < s.length()) {
            char c = s.charAt(i++);
            if (c == '"') {
                return sb.toString();
            }
            if (c == '\\') {
                char e = s.charAt(i++);
                if (e == 'n') {
                    sb.append('\n');
                } else if (e == 't') {
                    sb.append('\t');
                } else if (e == 'r') {
                    sb.append('\r');
                } else if (e == 'u') {
                    sb.append((char) Integer.parseInt(s.substring(i, i + 4), 16));
                    i += 4;
                } else {
                    sb.append(e);
                }
                continue;
            }
            sb.append(c);
        }
        throw new IllegalArgumentException("unterminated string");
    }

    private double num() {
        int st = i;
        while (i < s.length() && "-+.0123456789eE".indexOf(s.charAt(i)) >= 0) {
            i++;
        }
        return Double.parseDouble(s.substring(st, i));
    }

    private char peek() {
        if (i >= s.length()) {
            throw new IllegalArgumentException("unexpected end of json");
        }
        return s.charAt(i);
    }

    private void ws() {
        while (i < s.length() && " \t\r\n".indexOf(s.charAt(i)) >= 0) {
            i++;
        }
    }

    private void expect(String token) {
        if (!s.startsWith(token, i)) {
            throw new IllegalArgumentException("expected '" + token + "' at " + i);
        }
        i += token.length();
    }
}
