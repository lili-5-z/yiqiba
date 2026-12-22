<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="发现 · 一起吧"/>
<c:set var="pageTheme" value="vase"/>
<c:set var="pageBg" value="discover"/>
<c:set var="activeNav" value="discover"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="section-head">
        <div>
            <h2>✨ 发现</h2>
            <div class="sub">图文与视频里的真实成长记录，点开卡片阅读全文</div>
        </div>
        <c:choose>
            <c:when test="${not empty sessionScope.loginUser}">
                <a class="btn btn-primary btn-sm" data-magnetic href="${ctx}/discover?action=create">＋ 发布动态</a>
            </c:when>
            <c:otherwise>
                <a class="btn btn-primary btn-sm" data-magnetic href="${ctx}/login">登录后发布</a>
            </c:otherwise>
        </c:choose>
    </div>

    <div class="discover-filter" data-reveal>
        <a class="discover-filter-tab ${not favoritesOnly and empty activeTag and empty keyword ? 'active' : ''}" href="${ctx}/discover">全部动态</a>
        <a class="discover-filter-tab ${favoritesOnly ? 'active' : ''}"
           href="${ctx}/discover?filter=favorite">⭐ 我的收藏</a>
        <c:if test="${not empty activeTag}">
            <span class="discover-filter-tab active">#<c:out value="${activeTag}"/></span>
        </c:if>
        <c:if test="${not empty keyword}">
            <span class="discover-filter-tab active">搜索：<c:out value="${keyword}"/></span>
        </c:if>
        <c:if test="${not empty activeTag or not empty keyword}">
            <a class="discover-filter-clear" href="${ctx}/discover" title="清除筛选">✕ 清除筛选</a>
        </c:if>
        <form class="discover-search" method="get" action="${ctx}/discover">
            <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor"
                 stroke-width="2" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
            <input type="text" name="keyword" value="<c:out value='${keyword}'/>" placeholder="搜索动态、标签、作者…"
                   maxlength="60" aria-label="搜索动态">
            <button type="submit">搜索</button>
        </form>
    </div>

    <c:choose>
        <c:when test="${empty feed}">
            <div class="card">
                <div class="empty">
                    <span class="emoji">🌱</span>
                    还没有内容，去发布第一条吧
                </div>
            </div>
        </c:when>
        <c:otherwise>
            <div class="discover-grid">
                <c:forEach var="item" items="${feed}">
                    <div class="post-card" onclick="location.href='${ctx}${item.link}'">
                        <div class="post-author">
                            <a class="post-author-link" href="${ctx}/space?id=${item.authorId}"
                               title="进入 TA 的空间" onclick="event.stopPropagation()">
                                <c:choose>
                                    <c:when test="${not empty item.authorAvatar}">
                                        <img class="avatar avatar-img" src="${ctx}${item.authorAvatar}" alt="头像">
                                    </c:when>
                                    <c:otherwise>
                                        <span class="avatar">${fn:substring(item.authorName, 0, 1)}</span>
                                    </c:otherwise>
                                </c:choose>
                                <div class="post-author-meta">
                                    <b><c:out value="${item.authorName}"/></b>
                                    <small><fmt:formatDate value="${item.createTime}" pattern="MM-dd HH:mm"/></small>
                                </div>
                            </a>
                        </div>

                        <c:if test="${not empty item.title}">
                            <h3 class="post-title"><c:out value="${item.title}"/></h3>
                        </c:if>

                        <c:if test="${not empty item.category or not empty item.tags or not empty item.roomTitle}">
                            <div class="post-meta">
                                <c:if test="${not empty item.category}">
                                    <span class="post-cat"><c:out value="${item.category}"/></span>
                                </c:if>
                                <c:forEach var="tag" items="${item.tags}">
                                    <c:url var="tagUrl" value="/discover">
                                        <c:param name="tag" value="${tag}"/>
                                    </c:url>
                                    <a class="post-chip post-chip-link" href="${tagUrl}"
                                       onclick="event.stopPropagation()" title="查看 #<c:out value='${tag}'/> 相关动态">#<c:out value="${tag}"/></a>
                                </c:forEach>
                                <c:if test="${not empty item.roomTitle}">
                                    <a class="room-chip" href="${ctx}/room/detail?id=${item.roomId}"
                                       onclick="event.stopPropagation()">🪑 <c:out value="${item.roomTitle}"/></a>
                                </c:if>
                            </div>
                        </c:if>

                        <c:if test="${not empty item.excerpt}">
                            <p class="post-excerpt"><c:out value="${item.excerpt}"/></p>
                        </c:if>

                        <c:if test="${not empty item.mediaUrl}">
                            <c:choose>
                                <c:when test="${item.mediaType == 'VIDEO'}">
                                    <video class="post-media" controls preload="metadata"
                                           onclick="event.stopPropagation()"
                                           src="${ctx}${item.mediaUrl}"></video>
                                </c:when>
                                <c:otherwise>
                                    <img class="post-media" src="${ctx}${item.mediaUrl}" alt="配图">
                                </c:otherwise>
                            </c:choose>
                        </c:if>

                        <c:if test="${not empty item.attachmentUrl}">
                            <a class="post-file" href="${ctx}/discover?action=download&id=${item.id}"
                               title="下载附件" onclick="event.stopPropagation()">
                                <svg viewBox="0 0 24 24" width="15" height="15" fill="none"
                                     stroke="currentColor" stroke-width="2" stroke-linecap="round">
                                    <path d="M21 11.5 12.5 20a5 5 0 0 1-7-7l8-8a3.5 3.5 0 0 1 5 5l-8 8a2 2 0 0 1-3-3l7.5-7.5"/>
                                </svg>
                                <span class="post-file-name"><c:out value="${item.attachmentName}"/></span>
                                <span class="post-file-op">下载</span>
                            </a>
                        </c:if>

                        <div class="post-card-foot">
                            <div class="post-actions">
                                <button class="post-act ${item.liked ? 'active' : ''}" type="button"
                                        data-post-like="${item.id}" data-liked="${item.liked ? 1 : 0}"
                                        onclick="event.stopPropagation()" title="点赞">
                                    <span class="post-act-ico" data-like-ico>${item.liked ? '❤️' : '🤍'}</span>
                                    <span data-like-count>${item.likeCount}</span>
                                </button>
                                <button class="post-act ${item.favorited ? 'active' : ''}" type="button"
                                        data-post-favorite="${item.id}" data-favorited="${item.favorited ? 1 : 0}"
                                        onclick="event.stopPropagation()" title="收藏">
                                    <span class="post-act-ico" data-favorite-ico>${item.favorited ? '⭐' : '☆'}</span>
                                    <span data-favorite-count>${item.favoriteCount}</span>
                                </button>
                                <span class="post-comment-count">💬 ${item.commentCount}</span>
                            </div>
                            <span class="post-more">阅读全文 →</span>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>

    <!-- 分页 -->
    <c:if test="${totalPages > 1}">
        <nav class="pager" aria-label="动态分页">
            <c:url var="pageBase" value="/discover">
                <c:if test="${favoritesOnly}"><c:param name="filter" value="favorite"/></c:if>
                <c:if test="${not empty activeTag}"><c:param name="tag" value="${activeTag}"/></c:if>
                <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
            </c:url>
            <c:set var="pageSep" value="${favoritesOnly or not empty activeTag or not empty keyword ? '&amp;' : '?'}"/>
            <c:choose>
                <c:when test="${page <= 1}">
                    <span class="pager-btn disabled">‹ 上一页</span>
                </c:when>
                <c:otherwise>
                    <a class="pager-btn" href="${pageBase}${pageSep}page=${page - 1}">‹ 上一页</a>
                </c:otherwise>
            </c:choose>

            <c:forEach var="i" begin="1" end="${totalPages}">
                <c:choose>
                    <c:when test="${i == page}">
                        <span class="pager-btn current">${i}</span>
                    </c:when>
                    <c:otherwise>
                        <a class="pager-btn" href="${pageBase}${pageSep}page=${i}">${i}</a>
                    </c:otherwise>
                </c:choose>
            </c:forEach>

            <c:choose>
                <c:when test="${page >= totalPages}">
                    <span class="pager-btn disabled">下一页 ›</span>
                </c:when>
                <c:otherwise>
                    <a class="pager-btn" href="${pageBase}${pageSep}page=${page + 1}">下一页 ›</a>
                </c:otherwise>
            </c:choose>
            <span class="pager-info">第 ${page} / ${totalPages} 页 · 共 ${total} 条</span>
        </nav>
    </c:if>
</div>

<c:set var="isGuest" value="${empty sessionScope.loginUser}"/>
<script>
    // 发布成功后回到本页：清掉发布页遗留的本地草稿（取消返回时不会触发）
    try {
        if (sessionStorage.getItem('yqb.postDraft.submitted')) {
            sessionStorage.removeItem('yqb.postDraft.submitted');
            Object.keys(localStorage).forEach(function (key) {
                if (key.indexOf('yqb.postDraft:') === 0) {
                    localStorage.removeItem(key);
                }
            });
        }
    } catch (e) {
        // 隐私模式下 localStorage 不可用，忽略
    }

    // 瀑布流：把卡片按序放进当前最矮的列，避免 CSS column-count 按 DOM 顺序填充导致末列偏少。
    (function () {
        var grid = document.querySelector('.discover-grid');
        if (!grid) { return; }
        var cards = Array.prototype.slice.call(grid.querySelectorAll('.post-card'));
        if (!cards.length) { return; }

        function columnCount() {
            var w = window.innerWidth;
            if (w <= 560) { return 1; }
            if (w <= 860) { return 2; }
            if (w < 1400) { return 3; }
            if (w < 1800) { return 4; }
            return 5;
        }

        function layout() {
            var n = columnCount();
            var cols = [];
            grid.innerHTML = '';
            for (var i = 0; i < n; i++) {
                var col = document.createElement('div');
                col.className = 'masonry-col';
                grid.appendChild(col);
                cols.push(col);
            }
            grid.classList.add('masonry');
            cards.forEach(function (card) {
                var shortest = cols[0];
                for (var j = 1; j < cols.length; j++) {
                    if (cols[j].offsetHeight < shortest.offsetHeight) { shortest = cols[j]; }
                }
                shortest.appendChild(card);
            });
        }

        layout();
        // 图片加载完成后按真实高度重排（图片高度影响列高计算）
        var imgs = grid.querySelectorAll('img.post-media');
        var remain = imgs.length;
        if (remain === 0) { return; }
        imgs.forEach(function (img) {
            var done = function () { if (--remain <= 0) { layout(); } };
            if (img.complete) { done(); }
            else { img.addEventListener('load', done); img.addEventListener('error', done); }
        });
        // 窗口尺寸变化时按新列数重排
        var timer;
        window.addEventListener('resize', function () {
            clearTimeout(timer);
            timer = setTimeout(layout, 160);
        });
    })();

    document.addEventListener('DOMContentLoaded', function () {
        YQB.bindPostActions({
            guest: ${isGuest},
            loginUrl: '${ctx}/login?redirect=%2Fdiscover'
        });
    });
</script>

<%@ include file="common/foot.jspf" %>
