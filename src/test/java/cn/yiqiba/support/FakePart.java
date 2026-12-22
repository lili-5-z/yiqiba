package cn.yiqiba.support;

import javax.servlet.http.Part;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;

/**
 * 单元测试用的内存上传分片：不依赖 Tomcat 容器即可模拟文件上传。
 * 支持 size 与实际字节数分离，便于验证“超过大小上限”的分支而不必真的分配大数组。
 */
public class FakePart implements Part {

    private final String submittedFileName;
    private final byte[] data;
    private final long size;

    public FakePart(String submittedFileName, byte[] data) {
        this(submittedFileName, data, data.length);
    }

    public FakePart(String submittedFileName, byte[] data, long size) {
        this.submittedFileName = submittedFileName;
        this.data = data == null ? new byte[0] : data;
        this.size = size;
    }

    public static FakePart text(String filename, String content) {
        return new FakePart(filename, content.getBytes(StandardCharsets.UTF_8));
    }

    /** 伪造指定大小（用于触发上限校验），实际只提供空内容。 */
    public static FakePart ofSize(String filename, long size) {
        return new FakePart(filename, new byte[0], size);
    }

    @Override
    public InputStream getInputStream() {
        return new ByteArrayInputStream(data);
    }

    @Override
    public String getContentType() {
        return "application/octet-stream";
    }

    @Override
    public String getName() {
        return "file";
    }

    @Override
    public String getSubmittedFileName() {
        return submittedFileName;
    }

    @Override
    public long getSize() {
        return size;
    }

    @Override
    public String getHeader(String name) {
        return null;
    }

    @Override
    public java.util.Collection<String> getHeaders(String name) {
        return java.util.Collections.emptyList();
    }

    @Override
    public java.util.Collection<String> getHeaderNames() {
        return java.util.Collections.emptySet();
    }

    @Override
    public void write(String fileName) throws IOException {
        throw new UnsupportedOperationException("测试用 Part 不支持 writeTo");
    }

    @Override
    public void delete() throws IOException {
        // 内存数据，无需清理
    }
}
