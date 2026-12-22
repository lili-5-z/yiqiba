<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="自习室 · 一起吧"/>
<c:set var="pageTheme" value="tableware"/>
<c:set var="pageBg" value="rooms"/>
<c:set var="activeNav" value="rooms"/>
<%@ include file="common/header.jspf" %>

<div class="page rooms-page">

    <!-- 热门房间焦点区 -->
    <c:if test="${not empty featuredRooms}">
        <section class="featured-section">
            <div class="featured-heading">
                <span class="featured-flame">🔥</span>
                <h2>热门房间</h2>
                <span class="featured-sub">现在最热闹的自习室</span>
            </div>
            <div class="featured-grid">
                <c:forEach var="fr" items="${featuredRooms}" varStatus="fs">
                    <a class="featured-card type-${fr.room_type} ${fs.index == 0 ? 'featured-primary' : 'featured-secondary'}"
                       data-reveal style="--i:${fs.index}"
                       href="${ctx}/room/detail?id=${fr.room_id}">
                        <div class="featured-cover">
                            <span class="featured-cover-icon">${fr.room_type == 'FOCUS' ? '🎯' : (fr.room_type == 'MUSIC' ? '🎧' : (fr.room_type == 'VIDEO' ? '🎬' : (fr.room_type == 'VOICE' ? '🎙️' : '📖')))}</span>
                            <span class="featured-cover-type">
                                ${fr.room_type == 'FOCUS' ? '专注自习' : (fr.room_type == 'MUSIC' ? '一起听歌' : (fr.room_type == 'VIDEO' ? '一起观影' : (fr.room_type == 'VOICE' ? '一起说话' : '一起共读')))}
                            </span>
                        </div>
                        <div class="featured-info">
                            <div class="featured-info-top">
                                <span class="badge ${fr.status == 'IN_PROGRESS' ? 'badge-secondary' : 'badge-muted'}">
                                    ${fr.status == 'IN_PROGRESS' ? '进行中' : '可加入'}
                                </span>
                                <span class="featured-hot-badge">🔥 热门</span>
                            </div>
                            <h3 class="featured-title"><c:out value="${fr.title}"/></h3>
                            <p class="featured-desc"><c:out value="${fr.description}"/></p>
                            <div class="featured-tags">
                                <span class="featured-tag">
                                    ${fr.room_type == 'FOCUS' ? '专注' : (fr.room_type == 'MUSIC' ? '音乐' : (fr.room_type == 'VIDEO' ? '观影' : (fr.room_type == 'VOICE' ? '语音' : '共读')))}
                                </span>
                                <c:if test="${not empty fr.content_title}">
                                    <span class="featured-tag"><c:out value="${fr.content_title}"/></span>
                                </c:if>
                            </div>
                            <div class="featured-foot">
                                <span class="featured-owner">👤 <c:out value="${fr.owner_name}"/></span>
                                <span class="featured-foot-right">
                                    <span class="live-online" data-online-room="${fr.room_id}"><i class="dot"></i><span data-online-text>-- 人在线</span></span>
                                    <span class="featured-member">👥 ${fr.member_count}/${fr.max_members} 人</span>
                                </span>
                            </div>
                        </div>
                    </a>
                </c:forEach>
            </div>
        </section>
    </c:if>

    <!-- 筛选栏：左侧 类型 / 我的房间 / 搜索，右侧 排序 -->
    <c:url var="mineToggle" value="/room/list">
        <c:param name="filter" value="${filter == 'mine' ? 'all' : 'mine'}"/>
        <c:if test="${not empty roomType}"><c:param name="type" value="${roomType}"/></c:if>
        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
        <c:if test="${sort != 'hot'}"><c:param name="sort" value="${sort}"/></c:if>
    </c:url>

    <div class="room-filter-bar" data-reveal>
        <form class="room-filter-tools" method="get" action="${ctx}/room/list">
            <input type="hidden" name="filter" value="${fn:escapeXml(filter)}">
            <div class="room-tools-left">
                <select class="input room-type-select" name="type" data-autosubmit title="房间类型">
                    <option value="">全部类型</option>
                    <option value="FOCUS" ${roomType == 'FOCUS' ? 'selected' : ''}>🎯 专注</option>
                    <option value="MUSIC" ${roomType == 'MUSIC' ? 'selected' : ''}>🎧 听歌</option>
                    <option value="VIDEO" ${roomType == 'VIDEO' ? 'selected' : ''}>🎬 观影</option>
                    <option value="READ" ${roomType == 'READ' ? 'selected' : ''}>📖 共读</option>
                    <option value="VOICE" ${roomType == 'VOICE' ? 'selected' : ''}>🎙️ 说话</option>
                </select>
                <a class="room-mine-toggle ${filter == 'mine' ? 'active' : ''}" href="${mineToggle}" title="只看我加入的和我创建的房间">🏠 我的房间</a>
                <input class="input room-search-input" name="keyword" value="${fn:escapeXml(keyword)}" placeholder="搜索房间名称或简介">
                <button class="btn btn-ghost btn-sm" type="submit">搜索</button>
            </div>
            <div class="room-tools-right">
                <select class="input room-sort-select" name="sort" data-autosubmit title="排序方式">
                    <option value="hot" ${sort == 'hot' ? 'selected' : ''}>🔥 最热闹</option>
                    <option value="newest" ${sort == 'newest' ? 'selected' : ''}>🕒 最新</option>
                </select>
                <c:if test="${not empty sessionScope.loginUser}">
                    <a class="btn btn-primary btn-sm room-create-btn" data-magnetic href="${ctx}/room/create">＋ 创建</a>
                </c:if>
            </div>
        </form>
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
        <c:forEach var="r" items="${rooms}" varStatus="rs">
            <a class="room-card type-${r.room_type}" data-reveal style="--i:${rs.index % 3}" href="${ctx}/room/detail?id=${r.room_id}">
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

    <c:if test="${totalPages > 1}">
        <c:url var="roomPageBase" value="/room/list">
            <c:if test="${not empty roomType}"><c:param name="type" value="${roomType}"/></c:if>
            <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
            <c:if test="${filter != 'all'}"><c:param name="filter" value="${filter}"/></c:if>
            <c:if test="${sort != 'hot'}"><c:param name="sort" value="${sort}"/></c:if>
        </c:url>
        <c:set var="roomPageSep" value="${fn:contains(roomPageBase, '?') ? '&amp;' : '?'}"/>
        <nav class="pager">
            <c:choose>
                <c:when test="${page <= 1}"><span class="pager-btn disabled">‹ 上一页</span></c:when>
                <c:otherwise><a class="pager-btn" href="${roomPageBase}${roomPageSep}page=${page - 1}">‹ 上一页</a></c:otherwise>
            </c:choose>
            <c:forEach var="i" begin="1" end="${totalPages}">
                <c:choose>
                    <c:when test="${i == page}"><span class="pager-btn current">${i}</span></c:when>
                    <c:otherwise><a class="pager-btn" href="${roomPageBase}${roomPageSep}page=${i}">${i}</a></c:otherwise>
                </c:choose>
            </c:forEach>
            <c:choose>
                <c:when test="${page >= totalPages}"><span class="pager-btn disabled">下一页 ›</span></c:when>
                <c:otherwise><a class="pager-btn" href="${roomPageBase}${roomPageSep}page=${page + 1}">下一页 ›</a></c:otherwise>
            </c:choose>
            <span class="pager-info">第 ${page} / ${totalPages} 页 · 共 ${total} 个房间</span>
        </nav>
    </c:if>
</div>

<script>
(function () {
    // 筛选/搜索/翻页后保持原来的滚动位置，避免跳回页面顶部
    var KEY = 'yiqiba:roomsScrollY';
    var bar = document.querySelector('.room-filter-bar');
    var pager = document.querySelector('.rooms-page .pager');
    var mine = bar && bar.querySelector('.room-mine-toggle');
    var selects = bar ? bar.querySelectorAll('select[data-autosubmit]') : [];
    var form = bar && bar.querySelector('form.room-filter-tools');
    var searchBtn = bar && bar.querySelector('button[type="submit"]');

    function saveScroll() {
        try { sessionStorage.setItem(KEY, String(window.pageYOffset || 0)); } catch (e) {}
    }
    if (form) { form.addEventListener('submit', saveScroll); }
    if (searchBtn) { searchBtn.addEventListener('click', saveScroll); }
    if (mine) { mine.addEventListener('click', saveScroll); }
    Array.prototype.forEach.call(selects, function (s) {
        s.addEventListener('change', saveScroll);
    });
    if (pager) {
        Array.prototype.forEach.call(pager.querySelectorAll('a'), function (a) {
            a.addEventListener('click', saveScroll);
        });
    }

    var saved = 0;
    try { saved = parseInt(sessionStorage.getItem(KEY) || '0', 10) || 0; } catch (e) {}
    try { sessionStorage.removeItem(KEY); } catch (e) {}
    if (saved > 0) {
        window.scrollTo(0, saved);
    }
})();
</script>

<%@ include file="common/foot.jspf" %>
