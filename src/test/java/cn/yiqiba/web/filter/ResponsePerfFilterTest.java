package cn.yiqiba.web.filter;

import org.junit.jupiter.api.Test;

import javax.servlet.FilterChain;
import javax.servlet.ServletOutputStream;
import javax.servlet.WriteListener;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.zip.GZIPInputStream;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ResponsePerfFilterTest {

    private static final String CTX = "/yiqiba";
    private final ResponsePerfFilter filter = new ResponsePerfFilter();

    // ---------- 测试替身 ----------

    private static HttpServletRequest request(String method, String path, String query,
                                              String acceptEncoding, String accept) {
        InvocationHandler handler = (proxy, method_, args) -> {
            switch (method_.getName()) {
                case "getMethod": return method;
                case "getRequestURI": return CTX + path;
                case "getContextPath": return CTX;
                case "getQueryString": return query;
                case "getHeader": {
                    String name = String.valueOf(args[0]);
                    if ("Accept-Encoding".equalsIgnoreCase(name)) return acceptEncoding;
                    if ("Accept".equalsIgnoreCase(name)) return accept;
                    if ("Range".equalsIgnoreCase(name)) return null;
                    return null;
                }
                case "getParameter": {
                    if ("action".equals(args[0]) && query != null && query.contains("action=download")) {
                        return "download";
                    }
                    return null;
                }
                case "toString": return "MockRequest";
                case "hashCode": return System.identityHashCode(proxy);
                case "equals": return proxy == args[0];
                default: break;
            }
            return defaultValue(method_.getReturnType());
        };
        return (HttpServletRequest) Proxy.newProxyInstance(
                HttpServletRequest.class.getClassLoader(),
                new Class<?>[]{HttpServletRequest.class}, handler);
    }

    private static final class MockResponse implements InvocationHandler {
        final Map<String, String> headers = new LinkedHashMap<>();
        final ByteArrayOutputStream body = new ByteArrayOutputStream();
        String contentType;
        String characterEncoding = "UTF-8";
        int status = 200;
        boolean committed;
        private ServletOutputStream outputStream;
        private PrintWriter writer;

        HttpServletResponse proxy() {
            return (HttpServletResponse) Proxy.newProxyInstance(
                    HttpServletResponse.class.getClassLoader(),
                    new Class<?>[]{HttpServletResponse.class}, this);
        }

        byte[] bodyBytes() {
            if (writer != null) writer.flush();
            return body.toByteArray();
        }

        String bodyText() {
            return new String(bodyBytes(), StandardCharsets.UTF_8);
        }

        @Override
        public Object invoke(Object proxy, Method method, Object[] args) {
            switch (method.getName()) {
                case "getOutputStream":
                    if (outputStream == null) outputStream = new ByteArrayOutputStreamWrapper(body);
                    return outputStream;
                case "getWriter":
                    if (writer == null) writer = new PrintWriter(new OutputStreamWriter(body, StandardCharsets.UTF_8), false);
                    return writer;
                case "setHeader":
                    headers.put(String.valueOf(args[0]), String.valueOf(args[1]));
                    return null;
                case "addHeader":
                    headers.put(String.valueOf(args[0]), String.valueOf(args[1]));
                    return null;
                case "setContentType":
                    contentType = String.valueOf(args[0]);
                    return null;
                case "getContentType":
                    return contentType;
                case "setCharacterEncoding":
                    characterEncoding = String.valueOf(args[0]);
                    return null;
                case "getCharacterEncoding":
                    return characterEncoding;
                case "setContentLength":
                case "setContentLengthLong":
                    return null;
                case "getHeader": {
                    Object value = headers.get(String.valueOf(args[0]));
                    return value == null ? null : value.toString();
                }
                case "containsHeader":
                    return headers.containsKey(String.valueOf(args[0]));
                case "setStatus":
                    status = (Integer) args[0];
                    return null;
                case "getStatus":
                    return status;
                case "isCommitted":
                    return committed;
                case "flushBuffer":
                    if (writer != null) writer.flush();
                    return null;
                case "resetBuffer":
                    body.reset();
                    return null;
                case "reset":
                    headers.clear();
                    body.reset();
                    status = 200;
                    committed = false;
                    return null;
                case "sendRedirect":
                    status = 302;
                    headers.put("Location", String.valueOf(args[0]));
                    committed = true;
                    return null;
                case "sendError":
                    status = (Integer) args[0];
                    committed = true;
                    return null;
                case "encodeURL":
                case "encodeRedirectURL":
                    return args[0];
                case "toString":
                    return "MockResponse";
                case "hashCode":
                    return System.identityHashCode(proxy);
                case "equals":
                    return proxy == args[0];
                default:
                    break;
            }
            return defaultValue(method.getReturnType());
        }
    }

    private static final class ByteArrayOutputStreamWrapper extends ServletOutputStream {
        private final ByteArrayOutputStream target;

        ByteArrayOutputStreamWrapper(ByteArrayOutputStream target) {
            this.target = target;
        }

        @Override public boolean isReady() {
            return true;
        }

        @Override public void setWriteListener(WriteListener listener) {
        }

        @Override public void write(int b) {
            target.write(b);
        }

        @Override public void write(byte[] b, int off, int len) {
            target.write(b, off, len);
        }
    }

    private static Object defaultValue(Class<?> type) {
        if (type == boolean.class) return false;
        if (type == int.class) return 0;
        if (type == long.class) return 0L;
        return null;
    }

    private static String gunzip(byte[] bytes) throws IOException {
        try (GZIPInputStream in = new GZIPInputStream(new ByteArrayInputStream(bytes))) {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buf = new byte[1024];
            int n;
            while ((n = in.read(buf)) > 0) {
                out.write(buf, 0, n);
            }
            return new String(out.toByteArray(), StandardCharsets.UTF_8);
        }
    }

    private static String largeHtml() {
        StringBuilder sb = new StringBuilder("<!DOCTYPE html>\n<html>\n  <head>\n    <title>发现页</title>\n  </head>\n  <body>\n");
        for (int i = 0; i < 30; i++) {
            sb.append("    <div class=\"post-card\">\n      <p>你好，   世界 ").append(i).append("</p>\n    </div>\n");
        }
        sb.append("    <script>\n      var a = \"x    y\";\n      // 保持原样\n    </script>\n");
        sb.append("    <pre>  保留\n  格式  </pre>\n  </body>\n</html>");
        return sb.toString();
    }

    // ---------- 用例 ----------

    @Test
    void getHtmlIsMinifiedAndGzipped() throws Exception {
        MockResponse resp = new MockResponse();
        HttpServletRequest req = request("GET", "/discover", null, "gzip, deflate", "text/html");
        String html = largeHtml();
        FilterChain chain = (rq, rs) -> {
            rs.setContentType("text/html;charset=UTF-8");
            rs.getWriter().write(html);
        };

        filter.doFilter(req, resp.proxy(), chain);

        assertEquals("gzip", resp.headers.get("Content-Encoding"));
        assertEquals("Accept-Encoding", resp.headers.get("Vary"));
        assertEquals("private, no-cache", resp.headers.get("Cache-Control"));
        assertEquals(String.valueOf(resp.bodyBytes().length), resp.headers.get("Content-Length"));

        String decoded = gunzip(resp.bodyBytes());
        assertEquals(cn.yiqiba.util.HtmlMinifier.minify(html), decoded);
        assertTrue(resp.bodyBytes().length < decoded.getBytes(StandardCharsets.UTF_8).length, "GZIP 后应显著变小");
        assertTrue(decoded.contains("你好， 世界"), "中文不能乱码");
        assertTrue(decoded.contains("<script>\n      var a = \"x    y\";\n      // 保持原样\n    </script>"),
                "script 内容必须保留");
        assertTrue(decoded.contains("<pre>  保留\n  格式  </pre>"), "pre 内容必须保留");
        assertTrue(decoded.startsWith("<!DOCTYPE html> <html> <head> <title>发现页</title>"), "模板缩进应被折叠");
    }

    @Test
    void htmlWithoutGzipSupportIsStillMinified() throws Exception {
        MockResponse resp = new MockResponse();
        HttpServletRequest req = request("GET", "/discover", null, "gzip;q=0", null);
        FilterChain chain = (rq, rs) -> {
            rs.setContentType("text/html;charset=UTF-8");
            rs.getWriter().write("<p>  你好   世界  </p>  \n  <p>ok</p>");
        };

        filter.doFilter(req, resp.proxy(), chain);

        assertNull(resp.headers.get("Content-Encoding"));
        assertEquals("Accept-Encoding", resp.headers.get("Vary"));
        assertEquals("<p> 你好 世界 </p> <p>ok</p>", resp.bodyText());
        assertEquals(String.valueOf(resp.bodyBytes().length), resp.headers.get("Content-Length"));
    }

    @Test
    void smallHtmlIsMinifiedButNotGzipped() throws Exception {
        MockResponse resp = new MockResponse();
        HttpServletRequest req = request("GET", "/home", null, "gzip", "text/html");
        FilterChain chain = (rq, rs) -> {
            rs.setContentType("text/html;charset=UTF-8");
            rs.getWriter().write("<div>\n   小页面\n</div>");
        };

        filter.doFilter(req, resp.proxy(), chain);

        assertNull(resp.headers.get("Content-Encoding"));
        assertEquals("<div> 小页面 </div>", resp.bodyText());
    }

    @Test
    void versionedStaticCssGetsGzipAndImmutableCache() throws Exception {
        MockResponse resp = new MockResponse();
        HttpServletRequest req = request("GET", "/static/css/app.css", "v=20261222a", "gzip", "text/css");
        StringBuilder css = new StringBuilder();
        for (int i = 0; i < 100; i++) css.append(".c").append(i).append(" { color: #fff; }\n");
        String content = css.toString();
        FilterChain chain = (rq, rs) -> {
            rs.setContentType("text/css;charset=UTF-8");
            rs.getOutputStream().write(content.getBytes(StandardCharsets.UTF_8));
        };

        filter.doFilter(req, resp.proxy(), chain);

        assertEquals("gzip", resp.headers.get("Content-Encoding"));
        assertEquals("public, max-age=31536000, immutable", resp.headers.get("Cache-Control"));
        assertEquals(content, gunzip(resp.bodyBytes()), "CSS 不应被空白压缩");
    }

    @Test
    void unversionedStaticAssetGetsOneDayCache() throws Exception {
        MockResponse resp = new MockResponse();
        HttpServletRequest req = request("GET", "/static/js/old.js", null, "gzip", "application/javascript");
        FilterChain chain = (rq, rs) -> {
            rs.setContentType("application/javascript;charset=UTF-8");
            rs.getWriter().write("var a = 1;");
        };

        filter.doFilter(req, resp.proxy(), chain);

        assertEquals("public, max-age=86400", resp.headers.get("Cache-Control"));
        assertNull(resp.headers.get("Content-Encoding"));
        assertEquals("var a = 1;", resp.bodyText());
    }

    @Test
    void uploadedMediaIsPassedThroughWithLongCache() throws Exception {
        MockResponse resp = new MockResponse();
        HttpServletRequest req = request("GET", "/static/uploads/space/a.png", null, "gzip", "image/png");
        byte[] raw = new byte[]{1, 2, 3, (byte) 200, 4};
        FilterChain chain = (rq, rs) -> {
            rs.setContentType("image/png");
            rs.getOutputStream().write(raw);
        };

        filter.doFilter(req, resp.proxy(), chain);

        assertEquals("public, max-age=2592000, immutable", resp.headers.get("Cache-Control"));
        assertNull(resp.headers.get("Content-Encoding"));
        assertEquals(5, resp.bodyBytes().length);
        assertEquals(1, resp.bodyBytes()[0]);
    }

    @Test
    void postRequestsAreNeverBuffered() throws Exception {
        MockResponse resp = new MockResponse();
        HttpServletRequest req = request("POST", "/login", null, "gzip", "text/html");
        FilterChain chain = (rq, rs) -> {
            rs.setContentType("text/html;charset=UTF-8");
            rs.getWriter().write("  未折叠   的响应  ");
        };

        filter.doFilter(req, resp.proxy(), chain);

        assertNull(resp.headers.get("Content-Encoding"));
        assertNull(resp.headers.get("Cache-Control"));
        assertEquals("  未折叠   的响应  ", resp.bodyText());
    }

    @Test
    void downloadActionsAndRangeRequestsAreNotBuffered() throws Exception {
        for (String query : new String[]{"action=download", "action=downloadComment"}) {
            MockResponse resp = new MockResponse();
            HttpServletRequest req = request("GET", "/discover", query, "gzip", "*/*");
            byte[] raw = new byte[]{10, 20, 30};
            FilterChain chain = (rq, rs) -> {
                rs.setContentType("application/octet-stream");
                rs.getOutputStream().write(raw);
            };

            filter.doFilter(req, resp.proxy(), chain);

            assertNull(resp.headers.get("Content-Encoding"), query);
            assertEquals(3, resp.bodyBytes().length, query);
            assertEquals("private, no-cache", resp.headers.get("Cache-Control"), query);
        }
    }

    @Test
    void redirectsAndEmptyBodiesAreNotTouched() throws Exception {
        MockResponse resp = new MockResponse();
        HttpServletRequest req = request("GET", "/home", null, "gzip", "text/html");
        FilterChain chain = (rq, rs) -> {
            ((HttpServletResponse) rs).sendRedirect(CTX + "/login");
        };

        filter.doFilter(req, resp.proxy(), chain);

        assertEquals(302, resp.status);
        assertEquals("true", String.valueOf(resp.committed));
        assertEquals(0, resp.bodyBytes().length);
        assertNull(resp.headers.get("Content-Encoding"));
        assertEquals(CTX + "/login", resp.headers.get("Location"));
    }

    @Test
    void existingContentEncodingIsNotCompressedTwice() throws Exception {
        MockResponse resp = new MockResponse();
        HttpServletRequest req = request("GET", "/api/static", null, "gzip", "application/json");
        String json = "{\"code\":0,\"msg\":\"ok\",\"data\":\"" + repeated('x', 1500) + "\"}";
        FilterChain chain = (rq, rs) -> {
            ((HttpServletResponse) rs).setContentType("application/json;charset=UTF-8");
            ((HttpServletResponse) rs).setHeader("Content-Encoding", "br");
            rs.getWriter().write(json);
        };

        filter.doFilter(req, resp.proxy(), chain);

        assertEquals("br", resp.headers.get("Content-Encoding"), "已编码的响应不能重复压缩");
        assertEquals(json, resp.bodyText());
        assertEquals("private, no-cache", resp.headers.get("Cache-Control"));
    }

    private static String repeated(char c, int count) {
        char[] chars = new char[count];
        java.util.Arrays.fill(chars, c);
        return new String(chars);
    }
}
