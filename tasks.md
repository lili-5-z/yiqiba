# 任务清单：下线笔记 · 发现页瀑布流与详情评论

## T1 数据库脚本（需授权执行）
- [ ] `sql/schema.sql`：post 增加 room_id + idx_post_room；新增 post_comment；移除 note/note_collect；report.target_type 注释改 ROOM/POST/USER。
- [ ] 新建 `sql/migrate_note_to_post.sql`：幂等加列/建表 + 迁移 APPROVED 笔记到 post。
- [ ] `sql/data.sql`：note/note_collect 种子改为 post 种子（含 room_id），report 改 POST。
- 验证：本地 MySQL 执行迁移无报错；post 行数增加，post_comment 存在。

## T2 后端：删除笔记模块 + 举报服务独立
- [ ] 删除 NoteServlet / NoteService / NoteDao / NoteDaoImpl / Note.java。
- [ ] 新建 service/ReportService.java（迁移举报方法，TARGET_TYPES=ROOM/POST/USER）。
- [ ] ServiceFactory 移除 NOTE、新增 REPORT。
- [ ] RoomServlet 举报改 `ServiceFactory.report().report(...)`。
- [ ] AuthFilter 白名单移除 `/note/list`、`/note/detail`。

## T3 后端：Post 实体/DAO/Service 扩展
- [ ] Post.java 增加 roomId。
- [ ] PostDao + Impl：insert 带 room_id；新增 findDetail / listByUser / insertComment / listComments / countComments / countAll。
- [ ] PostService：publish 按标签匹配当前用户房间并写 roomId；新增 detail / comments / addComment（敏感词分级）。

## T4 后端：DiscoverServlet 与其它 Servlet
- [ ] DiscoverServlet：action=detail 转发 discover-detail；feed 只含 post 并补 excerpt/commentCount/roomTitle；doPost 新增 action=comment。
- [ ] HomeServlet：notes → latestPosts(listApproved(3))。
- [ ] SpaceServlet：myNotes/myCollects → myPosts。
- [ ] AdminServlet：移除待审核笔记、note 审核分支；举报改用 ReportService；recentNotes → recentPosts。
- [ ] AdminService：移除 NoteDao；dashboard 用 postCount/pendingPosts。
- 验证：`mvn.cmd -DskipTests compile` 通过。

## T5 前端 JSP
- [ ] 删除 notes.jsp / note.jsp / note-create.jsp。
- [ ] 重写 discover.jsp 为整卡可点瀑布流（excerpt/房间标签/评论数）。
- [ ] 新建 discover-detail.jsp（全文 + 评论区 + 未登录引导）。
- [ ] discover-create.jsp 加房间标签提示。
- [ ] space.jsp 移除我的收藏、我的发布改 myPosts、清理 /note 链接。
- [ ] home.jsp 最新成长笔记 → 最新发布、去写笔记按钮与文案。
- [ ] admin-audit.jsp / admin-dashboard.jsp 去笔记统计与区块。
- [ ] login.jsp / verify.jsp 文案去「成长笔记/笔记」。

## T6 样式
- [ ] app.css 追加瀑布流、3 行 clamp、房间标签、详情/评论区样式。
- [ ] common/header.jspf 版本号更新为 20261202a。

## T7 构建与部署（需授权）
- [ ] `mvn.cmd -DskipTests package` 生成 yiqiba.war。
- [ ] 执行数据库迁移（T1）。
- [ ] 重启 Tomcat(18080) 部署新 WAR。

## T8 浏览器验证
- [ ] 发现页瀑布流 3 列、纯文字 3 行、整卡进详情。
- [ ] 详情全文 + 登录评论成功 + 未登录跳登录。
- [ ] 标签写房间名发布后卡片出现房间标签并可进房间。
- [ ] 空间我的发布显示动态、无我的收藏、无 /note 链接。
- [ ] 首页最新发布、后台审核无笔记残留。
