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
                    <c:choose>
                        <c:when test="${not empty music}">
                            <div class="space-music-player" data-space-player>
                                <button class="space-music-toggle" type="button" data-music-toggle aria-label="播放背景音乐">
                                    <svg data-icon-play viewBox="0 0 24 24" width="18" height="18" fill="currentColor" aria-hidden="true"><path d="M8 5v14l11-7z"/></svg>
                                    <svg data-icon-pause viewBox="0 0 24 24" width="18" height="18" fill="currentColor" aria-hidden="true" hidden><path d="M7 5h4v14H7zm6 0h4v14h-4z"/></svg>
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

                        <div class="tab-panel active" data-panel="notes">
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
        var playIcon = player.querySelector('[data-icon-play]');
        var pauseIcon = player.querySelector('[data-icon-pause]');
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
            playIcon.hidden = playing;
            pauseIcon.hidden = !playing;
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

<%@ include file="common/foot.jspf" %>
