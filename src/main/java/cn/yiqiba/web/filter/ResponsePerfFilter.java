package cn.yiqiba.web.filter;

import cn.yiqiba.util.HtmlMinifier;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletOutputStream;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.WriteListener;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpServletResponseWrapper;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.util.Locale;
import java.util.zip.GZIPOutputStream;

/**
 * 响应优化过滤器（随 WAR 部署，不依赖 Tomcat server.xml）：
 * 1. 静态资源缓存头：带 ?v= 版本的 CSS/JS 一年 immutable，上传媒体 30 天，其余静态 1 天；
 * 2. HTML 无损空白压缩 + 文本响应 GZIP（≥1KB 且客户端支持）；
 * 3. 二进制下载、上传媒体、流式接口、POST 请求直接透传。
 */
public class ResponsePerfFilter implements Filter {

    /** 小于该字节数的响应不压缩，避免 GZIP 头开销大于收益。 */
    private static final int GZIP_MIN_BYTES = 1024;

    @Override
    public void init(FilterConfig filterConfig) {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (!(request instanceof HttpServletRequest) || !(response instanceof HttpServletResponse)) {
            chain.doFilter(request, response);
            return;
        }
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        String path = req.getRequestURI().substring(req.getContextPath().length());
        applyCacheHeaders(req, resp, path);

        if (!shouldBuffer(req, path)) {
            chain.doFilter(request, response);
            return;
        }
        BufferedResponse wrapped = new BufferedResponse(resp, acceptsGzip(req.getHeader("Accept-Encoding")));
        boolean failed = false;
        try {
            chain.doFilter(request, wrapped);
        } catch (IOException | ServletException | RuntimeException | Error e) {
            failed = true;
            throw e;
        } finally {
            if (!failed) {
                wrapped.finish();
            }
        }
    }

    /** 只缓冲 GET 的动态文本响应；二进制/下载/流式接口直接透传。 */
    private static boolean shouldBuffer(HttpServletRequest req, String path) {
        if (!"GET".equalsIgnoreCase(req.getMethod())) {
            return false;
        }
        if (path.startsWith("/ws/") || path.startsWith("/assistant/")) {
            return false;
        }
        if (path.startsWith("/static/uploads/")) {
            return false;
        }
        String accept = req.getHeader("Accept");
        if (accept != null && accept.contains("text/event-stream")) {
            return false;
        }
        if (req.getHeader("Range") != null) {
            return false;
        }
        if (path.startsWith("/discover")) {
            String action = req.getParameter("action");
            if ("download".equals(action) || "downloadComment".equals(action)) {
                return false;
            }
        }
        if (path.startsWith("/room/") && path.endsWith("/locker/download")) {
            return false;
        }
        if (path.startsWith("/static/")) {
            String lower = path.toLowerCase(Locale.ROOT);
            return lower.endsWith(".css") || lower.endsWith(".js") || lower.endsWith(".svg")
                    || lower.endsWith(".json") || lower.endsWith(".txt") || lower.endsWith(".map");
        }
        return true;
    }

    private static void applyCacheHeaders(HttpServletRequest req, HttpServletResponse resp, String path) {
        if (path.startsWith("/static/")) {
            if (path.startsWith("/static/uploads/")) {
                resp.setHeader("Cache-Control", "public, max-age=2592000, immutable");
            } else if (req.getQueryString() != null && req.getQueryString().contains("v=")) {
                resp.setHeader("Cache-Control", "public, max-age=31536000, immutable");
            } else {
                resp.setHeader("Cache-Control", "public, max-age=86400");
            }
            return;
        }
        // 动态页面/接口：允许浏览器存副本但每次必须回源校验，避免登录态与新内容读到旧结果
        if ("GET".equalsIgnoreCase(req.getMethod()) && !path.startsWith("/ws/") && !path.startsWith("/assistant/")) {
            resp.setHeader("Cache-Control", "private, no-cache");
        }
    }

    private static boolean acceptsGzip(String header) {
        if (header == null || header.trim().isEmpty()) {
            return false;
        }
        for (String part : header.split(",")) {
            String[] segments = part.trim().split(";");
            String coding = segments[0].trim();
            if (!"gzip".equalsIgnoreCase(coding) && !"*".equals(coding)) {
                continue;
            }
            boolean rejected = false;
            for (int i = 1; i < segments.length; i++) {
                String param = segments[i].trim().replace(" ", "");
                if ("q=0".equals(param) || "q=0.0".equals(param) || "q=0.00".equals(param)) {
                    rejected = true;
                }
            }
            if (!rejected) {
                return true;
            }
        }
        return false;
    }

    private static boolean isCompressible(String contentType) {
        if (contentType == null) {
            return false;
        }
        String type = contentType.toLowerCase(Locale.ROOT);
        int semi = type.indexOf(';');
        if (semi >= 0) {
            type = type.substring(0, semi).trim();
        }
        return "text/html".equals(type)
                || "text/plain".equals(type)
                || "text/css".equals(type)
                || "text/javascript".equals(type)
                || "application/javascript".equals(type)
                || "application/x-javascript".equals(type)
                || "application/json".equals(type)
                || "application/xml".equals(type)
                || "text/xml".equals(type)
                || "image/svg+xml".equals(type);
    }

    @Override
    public void destroy() {
    }

    /** 缓冲输出，待 Servlet/JSP 写完后统一压缩与输出。 */
    private static final class BufferedResponse extends HttpServletResponseWrapper {

        private final ByteArrayOutputStream buffer = new ByteArrayOutputStream(8192);
        private final boolean gzipAccepted;
        private ServletOutputStream outputStream;
        private PrintWriter writer;
        private boolean finished;

        BufferedResponse(HttpServletResponse response, boolean gzipAccepted) {
            super(response);
            this.gzipAccepted = gzipAccepted;
        }

        @Override
        public ServletOutputStream getOutputStream() {
            if (outputStream == null) {
                outputStream = new ServletOutputStream() {
                    @Override
                    public boolean isReady() {
                        return true;
                    }

                    @Override
                    public void setWriteListener(WriteListener listener) {
                        // 同步缓冲输出，不需要异步回调
                    }

                    @Override
                    public void write(int b) {
                        buffer.write(b);
                    }

                    @Override
                    public void write(byte[] b, int off, int len) {
                        buffer.write(b, off, len);
                    }
                };
            }
            return outputStream;
        }

        @Override
        public PrintWriter getWriter() {
            if (writer == null) {
                writer = new PrintWriter(new OutputStreamWriter(buffer, StandardCharsets.UTF_8), false);
            }
            return writer;
        }

        @Override
        public void setContentLength(int len) {
            // 压缩后长度由 finish() 重新计算
        }

        @Override
        public void setContentLengthLong(long len) {
            // 压缩后长度由 finish() 重新计算
        }

        @Override
        public void flushBuffer() {
            if (writer != null) {
                writer.flush();
            }
        }

        @Override
        public void resetBuffer() {
            if (writer != null) {
                writer.flush();
            }
            buffer.reset();
        }

        @Override
        public void reset() {
            if (writer != null) {
                writer.flush();
            }
            buffer.reset();
            super.reset();
        }

        void finish() throws IOException {
            if (finished) {
                return;
            }
            finished = true;
            if (writer != null) {
                writer.flush();
            }
            byte[] body = buffer.toByteArray();
            HttpServletResponse response = (HttpServletResponse) getResponse();
            if (body.length == 0 || response.isCommitted()) {
                return;
            }
            String contentType = response.getContentType();
            String type = contentType == null ? "" : contentType.toLowerCase(Locale.ROOT);
            if (type.startsWith("text/html")) {
                String html = new String(body, StandardCharsets.UTF_8);
                String minified = HtmlMinifier.minify(html);
                if (!minified.isEmpty()) {
                    body = minified.getBytes(StandardCharsets.UTF_8);
                }
            }
            boolean compress = gzipAccepted
                    && isCompressible(contentType)
                    && body.length >= GZIP_MIN_BYTES
                    && response.getHeader("Content-Encoding") == null;
            if (compress) {
                ByteArrayOutputStream zipped = new ByteArrayOutputStream(Math.max(256, body.length / 3));
                try (GZIPOutputStream gz = new GZIPOutputStream(zipped)) {
                    gz.write(body);
                }
                body = zipped.toByteArray();
                response.setHeader("Content-Encoding", "gzip");
                response.setHeader("Vary", "Accept-Encoding");
            } else if (isCompressible(contentType)) {
                response.setHeader("Vary", "Accept-Encoding");
            }
            response.setHeader("Content-Length", String.valueOf(body.length));
            response.getOutputStream().write(body);
        }
    }
}
