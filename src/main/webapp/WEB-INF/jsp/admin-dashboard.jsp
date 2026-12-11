<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="adminPageTitle" value="运营概览"/>
<c:set var="adminPageSub" value="聚合今日运营状态与待办事项"/>
<c:set var="activeAdmin" value="dashboard"/>
<c:set var="pendingContent" value="${stats.pendingRooms + stats.pendingPosts}"/>
<c:set var="pendingAll" value="${pendingContent + stats.pendingReports + (sessionScope.loginUser.role == 'ADMIN' ? stats.pendingFeedback : 0)}"/>
<c:set var="userMetricUrl" value="${sessionScope.loginUser.role == 'ADMIN' ? '/admin/users' : '/admin/analytics'}"/>
<%@ include file="common/admin-header.jspf" %>

<section class="overview-hero">
    <div class="overview-hero-copy">
        <span class="overview-eyebrow">今日运营</span>
        <strong><b class="num">${pendingAll}</b> 项事务等待处理</strong>
        <p>审核、举报与反馈已集中整理，完成待办后即可继续查看平台趋势。</p>
    </div>
    <div class="overview-hero-actions">
        <a class="btn btn-primary" href="${ctx}/admin/content">开始处理</a>
        <a class="btn btn-ghost" href="${ctx}/admin/analytics">查看数据分析</a>
        <c:if test="${sessionScope.loginUser.role == 'ADMIN'}"><a class="btn btn-ghost" href="${ctx}/admin/notices">发布公告</a></c:if>
    </div>
</section>

<div class="overview-kpis">
    <a class="overview-kpi tone-green" href="${ctx}${userMetricUrl}">
        <span>注册用户</span><strong class="num">${stats.userCount}</strong>
        <small>近 7 天活跃 <b class="num">${stats.activeUsers7}</b> 人</small>
    </a>
    <a class="overview-kpi tone-orange" href="${ctx}/admin/rooms">
        <span>房间总数</span><strong class="num">${stats.roomCount}</strong>
        <small><b class="num">${stats.roomRunning}</b> 个房间正在进行</small>
    </a>
    <a class="overview-kpi tone-blue" href="${ctx}/admin/analytics">
        <span>今日专注</span><strong class="num">${stats.focusToday}</strong>
        <small>累计完成 <b class="num">${stats.focusCount}</b> 次专注</small>
    </a>
    <a class="overview-kpi tone-yellow" href="${ctx}/admin/analytics">
        <span>今日打卡</span><strong class="num">${stats.checkinToday}</strong>
        <small>累计打卡 <b class="num">${stats.checkinCount}</b> 次</small>
    </a>
</div>

<div class="dashboard-workspace">
    <section class="card pending-panel">
        <div class="card-title"><div><span class="section-kicker">TO DO</span><h3>待办队列</h3></div><span class="sub">按事项进入对应处理页</span></div>
        <div class="task-list">
            <a class="task-row" href="${ctx}/admin/content">
                <span class="task-index">01</span><span class="task-copy"><strong>内容审核</strong><small>房间 ${stats.pendingRooms} 条 · 动态 ${stats.pendingPosts} 条</small></span>
                <b class="task-count num">${pendingContent}</b><span class="task-arrow">→</span>
            </a>
            <a class="task-row" href="${ctx}/admin/reports">
                <span class="task-index">02</span><span class="task-copy"><strong>举报处理</strong><small>核对举报目标、理由与处理意见</small></span>
                <b class="task-count num">${stats.pendingReports}</b><span class="task-arrow">→</span>
            </a>
            <c:if test="${sessionScope.loginUser.role == 'ADMIN'}"><a class="task-row" href="${ctx}/admin/feedback">
                <span class="task-index">03</span><span class="task-copy"><strong>用户反馈</strong><small>回复用户建议并跟进处理状态</small></span>
                <b class="task-count num">${stats.pendingFeedback}</b><span class="task-arrow">→</span>
            </a></c:if>
            <a class="task-row" href="${ctx}/admin/rooms">
                <span class="task-index">04</span><span class="task-copy"><strong>房间巡检</strong><small>当前 ${stats.roomRunning} 个房间正在进行</small></span>
                <b class="task-count num">${stats.roomRunning}</b><span class="task-arrow">→</span>
            </a>
        </div>
    </section>

    <aside class="card platform-panel">
        <div class="card-title"><div><span class="section-kicker">OVERVIEW</span><h3>平台运行摘要</h3></div></div>
        <div class="platform-stats">
            <div><span>动态内容</span><strong class="num">${stats.postCount}</strong><small>篇</small></div>
            <div><span>共享目标</span><strong class="num">${stats.goalCount}</strong><small>个</small></div>
            <div><span>进行中目标</span><strong class="num">${stats.goalActive}</strong><small>个</small></div>
            <div><span>累计专注</span><strong class="num">${stats.focusMinutes}</strong><small>分钟</small></div>
        </div>
        <a class="platform-link" href="${ctx}/admin/analytics">查看完整运营趋势 <span>→</span></a>
    </aside>
</div>

<div class="dashboard-bottom">
    <div class="card">
        <div class="card-title"><div><span class="section-kicker">ROOMS</span><h3>最近房间</h3></div><a class="link" href="${ctx}/admin/rooms">全部房间</a></div>
        <div class="table-wrap">
            <table class="data dashboard-table">
                <thead><tr><th>房间</th><th>房主</th><th>状态</th></tr></thead>
                <tbody>
                <c:choose><c:when test="${empty recentRooms}"><tr><td colspan="3" class="muted">暂无房间</td></tr></c:when><c:otherwise>
                <c:forEach var="r" items="${recentRooms}" end="5">
                    <tr><td><a class="link" href="${ctx}/room/detail?id=${r.room_id}"><c:out value="${r.title}"/></a></td><td><c:out value="${r.owner_name}"/></td><td><c:choose><c:when test="${r.status == 'PENDING'}"><span class="badge warn">待审核</span></c:when><c:when test="${r.status == 'IN_PROGRESS'}"><span class="badge ok">进行中</span></c:when><c:when test="${r.status == 'ENDED'}"><span class="badge muted">已结束</span></c:when><c:when test="${r.status == 'REJECTED'}"><span class="badge danger">已驳回</span></c:when><c:otherwise><span class="badge muted">已封禁</span></c:otherwise></c:choose></td></tr>
                </c:forEach></c:otherwise></c:choose>
                </tbody>
            </table>
        </div>
    </div>
    <div class="card">
        <div class="card-title"><div><span class="section-kicker">ACTIVITY</span><h3>最近操作</h3></div><c:if test="${sessionScope.loginUser.role == 'ADMIN'}"><a class="link" href="${ctx}/admin/logs">操作日志</a></c:if></div>
        <div class="activity-list">
            <c:choose><c:when test="${empty recentLogs}"><div class="admin-empty">暂无操作记录</div></c:when><c:otherwise>
                <c:forEach var="l" items="${recentLogs}" end="5"><div class="activity-item"><span class="activity-dot"></span><div><strong><c:out value="${l.admin_name}"/></strong><p><c:out value="${l.action}"/></p></div><time><fmt:formatDate value="${l.create_time}" pattern="MM-dd HH:mm"/></time></div></c:forEach>
            </c:otherwise></c:choose>
        </div>
    </div>
</div>

<%@ include file="common/admin-foot.jspf" %>
