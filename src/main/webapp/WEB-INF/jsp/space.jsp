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
                                    <%@ include file="common/postFeedCards.jspf" %>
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
                    <div class="card" data-tabs>
                        <div class="tabs">
                            <span class="tab-btn active">TA 发布的动态 <span class="tiny muted">${fn:length(myPostFeed)} 条</span></span>
                        </div>
                        <div class="tab-panel active">
                            <c:choose>
                                <c:when test="${empty myPostFeed}">
                                    <div class="empty"><span class="emoji">✍️</span>TA 还没有公开动态</div>
                                </c:when>
                                <c:otherwise>
                                    <%@ include file="common/postFeedCards.jspf" %>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script>
    (function () {
        var audio = document.querySelector('[data-space-music-audio]');
        var player = document.querySelector('[data-space-player]');
        if (!audio || !player) { return; }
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

        // 首页局部切换回来时重新绑定最新控件；音频事件统一走这个入口
        window.__yqbMusicSync = function () {
            updateProgress();
            syncPlaying();
        };

        // 音频节点是常驻的，事件监听只绑定一次
        if (!audio.getAttribute('data-music-bound')) {
            audio.setAttribute('data-music-bound', '1');
            ['loadedmetadata', 'durationchange', 'timeupdate', 'play', 'pause', 'ended'].forEach(function (ev) {
                audio.addEventListener(ev, function () {
                    if (typeof window.__yqbMusicSync === 'function') { window.__yqbMusicSync(); }
                });
            });
        }

        // 离开空间大页面（切到目标、消息、后台等）音频节点会被整体替换，主动暂停避免残留播放
        window.__yqbSpaceAudio = audio;
        if (!window.__yqbMusicWatch) {
            var pageEl = document.querySelector('.page') || document.body;
            window.__yqbMusicWatch = new MutationObserver(function () {
                var current = window.__yqbSpaceAudio;
                if (current && !current.isConnected && !current.paused) { current.pause(); }
            });
            window.__yqbMusicWatch.observe(pageEl, { childList: true });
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
        player.classList.add('is-custom');
        window.__yqbMusicSync();
    })();
</script>

<c:if test="${not empty myPostFeed}">
<script>
    document.addEventListener('DOMContentLoaded', function () {
        if (window.YQB && YQB.bindPostActions) {
            YQB.bindPostActions({
                guest: ${empty sessionScope.loginUser},
                loginUrl: '${ctx}/login?redirect=%2Fspace'
            });
        }
    });
</script>
</c:if>

<%@ include file="common/foot.jspf" %>
