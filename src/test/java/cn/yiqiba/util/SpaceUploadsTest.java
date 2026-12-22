package cn.yiqiba.util;

import cn.yiqiba.support.FakePart;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.function.Executable;
import org.junit.jupiter.api.io.TempDir;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class SpaceUploadsTest {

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

    private static String failure(Executable action) {
        return assertThrows(BusinessException.class, action).getMessage();
    }

    @Test
    void sizeLimitsAreFiveTwentyFiveHundredMegabytes() {
        assertEquals(5L * 1024 * 1024, SpaceUploads.MAX_IMAGE);
        assertEquals(20L * 1024 * 1024, SpaceUploads.MAX_MUSIC);
        assertEquals(500L * 1024 * 1024, SpaceUploads.MAX_VIDEO);
    }

    // ---------- 视频：动态视频 / 房间换片 ----------

    @Test
    void saveVideoReturnsNullForMissingOrEmptyPart() throws Exception {
        assertNull(SpaceUploads.saveVideo(null, null));
        assertNull(SpaceUploads.saveVideo(FakePart.ofSize("a.mp4", 0), null));
    }

    @Test
    void saveVideoRejectsOverFiveHundredMegabytes() {
        FakePart tooBig = FakePart.ofSize("big.mp4", SpaceUploads.MAX_VIDEO + 1);

        assertEquals("视频不能超过 500MB", failure(() -> SpaceUploads.saveVideo(tooBig, null)));
    }

    @Test
    void saveVideoAcceptsExactlyFiveHundredMegabytes() throws Exception {
        FakePart boundary = FakePart.ofSize("boundary.mp4", SpaceUploads.MAX_VIDEO);

        String url = SpaceUploads.saveVideo(boundary, null);

        assertTrue(url.startsWith("/static/uploads/space/video/"), url);
        assertTrue(url.endsWith(".mp4"));
        assertNotNull(UploadStore.resolveUrl(url));
    }

    @Test
    void saveVideoRejectsUnsupportedExtensions() {
        assertEquals("视频仅支持 mp4、webm 格式",
                failure(() -> SpaceUploads.saveVideo(FakePart.text("movie.avi", "x"), null)));
        assertEquals("视频仅支持 mp4、webm 格式",
                failure(() -> SpaceUploads.saveVideo(FakePart.text("movie", "x"), null)));
    }

    @Test
    void saveVideoAcceptsUppercaseExtensionAndWebm() throws Exception {
        String upper = SpaceUploads.saveVideo(FakePart.text("CLIP.MP4", "data"), null);
        String webm = SpaceUploads.saveVideo(FakePart.text("clip.webm", "data"), null);

        assertTrue(upper.endsWith(".mp4"), "扩展名应归一化为小写: " + upper);
        assertTrue(webm.endsWith(".webm"));
    }

    @Test
    void saveRoomVideoValidatesAndStoresUnderRoomFolder() throws Exception {
        assertEquals("请选择要上传的视频文件",
                failure(() -> SpaceUploads.saveRoomVideo(null, 9)));
        assertEquals("视频不能超过 500MB",
                failure(() -> SpaceUploads.saveRoomVideo(
                        FakePart.ofSize("a.mp4", SpaceUploads.MAX_VIDEO + 1), 9)));
        assertEquals("视频仅支持 mp4、webm 格式",
                failure(() -> SpaceUploads.saveRoomVideo(FakePart.text("a.mkv", "x"), 9)));

        String url = SpaceUploads.saveRoomVideo(FakePart.text("月升王国.mp4", "video-bytes"), 9);

        assertTrue(url.startsWith("/static/uploads/room/video/9/"), url);
        assertTrue(url.endsWith(".mp4"));
        Path saved = UploadStore.resolveUrl(url).toPath();
        assertEquals("video-bytes", new String(Files.readAllBytes(saved), StandardCharsets.UTF_8));
    }

    // ---------- 图片 / 头像 ----------

    @Test
    void saveImageValidatesSizeAndExtension() throws Exception {
        assertNull(SpaceUploads.saveImage(null, null));
        assertNull(SpaceUploads.saveImage(FakePart.ofSize("a.png", 0), null));

        assertEquals("图片不能超过 5MB", failure(() ->
                SpaceUploads.saveImage(FakePart.ofSize("a.png", SpaceUploads.MAX_IMAGE + 1), null)));
        assertEquals("图片仅支持 jpg、png、gif、webp 格式", failure(() ->
                SpaceUploads.saveImage(FakePart.text("a.bmp", "x"), null)));

        String url = SpaceUploads.saveImage(FakePart.text("photo.PNG", "img"), null);
        assertTrue(url.startsWith("/static/uploads/space/"), url);
        assertTrue(url.endsWith(".png"));
        assertNotNull(UploadStore.resolveUrl(url));
    }

    @Test
    void saveAvatarUsesAvatarFolderAndOwnMessage() throws Exception {
        String url = SpaceUploads.saveAvatar(FakePart.text("me.jpg", "img"), null);
        assertTrue(url.startsWith("/static/uploads/space/avatar/"), url);

        assertEquals("头像不能超过 5MB", failure(() ->
                SpaceUploads.saveAvatar(FakePart.ofSize("me.jpg", SpaceUploads.MAX_IMAGE + 1), null)));
        assertEquals("头像仅支持 jpg、png、gif、webp 格式", failure(() ->
                SpaceUploads.saveAvatar(FakePart.text("me.svg", "x"), null)));
    }

    // ---------- 音乐 / 房间音频 ----------

    @Test
    void saveMusicValidatesAndStoresUnderSpaceMusic() throws Exception {
        assertNull(SpaceUploads.saveMusic(null, null));

        assertEquals("音乐不能超过 20MB", failure(() ->
                SpaceUploads.saveMusic(FakePart.ofSize("a.mp3", SpaceUploads.MAX_MUSIC + 1), null)));
        assertEquals("音乐仅支持 mp3、wav、ogg、flac、m4a 格式", failure(() ->
                SpaceUploads.saveMusic(FakePart.text("a.aac", "x"), null)));

        String url = SpaceUploads.saveMusic(FakePart.text("song.flac", "music"), null);
        assertTrue(url.startsWith("/static/uploads/space/music/"), url);
        assertTrue(url.endsWith(".flac"));
    }

    @Test
    void saveRoomMusicRequiresFileAndStoresUnderRoom() throws Exception {
        assertEquals("请选择要上传的音频文件", failure(() ->
                SpaceUploads.saveRoomMusic(FakePart.ofSize("a.mp3", 0), null, 3)));
        assertEquals("音频不能超过 20MB", failure(() ->
                SpaceUploads.saveRoomMusic(FakePart.ofSize("a.mp3", SpaceUploads.MAX_MUSIC + 1), null, 3)));
        assertEquals("音频仅支持 mp3、wav、ogg、flac、m4a 格式", failure(() ->
                SpaceUploads.saveRoomMusic(FakePart.text("a.mp4", "x"), null, 3)));

        String url = SpaceUploads.saveRoomMusic(FakePart.text("song.m4a", "music"), null, 3);
        assertTrue(url.startsWith("/static/uploads/room/music/3/"), url);
        assertTrue(url.endsWith(".m4a"));
    }

    @Test
    void saveAudioAcceptsVoiceFormatsOnly() throws Exception {
        assertNull(SpaceUploads.saveAudio(null, null));

        assertEquals("语音消息不能超过 20MB", failure(() ->
                SpaceUploads.saveAudio(FakePart.ofSize("a.ogg", SpaceUploads.MAX_MUSIC + 1), null)));
        assertEquals("语音仅支持 webm、ogg、mp3、wav、m4a 格式", failure(() ->
                SpaceUploads.saveAudio(FakePart.text("a.flac", "x"), null)));

        String url = SpaceUploads.saveAudio(FakePart.text("voice.webm", "audio"), null);
        assertTrue(url.startsWith("/static/uploads/room/audio/"), url);
        assertTrue(url.endsWith(".webm"));
    }

    // ---------- 储物柜 / 书籍 / 动态附件 ----------

    @Test
    void saveLockerValidatesSizeAndWhitelist() throws Exception {
        assertEquals("请选择要上传的文件", failure(() ->
                SpaceUploads.saveLocker(FakePart.ofSize("a.zip", 0), null, 1)));
        assertEquals("文件不能超过 20MB", failure(() ->
                SpaceUploads.saveLocker(FakePart.ofSize("a.zip", SpaceUploads.MAX_MUSIC + 1), null, 1)));
        assertEquals("暂不支持该文件类型", failure(() ->
                SpaceUploads.saveLocker(FakePart.text("run.exe", "x"), null, 1)));

        String url = SpaceUploads.saveLocker(FakePart.text("资料.zip", "zip-bytes"), null, 1);
        assertTrue(url.startsWith("/static/uploads/room/locker/1/"), url);
        assertTrue(url.endsWith(".zip"));
    }

    @Test
    void saveBookOnlyAcceptsPdfTxtMd() throws Exception {
        assertEquals("请选择要上传的文件", failure(() ->
                SpaceUploads.saveBook(FakePart.ofSize("a.pdf", 0), null, 2)));
        assertEquals("书籍文件不能超过 20MB", failure(() ->
                SpaceUploads.saveBook(FakePart.ofSize("a.pdf", SpaceUploads.MAX_MUSIC + 1), null, 2)));
        assertEquals("书架只支持 PDF / TXT / MD 文件", failure(() ->
                SpaceUploads.saveBook(FakePart.text("a.docx", "x"), null, 2)));

        String url = SpaceUploads.saveBook(FakePart.text("书.PDF", "pdf"), null, 2);
        assertTrue(url.startsWith("/static/uploads/room/book/2/"), url);
        assertTrue(url.endsWith(".pdf"));
    }

    @Test
    void saveAttachmentValidatesAndStoresUnderPostFolder() throws Exception {
        assertNull(SpaceUploads.saveAttachment(null, null));

        assertEquals("附件不能超过 20MB", failure(() ->
                SpaceUploads.saveAttachment(FakePart.ofSize("a.docx", SpaceUploads.MAX_MUSIC + 1), null)));
        assertEquals("暂不支持该附件类型", failure(() ->
                SpaceUploads.saveAttachment(FakePart.text("a.exe", "x"), null)));

        String url = SpaceUploads.saveAttachment(FakePart.text("实验报告.docx", "doc"), null);
        assertTrue(url.startsWith("/static/uploads/post/"), url);
        assertTrue(url.endsWith(".docx"));
        assertNotNull(UploadStore.resolveUrl(url));
    }

    @Test
    void commentAndMessageUploadsUseDedicatedFolders() throws Exception {
        assertNull(SpaceUploads.saveCommentImage(null, null));
        assertNull(SpaceUploads.saveCommentAttachment(null, null));
        assertNull(SpaceUploads.saveMessageImage(null, null));
        assertNull(SpaceUploads.saveMessageAttachment(null, null));
        assertNull(SpaceUploads.saveMessageAudio(null, null));

        assertTrue(SpaceUploads.saveCommentImage(FakePart.text("c.png", "img"), null)
                .startsWith("/static/uploads/comment/image/"));
        assertTrue(SpaceUploads.saveCommentAttachment(FakePart.text("c.pdf", "doc"), null)
                .startsWith("/static/uploads/comment/file/"));
        assertTrue(SpaceUploads.saveMessageImage(FakePart.text("m.jpg", "img"), null)
                .startsWith("/static/uploads/message/image/"));
        assertTrue(SpaceUploads.saveMessageAttachment(FakePart.text("m.zip", "doc"), null)
                .startsWith("/static/uploads/message/file/"));
        assertTrue(SpaceUploads.saveMessageAudio(FakePart.text("m.webm", "audio"), null)
                .startsWith("/static/uploads/message/audio/"));
    }

    @Test
    void roomChatUploadsUseRoomScopedFolders() throws Exception {
        assertNull(SpaceUploads.saveChatImage(FakePart.ofSize("a.png", 0), 5));
        assertNull(SpaceUploads.saveChatAttachment(FakePart.ofSize("a.pdf", 0), 5));

        String image = SpaceUploads.saveChatImage(FakePart.text("chat.png", "img"), 5);
        String file = SpaceUploads.saveChatAttachment(FakePart.text("notes.pdf", "doc"), 5);

        assertTrue(image.startsWith("/static/uploads/room/chat/5/image/"), image);
        assertTrue(file.startsWith("/static/uploads/room/chat/5/file/"), file);
        assertNotNull(UploadStore.resolveUrl(image));
        assertNotNull(UploadStore.resolveUrl(file));
    }
}
