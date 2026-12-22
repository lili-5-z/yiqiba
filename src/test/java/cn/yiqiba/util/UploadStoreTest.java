package cn.yiqiba.util;

import cn.yiqiba.support.FakePart;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class UploadStoreTest {

    @TempDir
    Path tempDir;

    private String previousDir;

    @BeforeEach
    void redirectUploadRoot() {
        previousDir = System.getProperty(UploadStore.DIR_PROPERTY);
        System.setProperty(UploadStore.DIR_PROPERTY, tempDir.toString());
    }

    @AfterEach
    void restoreUploadRoot() {
        if (previousDir == null) {
            System.clearProperty(UploadStore.DIR_PROPERTY);
        } else {
            System.setProperty(UploadStore.DIR_PROPERTY, previousDir);
        }
    }

    @Test
    void rootHonorsCustomDirectoryProperty() {
        assertEquals(tempDir.toFile().getAbsolutePath(), UploadStore.root().getAbsolutePath());
    }

    @Test
    void saveWritesFileAndReturnsSiteUrl() throws Exception {
        String url = UploadStore.save(FakePart.text("demo.txt", "你好，上传"), "space/test", "txt");

        assertTrue(url.startsWith("/static/uploads/space/test/"), "返回站内访问路径: " + url);
        assertTrue(url.endsWith(".txt"));

        File saved = UploadStore.resolveUrl(url);
        assertNotNull(saved, "保存后应能按 URL 解析到文件");
        assertTrue(saved.isFile());
        assertEquals("你好，上传", new String(Files.readAllBytes(saved.toPath()), StandardCharsets.UTF_8));
        // 文件名使用 UUID，不应保留原始文件名
        assertFalse(saved.getName().contains("demo"));
    }

    @Test
    void saveIntoRootWhenFolderBlank() throws Exception {
        String url = UploadStore.save(FakePart.text("a.mp4", "video-bytes"), "  ", "mp4");

        assertTrue(url.startsWith("/static/uploads/"));
        assertTrue(url.endsWith(".mp4"));
        assertTrue(url.indexOf('/', "/static/uploads/".length()) < 0, "根目录下不应再出现子目录: " + url);
        assertNotNull(UploadStore.resolveUrl(url));
    }

    @Test
    void saveGeneratesUniqueNamesForSameInput() throws Exception {
        String first = UploadStore.save(FakePart.text("same.txt", "a"), "dup", "txt");
        String second = UploadStore.save(FakePart.text("same.txt", "b"), "dup", "txt");

        assertNotEquals(first, second);
        assertNotNull(UploadStore.resolveUrl(first));
        assertNotNull(UploadStore.resolveUrl(second));
    }

    @Test
    void resolveUrlRejectsNullAndUnknownFiles() {
        assertNull(UploadStore.resolveUrl(null));
        assertNull(UploadStore.resolveUrl("/static/uploads/not-exists.txt"));
    }

    @Test
    void resolveRejectsPathTraversalAndBlank() {
        assertNull(UploadStore.resolve(null));
        assertNull(UploadStore.resolve(""));
        assertNull(UploadStore.resolve("/"));
        assertNull(UploadStore.resolve("../outside.txt"));
        assertNull(UploadStore.resolve("a/../../outside.txt"));
        assertNull(UploadStore.resolve("space/../secret.txt"));
        assertNull(UploadStore.resolveUrl("/static/uploads/../outside.txt"));
        assertNull(UploadStore.resolve("..\\outside.txt"));
    }

    @Test
    void resolveReturnsNullForDirectories() throws Exception {
        Files.createDirectories(tempDir.resolve("space"));

        assertNull(UploadStore.resolve("space"));
        assertNull(UploadStore.resolveUrl("/static/uploads/space"));
    }

    @Test
    void resolveAcceptsExistingFileWithOrWithoutUrlPrefix() throws Exception {
        Path dir = Files.createDirectories(tempDir.resolve("space"));
        Files.write(dir.resolve("a.png"), new byte[]{1, 2, 3});

        assertEquals(tempDir.resolve("space/a.png").toFile().getAbsolutePath(),
                UploadStore.resolveUrl("/static/uploads/space/a.png").getAbsolutePath());
        assertEquals(tempDir.resolve("space/a.png").toFile().getAbsolutePath(),
                UploadStore.resolve("space/a.png").getAbsolutePath());
    }

    @Test
    void saveCreatesNestedFolders() throws Exception {
        String url = UploadStore.save(FakePart.text("v.webm", "x"), "room/video/8", "webm");

        assertTrue(Files.isDirectory(tempDir.resolve("room/video/8")));
        assertNotNull(UploadStore.resolveUrl(url));
    }
}
