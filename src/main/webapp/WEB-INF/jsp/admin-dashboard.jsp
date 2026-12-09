<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="后台概览 · 一起吧"/>
<c:set var="activeNav" value="admin"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="section-head">
        <div>
            <h2>🧭 管理后台</h2>
            <div class="sub">平台运营数据与待处理事项一览</div>
        </div>
        <div class="flex gap-10 wrap">
            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/audit">前往审核</a>
            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/users">用户管理</a>
            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/sensitive">敏感词库</a>
            <a class="btn btn-primary btn-sm" href="${ctx}/admin/export">导出用户 CSV</a>
        </div>
    </div>

    <div class="admin-stats">
        <div class="admin-stat">
            <span class="emoji">👥</span>
            <b class="num">${stats.userCount}</b>
            <span>注册用户</span>
        </div>
        <div class="admin-stat">
            <span class="emoji">🪑</span>
            <b class="num">${stats.roomCount}</b>
            <span>自习室总数</span>
            <span class="badge badge-secondary hint-badge num">${stats.roomRunning} 进行中</span>
        </div>
        <div class="admin-stat">
            <span class="emoji">⏱️</span>
            <b class="num">${stats.focusToday}</b>
            <span>今日专注次数</span>
            <span class="badge badge-muted hint-badge num">累计 ${stats.focusCount}</span>
        </div>
        <div class="admin-stat">
            <span class="emoji">🎯</span>
            <b class="num">${stats.goalCount}</b>
            <span>共享目标</span>
            <span class="badge badge-secondary hint-badge num">${stats.goalActive} 进行中</span>
        </div>
        <div class="admin-stat">
            <span class="emoji">✅</span>
            <b class="num">${stats.checkinToday}</b>
            <span>今日打卡</span>
            <span class="badge badge-muted hint-badge num">累计 ${stats.checkinCount}</span>
        </div>
        <div class="admin-stat">
            <span class="emoji">🖼️</span>
            <b class="num">${stats.postCount}</b>
            <span>发现动态</span>
            <span class="badge badge-muted hint-badge num">累计</span>
        </div>
    </div>

    <h3 class="section-title">⏳ 待处理事项</h3>
    <div class="admin-stats">
        <a class="admin-stat" href="${ctx}/admin/audit">
            <span class="emoji">🪪</span>
            <b class="num">${stats.pendingVerifies}</b>
            <span>待审核实名认证</span>
            <c:if test="${stats.pendingVerifies > 0}"><span class="badge badge-warning hint-badge">待处理</span></c:if>
        </a>
        <a class="admin-stat" href="${ctx}/admin/audit">
            <span class="emoji">🪑</span>
            <b class="num">${stats.pendingRooms}</b>
            <span>待审核自习室</span>
            <c:if test="${stats.pendingRooms > 0}"><span class="badge badge-warning hint-badge">待处理</span></c:if>
        </a>
        <a class="admin-stat" href="${ctx}/admin/audit">
            <span class="emoji">🖼️</span>
            <b class="num">${stats.pendingPosts}</b>
            <span>待审核动态</span>
            <c:if test="${stats.pendingPosts > 0}"><span class="badge badge-warning hint-badge">待处理</span></c:if>
        </a>
        <a class="admin-stat" href="${ctx}/admin/audit">
            <span class="emoji">🚩</span>
            <b class="num">${stats.pendingReports}</b>
            <span>待处理举报</span>
            <c:if test="${stats.pendingReports > 0}"><span class="badge badge-danger hint-badge">待处理</span></c:if>
        </a>
    </div>

    <h3 class="section-title">📢 发布全体公告</h3>
    <div class="card">
        <form class="toolbar-form" method="post" action="${ctx}/admin/notice">
            <input class="input" type="text" name="content" maxlength="500" required
                   placeholder="公告内容，所有用户都能在消息中心看到" style="flex:1;min-width:240px;">
            <input class="input" type="text" name="link" maxlength="300"
                   placeholder="跳转链接（可选，如 /discover）" style="max-width:240px;">
            <button class="btn btn-primary btn-sm" type="submit">发布公告</button>
        </form>
    </div>

    <h3 class="section-title">💡 用户反馈</h3>
    <div class="table-wrap">
        <table class="data">
            <thead><tr><th>ID</th><th>用户</th><th>内容</th><th>状态 / 回复</th><th>提交时间</th><th>处理</th></tr></thead>
            <tbody>
            <c:choose>
                <c:when test="${empty feedbacks}">
                    <tr><td colspan="6" class="muted">暂无用户反馈</td></tr>
                </c:when>
                <c:otherwise>
                    <c:forEach var="fb" items="${feedbacks}" end="9">
                        <tr>
                            <td class="num">${fb.feedback_id}</td>
                            <td><c:out value="${fb.nickname}"/></td>
                            <td style="max-width:340px;white-space:normal;"><c:out value="${fb.content}"/></td>
                            <td>
                                <span class="badge ${fb.status == 'HANDLED' ? 'badge-secondary' : 'badge-warning'}">
                                    ${fb.status == 'HANDLED' ? '已处理' : '待处理'}
                                </span>
                                <c:if test="${not empty fb.reply}">
                                    <div class="small muted" style="margin-top:4px;">回复：<c:out value="${fb.reply}"/></div>
                                </c:if>
                            </td>
                            <td><fmt:formatDate value="${fb.create_time}" pattern="MM-dd HH:mm"/></td>
                            <td>
                                <c:if test="${fb.status != 'HANDLED'}">
                                    <form class="flex gap-6" method="post" action="${ctx}/admin/feedback/handle" style="margin:0;">
                                        <input type="hidden" name="id" value="${fb.feedback_id}">
                                        <input class="input" name="reply" maxlength="500" placeholder="回复（可选）" style="width:150px;">
                                        <button class="btn btn-secondary btn-sm" type="submit">标记已处理</button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
            </tbody>
        </table>
    </div>

    <h3 class="section-title">🪑 最近自习室</h3>
    <div class="table-wrap">
        <table class="data">
            <thead><tr><th>ID</th><th>名称</th><th>类型</th><th>房主</th><th>成员</th><th>状态</th><th>创建时间</th></tr></thead>
            <tbody>
            <c:forEach var="r" items="${recentRooms}" end="9">
                <tr>
                    <td class="num">${r.room_id}</td>
                    <td><a class="link" href="${ctx}/room/detail?id=${r.room_id}"><c:out value="${r.title}"/></a></td>
                    <td>${r.room_type}</td>
                    <td><c:out value="${r.owner_name}"/></td>
                    <td class="num">${r.member_count}/${r.max_members}</td>
                    <td><span class="badge badge-muted">${r.status}</span></td>
                    <td><fmt:formatDate value="${r.create_time}" pattern="MM-dd HH:mm"/></td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>

    <h3 class="section-title">🖼️ 最近发布</h3>
    <div class="table-wrap">
        <table class="data">
            <thead><tr><th>ID</th><th>标题</th><th>作者</th><th>状态</th><th>评论</th><th>发布时间</th></tr></thead>
            <tbody>
            <c:forEach var="p" items="${recentPosts}" end="9">
                <tr>
                    <td class="num">${p.post_id}</td>
                    <td><a class="link" href="${ctx}/discover?action=detail&id=${p.post_id}"><c:out value="${p.title}"/></a></td>
                    <td><c:out value="${p.author_name}"/></td>
                    <td><span class="badge badge-muted">${p.status}</span></td>
                    <td class="num">${p.comment_count}</td>
                    <td><fmt:formatDate value="${p.create_time}" pattern="MM-dd HH:mm"/></td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
