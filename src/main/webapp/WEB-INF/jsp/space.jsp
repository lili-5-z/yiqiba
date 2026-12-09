<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="${fn:escapeXml(owner.nickname)} 的空间 · 一起吧"/>
<c:set var="activeNav" value="profile"/>
<%@ include file="common/header.jspf" %>

<div class="page space-page">
    <div class="space-layout">
        <%@ include file="common/spaceNav.jspf" %>

        <div class="space-main">
            <div class="space-top">
                <div class="space-card space-welcome">
                    <b class="space-welcome-title">欢迎光临！</b>
                    <c:choose>
                        <c:when test="${isOwner}">
                            <form method="post" action="${ctx}/space" class="space-welcome-form">
                                <input type="hidden" name="action" value="saveWelcome">
                                <input class="input" type="text" name="text" maxlength="100"
                                       value="${fn:escapeXml(welcome)}" placeholder="写一句话欢迎来访者…">
                                <button class="btn btn-sm btn-primary" type="submit">保存</button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <p class="space-welcome-text"><c:out value="${empty welcome ? '很高兴你来我的小站做客。' : welcome}"/></p>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="space-card space-music">
                    <b class="tiny muted">背景音乐</b>
                    <c:choose>
                        <c:when test="${not empty music}">
                            <div class="space-music-title"><c:out value="${music.musicTitle}"/></div>
                            <audio controls preload="none" src="${ctx}${music.musicUrl}"></audio>
                            <c:if test="${isOwner}">
                                <form method="post" action="${ctx}/space" data-confirm="确定删除背景音乐？">
                                    <input type="hidden" name="action" value="deleteMusic">
                                    <button class="btn btn-sm btn-ghost" type="submit">删除音乐</button>
                                </form>
                            </c:if>
                        </c:when>
                        <c:when test="${isOwner}">
                            <form method="post" action="${ctx}/space" enctype="multipart/form-data" class="space-tool-form">
                                <input type="hidden" name="action" value="uploadMusic">
                                <input type="file" name="music" accept="audio/*" required>
                                <button class="btn btn-sm btn-primary" type="submit">上传音乐</button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <span class="small muted">主人还没有上传背景音乐。</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <c:choose>
                <c:when test="${isOwner}">
                    <div class="stat-strip">
                        <div class="stat-box"><b class="num">${focusStats.today}</b><span>今日专注（分钟）</span></div>
                        <div class="stat-box"><b class="num">${focusStats.continuous}</b><span>连续专注（天）</span></div>
                        <div class="stat-box"><b class="num">${focusStats.total}</b><span>累计专注（分钟）</span></div>
                        <div class="stat-box"><b class="num">${fn:length(myPosts)}</b><span>我的发布</span></div>
                    </div>

                    <div class="card" data-tabs>
                        <div class="tabs">
                            <button class="tab-btn active" data-tab="rooms" type="button">我的自习室</button>
                            <button class="tab-btn" data-tab="goals" type="button">我的目标</button>
                            <button class="tab-btn" data-tab="notes" type="button">我的发布</button>
                            <button class="tab-btn" data-tab="records" type="button">专注记录</button>
                        </div>

                        <div class="tab-panel active" data-panel="rooms">
                            <c:choose>
                                <c:when test="${empty myRooms}">
                                    <div class="empty"><span class="emoji">🪑</span>还没有加入自习室<br><a class="link" href="${ctx}/room/list">去逛逛 →</a></div>
                                </c:when>
                                <c:otherwise>
                                    <div class="room-grid">
                                        <c:forEach var="r" items="${myRooms}">
                                            <a class="room-card type-${r.room_type}" href="${ctx}/room/detail?id=${r.room_id}">
                                                <div class="room-card-top">
                                                    <div class="room-title"><c:out value="${r.title}"/></div>
                                                    <span class="badge badge-muted">${r.status == 'IN_PROGRESS' ? '进行中' : (r.status == 'PENDING' ? '待审核' : (r.status == 'ARCHIVED' ? '已结束' : '已通过'))}</span>
                                                </div>
                                                <div class="room-meta">
                                                    <span class="live-online" data-online-room="${r.room_id}"><i class="dot"></i><span data-online-text>-- 人在线</span></span>
                                                    <span>${r.member_count}/${r.max_members} 人</span>
                                                    <span><fmt:formatDate value="${r.update_time}" pattern="MM-dd HH:mm"/></span>
                                                </div>
                                            </a>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="tab-panel" data-panel="goals">
                            <c:choose>
                                <c:when test="${empty myGoals}">
                                    <div class="empty"><span class="emoji">🎯</span>还没有参与目标<br><a class="link" href="${ctx}/goal/list">去看看 →</a></div>
                                </c:when>
                                <c:otherwise>
                                    <div class="room-grid">
                                        <c:forEach var="g" items="${myGoals}">
                                            <a class="goal-card" href="${ctx}/goal/detail?id=${g.goal_id}">
                                                <div class="room-title"><c:out value="${g.title}"/></div>
                                                <div class="goal-stats">
                                                    <div class="item"><b class="num">${g.member_count}</b><span>成员</span></div>
                                                    <div class="item"><b class="num">${g.today_checkins}</b><span>今日打卡</span></div>
                                                    <div class="item"><b class="num"><fmt:formatDate value="${g.end_date}" pattern="MM-dd"/></b><span>截止</span></div>
                                                </div>
                                            </a>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="tab-panel" data-panel="notes">
                            <c:choose>
                                <c:when test="${empty myPosts}">
                                    <div class="empty"><span class="emoji">✍️</span>还没有发布动态<br><a class="link" href="${ctx}/discover?action=create">去发布 →</a></div>
                                </c:when>
                                <c:otherwise>
                                    <div class="table-wrap">
                                        <table class="data">
                                            <thead><tr><th>标题</th><th>状态</th><th>发布时间</th><th>操作</th></tr></thead>
                                            <tbody>
                                            <c:forEach var="p" items="${myPosts}">
                                                <tr>
                                                    <td style="max-width:320px;overflow:hidden;text-overflow:ellipsis;"><c:out value="${p.title}"/></td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${p.status == 'APPROVED'}"><span class="badge badge-secondary">已通过</span></c:when>
                                                            <c:when test="${p.status == 'PENDING'}"><span class="badge badge-warning">审核中</span></c:when>
                                                            <c:otherwise><span class="badge badge-danger">已驳回</span></c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td><fmt:formatDate value="${p.create_time}" pattern="MM-dd HH:mm"/></td>
                                                    <td><a class="link" href="${ctx}/discover?action=detail&id=${p.post_id}">查看</a></td>
                                                </tr>
                                            </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="tab-panel" data-panel="records">
                            <c:choose>
                                <c:when test="${empty focusStats.records}">
                                    <div class="empty"><span class="emoji">⏱️</span>还没有专注记录<br><a class="link" href="${ctx}/room/list">开始一段专注 →</a></div>
                                </c:when>
                                <c:otherwise>
                                    <div class="table-wrap">
                                        <table class="data">
                                            <thead><tr><th>房间</th><th>开始时间</th><th>时长</th></tr></thead>
                                            <tbody>
                                            <c:forEach var="f" items="${focusStats.records}">
                                                <tr>
                                                    <td><c:out value="${f.room_title}"/></td>
                                                    <td><fmt:formatDate value="${f.start_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                                                    <td class="num">${f.duration} 分钟</td>
                                                </tr>
                                            </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <c:if test="${not empty latestVerify}">
                        <div class="card">
                            <div class="card-title"><h3>🪪 认证记录</h3><a class="link" href="${ctx}/verify">查看详情</a></div>
                            <div class="meta-grid">
                                <div class="meta-box"><small>真实姓名</small><b>${latestVerify.realName}</b></div>
                                <div class="meta-box"><small>学号</small><b class="num">${latestVerify.studentNo}</b></div>
                                <div class="meta-box"><small>状态</small><b>${latestVerify.status == 'APPROVED' ? '已通过' : (latestVerify.status == 'REJECTED' ? '已驳回' : '审核中')}</b></div>
                                <div class="meta-box"><small>提交时间</small><b><fmt:formatDate value="${latestVerify.createTime}" pattern="yyyy-MM-dd"/></b></div>
                            </div>
                        </div>
                    </c:if>
                </c:when>
                <c:otherwise>
                    <div class="card space-visitor">
                        <div class="card-title"><h3>🌿 <c:out value="${owner.nickname}"/> 的空间</h3></div>
                        <p class="muted small">
                            这里记录了 TA 的生活点滴。去
                            <a class="link" href="${ctx}/space/photos?id=${ownerId}">照片墙</a>、
                            <a class="link" href="${ctx}/space/moments?id=${ownerId}">说说</a>、
                            <a class="link" href="${ctx}/space/projects?id=${ownerId}">项目</a>、
                            <a class="link" href="${ctx}/space/life?id=${ownerId}">生活</a> 逛逛吧，
                            也可以在 <a class="link" href="${ctx}/space/messages?id=${ownerId}">留言板</a> 留下一句话。
                        </p>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
