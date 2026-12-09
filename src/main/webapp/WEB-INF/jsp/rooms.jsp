<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="自习室 · 一起吧"/>
<c:set var="activeNav" value="rooms"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="section-head">
        <div style="display:flex;align-items:center;gap:14px;flex-wrap:wrap;">
            <form class="flex gap-6" method="get" action="${ctx}/room/list" style="margin:0;">
                <select class="input" name="type" style="width:130px;" data-autosubmit>
                    <option value="">全部类型</option>
                    <option value="FOCUS" ${roomType == 'FOCUS' ? 'selected' : ''}>🎯 专注自习</option>
                    <option value="MUSIC" ${roomType == 'MUSIC' ? 'selected' : ''}>🎧 一起听歌</option>
                    <option value="VIDEO" ${roomType == 'VIDEO' ? 'selected' : ''}>🎬 一起观影</option>
                    <option value="READ" ${roomType == 'READ' ? 'selected' : ''}>📖 一起共读</option>
                    <option value="VOICE" ${roomType == 'VOICE' ? 'selected' : ''}>🎙️ 一起说话</option>
                </select>
                <input class="input" name="keyword" value="${fn:escapeXml(keyword)}" placeholder="搜索房间名称或简介"
                       style="width:220px;">
                <button class="btn btn-ghost btn-sm" type="submit">搜索</button>
            </form>
        </div>
        <c:if test="${not empty sessionScope.loginUser}">
            <a class="btn btn-primary btn-sm" href="${ctx}/room/create">＋ 创建自习室</a>
        </c:if>
    </div>

    <c:if test="${empty rooms}">
        <div class="card">
            <div class="empty">
                <span class="emoji">🫧</span>
                没有找到符合条件的自习室<br>
                <a class="link" href="${ctx}/room/list">清除筛选条件</a>
            </div>
        </div>
    </c:if>

    <div class="room-grid">
        <c:forEach var="r" items="${rooms}">
            <a class="room-card type-${r.room_type}" href="${ctx}/room/detail?id=${r.room_id}">
                <div class="room-card-top">
                    <div class="flex gap-10">
                        <span class="room-icon">${r.room_type == 'FOCUS' ? '🎯' : (r.room_type == 'MUSIC' ? '🎧' : (r.room_type == 'VIDEO' ? '🎬' : (r.room_type == 'VOICE' ? '🎙️' : '📖')))}</span>
                        <div>
                            <div class="room-title"><c:out value="${r.title}"/></div>
                            <div class="muted small">
                                ${r.room_type == 'FOCUS' ? '专注自习' : (r.room_type == 'MUSIC' ? '一起听歌' : (r.room_type == 'VIDEO' ? '一起观影' : (r.room_type == 'VOICE' ? '一起说话' : '一起共读')))}
                                <c:if test="${not empty r.content_title}"> · <c:out value="${r.content_title}"/></c:if>
                            </div>
                        </div>
                    </div>
                    <span class="badge ${r.status == 'IN_PROGRESS' ? 'badge-secondary' : 'badge-muted'}">
                        ${r.status == 'IN_PROGRESS' ? '进行中' : '可加入'}
                    </span>
                </div>
                <div class="room-desc"><c:out value="${r.description}"/></div>
                <c:if test="${(r.room_type == 'MUSIC' || r.room_type == 'VIDEO' || r.room_type == 'READ') && r.live_progress > 0}">
                    <div class="progress ${r.room_type == 'READ' ? 'accent' : ''}">
                        <i style="width:${r.live_progress > 3600 ? 100 : (r.live_progress * 100 / 3600)}%"></i>
                    </div>
                </c:if>
                <div class="room-meta">
                    <span class="who">👤 <span><c:out value="${r.owner_name}"/></span></span>
                    <span class="room-meta-right">
                        <span class="live-online" data-online-room="${r.room_id}"><i class="dot"></i><span data-online-text>-- 人在线</span></span>
                        <span class="num">${r.member_count}/${r.max_members} 人</span>
                    </span>
                </div>
            </a>
        </c:forEach>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
