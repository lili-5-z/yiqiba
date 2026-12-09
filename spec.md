# 下线「成长笔记」· 发现页瀑布流与详情评论

## 1. 背景与目标
当前项目同时存在「成长笔记（note）」与「发现动态（post）」两套 UGC，入口、列表、详情、收藏、审核均有重复。用户要求彻底下线成长笔记模块，只保留「发现」页，并让发现页承担笔记发布能力：

- 删除所有笔记相关页面、Servlet、Service、DAO、实体与入口链接（写笔记页、笔记列表、笔记详情、我的收藏等全部视为残留）。
- 发现页改为瀑布流（3 列，纯文字卡片宽度约为屏幕 1/3，正文最多显示 3 行）。
- 点击任意卡片进入详情阅读全文，并可在详情页发表评论（仅登录用户，显示昵称头像，未登录点击跳登录）。
- 发布时通过在「标签」中填写房间名，后端匹配当前用户自己的房间并自动关联；卡片上展示房间标签，可点击进入房间。
- 已审核的笔记数据迁移为发现动态（post 表，保留标题/正文/配图/room_id）。
- 空间页「我的收藏」仅收藏笔记，移除该 tab；「我的发布」改为展示动态。
- 颜色不改：麻纸米白 #F1ECE0 / 草木深绿 #117C0D / 蜜柠暖黄 #FAC75E。

## 2. 数据模型（MySQL 8）
### 2.1 post 表新增
```sql
ALTER TABLE post ADD COLUMN room_id BIGINT DEFAULT NULL COMMENT '关联房间' AFTER user_id;
ALTER TABLE post ADD KEY idx_post_room (room_id);
```
`Post` 实体新增 `Long roomId` 及 getter/setter；`PostDaoImpl.insert` 增加 room_id 列。

### 2.2 新增 post_comment 表
```sql
CREATE TABLE post_comment (
  comment_id  BIGINT       NOT NULL AUTO_INCREMENT COMMENT '评论ID',
  post_id     BIGINT       NOT NULL COMMENT '动态',
  user_id     BIGINT       NOT NULL COMMENT '评论人',
  content     VARCHAR(500) NOT NULL COMMENT '评论内容',
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (comment_id),
  KEY idx_comment_post (post_id),
  CONSTRAINT fk_comment_post FOREIGN KEY (post_id) REFERENCES post (post_id),
  CONSTRAINT fk_comment_user FOREIGN KEY (user_id) REFERENCES `user` (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态评论';
```
`schema.sql` 同步上述两处，并移除 `note`、`note_collect` 建表语句；`report.target_type` 注释改为 `ROOM/POST/USER`。

### 2.3 数据迁移（sql/migrate_note_to_post.sql）
- 加列 + 建表（幂等写法）。
- `INSERT INTO post (...) SELECT ... FROM note n WHERE n.status='APPROVED' AND NOT EXISTS (已存在同作者同标题同正文)`，把已审核笔记迁移为 APPROVED 动态，`image_path → media_url/media_type=IMAGE`，保留 room_id/审核时间。
- 迁移后 note/note_collect 表保留但不被代码引用（不删除物理表，降低风险）。
- `data.sql` 的 note/note_collect 种子数据改写为 post 种子数据（3 条 APPROVED + 1 PENDING + 1 REJECTED，含 room_id），report 的 NOTE 改为 POST。

## 3. 后端改造（Java，Servlet 3.1 + DBUtils）
### 3.1 删除文件
- `src/main/java/cn/yiqiba/web/servlet/NoteServlet.java`
- `src/main/java/cn/yiqiba/service/NoteService.java`
- `src/main/java/cn/yiqiba/dao/NoteDao.java`
- `src/main/java/cn/yiqiba/dao/impl/NoteDaoImpl.java`
- `src/main/java/cn/yiqiba/entity/Note.java`

### 3.2 新增 ReportService
- `service/ReportService.java`：从 NoteService 迁移 `report()/listReports()/countReports()/handleReport()`，使用 `ReportDao`；`TARGET_TYPES = {ROOM, POST, USER}`。
- `ServiceFactory`：移除 `NOTE`，新增 `REPORT`；`RoomServlet` 的举报改调 `ServiceFactory.report().report(...)`；`AdminServlet` 举报列表/处理改调 `ServiceFactory.report()`。

### 3.3 PostDao / PostDaoImpl 扩展
- `Post findById(long)`（保留）
- `Map<String,Object> findDetail(long postId)`：`SELECT p.*, u.nickname AS author_name, u.avatar AS author_avatar, r.title AS room_title FROM post p JOIN user u ... LEFT JOIN room r ON p.room_id=r.room_id WHERE p.post_id=?`
- `List<Map<String,Object>> listByUser(long userId)`：`WHERE p.user_id=? ORDER BY p.post_id DESC LIMIT 50`
- `long insertComment(long postId, long userId, String content)`
- `List<Map<String,Object>> listComments(long postId)`：`SELECT c.*, u.nickname AS author_name, u.avatar AS author_avatar FROM post_comment c JOIN user u ... WHERE c.post_id=? ORDER BY c.comment_id ASC`
- `int countComments(long postId)`
- `int countAll()`
- `insert` 增加 room_id。

### 3.4 PostService
- `publish(...)` 保持现有参数；内部增加 **按标签匹配房间**：遍历 normalizeTags 后的标签，与 `ServiceFactory.room().listMy(userId)` 的房间标题精确匹配（忽略大小写/空格），命中则 `post.setRoomId(roomId)`；最多关联一个。
- 新增 `Map<String,Object> detail(long postId, User viewer)`：审核状态权限校验（APPROVED 或作者/管理员可看，否则抛 BusinessException），返回详情 Map（含 room_title/author）。
- 新增 `List<Map<String,Object>> comments(long postId)`、`long addComment(long postId, long userId, String content)`：
  - 动态必须存在且 APPROVED；
  - content 去空格后 1–300 字；
  - 敏感词：HIGH 拒绝，MEDIUM 打码，LOW 直接入库。
- 保留 `listApproved/listPending/categories/find/audit`。

### 3.5 DiscoverServlet
- `doGet`：
  - `action=download` 不变；
  - `action=create` 不变；
  - `action=detail`：解析 id → `post = ServiceFactory.post().detail(id, user)`，`comments = ServiceFactory.post().comments(id)`，forward `discover-detail`；异常 → 404 error 页。
  - 默认：`feed` 只由 post 构建（不再混入 note）。每个 item 增加：
    - `id/title/category/tags(数组)/mediaUrl/mediaType/attachmentUrl/attachmentName/authorName/authorAvatar/authorId/createTime/roomId/roomTitle`
    - `excerpt`：`HtmlSanitizer.toPlainText(content)` 截断 140 字
    - `contentHtml`：富文本 `HtmlSanitizer.clean`；纯文本则 escape
    - `contentIsHtml`
    - `commentCount`：`countComments`
    - `link = "/discover?action=detail&id=" + id`
- `doPost`：
  - `action=publish` 现有逻辑保留（publish 内部解析房间标签）。
  - 新增 `action=comment`：未登录跳 `/login`；解析 `postId/content`，`ServiceFactory.post().addComment(...)`，flash 后重定向回详情页；BusinessException → flashError + 回详情。

### 3.6 其他 Servlet/Service
- `HomeServlet`：`notes` → `latestPosts = ServiceFactory.post().listApproved(3)`。
- `SpaceServlet`：删除 `myNotes`/`myCollects`，新增 `myPosts = ServiceFactory.post().listByUser(ownerId)`。
- `AdminServlet`：
  - `/audit`：删除 `pendingNotes`；`pendingPosts` 保留；`reports` 改用 `ServiceFactory.report()`。
  - `/audit/pass|reject`：删除 `kind=="note"` 分支；举报处理改用 `ServiceFactory.report()`。
  - dashboard：`recentNotes` → `recentPosts = ServiceFactory.post().listApproved(10)`。
- `AdminService`：移除 `NoteDao`；dashboard 用 `postCount`、`pendingPosts` 替代 `noteCount/pendingNotes`（删除后者）。
- `AuthFilter`：白名单移除 `/note/list`、`/note/detail`。

## 4. 前端（JSP + CSS）
### 4.1 删除页面
- `WEB-INF/jsp/notes.jsp`、`note.jsp`、`note-create.jsp`

### 4.2 discover.jsp（重写）
- 顶部保留「发现 + 发布动态」。
- 容器 `.discover-grid` 瀑布流；每个 `.post-card` 整卡可点击跳 `item.link`（详情），卡片内作者链接、房间标签、附件下载用 `event.stopPropagation()` 避免冒泡。
- 卡片内容：作者头像昵称时间 → 标题 → 分类/标签（房间标签 `.room-chip` 可点击 `/room/detail?id=roomId`）→ 纯文本摘要 `.post-excerpt`（3 行 clamp）/ 富文本摘要 → 配图或视频 → 附件条 → 底部评论数「💬 N」。
- 移除所有 `kind == 'NOTE'` 分支与「笔记」标识。

### 4.3 新建 discover-detail.jsp
- 顶部返回「← 返回发现」。
- 文章：作者信息、标题、分类/标签/房间标签、完整富文本正文、图片/视频、附件下载。
- 评论区：评论数标题；评论列表（头像/昵称/时间/内容）；登录用户显示评论输入框+发表按钮，未登录显示「登录后参与评论」链接。

### 4.4 discover-create.jsp
- 标签输入框下方增加提示：`在标签里填写你的房间名，即可自动关联对应房间（如：#考研英语自习室）`。

### 4.5 space.jsp
- 删除「我的收藏」tab 按钮与 `collects` 面板；`notes` 面板改为「我的发布」，列表遍历 `myPosts`，链接 `/discover?action=detail&id=...`，显示标题/摘要/审核状态；空态链接改为去发布动态。
- 统计卡 `fn:length(myNotes)` → `fn:length(myPosts)`。
- 移除所有 `/note/*` 链接。

### 4.6 home.jsp
- 「最新成长笔记」区域改名「最新发布」，遍历 `latestPosts`（end=2），链接详情，卡片显示标题/摘要/作者。
- 删除「写成长笔记」按钮，改为「去发现发布」链接 `/discover?action=create`；文案去掉「成长笔记」。

### 4.7 admin-audit.jsp / admin-dashboard.jsp
- admin-audit：删除「待审核成长笔记」整段；副标题去掉「成长笔记」。
- admin-dashboard：删除「成长笔记」「待审核笔记」统计卡与「最近笔记」区块；改为动态统计（动态总数/待审核动态）与「最近发布」列表（recentPosts）。

### 4.8 login.jsp / verify.jsp
- login.jsp：`发现与笔记` → `发现与动态`；去掉「成长笔记」表述。
- verify.jsp：`发布成长笔记` → `发布动态`，`发布笔记` → `发布动态`。

### 4.9 app.css
在末尾追加：
- `.discover-grid { column-count:3; column-gap:18px; }`，`.post-card { break-inside:avoid; margin:0 0 18px; cursor:pointer; }`；`@media(max-width:900px){column-count:2}` `@media(max-width:600px){column-count:1}`。
- `.post-excerpt { display:-webkit-box; -webkit-line-clamp:3; -webkit-box-orient:vertical; overflow:hidden; }`（纯文字 3 行）。
- `.room-chip`（房间标签）、`.post-comment-*`、`.comment-item`、`.comment-form` 样式。
- 新版本号：`common/header.jspf` 的 `app.css?v=` 更新为 `20261202a`。

## 5. 验证
1. Maven 构建成功（`mvn.cmd -DskipTests package`），WAR 生成。
2. 数据库迁移脚本执行成功，post 有 room_id，post_comment 存在，已审核笔记进入发现流。
3. 发现页：3 列瀑布流；纯文字卡片正文 3 行截断；点击整卡进入详情。
4. 详情页：全文显示；登录用户评论成功并即时出现；未登录点评论跳登录。
5. 发布：标签写房间名后发布，卡片出现房间标签且可跳房间。
6. 空间「我的发布」显示动态；无「我的收藏」；无任何 `/note` 链接。
7. 首页显示「最新发布」；后台审核页只展示动态审核与举报；无笔记残留。
8. 全局搜索 `note`/`笔记` 无业务引用（除数据库保留表与迁移脚本）。

## 6. 需要用户授权的操作
- 执行数据库变更（ALTER post / CREATE post_comment / 迁移 note 数据）。
- 重新构建并重启 Tomcat（18080）部署新 WAR。
