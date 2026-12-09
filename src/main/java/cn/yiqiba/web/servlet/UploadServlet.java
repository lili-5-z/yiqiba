package cn.yiqiba.web.servlet;

import cn.yiqiba.util.UploadStore;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.IOException;
import java.io.OutputStream;
import java.io.RandomAccessFile;

/** 读取持久化上传目录中的文件，支持 Range 以便视频拖动播放。 */
@WebServlet("/static/uploads/*")
public class UploadServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        File file = UploadStore.resolve(pathInfo);
        if (file == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        long length = file.length();
        String mime = getServletContext().getMimeType(file.getName());
        resp.setContentType(mime == null ? "application/octet-stream" : mime);
        resp.setHeader("Accept-Ranges", "bytes");
        resp.setHeader("Cache-Control", "public, max-age=2592000");

        long start = 0L;
        long end = length - 1L;
        boolean partial = false;
        String range = req.getHeader("Range");
        if (range != null && range.startsWith("bytes=")) {
            String spec = range.substring("bytes=".length()).split(",")[0].trim();
            int dash = spec.indexOf('-');
            if (dash >= 0) {
                try {
                    String from = spec.substring(0, dash).trim();
                    String to = spec.substring(dash + 1).trim();
                    if (!from.isEmpty()) {
                        start = Long.parseLong(from);
                    }
                    if (!to.isEmpty()) {
                        end = Long.parseLong(to);
                    }
                    if (start < 0) {
                        start = 0L;
                    }
                    if (end >= length) {
                        end = length - 1L;
                    }
                    partial = start <= end;
                } catch (NumberFormatException ignored) {
                    start = 0L;
                    end = length - 1L;
                    partial = false;
                }
            }
        }

        if (length == 0L) {
            resp.setContentLengthLong(0L);
            return;
        }

        if (partial) {
            resp.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
            resp.setHeader("Content-Range", "bytes " + start + "-" + end + "/" + length);
        }
        resp.setContentLengthLong(end - start + 1L);

        try (RandomAccessFile raf = new RandomAccessFile(file, "r");
             OutputStream out = resp.getOutputStream()) {
            raf.seek(start);
            byte[] buffer = new byte[8192];
            long remaining = end - start + 1L;
            while (remaining > 0L) {
                int read = raf.read(buffer, 0, (int) Math.min(buffer.length, remaining));
                if (read <= 0) {
                    break;
                }
                out.write(buffer, 0, read);
                remaining -= read;
            }
        }
    }
}
