package cn.yiqiba.service;

import cn.yiqiba.dao.RoomDao;
import cn.yiqiba.dao.impl.RoomDaoImpl;
import cn.yiqiba.entity.Room;
import cn.yiqiba.entity.User;
import cn.yiqiba.util.BeanValidator;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.Dfa;
import cn.yiqiba.util.NetEaseOpenApi;
import cn.yiqiba.util.RoomPresence;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Arrays;
import java.util.Date;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** 房间业务：创建、加入、房主控制、审核与进度同步。 */
public class RoomService {

    public static final Set<String> TYPES = new HashSet<>(Arrays.asList("FOCUS", "MUSIC", "VIDEO", "READ", "VOICE"));

    /** 可直连媒体：只有这类地址才能共享同一条时间轴（第三方页面 iframe 跨域拿不到进度）。 */
    private static final Pattern DIRECT_MEDIA = Pattern.compile(
            "(?i)^https?://[^\\s]+\\.(mp4|m4v|webm|ogv|ogg|mp3|m4a|wav|aac|flac)([?#][^\\s]*)?$");

    /** 听歌房只接受音频直链，视频直链要引到观影房。 */
    private static final Pattern AUDIO_MEDIA = Pattern.compile(
            "(?i)^https?://[^\\s]+\\.(ogg|mp3|m4a|wav|aac|flac)([?#][^\\s]*)?$");

    /** 站内上传的音频路径（/static/uploads/... 可带应用名前缀），同样是可同步直链。 */
    private static final Pattern SITE_AUDIO = Pattern.compile(
            "(?i)^(/[A-Za-z0-9_-]+)?/static/uploads/[^\\s]+\\.(ogg|mp3|m4a|wav|aac|flac)([?#][^\\s]*)?$");

    /** 站内上传的视频路径（观影房本地上传换片），同样走站内直链同步。 */
    private static final Pattern SITE_VIDEO = Pattern.compile(
            "(?i)^(/[A-Za-z0-9_-]+)?/static/uploads/[^\\s]+\\.(mp4|m4v|webm|ogv)([?#][^\\s]*)?$");

    /**
     * B 站视频：完整链接、裸 BV 号、分享嵌入代码里的 bvid= 参数或已规范化的 bilibili:BV 前缀，
     * 统一收成 bilibili:BVxxx。
     */
    private static final Pattern BILIBILI = Pattern.compile(
            "(?i)(?:bilibili\\.com/video/|bvid=|^bilibili:)(BV[0-9A-Za-z]+)");

    /** 裸 BV 号（BV + 10 位字符）。 */
    private static final Pattern BARE_BV = Pattern.compile("(?i)^BV[0-9A-Za-z]{10}$");

    /** 网易云歌曲链接：分享文案里带 music.163.com/song?id=xxx 或 /song/xxx/ 都能提取出歌曲 id。 */
    private static final Pattern NETEASE_SONG = Pattern.compile(
            "(?i)music\\.163\\.com[^\\s]*?(?:[?&]id=|/song/)(\\d+)");

    private static final int MAX_POSITION_SEC = 12 * 3600;

    private final RoomDao roomDao = new RoomDaoImpl();

    /** 判断是否为可同步的直链媒体地址（含站内上传路径）。 */
    public static boolean isDirectMedia(String ref) {
        if (ref == null) {
            return false;
        }
        String text = ref.trim();
        return DIRECT_MEDIA.matcher(text).matches()
                || SITE_AUDIO.matcher(text).matches()
                || SITE_VIDEO.matcher(text).matches();
    }

    /** 是否为可同步音频（外链音频直链或站内上传音频）。 */
    public static boolean isAudioMedia(String ref) {
        if (ref == null) {
            return false;
        }
        String text = ref.trim();
        return AUDIO_MEDIA.matcher(text).matches() || SITE_AUDIO.matcher(text).matches();
    }

    /** 识别 B 站内容并规范化为 bilibili:BVxxx；其余原样返回。 */
    public static String normalizeContentRef(String ref) {
        String text = ref == null ? "" : ref.trim();
        Matcher matcher = BILIBILI.matcher(text);
        if (matcher.find()) {
            return "bilibili:" + matcher.group(1);
        }
        if (BARE_BV.matcher(text).matches()) {
            return "bilibili:" + text;
        }
        return text;
    }

    /** 内容形态：DIRECT 直链强同步 / BILIBILI 同片共看 / UNSUPPORTED 不支持。 */
    public static String contentKind(String ref) {
        String text = ref == null ? "" : ref.trim();
        if (isDirectMedia(text)) {
            return "DIRECT";
        }
        if (BILIBILI.matcher(text).find() || BARE_BV.matcher(text).matches()) {
            return "BILIBILI";
        }
        return "UNSUPPORTED";
    }

    /** 网易云歌曲链接形态：NETEASE（可提取歌曲 id 转 outchain 内嵌）/ null。 */
    public static String musicLinkKind(String ref) {
        String text = ref == null ? "" : ref.trim();
        return NETEASE_SONG.matcher(text).find() ? "NETEASE" : null;
    }

    /**
     * 把网易云歌曲链接解析为可强同步的音频直链。
     * 需要房间成员身份；服务端未配置凭证或接口拒绝时抛 BusinessException，前端据此回退官方播放器。
     */
    public Map<String, Object> resolveMusic(long roomId, long viewerId, String ref) throws BusinessException {
        Room room = requireRoom(roomId);
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == viewerId;
        if (!owner && !roomDao.isMember(roomId, viewerId)) {
            throw new BusinessException("加入房间后才能解析歌曲");
        }
        String songId = NetEaseOpenApi.songId(ref);
        if (songId == null) {
            throw new BusinessException("不是有效的网易云歌曲链接");
        }
        try {
            NetEaseOpenApi.PlayUrl play = NetEaseOpenApi.resolve(songId);
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("url", play.url);
            data.put("bitrate", play.bitrate);
            data.put("level", play.level == null ? "" : play.level);
            data.put("freeTrial", play.freeTrial);
            data.put("songId", songId);
            return data;
        } catch (NetEaseOpenApi.NetEaseException e) {
            throw new BusinessException(e.getMessage());
        }
    }

    /** 网易云授权状态（仅布尔开关，不含密钥）。 */
    public Map<String, Object> neteaseStatus() {
        return NetEaseOpenApi.status();
    }

    /** 运行时配置网易云凭证（仅管理员，内存生效）。 */
    public void configureNetease(String appId, String privateKey) throws BusinessException {
        try {
            NetEaseOpenApi.configure(appId, privateKey);
        } catch (NetEaseOpenApi.NetEaseException e) {
            throw new BusinessException(e.getMessage());
        }
    }

    /** 创建扫码登录会话，返回二维码链接与 key。 */
    public Map<String, Object> neteaseQrcode() throws BusinessException {
        try {
            NetEaseOpenApi.QrSession s = NetEaseOpenApi.createQrSession();
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("key", s.key);
            data.put("qrCodeUrl", s.qrCodeUrl);
            data.put("expireAt", s.expireAt);
            return data;
        } catch (NetEaseOpenApi.NetEaseException e) {
            throw new BusinessException(e.getMessage());
        }
    }

    /** 轮询扫码状态。 */
    public Map<String, Object> neteaseQrPoll(String key) throws BusinessException {
        try {
            NetEaseOpenApi.QrPoll p = NetEaseOpenApi.poll(key);
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("status", p.status);
            data.put("message", p.message == null ? "" : p.message);
            return data;
        } catch (NetEaseOpenApi.NetEaseException e) {
            throw new BusinessException(e.getMessage());
        }
    }

    public long create(long ownerId, String roomType, String title, String description, String contentRef,
                       String contentTitle, int maxMembers, String startTime, String endTime) throws BusinessException {
        Room room = buildRoom(null, ownerId, roomType, title, description, contentRef, contentTitle,
                maxMembers, startTime, endTime);
        long roomId = roomDao.insert(room);
        roomDao.addMember(roomId, ownerId);
        return roomId;
    }

    /** 读取房间实体（供编辑后判断最新状态等内部场景使用）。 */
    public Room findById(long roomId) {
        return roomDao.findById(roomId);
    }

    /** 房主修改自己的房间（任何状态均可）：重新过风控，已上架房间保持原状态。 */
    public void update(long roomId, long ownerId, String roomType, String title, String description,
                       String contentRef, String contentTitle, int maxMembers,
                       String startTime, String endTime) throws BusinessException {
        Room existing = requireRoom(roomId);
        if (existing.getOwnerId() == null || existing.getOwnerId().longValue() != ownerId) {
            throw new BusinessException("只有房主可以修改自己的房间");
        }
        if (maxMembers < roomDao.memberCount(roomId)) {
            throw new BusinessException("人数上限不能小于当前房间成员数");
        }
        String oldStatus = existing.getStatus();
        Room room = buildRoom(existing, ownerId, roomType, title, description, contentRef, contentTitle,
                maxMembers, startTime, endTime);
        boolean needReview = "PENDING".equals(room.getStatus());
        if ("REJECTED".equals(oldStatus) || needReview) {
            // 驳回后修改、或新内容命中敏感词，都要重新人工复核
            room.setStatus("PENDING");
            room.setRejectReason(null);
        } else {
            // 已通过/进行中/封禁/归档的房间，正常修改不中断当前状态，也不能借编辑绕过封禁
            room.setStatus(oldStatus);
        }
        roomDao.update(room);
    }

    /** 房主删除自己的房间。 */
    public void deleteOwnRoom(long roomId, long ownerId) throws BusinessException {
        Room room = requireRoom(roomId);
        if (room.getOwnerId() == null || room.getOwnerId().longValue() != ownerId) {
            throw new BusinessException("只有房主可以删除自己的房间");
        }
        deleteRoom(roomId);
    }

    /** 管理员删除任意房间；调用方负责写操作日志。 */
    public void deleteRoom(long roomId) throws BusinessException {
        requireRoom(roomId);
        try {
            roomDao.deleteRoomCascade(roomId);
        } catch (RuntimeException e) {
            throw new BusinessException("删除房间失败，请稍后再试");
        }
        RoomPresence.removeRoom(roomId);
    }

    /** 校验房间字段并做风控：高危拦截，命中低/中危进入待审核，未命中直接上架。 */
    private Room buildRoom(Room target, long ownerId, String roomType, String title, String description,
                           String contentRef, String contentTitle, int maxMembers,
                           String startTime, String endTime) throws BusinessException {
        String type = BeanValidator.require(roomType, "房间类型");
        if (!TYPES.contains(type)) {
            throw new BusinessException("房间类型不合法");
        }
        String roomTitle = BeanValidator.length(title, "房间名称", 100);
        String desc = description == null ? null : description.trim();
        if (desc != null && desc.length() > 300) {
            throw new BusinessException("房间简介不能超过 300 个字符");
        }
        if (maxMembers < 2 || maxMembers > 200) {
            throw new BusinessException("人数上限需在 2-200 之间");
        }
        Date start = parseTime(startTime, "开始时间");
        Date end = parseTime(endTime, "结束时间");
        if (!end.after(start)) {
            throw new BusinessException("结束时间必须晚于开始时间");
        }
        String safeContentTitle = contentTitle == null ? "" : contentTitle.trim();
        String ref = normalizeContentRef(contentRef);
        if ("VIDEO".equals(type) && ref.isEmpty()) {
            throw new BusinessException("视频房间需要填写视频链接");
        }
        // 观影房：媒体直链或 B 站链接/BV 号；听歌房只接受音频直链或网易云歌曲链接
        if ("VIDEO".equals(type) && !ref.isEmpty()
                && !"DIRECT".equals(contentKind(ref)) && !"BILIBILI".equals(contentKind(ref))) {
            throw new BusinessException("观影房支持：视频直链（.mp4 / .webm / .ogv，完整同步）或 B 站视频链接 / BV 号（同片共看）");
        }
        if ("MUSIC".equals(type) && !ref.isEmpty()
                && !isAudioMedia(ref)
                && !"NETEASE".equals(musicLinkKind(ref))) {
            throw new BusinessException("听歌房只支持两种填法：音频直链（.mp3 / .m4a / .wav / .aac / .flac / .ogg，完整同步）"
                    + "或网易云歌曲链接（授权后可解析直链同步，未授权则同曲共听）");
        }
        if (ref.length() > 300) {
            throw new BusinessException("内容链接不能超过 300 个字符");
        }

        // 与动态共用一套风控：高危直接拦截，命中低/中危进入人工审核
        Dfa.Result scan = ServiceFactory.sensitive().check(
                roomTitle + "\n" + (desc == null ? "" : desc) + "\n" + safeContentTitle);
        if (scan.isHigh()) {
            throw new BusinessException("房间信息含高危敏感词，无法发布");
        }
        if (scan.isMedium()) {
            roomTitle = ServiceFactory.sensitive().check(roomTitle).getMasked();
            if (desc != null) {
                desc = ServiceFactory.sensitive().check(desc).getMasked();
            }
            safeContentTitle = ServiceFactory.sensitive().check(safeContentTitle).getMasked();
        }

        Room room = target == null ? new Room() : target;
        room.setOwnerId(ownerId);
        room.setRoomType(type);
        room.setTitle(roomTitle);
        room.setDescription(desc);
        room.setContentRef(contentRef == null ? null : contentRef.trim());
        room.setContentTitle(safeContentTitle.isEmpty() ? null : safeContentTitle);
        room.setMaxMembers(maxMembers);
        room.setStatus(scan.hasHit() ? "PENDING" : "APPROVED");
        room.setStartTime(start);
        room.setEndTime(end);
        return room;
    }

    /** 仅返回已封禁房间，用于向普通访客展示独立的封禁提示页。 */
    public Room bannedInfo(long roomId) {
        roomDao.releaseExpiredBans();
        Room room = roomDao.findById(roomId);
        return room != null && "BANNED".equals(room.getStatus()) ? room : null;
    }

    public Map<String, Object> detail(long roomId, long viewerId, User viewer) throws BusinessException {
        roomDao.releaseExpiredBans();
        Map<String, Object> room = roomDao.findDetail(roomId, viewerId);
        if (room == null) {
            throw new BusinessException("房间不存在");
        }
        String status = String.valueOf(room.get("status"));
        boolean owner = viewer != null && room.get("owner_id") != null
                && ((Number) room.get("owner_id")).longValue() == viewer.getUserId();
        boolean admin = viewer != null && viewer.isStaff();
        if ("BANNED".equals(status) && !admin) {
            throw new BusinessException("该房间已被封禁");
        }
        if (!"APPROVED".equals(status) && !"IN_PROGRESS".equals(status) && !owner && !admin) {
            throw new BusinessException("房间不存在或尚未通过审核");
        }
        return room;
    }

    public List<Map<String, Object>> listPublic(String roomType, String keyword, long viewerId) {
        roomDao.releaseExpiredBans();
        return roomDao.listPublic(roomType, keyword, viewerId);
    }

    public List<Map<String, Object>> listPublicPaged(String roomType, String keyword, String filter, String sort,
                                                     long viewerId, int offset, int limit) {
        roomDao.releaseExpiredBans();
        return roomDao.listPublicPaged(roomType, keyword, filter, sort, viewerId, offset, limit);
    }

    public long countPublic(String roomType, String keyword, String filter, String sort, long viewerId) {
        return roomDao.countPublic(roomType, keyword, filter, sort, viewerId);
    }

    public List<Map<String, Object>> listFeatured(int limit, long viewerId) {
        roomDao.releaseExpiredBans();
        return roomDao.listFeatured(limit, viewerId);
    }

    public List<Map<String, Object>> listMy(long userId) {
        roomDao.releaseExpiredBans();
        return roomDao.listMy(userId);
    }

    public List<Map<String, Object>> listByOwner(long ownerId) {
        roomDao.releaseExpiredBans();
        return roomDao.listByOwner(ownerId);
    }

    public List<Map<String, Object>> listAll() {
        roomDao.releaseExpiredBans();
        return roomDao.listAll();
    }

    public List<Map<String, Object>> listPending() {
        roomDao.releaseExpiredBans();
        return roomDao.listPending();
    }

    public List<Map<String, Object>> listMembers(long roomId) {
        return roomDao.listMembers(roomId);
    }

    public void join(long roomId, long userId) throws BusinessException {
        Room room = requireRoom(roomId);
        if (!"APPROVED".equals(room.getStatus()) && !"IN_PROGRESS".equals(room.getStatus())) {
            throw new BusinessException("房间暂不可加入");
        }
        if (roomDao.isMember(roomId, userId)) {
            throw new BusinessException("你已在该房间中");
        }
        int limit = room.getMaxMembers() == null ? 0 : room.getMaxMembers();
        if (roomDao.memberCount(roomId) >= limit) {
            throw new BusinessException("房间人数已满");
        }
        roomDao.addMember(roomId, userId);
    }

    public void leave(long roomId, long userId) throws BusinessException {
        Room room = requireRoom(roomId);
        if (room.getOwnerId() != null && room.getOwnerId() == userId) {
            throw new BusinessException("房主不能退出自己的房间");
        }
        roomDao.removeMember(roomId, userId);
    }

    public void start(long roomId, long userId) throws BusinessException {
        Room room = requireOwner(roomId, userId);
        if ("IN_PROGRESS".equals(room.getStatus())) {
            return;
        }
        if (!"APPROVED".equals(room.getStatus())) {
            throw new BusinessException("房间尚未通过审核，无法开始");
        }
        roomDao.updateStatus(roomId, "IN_PROGRESS");
    }

    public void end(long roomId, long userId) throws BusinessException {
        requireOwner(roomId, userId);
        roomDao.updateStatus(roomId, "ARCHIVED");
    }

    public void control(long roomId, long userId, int progressSec, int playing) throws BusinessException {
        Room room = requireOwner(roomId, userId);
        if (!"MUSIC".equals(room.getRoomType()) && !"VIDEO".equals(room.getRoomType())
                && !"READ".equals(room.getRoomType())) {
            throw new BusinessException("该房间类型不支持同步控制");
        }
        int safeProgress = Math.max(0, Math.min(progressSec, 24 * 3600));
        roomDao.updateProgress(roomId, safeProgress, playing == 1 ? 1 : 0);
    }

    /** 房主控制（秒级浮点版），供 WebSocket 信令复用。 */
    public void control(long roomId, long userId, double progressSec, boolean playing) throws BusinessException {
        double safe = Math.max(0, Math.min(progressSec, MAX_POSITION_SEC));
        control(roomId, userId, (int) Math.round(safe), playing ? 1 : 0);
    }

    /**
     * 播放状态快照：position 是锚点秒数，serverTime 是锚点对应的服务端毫秒时间戳。
     * 客户端用「服务端时钟轴」换算当前应播位置，避免把网络延迟算进进度。
     */
    public Map<String, Object> playback(long roomId) throws BusinessException {
        Room room = requireRoom(roomId);
        long now = System.currentTimeMillis();
        int base = room.getProgressSec() == null ? 0 : Math.max(0, room.getProgressSec());
        boolean playing = room.getPlaying() != null && room.getPlaying() == 1;
        long anchorAt = room.getUpdateTime() == null ? now : room.getUpdateTime().getTime();
        double position = base;
        if (playing) {
            position = base + Math.max(0, (now - anchorAt) / 1000.0);
        } else {
            anchorAt = now;
        }
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("roomId", roomId);
        data.put("position", position);
        data.put("playing", playing);
        data.put("serverTime", now);
        data.put("ownerId", room.getOwnerId());
        data.put("roomType", room.getRoomType());
        data.put("contentRef", room.getContentRef());
        data.put("status", room.getStatus());
        return data;
    }

    /** 房间基础信息，供同步端点做类型与房主校验。 */
    public Room roomInfo(long roomId) throws BusinessException {
        return requireRoom(roomId);
    }

    /** 当前控场者：未设置时即房主。 */
    public long controllerOf(Room room) {
        if (room.getControllerId() != null) {
            return room.getControllerId();
        }
        return room.getOwnerId() == null ? 0L : room.getOwnerId();
    }

    /**
     * 变更控场者。operator 为当前控场者可移交给任意成员；
     * 房主随时可收回控场到自己手里。
     */
    public void transferControl(long roomId, long operatorId, Long targetId) throws BusinessException {
        Room room = requireRoom(roomId);
        long current = controllerOf(room);
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == operatorId;
        if (operatorId != current && !owner) {
            throw new BusinessException("只有当前控场者可以移交控场");
        }
        Long next;
        if (targetId == null || targetId.longValue() == room.getOwnerId()) {
            // 收回控场 = 还给房主，controller_id 置空
            next = null;
        } else {
            if (!roomDao.isMember(roomId, targetId)) {
                throw new BusinessException("控场对象必须是房间成员");
            }
            next = targetId;
        }
        roomDao.updateController(roomId, next);
    }

    public Map<String, Object> sync(long roomId) {
        return roomDao.findDetail(roomId, 0L);
    }

    public long chat(long roomId, long userId, String content) throws BusinessException {
        return chatRich(roomId, userId, content, null, null, null, null);
    }

    /** 房间聊天：文字、图片、文件、语音可单独或组合发送。 */
    public long chatRich(long roomId, long userId, String content,
                         String imageUrl, String attachmentUrl, String attachmentName, String audioUrl)
            throws BusinessException {
        requireRoom(roomId);
        String text = content == null ? "" : content.trim();
        boolean hasImage = imageUrl != null && !imageUrl.trim().isEmpty();
        boolean hasFile = attachmentUrl != null && !attachmentUrl.trim().isEmpty();
        boolean hasAudio = audioUrl != null && !audioUrl.trim().isEmpty();
        if (text.isEmpty() && !hasImage && !hasFile && !hasAudio) {
            throw new BusinessException("消息内容不能为空");
        }
        if (text.length() > 500) {
            throw new BusinessException("消息不能超过 500 字");
        }
        if (!text.isEmpty()) {
            Dfa.Result scan = ServiceFactory.sensitive().check(text);
            if (scan.isHigh()) {
                throw new BusinessException("消息含高危敏感词，无法发送");
            }
            if (scan.isMedium()) {
                text = scan.getMasked();
            }
        }
        String type = hasAudio ? "AUDIO" : (hasImage ? "IMAGE" : (hasFile ? "FILE" : "TEXT"));
        return roomDao.addChat(roomId, userId, type, text, audioUrl,
                imageUrl, hasImage ? "IMAGE" : null, attachmentUrl, attachmentName);
    }

    /** 敏感词过滤后的安全文本，供聊天 WS 广播复用（与 chat 内同一套规则）。 */
    public String safeText(String content) {
        String text = content == null ? "" : content.trim();
        if (text.isEmpty() || text.length() > 500) {
            return text;
        }
        Dfa.Result scan = ServiceFactory.sensitive().check(text);
        return scan.isMedium() ? scan.getMasked() : text;
    }

    public long voice(long roomId, long userId, String audioUrl) throws BusinessException {
        requireRoom(roomId);
        if (audioUrl == null || audioUrl.trim().isEmpty()) {
            throw new BusinessException("语音消息为空");
        }
        return roomDao.addChat(roomId, userId, "AUDIO", null, audioUrl.trim(),
                null, null, null, null);
    }

    public List<Map<String, Object>> chatList(long roomId, long afterId) {
        return roomDao.listChat(roomId, afterId);
    }

    public Map<String, Object> chatMessage(long chatId) {
        return roomDao.findChat(chatId);
    }

    // ---- 听歌房：歌单队列与投票 ----

    public List<Map<String, Object>> queueList(long roomId, long viewerId) throws BusinessException {
        requireRoom(roomId);
        return roomDao.listQueue(roomId, viewerId);
    }

    /** 点歌：仅听歌房，需已加入房间；同一房间同一链接只收录一次（DB 唯一约束兜底）。 */
    public long queueAdd(long roomId, long userId, String mediaUrl, String title) throws BusinessException {
        Room room = requireRoom(roomId);
        if (!"MUSIC".equals(room.getRoomType())) {
            throw new BusinessException("只有听歌房可以点歌");
        }
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == userId;
        if (!owner && !roomDao.isMember(roomId, userId)) {
            throw new BusinessException("先加入房间才能点歌");
        }
        String ref = normalizeContentRef(mediaUrl == null ? "" : mediaUrl.trim());
        boolean audio = isAudioMedia(ref);
        if (!audio && !"NETEASE".equals(musicLinkKind(ref))) {
            throw new BusinessException("只支持音频直链（.mp3/.m4a/.wav/.aac/.flac/.ogg）、站内上传音频或网易云歌曲链接");
        }
        String songTitle = BeanValidator.length(title, "歌曲名", 100);
        long id = roomDao.addQueueItem(roomId, ref, songTitle, userId);
        if (id == 0L) {
            throw new BusinessException("这首歌已经在歌单里了");
        }
        return id;
    }

    /** 移除歌单项：添加者本人或房主可移除。 */
    public void queueRemove(long roomId, long userId, long queueId) throws BusinessException {
        Room room = requireRoom(roomId);
        Map<String, Object> item = roomDao.findQueueItem(queueId);
        if (item == null || ((Number) item.get("room_id")).longValue() != roomId) {
            throw new BusinessException("歌曲不存在");
        }
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == userId;
        boolean mine = item.get("added_by") != null && ((Number) item.get("added_by")).longValue() == userId;
        if (!owner && !mine) {
            throw new BusinessException("只有添加者或房主可以移除");
        }
        roomDao.deleteQueueItem(roomId, queueId, userId);
    }

    /** 投票/取消投票：一人一歌一票，需已加入房间。 */
    public void queueVote(long roomId, long userId, long queueId, boolean cancel) throws BusinessException {
        Room room = requireRoom(roomId);
        if (!"MUSIC".equals(room.getRoomType())) {
            throw new BusinessException("只有听歌房可以投票");
        }
        Map<String, Object> item = roomDao.findQueueItem(queueId);
        if (item == null || ((Number) item.get("room_id")).longValue() != roomId) {
            throw new BusinessException("歌曲不存在");
        }
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == userId;
        if (!owner && !roomDao.isMember(roomId, userId)) {
            throw new BusinessException("先加入房间才能投票");
        }
        if (cancel) {
            roomDao.unvoteQueueItem(queueId, userId);
        } else {
            roomDao.voteQueueItem(queueId, userId);
        }
    }

    /** 管理员封禁房间：支持限时与永久封禁，并发送站内通知给房主。 */
    public void ban(long roomId, String reason, String banUntil, boolean permanent) throws BusinessException {
        Room room = requireRoom(roomId);
        if ("BANNED".equals(room.getStatus())) {
            return;
        }
        Date until = null;
        if (!permanent) {
            until = parseTime(banUntil, "解封时间");
            if (!until.after(new Date())) {
                throw new BusinessException("解封时间必须晚于当前时间");
            }
        }
        String cleanReason = BeanValidator.length(reason, "封禁理由", 200);
        roomDao.ban(roomId, cleanReason, until);
        String duration = until == null ? "永久封禁" : "封禁至 " + new SimpleDateFormat("yyyy-MM-dd HH:mm").format(until);
        StringBuilder notice = new StringBuilder("你创建的房间「").append(room.getTitle()).append("」已被管理员封禁，")
                .append(duration).append('。');
        if (cleanReason != null && !cleanReason.trim().isEmpty()) {
            notice.append("封禁理由：").append(cleanReason.trim()).append('。');
        }
        notice.append("如有异议，可前往意见反馈申诉。");
        try {
            ServiceFactory.message().addNotice(room.getOwnerId(), "ROOM", notice.toString(), "/room/detail?id=" + roomId);
        } catch (Exception ignored) {
            // 通知失败不影响封禁结果
        }
    }

    /** 后台房间状态管理：通过、封禁、归档、恢复。 */
    public void adminSetStatus(long roomId, String status, String reason, String banUntil, boolean permanent) throws BusinessException {
        Room room = requireRoom(roomId);
        if (!"APPROVED".equals(status) && !"BANNED".equals(status) && !"ARCHIVED".equals(status) && !"REJECTED".equals(status)) {
            throw new BusinessException("房间状态不合法");
        }
        if ("BANNED".equals(status)) {
            ban(roomId, reason, banUntil, permanent);
        } else if ("BANNED".equals(room.getStatus())) {
            roomDao.restore(roomId, status);
        } else {
            roomDao.updateStatus(roomId, status);
        }
    }

    /** 观影房上传本地视频前先校验房间类型与控场权限，避免先落盘再被拒产生孤儿文件。 */
    public void checkVideoUpload(long roomId, long userId) throws BusinessException {
        Room room = requireRoom(roomId);
        if (!"VIDEO".equals(room.getRoomType())) {
            throw new BusinessException("只有观影房支持上传本地视频");
        }
        long controller = controllerOf(room);
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == userId;
        if (userId != controller && !owner) {
            throw new BusinessException("只有控场者可以换片");
        }
    }

    /** 控场者换片/换歌：同步内容变了就重置到 0 秒并暂停，避免观众对着旧时间轴空跑。 */
    public void changeContent(long roomId, long userId, String contentRef, String contentTitle)
            throws BusinessException {
        Room room = requireRoom(roomId);
        long controller = controllerOf(room);
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == userId;
        if (userId != controller && !owner) {
            throw new BusinessException("只有控场者可以换片");
        }
        String ref = normalizeContentRef(contentRef);
        if ("MUSIC".equals(room.getRoomType())) {
            // 非房主不能切歌：即使控场移交，切歌权仍归房主
            if (!owner) {
                throw new BusinessException("只有房主可以切歌");
            }
            boolean audio = isAudioMedia(ref);
            if (!audio && !"NETEASE".equals(musicLinkKind(ref))) {
                throw new BusinessException("听歌房只支持：音频直链（.mp3 / .m4a / .wav / .aac / .flac / .ogg）、站内上传音频或网易云歌曲链接");
            }
        } else if (!"DIRECT".equals(contentKind(ref)) && !"BILIBILI".equals(contentKind(ref))) {
            throw new BusinessException("观影房支持：视频直链、B 站视频链接 / BV 号或上传本地视频");
        }
        if (ref.length() > 300) {
            throw new BusinessException("内容链接不能超过 300 个字符");
        }
        roomDao.updateContent(roomId, ref, contentTitle == null ? null : contentTitle.trim(), 0, 0);
    }

    /** 房主上传/更新歌词文件地址（.lrc），第 2 期唱片机使用。 */
    public void setLrc(long roomId, long userId, String lrcUrl) throws BusinessException {
        Room room = requireOwner(roomId, userId);
        String url = lrcUrl == null ? null : lrcUrl.trim();
        if (url != null && url.length() > 300) {
            throw new BusinessException("歌词地址不能超过 300 个字符");
        }
        roomDao.updateLrc(roomId, url);
    }

    // ---------------- 共读房：书架 + 阅读锚点同步 ----------------

    /** 书籍类型：PDF 用页码锚点，TXT 用滚动百分比。 */
    public static String bookKind(String url) {
        String text = url == null ? "" : url.trim().toLowerCase();
        if (text.endsWith(".pdf")) {
            return "PDF";
        }
        if (text.endsWith(".txt") || text.endsWith(".md")) {
            return "TXT";
        }
        return null;
    }

    public List<Map<String, Object>> listBooks(long roomId) throws BusinessException {
        requireRoom(roomId);
        return roomDao.listBooks(roomId);
    }

    /**
     * 上架一本书（上传文件后的站内路径，或外部 PDF/TXT 直链）。
     * 房主/控场者直接上架；普通成员上传后进入待审核，房主审核通过后大家可见。
     */
    public long addBook(long roomId, long userId, String title, String author, String fileUrl,
                        String tags) throws BusinessException {
        Room room = requireRoom(roomId);
        boolean manager = room.getOwnerId() != null && room.getOwnerId().longValue() == userId
                || userId == controllerOf(room);
        if (!manager && !roomDao.isMember(roomId, userId)) {
            throw new BusinessException("加入房间后才能上传书籍");
        }
        String name = BeanValidator.length(title, "书名", 100);
        String url = fileUrl == null ? "" : fileUrl.trim();
        if (url.isEmpty()) {
            throw new BusinessException("请上传 PDF/TXT 文件或填写外部直链");
        }
        String kind = bookKind(url);
        if (kind == null) {
            throw new BusinessException("只支持 PDF 或 TXT（.pdf / .txt / .md）");
        }
        if (url.length() > 300) {
            throw new BusinessException("文件地址不能超过 300 个字符");
        }
        String bookAuthor = author == null ? null : author.trim();
        if (bookAuthor != null && bookAuthor.length() > 100) {
            bookAuthor = bookAuthor.substring(0, 100);
        }
        String safeTags = tags == null ? null : tags.trim();
        if (safeTags != null && safeTags.length() > 200) {
            safeTags = safeTags.substring(0, 200);
        }
        return roomDao.addBook(roomId, name, bookAuthor, url, kind, safeTags, userId,
                manager ? "APPROVED" : "PENDING");
    }

    /** 审核成员上传的书：通过（APPROVED）或拒绝（REJECTED）。仅房主/控场者。 */
    public void reviewBook(long roomId, long userId, long bookId, boolean approve) throws BusinessException {
        Room room = requireRoom(roomId);
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == userId;
        if (userId != controllerOf(room) && !owner) {
            throw new BusinessException("只有控场者可以审核书籍");
        }
        Map<String, Object> book = roomDao.findBook(bookId);
        if (book == null || ((Number) book.get("room_id")).longValue() != roomId) {
            throw new BusinessException("书籍不存在");
        }
        if (!"PENDING".equals(book.get("status"))) {
            throw new BusinessException("这本书已经审核过了");
        }
        roomDao.reviewBook(bookId, approve ? "APPROVED" : "REJECTED");
    }

    /** 下架一本书：房主或上传者本人。 */
    public void deleteBook(long roomId, long userId, long bookId) throws BusinessException {
        Room room = requireRoom(roomId);
        Map<String, Object> book = roomDao.findBook(bookId);
        if (book == null || ((Number) book.get("room_id")).longValue() != roomId) {
            throw new BusinessException("书籍不存在");
        }
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == userId;
        boolean uploader = ((Number) book.get("added_by")).longValue() == userId;
        if (!owner && !uploader) {
            throw new BusinessException("只有房主或上传者可以下架这本书");
        }
        roomDao.deleteBook(bookId, roomId);
    }

    /**
     * 开关同步阅读。开启时必须指定书；关闭时保留锚点字段但 read_sync 置 0。
     * 同步阅读是「房主对齐所有人」的开关，关闭后各读各的。
     */
    public void setReadSync(long roomId, long userId, boolean on, Long bookId,
                            String anchorType, double anchor) throws BusinessException {
        Room room = requireRoom(roomId);
        requireReadController(room, userId);
        if (!"READ".equals(room.getRoomType())) {
            throw new BusinessException("该房间类型不支持同步阅读");
        }
        if (on) {
            if (bookId == null) {
                throw new BusinessException("开启同步阅读前请先选择一本书");
            }
            Map<String, Object> book = roomDao.findBook(bookId);
            if (book == null || ((Number) book.get("room_id")).longValue() != roomId) {
                throw new BusinessException("书籍不存在");
            }
            String type = String.valueOf(book.get("file_type"));
            anchorType = "SCROLL".equals(anchorType) ? "SCROLL" : "PAGE";
            double safe = clampAnchor(anchorType, anchor);
            roomDao.updateReadSync(roomId, true, bookId, anchorType, safe);
        } else {
            roomDao.updateReadSync(roomId, false, null, "PAGE", 0);
        }
    }

    /** 带读者翻页/滚动时的锚点更新，广播由 WS 层负责。 */
    public void updateReadAnchor(long roomId, long userId, String anchorType, double anchor) throws BusinessException {
        Room room = requireRoom(roomId);
        requireReadController(room, userId);
        String type = "SCROLL".equals(anchorType) ? "SCROLL" : "PAGE";
        roomDao.updateReadAnchor(roomId, type, clampAnchor(type, anchor));
    }

    /** 当前同步阅读状态：read_sync / read_book_id / anchorType / anchor。 */
    public Map<String, Object> readState(long roomId) throws BusinessException {
        Room room = requireRoom(roomId);
        Map<String, Object> state = new LinkedHashMap<>();
        state.put("syncOn", room.getReadSync() != null && room.getReadSync() == 1);
        state.put("bookId", room.getReadBookId());
        state.put("anchorType", room.getReadAnchorType() == null ? "PAGE" : room.getReadAnchorType());
        state.put("anchor", room.getReadAnchor() == null ? 0D : room.getReadAnchor());
        return state;
    }

    /** 成员上报自己的阅读进度（默认自由阅读下各读各的）。 */
    public void saveProgress(long roomId, long userId, long bookId, String anchorType,
                             double anchor, Integer pageTotal) throws BusinessException {
        Room room = requireRoom(roomId);
        if (!roomDao.isMember(roomId, userId)) {
            throw new BusinessException("加入房间后才能记录阅读进度");
        }
        Map<String, Object> book = roomDao.findBook(bookId);
        if (book == null || ((Number) book.get("room_id")).longValue() != roomId) {
            throw new BusinessException("书籍不存在");
        }
        String type = "SCROLL".equals(anchorType) ? "SCROLL" : "PAGE";
        roomDao.saveReadProgress(roomId, userId, bookId, type, clampAnchor(type, anchor), pageTotal);
    }

    /** 某本书的全体成员阅读进度（阅读器右侧进度条）。 */
    public List<Map<String, Object>> progressList(long roomId, long userId, long bookId) throws BusinessException {
        requireRoom(roomId);
        if (!roomDao.isMember(roomId, userId)) {
            throw new BusinessException("加入房间后才能查看成员进度");
        }
        return roomDao.listReadProgress(roomId, bookId);
    }

    /** 共读房的翻页权在控场者/房主手里（轮流带读）。 */
    private void requireReadController(Room room, long userId) throws BusinessException {
        long controller = controllerOf(room);
        boolean owner = room.getOwnerId() != null && room.getOwnerId().longValue() == userId;
        if (userId != controller && !owner) {
            throw new BusinessException("只有控场者可以操作，可在页面里申请控场");
        }
    }

    private double clampAnchor(String anchorType, double anchor) {
        if ("SCROLL".equals(anchorType)) {
            return Math.max(0D, Math.min(anchor, 100D));
        }
        return Math.max(0D, Math.min(anchor, 100000D));
    }

    public long stroke(long roomId, long userId, String color, int width, String points) throws BusinessException {
        requireRoom(roomId);
        if (points == null || points.trim().isEmpty() || points.length() > 20000) {
            throw new BusinessException("笔迹数据不合法");
        }
        String safeColor = color == null || !color.matches("#[0-9A-Fa-f]{6}") ? "#2B2A27" : color;
        int safeWidth = Math.max(1, Math.min(width, 20));
        return roomDao.addStroke(roomId, userId, safeColor, safeWidth, points.trim());
    }

    public List<Map<String, Object>> strokes(long roomId, long afterId) {
        return roomDao.listStrokes(roomId, afterId);
    }

    public void clearWhiteboard(long roomId, long userId) throws BusinessException {
        Room room = requireRoom(roomId);
        boolean owner = room.getOwnerId() != null && room.getOwnerId() == userId;
        if (!owner && !roomDao.isMember(roomId, userId)) {
            throw new BusinessException("只有房间成员可以清空白板");
        }
        roomDao.clearStrokes(roomId);
    }

    public long uploadLocker(long roomId, long userId, String originalName, String filePath, long fileSize)
            throws BusinessException {
        requireRoom(roomId);
        String name = originalName == null ? "未命名文件" : originalName.trim();
        if (name.length() > 200) {
            name = name.substring(name.length() - 200);
        }
        return roomDao.addLocker(roomId, userId, name, filePath, fileSize);
    }

    public List<Map<String, Object>> lockerFiles(long roomId) {
        return roomDao.listLocker(roomId);
    }

    public Map<String, Object> lockerFile(long fileId) throws BusinessException {
        Map<String, Object> file = roomDao.findLocker(fileId);
        if (file == null) {
            throw new BusinessException("文件不存在或已删除");
        }
        return file;
    }

    public Map<String, Object> downloadLocker(long fileId) throws BusinessException {
        Map<String, Object> file = lockerFile(fileId);
        roomDao.addLockerDownload(fileId);
        return file;
    }

    public void deleteLocker(long fileId, long userId) throws BusinessException {
        Map<String, Object> file = lockerFile(fileId);
        long roomId = ((Number) file.get("room_id")).longValue();
        Room room = requireRoom(roomId);
        boolean owner = room.getOwnerId() != null && room.getOwnerId() == userId;
        boolean uploader = ((Number) file.get("user_id")).longValue() == userId;
        if (!owner && !uploader) {
            throw new BusinessException("只有上传者或房主可以删除文件");
        }
        roomDao.deleteLocker(fileId);
    }

    public void audit(long roomId, boolean pass, String reason) throws BusinessException {
        Room room = requireRoom(roomId);
        if (!"PENDING".equals(room.getStatus())) {
            throw new BusinessException("该房间已审核");
        }
        String rejectReason = pass ? null : BeanValidator.length(reason, "驳回理由", 200);
        roomDao.audit(roomId, pass ? "APPROVED" : "REJECTED", rejectReason);
        try {
            ServiceFactory.message().createAuditNotice(room.getOwnerId(), "房间", pass, rejectReason,
                    "/room/detail?id=" + roomId);
        } catch (Exception ignored) {
            // 通知失败不影响审核结果
        }
    }

    private Room requireRoom(long roomId) throws BusinessException {
        roomDao.releaseExpiredBans();
        Room room = roomDao.findById(roomId);
        if (room == null) {
            throw new BusinessException("房间不存在");
        }
        return room;
    }

    private Room requireOwner(long roomId, long userId) throws BusinessException {
        Room room = requireRoom(roomId);
        if (room.getOwnerId() == null || room.getOwnerId() != userId) {
            throw new BusinessException("只有房主可以进行该操作");
        }
        return room;
    }

    private Date parseTime(String value, String label) throws BusinessException {
        String text = BeanValidator.require(value, label);
        String[] patterns = {"yyyy-MM-dd'T'HH:mm", "yyyy-MM-dd HH:mm", "yyyy-MM-dd"};
        for (String pattern : patterns) {
            try {
                return new SimpleDateFormat(pattern).parse(text);
            } catch (ParseException ignored) {
                // try next pattern
            }
        }
        throw new BusinessException(label + "格式不正确");
    }
}
