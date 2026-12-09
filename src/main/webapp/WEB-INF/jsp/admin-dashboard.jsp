<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="运营概览"/>
<c:set var="adminPageSub" value="平台核心指标与待处理事项"/>
<c:set var="activeAdmin" value="dashboard"/>
<%@ include file="common/admin-header.jspf" %>

<div class="section-head">
    <div><h2>平台运营总览</h2><div class="sub">数据实时来自数据库统计</div></div>
    <a class="btn btn-primary btn-sm" href="${ctx}/admin/analytics">查看数据分析</a>
</div>

<div class="admin-grid-3">
    <a class="admin-metric" href="${ctx}/admin/users"><small>注册用户</small><b class="num">${stats.userCount}</b><span class="delta">近 7 天活跃 ${stats.activeUsers7}</span></a>
    <a class="admin-metric" href="${ctx}/admin/rooms"><small>房间总数</small><b class="num">${stats.roomCount}</b><span class="delta">${stats.roomRunning} 个进行中</span></a>
    <a class="admin-metric" href="${ctx}/admin/analytics"><small>累计专注时长</small><b class="num">${stats.focusMinutes}</b><span class="delta">分钟</span></a>
    <a class="admin-metric" href="${ctx}/admin/content"><small>待审核动态</small><b class="num">${stats.pendingPosts}</b></a>
    <a class="admin-metric" href="${ctx}/admin/reports"><small>待处理举报</small><b class="num">${stats.pendingReports}</b></a>
    <a class="admin-metric" href="${ctx}/admin/feedback"><small>待处理反馈</small><b class="num">${stats.pendingFeedback}</b></a>
</div>

<h3 class="section-title">⏳ 待处理事项</h3>
<div class="admin-grid-2">
    <a class="card admin-metric" href="${ctx}/admin/content"><small>内容审核</small><b class="num">${stats.pendingPosts}</b><span>条动态等待审核</span></a>
    <a class="card admin-metric" href="${ctx}/admin/reports"><small>举报处理</small><b class="num">${stats.pendingReports}</b><span>条举报等待处理</span></a>
    <a class="card admin-metric" href="${ctx}/admin/feedback"><small>用户反馈</small><b class="num">${stats.pendingFeedback}</b><span>条反馈等待处理</span></a>
    <a class="card admin-metric" href="${ctx}/admin/rooms"><small>房间巡检</small><b class="num">${stats.roomRunning}</b><span>个房间正在进行</span></a>
</div>

<div class="admin-grid-2">
    <div class="card">
        <div class="card-title"><h3>🪑 最近房间</h3><a class="link" href="${ctx}/admin/rooms">全部房间</a></div>
        <div class="table-wrap">
            <table class="data">
                <thead><tr><th>房间</th><th>房主</th><th>状态</th></tr></thead>
                <tbody>
                <c:forEach var="r" items="${recentRooms}" end="7">
                    <tr><td><a class="link" href="${ctx}/room/detail?id=${r.room_id}"><c:out value="${r.title}"/></a></td><td><c:out value="${r.owner_name}"/></td><td>${r.status}</td></tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
    <div class="card">
        <div class="card-title"><h3>≡ 最近操作</h3><a class="link" href="${ctx}/admin/logs">操作日志</a></div>
        <div class="table-wrap">
            <table class="data">
                <thead><tr><th>管理员</th><th>操作</th><th>时间</th></tr></thead>
                <tbody>
                <c:choose>
                    <c:when test="${empty recentLogs}"><tr><td colspan="3" class="muted">暂无操作记录</td></tr></c:when>
                    <c:otherwise><c:forEach var="l" items="${recentLogs}"><tr><td>${l.admin_name}</td><td>${l.action}</td><td><fmt:formatDate value="${l.create_time}" pattern="MM-dd HH:mm"/></td></tr></c:forEach></c:otherwise>
                </c:choose>
                </tbody>
            </table>
        </div>
    </div>
</div>

<%@ include file="common/admin-foot.jspf" %>
