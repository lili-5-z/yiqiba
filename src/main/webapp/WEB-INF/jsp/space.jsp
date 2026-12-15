<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="${fn:escapeXml(owner.nickname)} 的空间 · 一起吧"/>
<c:set var="pageTheme" value="picnic"/>
<c:set var="pageBg" value="space"/>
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
                    <c:choose>
                        <c:when test="${not empty music}">
                            <div class="space-music-player" data-space-player>
                                <button class="space-music-toggle" type="button" data-music-toggle aria-label="播放背景音乐">
                                    <svg data-icon-play viewBox="0 0 24 24" width="16" height="16" fill="currentColor" aria-hidden="true"><path d="M8 5v14l11-7z"/></svg>
                                    <svg data-icon-pause viewBox="0 0 24 24" width="16" height="16" fill="currentColor" aria-hidden="true"><path d="M7 5h4v14H7zm6 0h4v14h-4z"/></svg>
                                </button>
                                <div class="space-music-track">
                                    <div class="space-music-line">
                                        <span class="space-music-title"><c:out value="${music.musicTitle}"/></span>
                                        <span class="space-music-time num" data-music-time>00:00 / 00:00</span>
                                    </div>
                                    <input class="space-music-progress" type="range" min="0" max="1000" value="0"
                                           step="1" data-music-progress aria-label="音乐播放进度">
                                </div>
                                <span class="space-music-bars" aria-hidden="true"><i></i><i></i><i></i><i></i></span>
                                <c:if test="${isOwner}">
                                    <form class="space-music-remove" method="post" action="${ctx}/space" data-confirm="确定删除背景音乐？">
                                        <input type="hidden" name="action" value="deleteMusic">
                                        <button class="space-music-delete" type="submit" title="删除音乐" aria-label="删除音乐">×</button>
                                    </form>
                                </c:if>
                                <audio controls preload="metadata" src="${ctx}${music.musicUrl}" data-music-audio></audio>
                            </div>
                        </c:when>
                        <c:when test="${isOwner}">
                            <div class="space-music-empty">
                                <span>♫ 还没有背景音乐</span>
                                <form method="post" action="${ctx}/space" enctype="multipart/form-data">
                                    <input type="hidden" name="action" value="uploadMusic">
                                    <input type="file" name="music" accept="audio/*" required hidden data-auto-upload>
                                    <button class="space-music-upload" type="button" data-file-trigger>上传音乐</button>
                                </form>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <b class="tiny muted">背景音乐</b>
                            <span class="small muted">主人还没有上传背景音乐。</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <c:choose>
                <c:when test="${isOwner}">
                    <div class="card" data-tabs>
                        <div class="tabs">
                            <button class="tab-btn active" data-tab="notes" type="button">我的发布</button>
                            <button class="tab-btn" data-tab="rooms" type="button">我的自习室</button>
                            <button class="tab-btn" data-tab="goals" type="button">我的目标</button>
                            <button class="tab-btn" data-tab="records" type="button">专注记录</button>
                        </div>

                        <div class="tab-panel" data-panel="rooms">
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
                                                    <span class="badge ${r.status == 'BANNED' ? 'badge-danger' : 'badge-muted'}">${r.status == 'IN_PROGRESS' ? '进行中' : (r.status == 'PENDING' ? '待审核' : (r.status == 'REJECTED' ? '已驳回' : (r.status == 'ARCHIVED' ? '已结束' : (r.status == 'BANNED' ? '已封禁' : '已通过'))))}</span>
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

                        <div class="tab-panel active" data-panel="notes">
                            <c:choose>
                                <c:when test="${empty myPostFeed}">
                                    <div class="empty"><span class="emoji">✍️</span>还没有发布动态<br><a class="link" href="${ctx}/discover?action=create">去发布 →</a></div>
                                </c:when>
                                <c:otherwise>
                                    <div class="discover-grid my-post-grid">
                                        <c:forEach var="item" items="${myPostFeed}">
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
                                                    <c:choose>
                                                        <c:when test="${item.status == 'APPROVED'}"><span class="post-tag status-approved">已通过</span></c:when>
                                                        <c:when test="${item.status == 'PENDING'}"><span class="post-tag status-pending">审核中</span></c:when>
                                                        <c:otherwise><span class="post-tag status-rejected">已驳回</span></c:otherwise>
                                                    </c:choose>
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
                                                            <span class="post-chip">#<c:out value="${tag}"/></span>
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

                </c:when>
                <c:otherwise>
                    <div class="space-card space-visitor">
                        <section class="space-visitor-block">
                            <div class="space-visitor-head">
                                <h3>✍️ 发布的动态</h3>
                                <span class="tiny muted">${fn:length(myPosts)} 条</span>
                            </div>
                            <c:choose>
                                <c:when test="${empty myPosts}">
                                    <div class="space-visitor-empty">还没有公开动态。</div>
                                </c:when>
                                <c:otherwise>
                                    <div class="space-visitor-list">
                                        <c:forEach var="p" items="${myPosts}">
                                            <a class="space-visitor-item" href="${ctx}/discover?action=detail&id=${p.post_id}">
                                                <span class="space-visitor-item-title"><c:out value="${p.title}"/></span>
                                                <span class="space-visitor-meta">
                                                    <c:if test="${not empty p.category}"><span class="post-cat"><c:out value="${p.category}"/></span></c:if>
                                                    <span><fmt:formatDate value="${p.create_time}" pattern="yyyy-MM-dd"/></span>
                                                    <span>💬 ${p.comment_count}</span>
                                                </span>
                                            </a>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </section>

                        <div class="space-visitor-split">
                            <section class="space-visitor-block">
                                <div class="space-visitor-head">
                                    <h3>🪑 参与的房间</h3>
                                    <span class="tiny muted">${fn:length(myRooms)} 个</span>
                                </div>
                                <c:choose>
                                    <c:when test="${empty myRooms}">
                                        <div class="space-visitor-empty">还没有公开房间。</div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="space-visitor-list">
                                            <c:forEach var="r" items="${myRooms}">
                                                <a class="space-visitor-item" href="${ctx}/room/detail?id=${r.room_id}">
                                                    <span class="space-visitor-item-title"><c:out value="${r.title}"/></span>
                                                    <span class="space-visitor-meta">
                                                        <span>${r.member_count}/${r.max_members} 人</span>
                                                        <span><fmt:formatDate value="${r.update_time}" pattern="MM-dd"/></span>
                                                    </span>
                                                </a>
                                            </c:forEach>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </section>

                            <section class="space-visitor-block">
                                <div class="space-visitor-head">
                                    <h3>🎯 参与的目标</h3>
                                    <span class="tiny muted">${fn:length(myGoals)} 个</span>
                                </div>
                                <c:choose>
                                    <c:when test="${empty myGoals}">
                                        <div class="space-visitor-empty">还没有参与目标。</div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="space-visitor-list">
                                            <c:forEach var="g" items="${myGoals}">
                                                <a class="space-visitor-item" href="${ctx}/goal/detail?id=${g.goal_id}">
                                                    <span class="space-visitor-item-title"><c:out value="${g.title}"/></span>
                                                    <span class="space-visitor-meta">
                                                        <span>${g.member_count} 人参与</span>
                                                        <span><fmt:formatDate value="${g.end_date}" pattern="MM-dd"/> 截止</span>
                                                    </span>
                                                </a>
                                            </c:forEach>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </section>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script>
    (function () {
        var player = document.querySelector('[data-space-player]');
        if (!player) { return; }
        var audio = player.querySelector('[data-music-audio]');
        var toggle = player.querySelector('[data-music-toggle]');
        var time = player.querySelector('[data-music-time]');
        var progress = player.querySelector('[data-music-progress]');

        function formatTime(seconds) {
            if (!isFinite(seconds) || seconds < 0) { seconds = 0; }
            var minutes = Math.floor(seconds / 60);
            var remain = Math.floor(seconds % 60);
            return (minutes < 10 ? '0' : '') + minutes + ':' + (remain < 10 ? '0' : '') + remain;
        }

        function updateProgress() {
            var duration = audio.duration;
            var ratio = isFinite(duration) && duration > 0 ? audio.currentTime / duration : 0;
            time.textContent = formatTime(audio.currentTime) + ' / ' + formatTime(duration);
            progress.value = Math.round(ratio * 1000);
            progress.style.setProperty('--progress', (ratio * 100) + '%');
        }

        function syncPlaying() {
            var playing = !audio.paused && !audio.ended;
            toggle.setAttribute('aria-label', playing ? '暂停背景音乐' : '播放背景音乐');
            player.classList.toggle('playing', playing);
        }

        toggle.addEventListener('click', function () {
            if (audio.paused) {
                var attempt = audio.play();
                if (attempt && attempt.catch) { attempt.catch(function () {}); }
            } else {
                audio.pause();
            }
        });
        progress.addEventListener('input', function () {
            if (isFinite(audio.duration) && audio.duration > 0) {
                audio.currentTime = Number(progress.value) / 1000 * audio.duration;
            }
        });
        audio.addEventListener('loadedmetadata', updateProgress);
        audio.addEventListener('durationchange', updateProgress);
        audio.addEventListener('timeupdate', updateProgress);
        audio.addEventListener('play', syncPlaying);
        audio.addEventListener('pause', syncPlaying);
        audio.addEventListener('ended', syncPlaying);
        player.classList.add('is-custom');
        updateProgress();
        syncPlaying();
    })();
</script>

<c:if test="${isOwner and not empty myPostFeed}">
<script>
    document.addEventListener('DOMContentLoaded', function () {
        if (window.YQB && YQB.bindPostActions) {
            YQB.bindPostActions({
                guest: false,
                loginUrl: '${ctx}/login?redirect=%2Fspace'
            });
        }
    });
</script>
</c:if>

<%@ include file="common/foot.jspf" %>
