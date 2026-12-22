package cn.yiqiba.util;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.Part;
import java.io.IOException;
import java.util.Arrays;
import java.util.Locale;

/** 空间图片/音乐上传：白名单 + 大小限制，落盘到 /static/uploads/space。 */
public final class SpaceUploads {

    public static final long MAX_IMAGE = 5L * 1024 * 1024;
    public static final long MAX_MUSIC = 20L * 1024 * 1024;
    public static final long MAX_VIDEO = 500L * 1024 * 1024;

    private static final String[] IMAGE_EXT = {"jpg", "jpeg", "png", "gif", "webp"};
    private static final String[] MUSIC_EXT = {"mp3", "wav", "ogg", "flac", "m4a"};
    private static final String[] AUDIO_EXT = {"webm", "ogg", "mp3", "wav", "m4a"};
    private static final String[] VIDEO_EXT = {"mp4", "webm"};
    private static final String[] LOCKER_EXT = {
            "doc", "docx", "pdf", "ppt", "pptx", "xls", "xlsx", "txt", "md", "csv",
            "zip", "rar", "7z", "jpg", "jpeg", "png", "gif", "webp", "bmp",
            "mp3", "wav", "m4a", "mp4", "webm"
    };

    private SpaceUploads() {
    }

    /** 保存图片，空文件返回 null。 */
    public static String saveImage(Part part, HttpServletRequest req) throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        if (part.getSize() > MAX_IMAGE) {
            throw new BusinessException("图片不能超过 5MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(IMAGE_EXT).contains(ext)) {
            throw new BusinessException("图片仅支持 jpg、png、gif、webp 格式");
        }
        return write(part, "space", ext);
    }

    /** 保存头像，空文件返回 null。 */
    public static String saveAvatar(Part part, HttpServletRequest req) throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        if (part.getSize() > MAX_IMAGE) {
            throw new BusinessException("头像不能超过 5MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(IMAGE_EXT).contains(ext)) {
            throw new BusinessException("头像仅支持 jpg、png、gif、webp 格式");
        }
        return write(part, "space/avatar", ext);
    }

    /** 保存背景音乐，空文件返回 null。 */
    public static String saveMusic(Part part, HttpServletRequest req) throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        if (part.getSize() > MAX_MUSIC) {
            throw new BusinessException("音乐不能超过 20MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(MUSIC_EXT).contains(ext)) {
            throw new BusinessException("音乐仅支持 mp3、wav、ogg、flac、m4a 格式");
        }
        return write(part, "space/music", ext);
    }

    /** 保存听歌房上传的歌曲音频，返回站内直链（可走共享时间轴同步）。 */
    public static String saveRoomMusic(Part part, HttpServletRequest req, long roomId)
            throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            throw new BusinessException("请选择要上传的音频文件");
        }
        if (part.getSize() > MAX_MUSIC) {
            throw new BusinessException("音频不能超过 20MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(MUSIC_EXT).contains(ext)) {
            throw new BusinessException("音频仅支持 mp3、wav、ogg、flac、m4a 格式");
        }
        return write(part, "room/music/" + roomId, ext);
    }

    /** 保存观影房本地换片视频，返回站内直链。 */
    public static String saveRoomVideo(Part part, long roomId) throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            throw new BusinessException("请选择要上传的视频文件");
        }
        if (part.getSize() > MAX_VIDEO) {
            throw new BusinessException("视频不能超过 500MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(VIDEO_EXT).contains(ext)) {
            throw new BusinessException("视频仅支持 mp4、webm 格式");
        }
        return write(part, "room/video/" + roomId, ext);
    }

    /** 保存房间语音消息，空文件返回 null。 */
    public static String saveAudio(Part part, HttpServletRequest req) throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        if (part.getSize() > MAX_MUSIC) {
            throw new BusinessException("语音消息不能超过 20MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(AUDIO_EXT).contains(ext)) {
            throw new BusinessException("语音仅支持 webm、ogg、mp3、wav、m4a 格式");
        }
        return write(part, "room/audio", ext);
    }

    /** 保存房间储物柜文件，返回存储路径。 */
    public static String saveLocker(Part part, HttpServletRequest req, long roomId)
            throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            throw new BusinessException("请选择要上传的文件");
        }
        if (part.getSize() > MAX_MUSIC) {
            throw new BusinessException("文件不能超过 20MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(LOCKER_EXT).contains(ext)) {
            throw new BusinessException("暂不支持该文件类型");
        }
        return write(part, "room/locker/" + roomId, ext);
    }

    /** 保存共读书架书籍（PDF/TXT/MD），返回站内路径。 */
    public static String saveBook(Part part, HttpServletRequest req, long roomId)
            throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            throw new BusinessException("请选择要上传的文件");
        }
        if (part.getSize() > MAX_MUSIC) {
            throw new BusinessException("书籍文件不能超过 20MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList("pdf", "txt", "md").contains(ext)) {
            throw new BusinessException("书架只支持 PDF / TXT / MD 文件");
        }
        return write(part, "room/book/" + roomId, ext);
    }

    /** 保存动态附件（文档、压缩包等），空文件返回 null。 */
    public static String saveAttachment(Part part, HttpServletRequest req) throws IOException, BusinessException {
        return saveAttachment(part, "post");
    }

    /** 保存评论图片。 */
    public static String saveCommentImage(Part part, HttpServletRequest req) throws IOException, BusinessException {
        return saveImageTo(part, "comment/image");
    }

    /** 保存评论附件。 */
    public static String saveCommentAttachment(Part part, HttpServletRequest req)
            throws IOException, BusinessException {
        return saveAttachment(part, "comment/file");
    }

    /** 保存私信图片。 */
    public static String saveMessageImage(Part part, HttpServletRequest req) throws IOException, BusinessException {
        return saveImageTo(part, "message/image");
    }

    /** 保存私信附件。 */
    public static String saveMessageAttachment(Part part, HttpServletRequest req)
            throws IOException, BusinessException {
        return saveAttachment(part, "message/file");
    }

    /** 保存私信语音。 */
    public static String saveMessageAudio(Part part, HttpServletRequest req) throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        if (part.getSize() > MAX_MUSIC) {
            throw new BusinessException("语音消息不能超过 20MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(AUDIO_EXT).contains(ext)) {
            throw new BusinessException("语音仅支持 webm、ogg、mp3、wav、m4a 格式");
        }
        return write(part, "message/audio", ext);
    }

    /** 保存房间聊天图片。 */
    public static String saveChatImage(Part part, long roomId) throws IOException, BusinessException {
        return saveImageTo(part, "room/chat/" + roomId + "/image");
    }

    /** 保存房间聊天附件。 */
    public static String saveChatAttachment(Part part, long roomId) throws IOException, BusinessException {
        return saveAttachment(part, "room/chat/" + roomId + "/file");
    }

    private static String saveImageTo(Part part, String folder) throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        if (part.getSize() > MAX_IMAGE) {
            throw new BusinessException("图片不能超过 5MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(IMAGE_EXT).contains(ext)) {
            throw new BusinessException("图片仅支持 jpg、png、gif、webp 格式");
        }
        return write(part, folder, ext);
    }

    private static String saveAttachment(Part part, String folder) throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        if (part.getSize() > MAX_MUSIC) {
            throw new BusinessException("附件不能超过 20MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(LOCKER_EXT).contains(ext)) {
            throw new BusinessException("暂不支持该附件类型");
        }
        return write(part, folder, ext);
    }

    /** 保存视频，空文件返回 null。 */
    public static String saveVideo(Part part, HttpServletRequest req) throws IOException, BusinessException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        if (part.getSize() > MAX_VIDEO) {
            throw new BusinessException("视频不能超过 500MB");
        }
        String ext = extension(part.getSubmittedFileName());
        if (!Arrays.asList(VIDEO_EXT).contains(ext)) {
            throw new BusinessException("视频仅支持 mp4、webm 格式");
        }
        return write(part, "space/video", ext);
    }

    /** 统一写入持久化目录，避免重新部署时文件被清空。 */
    private static String write(Part part, String folderName, String ext)
            throws IOException, BusinessException {
        return UploadStore.save(part, folderName, ext);
    }

    private static String extension(String filename) {
        if (filename == null || !filename.contains(".")) {
            return "";
        }
        return filename.substring(filename.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT);
    }
}
