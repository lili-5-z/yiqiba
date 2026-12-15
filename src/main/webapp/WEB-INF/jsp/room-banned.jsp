<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="房间已被封禁 · 一起吧"/>
<c:set var="pageTheme" value="tableware"/>
<c:set var="pageBg" value="rooms"/>
<c:set var="activeNav" value="rooms"/>
<%@ include file="common/header.jspf" %>

<div class="page banned-page">
    <div class="card banned-card">
        <div class="banned-icon" aria-hidden="true">
            <svg viewBox="0 0 48 48" width="46" height="46" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path d="M15 22v-7a9 9 0 0 1 18 0v7" stroke="currentColor" stroke-width="3" stroke-linecap="round"/>
                <rect x="9" y="21" width="30" height="23" rx="5" fill="currentColor"/>
                <circle cx="24" cy="31" r="3" fill="#F1ECE0"/>
                <path d="M24 33v5" stroke="#F1ECE0" stroke-width="3" stroke-linecap="round"/>
            </svg>
        </div>
        <h1>已被管理员封禁</h1>
        <div class="banned-duration">
            <c:choose>
                <c:when test="${not empty bannedRoom.banUntil}">封禁至 <fmt:formatDate value="${bannedRoom.banUntil}" pattern="yyyy-MM-dd HH:mm"/>，到期自动解除</c:when>
                <c:otherwise>永久封禁</c:otherwise>
            </c:choose>
        </div>
        <p class="banned-desc">封禁期间房间内的聊天、白板、储物柜与环境音均不可用；到期或管理员解除封禁后自动恢复，房主可通过意见反馈申诉。</p>
        <c:if test="${not empty bannedRoom.rejectReason}">
            <div class="banned-reason">封禁理由：<c:out value="${bannedRoom.rejectReason}"/></div>
        </c:if>
        <div class="banned-actions">
            <a class="btn btn-ghost" href="${ctx}/room/list">← 返回房间列表</a>
            <c:choose>
                <c:when test="${empty sessionScope.loginUser}">
                    <a class="btn btn-danger" href="${ctx}/login?redirect=/message?box=feedback">前往申诉</a>
                </c:when>
                <c:otherwise>
                    <a class="btn btn-danger" href="${ctx}/message?box=feedback">前往申诉</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
