<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="共享目标 · 一起吧"/>
<c:set var="activeNav" value="goals"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="section-head">
        <div style="display:flex;align-items:center;gap:14px;flex-wrap:wrap;">
            <h2 style="white-space:nowrap;">🎯 共享目标</h2>
            <form class="flex gap-6" method="get" action="${ctx}/goal/list" style="margin:0;">
                <input class="input" name="keyword" value="${fn:escapeXml(keyword)}"
                       placeholder="搜索目标名称或说明" style="width:240px;">
                <button class="btn btn-ghost btn-sm" type="submit">搜索</button>
            </form>
        </div>
        <c:if test="${not empty sessionScope.loginUser}">
            <a class="btn btn-primary btn-sm" href="${ctx}/goal/create">＋ 发起目标</a>
        </c:if>
    </div>

    <c:if test="${empty goals}">
        <div class="card">
            <div class="empty">
                <span class="emoji">🌱</span>
                还没有共享目标，发起第一个吧。<br>
                <a class="link" href="${ctx}/goal/create">＋ 发起目标</a>
            </div>
        </div>
    </c:if>

    <div class="room-grid">
        <c:forEach var="g" items="${goals}">
            <a class="goal-card" href="${ctx}/goal/detail?id=${g.goal_id}">
                <div class="goal-top">
                    <span class="goal-emoji">${g.title.contains('早起') ? '🌅' : (g.title.contains('单词') ? '📚' : (g.title.contains('运动') ? '🏃' : (g.title.contains('读') ? '📖' : '🌱')))}</span>
                    <div class="grow">
                        <div class="flex between gap-6">
                            <div class="room-title"><c:out value="${g.title}"/></div>
                            <span class="badge ${g.status == 'IN_PROGRESS' ? 'badge-secondary' : (g.status == 'FULL' ? 'badge-warning' : 'badge-muted')}">
                                ${g.status == 'IN_PROGRESS' ? '进行中' : (g.status == 'FULL' ? '已满员' : '已结束')}
                            </span>
                        </div>
                        <div class="muted small">发起人 <c:out value="${g.creator_name}"/></div>
                    </div>
                </div>
                <div class="room-desc"><c:out value="${g.description}"/></div>
                <div class="goal-stats">
                    <div class="item"><b class="num">${g.member_count}</b><span>参与人数</span></div>
                    <div class="item"><b class="num">${g.today_checkins}</b><span>今日打卡</span></div>
                    <div class="item"><b class="num"><fmt:formatDate value="${g.end_date}" pattern="MM-dd"/></b><span>截止日期</span></div>
                </div>
                <div class="room-meta">
                    <span class="who">🏁 <fmt:formatDate value="${g.start_date}" pattern="yyyy-MM-dd"/> 开始</span>
                    <span class="num">${g.member_count}/${g.max_members}</span>
                </div>
            </a>
        </c:forEach>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
