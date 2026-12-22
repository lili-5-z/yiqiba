package cn.yiqiba.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

class RoomServiceTest {

    // ---------- 直链媒体识别 ----------

    @Test
    void isDirectMediaAcceptsRemoteHttpMediaLinks() {
        assertTrue(RoomService.isDirectMedia("https://cdn.example.com/movie.mp4"));
        assertTrue(RoomService.isDirectMedia("http://cdn.example.com/movie.MP4"));
        assertTrue(RoomService.isDirectMedia("https://cdn.example.com/movie.webm?token=abc&t=3"));
        assertTrue(RoomService.isDirectMedia("https://cdn.example.com/song.mp3"));
        assertTrue(RoomService.isDirectMedia("https://cdn.example.com/song.flac#t=10"));
    }

    @Test
    void isDirectMediaAcceptsSiteUploadedAudioAndVideo() {
        // 站内上传路径：观影房换片 / 空间视频 / 房间音频
        assertTrue(RoomService.isDirectMedia("/static/uploads/room/video/8/abc.mp4"));
        assertTrue(RoomService.isDirectMedia("/static/uploads/space/video/8cf5ca75.mp4"));
        assertTrue(RoomService.isDirectMedia("/static/uploads/room/video/8/abc.webm?t=1"));
        assertTrue(RoomService.isDirectMedia("/static/uploads/space/music/song.mp3"));
        assertTrue(RoomService.isDirectMedia("/static/uploads/room/music/3/song.m4a"));
        // 带应用名前缀
        assertTrue(RoomService.isDirectMedia("/yiqiba/static/uploads/room/video/8/abc.mp4"));
    }

    @Test
    void isDirectMediaRejectsPagesCloudLinksAndNonMedia() {
        assertFalse(RoomService.isDirectMedia(null));
        assertFalse(RoomService.isDirectMedia(""));
        assertFalse(RoomService.isDirectMedia("   "));
        // B 站视频页、网盘分享链接都不是媒体直链
        assertFalse(RoomService.isDirectMedia("https://www.bilibili.com/video/BV1xx411c7mD"));
        assertFalse(RoomService.isDirectMedia("https://pan.baidu.com/s/1mMLj7POWt7P6bZLRFrz9Zg?pwd=u9a9"));
        assertFalse(RoomService.isDirectMedia("https://music.163.com/song?id=123456"));
        // 站内图片 / 未知扩展 / 非 http(s) / 带空格
        assertFalse(RoomService.isDirectMedia("/static/uploads/space/a.jpg"));
        assertFalse(RoomService.isDirectMedia("/static/uploads/space/video/a.avi"));
        assertFalse(RoomService.isDirectMedia("ftp://cdn.example.com/a.mp4"));
        assertFalse(RoomService.isDirectMedia("https://cdn.example.com/a.mp4 extra"));
        assertFalse(RoomService.isDirectMedia("https://cdn.example.com/play?file=123"));
        assertFalse(RoomService.isDirectMedia("/static/uploads/space/a b.mp4"));
    }

    @Test
    void isAudioMediaAcceptsOnlyAudioLinks() {
        assertTrue(RoomService.isAudioMedia("https://cdn.example.com/song.mp3?x=1"));
        assertTrue(RoomService.isAudioMedia("https://cdn.example.com/song.flac"));
        assertTrue(RoomService.isAudioMedia("https://cdn.example.com/song.ogg"));
        assertTrue(RoomService.isAudioMedia("/static/uploads/room/music/3/song.m4a"));
        assertTrue(RoomService.isAudioMedia("/static/uploads/space/music/song.wav"));

        assertFalse(RoomService.isAudioMedia("https://cdn.example.com/movie.mp4"));
        assertFalse(RoomService.isAudioMedia("/static/uploads/space/video/a.mp4"));
        assertFalse(RoomService.isAudioMedia("https://music.163.com/song?id=123456"));
        assertFalse(RoomService.isAudioMedia(null));
        assertFalse(RoomService.isAudioMedia(""));
    }

    // ---------- 内容地址规范化 ----------

    @Test
    void normalizeContentRefExtractsBilibiliBvid() {
        String expected = "bilibili:BV1xx411c7mD";

        assertEquals(expected, RoomService.normalizeContentRef("https://www.bilibili.com/video/BV1xx411c7mD"));
        assertEquals(expected, RoomService.normalizeContentRef("https://www.bilibili.com/video/BV1xx411c7mD/?p=1&share_source=copy"));
        assertEquals(expected, RoomService.normalizeContentRef("https://m.bilibili.com/video/BV1xx411c7mD?bvid=BV1xx411c7mD"));
        assertEquals(expected, RoomService.normalizeContentRef("bvid=BV1xx411c7mD"));
        assertEquals(expected, RoomService.normalizeContentRef("bilibili:BV1xx411c7mD"));
        assertEquals(expected, RoomService.normalizeContentRef("BV1xx411c7mD"));
        assertEquals(expected, RoomService.normalizeContentRef("  BV1xx411c7mD  "));
        // 分享文案中夹带链接也能提取
        assertEquals(expected, RoomService.normalizeContentRef("【标题】 https://www.bilibili.com/video/BV1xx411c7mD/?share_source=copy"));
    }

    @Test
    void normalizeContentRefKeepsOtherLinksUntouched() {
        assertEquals("https://example.com/video", RoomService.normalizeContentRef("  https://example.com/video  "));
        assertEquals("https://pan.baidu.com/s/1abc?pwd=u9a9",
                RoomService.normalizeContentRef("https://pan.baidu.com/s/1abc?pwd=u9a9"));
        assertEquals("BV123", RoomService.normalizeContentRef("BV123"), "长度不足的裸 BV 不应被当成 B 站视频");
        assertEquals("", RoomService.normalizeContentRef(null));
        assertEquals("", RoomService.normalizeContentRef("   "));
    }

    @Test
    void contentKindClassifiesDirectBilibiliAndUnsupported() {
        assertEquals("DIRECT", RoomService.contentKind("https://cdn.example.com/a.mp4"));
        assertEquals("DIRECT", RoomService.contentKind("/static/uploads/space/video/a.mp4"));
        assertEquals("BILIBILI", RoomService.contentKind("https://www.bilibili.com/video/BV1xx411c7mD"));
        assertEquals("BILIBILI", RoomService.contentKind("BV1xx411c7mD"));
        assertEquals("UNSUPPORTED", RoomService.contentKind("https://pan.baidu.com/s/1mMLj7POWt7P6bZLRFrz9Zg?pwd=u9a9"));
        assertEquals("UNSUPPORTED", RoomService.contentKind("/static/uploads/space/a.jpg"));
        assertEquals("UNSUPPORTED", RoomService.contentKind(null));
        assertEquals("UNSUPPORTED", RoomService.contentKind(""));
    }

    // ---------- 网易云链接识别 ----------

    @Test
    void musicLinkKindDetectsNeteaseSongLinks() {
        assertEquals("NETEASE", RoomService.musicLinkKind("https://music.163.com/song?id=123456"));
        assertEquals("NETEASE", RoomService.musicLinkKind("https://music.163.com/#/song?id=123456"));
        assertEquals("NETEASE", RoomService.musicLinkKind("https://music.163.com/song/123456/?userid=1"));
        assertEquals("NETEASE", RoomService.musicLinkKind("分享单曲 https://music.163.com/song?id=123456&userid=1"));

        assertNull(RoomService.musicLinkKind("https://y.qq.com/n/ryqq/songDetail/abc123"));
        assertNull(RoomService.musicLinkKind("https://music.163.com"));
        assertNull(RoomService.musicLinkKind(null));
        assertNull(RoomService.musicLinkKind(""));
    }
}
