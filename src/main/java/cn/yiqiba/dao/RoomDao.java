package cn.yiqiba.dao;

import cn.yiqiba.entity.Room;

import java.util.List;
import java.util.Map;

public interface RoomDao {
    long insert(Room room);

    int update(Room room);

    /** 物理删除房间及其关联数据（成员、聊天、书架、队列、专注记录等）。 */
    int deleteRoomCascade(long roomId);

    Room findById(long roomId);

    Map<String, Object> findDetail(long roomId, long viewerId);

    List<Map<String, Object>> listPublic(String roomType, String keyword, long viewerId);

    /** 公共房间分页列表（支持筛选与排序）。filter: all/active/available/mine；sort: hot/newest。 */
    List<Map<String, Object>> listPublicPaged(String roomType, String keyword, String filter, String sort,
                                              long viewerId, int offset, int limit);

    /** 公共房间总数（用于分页，条件与 listPublicPaged 一致）。 */
    long countPublic(String roomType, String keyword, String filter, String sort, long viewerId);

    /** 热门房间：进行中优先、成员数降序，取前 N 个。 */
    List<Map<String, Object>> listFeatured(int limit, long viewerId);

    List<Map<String, Object>> listByOwner(long ownerId);

    List<Map<String, Object>> listMy(long userId);

    List<Map<String, Object>> listAll();

    List<Map<String, Object>> listPending();

    int addMember(long roomId, long userId);

    int removeMember(long roomId, long userId);

    boolean isMember(long roomId, long userId);

    int memberCount(long roomId);

    List<Map<String, Object>> listMembers(long roomId);

    int updateStatus(long roomId, String status);

    int audit(long roomId, String status, String rejectReason);

    int updateProgress(long roomId, int progressSec, int playing);

    int updateController(long roomId, Long controllerId);

    int ban(long roomId, String reason, java.util.Date banUntil);

    int restore(long roomId, String status);

    int releaseExpiredBans();

    int updateLrc(long roomId, String lrcUrl);

    int updateContent(long roomId, String contentRef, String contentTitle, int progressSec, int playing);

    // ---- 共读房：书架 + 阅读锚点 + 个人进度 ----
    long addBook(long roomId, String title, String author, String fileUrl, String fileType, String tags, long addedBy, String status);

    int reviewBook(long bookId, String status);

    List<Map<String, Object>> listBooks(long roomId);

    Map<String, Object> findBook(long bookId);

    int deleteBook(long bookId, long roomId);

    int updateReadSync(long roomId, boolean on, Long bookId, String anchorType, double anchor);

    int updateReadAnchor(long roomId, String anchorType, double anchor);

    int saveReadProgress(long roomId, long userId, long bookId, String anchorType, double anchor, Integer pageTotal);

    Map<String, Object> findReadProgress(long roomId, long userId, long bookId);

    List<Map<String, Object>> listReadProgress(long roomId, long bookId);

    int countByStatus(String status);

    int countAll();

    long addChat(long roomId, long userId, String type, String content, String audioUrl,
                 String mediaUrl, String mediaType, String attachmentUrl, String attachmentName);

    Map<String, Object> findChat(long chatId);

    List<Map<String, Object>> listChat(long roomId, long afterId);

    long addStroke(long roomId, long userId, String color, int width, String points);

    List<Map<String, Object>> listStrokes(long roomId, long afterId);

    int clearStrokes(long roomId);

    long addLocker(long roomId, long userId, String originalName, String filePath, long fileSize);

    List<Map<String, Object>> listLocker(long roomId);

    Map<String, Object> findLocker(long fileId);

    int addLockerDownload(long fileId);

    int deleteLocker(long fileId);

    // ---- 听歌房：歌单队列与投票 ----
    List<Map<String, Object>> listQueue(long roomId, long viewerId);

    long addQueueItem(long roomId, String mediaUrl, String title, long addedBy);

    int deleteQueueItem(long roomId, long queueId, long userId);

    Map<String, Object> findQueueItem(long queueId);

    int voteQueueItem(long queueId, long userId);

    int unvoteQueueItem(long queueId, long userId);
}
