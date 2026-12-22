<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="一起吧 · 陪伴式同步共伴平台"/>
<c:set var="pageTheme" value="picnic"/>
<c:set var="pageBg" value="home"/>
<c:set var="activeNav" value="home"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="home-grid">
        <!-- 主栏：当前目标 + 自习室 + 动态 -->
        <main class="main-col">
            <c:choose>
                <c:when test="${not empty sessionScope.loginUser and not empty myGoals}">
                    <section class="hero goal-hero">
                        <div class="hero-goal-head">
                            <span class="badge badge-primary">🎯 我的目标</span>
                            <div class="hero-goal-nav" id="goalNav" style="display:none;">
                                <button class="goal-nav-btn" type="button" id="goalPrev" title="上一个目标">‹</button>
                                <span class="small muted" id="goalIndex">1/1</span>
                                <button class="goal-nav-btn" type="button" id="goalNext" title="下一个目标">›</button>
                            </div>
                        </div>
                        <c:forEach var="g" items="${myGoals}" end="4" varStatus="st">
                            <div class="hero-goal-slide" ${st.index == 0 ? '' : 'hidden'}>
                                <h1><c:out value="${g.title}"/></h1>
                                <c:if test="${not empty g.description}">
                                    <p class="desc"><c:out value="${g.description}"/></p>
                                </c:if>
                                <div class="hero-goal-meta">
                                    <span>👥 ${g.member_count}/${g.max_members} 人</span>
                                    <span>✅ 今日 ${g.today_checkins} 次打卡</span>
                                    <span>📅 截止 <fmt:formatDate value="${g.end_date}" pattern="MM-dd"/></span>
                                    <span class="badge ${g.status == 'IN_PROGRESS' ? 'badge-secondary' : (g.status == 'FULL' ? 'badge-warning' : 'badge-muted')}">
                                        ${g.status == 'IN_PROGRESS' ? '进行中' : (g.status == 'FULL' ? '已满员' : '已结束')}
                                    </span>
                                </div>
                                <div class="hero-actions">
                                    <a class="btn btn-primary" data-magnetic href="${ctx}/goal/detail?id=${g.goal_id}">进入目标</a>
                                    <c:if test="${not empty g.room_id}">
                                        <a class="btn btn-ghost" href="${ctx}/room/detail?id=${g.room_id}">进入专注房间</a>
                                    </c:if>
                                </div>
                            </div>
                        </c:forEach>
                    </section>
                </c:when>
                <c:when test="${not empty sessionScope.loginUser}">
                    <section class="hero">
                        <span class="badge badge-primary" style="width:fit-content;">🌱 还没有进行中的目标</span>
                        <h1 class="mt-10">先定一个<br>能每天打卡的小目标。</h1>
                        <p>和同伴一起坚持：同步专注、共享目标、互相打气。</p>
                        <div class="hero-actions">
                            <a class="btn btn-primary" data-magnetic href="${ctx}/goal/create">发起一个目标</a>
                            <a class="btn btn-ghost" href="${ctx}/goal/list">看看别人的目标</a>
                        </div>
                    </section>
                </c:when>
                <c:otherwise>
                    <section class="hero">
                        <span class="badge badge-primary" style="width:fit-content;">☀️ 今天也有人和你一起</span>
                        <h1 class="mt-10">找一间自习室，<br>把今天想做的事做完。</h1>
                        <p>同步专注 · 共享目标 · 发现动态。安静地陪伴，也可以很热闹。</p>
                        <div class="hero-actions">
                            <a class="btn btn-primary" data-magnetic href="${ctx}/room/list">进入自习室</a>
                            <a class="btn btn-ghost" href="${ctx}/goal/list">看看别人的目标</a>
                        </div>
                    </section>
                </c:otherwise>
            </c:choose>

            <section class="yq-features" aria-label="一起吧的三种陪伴方式">
                <a class="yq-feature" data-reveal style="--i:0" href="${ctx}/goal/list">
                    <span class="yq-feature-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
                            <circle cx="9" cy="8" r="3.1"/>
                            <path d="M3.5 19.2a5.6 5.6 0 0 1 11 0"/>
                            <path d="M16.2 6.2a3 3 0 0 1 0 5.6"/>
                            <path d="M17.6 13.6a5.4 5.4 0 0 1 3.4 5"/>
                        </svg>
                    </span>
                    <b>学习小队</b>
                    <span class="yq-feature-desc">同一个目标的人自动成队，每天打卡，连续天数一起涨。</span>
                    <span class="yq-feature-link">找一支小队 →</span>
                </a>
                <a class="yq-feature" data-reveal style="--i:1" href="${ctx}/room/list">
                    <span class="yq-feature-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M4 20V6.4a1.4 1.4 0 0 1 1.1-1.37l6.6-1.4A1 1 0 0 1 13 4.6V20"/>
                            <path d="M13 20h7"/>
                            <path d="M4 20h4"/>
                            <path d="M9.6 12.2v1.2"/>
                        </svg>
                    </span>
                    <b>同步房间</b>
                    <span class="yq-feature-desc">一起学、一起听、一起看、一起读、一起说、一起坚持，六种房间随时进。</span>
                    <span class="yq-feature-link">挑一间房间 →</span>
                </a>
                <a class="yq-feature" data-reveal style="--i:2" href="${ctx}/space">
                    <span class="yq-feature-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
                            <rect x="3.2" y="3.2" width="17.6" height="17.6" rx="4"/>
                            <circle cx="12" cy="10" r="2.6"/>
                            <path d="M7.8 17.4a4.6 4.6 0 0 1 8.4 0"/>
                        </svg>
                    </span>
                    <b>个人空间</b>
                    <span class="yq-feature-desc">专注统计、每日闭环、留言与相册，都收在你自己的那一页。</span>
                    <span class="yq-feature-link">打开我的空间 →</span>
                </a>
            </section>

            <section class="yq-tagline" data-reveal aria-label="一起吧的一句话">
                <p class="yq-tagline-text">
                    <span class="yq-tagline-line"><span class="w">一个人</span><span class="w">走得快，</span></span>
                    <span class="yq-tagline-line"><span class="w">一群人</span><span class="w">走得远。</span></span>
                </p>
                <p class="yq-tagline-sub">把想做的事写进共享目标，和同伴在同一间房间里同步专注，你不需要很厉害才能开始。</p>
            </section>

            <section>
                <div class="section-head">
                    <div>
                        <h2>🪑 正在等你加入的自习室</h2>
                        <div class="sub">同步进度，安静陪伴，随时可以进来</div>
                    </div>
                    <a class="btn btn-ghost btn-sm" href="${ctx}/room/list">全部自习室 →</a>
                </div>
                <c:choose>
                    <c:when test="${empty rooms}">
                        <div class="card"><div class="empty"><span class="emoji">🫧</span>还没有开放的自习室，去创建第一间吧。</div></div>
                    </c:when>
                    <c:otherwise>
                        <div class="room-grid">
                            <c:forEach var="r" items="${rooms}" end="2">
                                <a class="room-card type-${r.room_type}" href="${ctx}/room/detail?id=${r.room_id}">
                                    <div class="room-card-top">
                                        <div class="flex gap-10">
                                            <span class="room-icon">${r.room_type == 'FOCUS' ? '🎯' : (r.room_type == 'MUSIC' ? '🎧' : (r.room_type == 'VIDEO' ? '🎬' : '📖'))}</span>
                                            <div>
                                                <div class="room-title"><c:out value="${r.title}"/></div>
                                                <div class="muted small">${r.room_type == 'FOCUS' ? '专注自习' : (r.room_type == 'MUSIC' ? '一起听歌' : (r.room_type == 'VIDEO' ? '一起观影' : '一起共读'))}</div>
                                            </div>
                                        </div>
                                        <span class="badge ${r.status == 'IN_PROGRESS' ? 'badge-secondary' : 'badge-muted'}">${r.status == 'IN_PROGRESS' ? '进行中' : '可加入'}</span>
                                    </div>
                                    <div class="room-desc"><c:out value="${r.description}"/></div>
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
                    </c:otherwise>
                </c:choose>
            </section>

            <section>
                <div class="section-head">
                    <div>
                        <h2>✍️ 最新发布</h2>
                        <div class="sub">来自一起坚持的人</div>
                    </div>
                    <a class="btn btn-ghost btn-sm" href="${ctx}/discover">全部动态 →</a>
                </div>
                <c:choose>
                    <c:when test="${empty latestPosts}">
                        <div class="card"><div class="empty"><span class="emoji">📝</span>还没有公开的动态。</div></div>
                    </c:when>
                    <c:otherwise>
                        <div class="flex" style="flex-direction:column;gap:14px;">
                            <c:forEach var="p" items="${latestPosts}" end="2">
                                <div class="note-card ${not empty p.media_url and p.media_type != 'VIDEO' ? 'has-cover' : ''}">
                                    <div class="note-main">
                                        <div class="note-head">
                                            <a class="flex gap-10" href="${ctx}/space?id=${p.user_id}" title="进入 TA 的空间"
                                               style="align-items:center;min-width:0;">
                                                <span class="avatar">${fn:substring(p.author_name, 0, 1)}</span>
                                                <div class="meta">
                                                    <b><c:out value="${p.author_name}"/></b>
                                                    <small><fmt:formatDate value="${p.create_time}" pattern="MM-dd HH:mm"/> · ${empty p.room_title ? '发现' : p.room_title}</small>
                                                </div>
                                            </a>
                                            <span class="badge badge-secondary">已审核</span>
                                        </div>
                                        <a class="note-title" href="${ctx}/discover?action=detail&id=${p.post_id}"><c:out value="${p.title}"/></a>
                                        <div class="note-excerpt"><c:out value="${p.excerpt}"/></div>
                                        <div class="note-foot">
                                            <span>💬 ${p.comment_count}</span>
                                            <a href="${ctx}/discover?action=detail&id=${p.post_id}">阅读全文 →</a>
                                        </div>
                                    </div>
                                    <c:if test="${not empty p.media_url and p.media_type != 'VIDEO'}">
                                        <a class="note-cover" href="${ctx}/discover?action=detail&id=${p.post_id}"
                                           title="查看动态详情">
                                            <img src="${ctx}${p.media_url}" alt="动态封面" loading="lazy">
                                        </a>
                                    </c:if>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </section>
        </main>

        <!-- 侧栏：个人数据 + 热门目标 + 招募 + 快捷入口 -->
        <aside class="rail right">
            <c:choose>
                <c:when test="${not empty sessionScope.loginUser}">
                    <div class="card">
                        <div class="card-title">
                            <h3>⏱️ 我的专注</h3>
                            <a class="link" href="${ctx}/space">统计</a>
                        </div>
                        <div class="hero-stat" style="margin-top:0;">
                            <div class="item"><b class="num">${focusStats.today}</b><span>今日分钟</span></div>
                            <div class="item"><b class="num">${focusStats.continuous}</b><span>连续天数</span></div>
                            <div class="item"><b class="num">${focusStats.total}</b><span>累计分钟</span></div>
                        </div>
                        <c:choose>
                            <c:when test="${not empty activeFocus}">
                                <a class="btn btn-secondary btn-block mt-16" href="${ctx}/room/detail?id=${activeFocus.roomId}">
                                    🎯 正在专注中，回到房间
                                </a>
                            </c:when>
                            <c:otherwise>
                                <a class="btn btn-primary btn-block mt-16" href="${ctx}/room/list">开始一段专注</a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="card">
                        <div class="card-title"><h3>🌿 一起吧</h3></div>
                        <p class="muted small">登录后可以记录专注时长、加入自习室、参与共享目标打卡。</p>
                        <a class="btn btn-primary btn-block mt-16" href="${ctx}/login">登录 / 注册</a>
                    </div>
                </c:otherwise>
            </c:choose>

            <div class="card">
                <div class="card-title">
                    <h3>🎯 热门共享目标</h3>
                    <a class="link" href="${ctx}/goal/list">全部</a>
                </div>
                <c:choose>
                    <c:when test="${empty goals}">
                        <div class="empty" style="padding:16px 4px;"><span class="emoji">🌱</span>还没有共享目标</div>
                    </c:when>
                    <c:otherwise>
                        <div class="list">
                            <c:forEach var="g" items="${goals}" end="4" varStatus="st">
                                <a class="list-item" href="${ctx}/goal/detail?id=${g.goal_id}">
                                    <span class="rank-no ${st.index == 0 ? 'top1' : (st.index == 1 ? 'top2' : (st.index == 2 ? 'top3' : ''))}">${st.index + 1}</span>
                                    <span class="grow">
                                        <b><c:out value="${g.title}"/></b>
                                        <small>${g.member_count}/${g.max_members} 人 · 今日 ${g.today_checkins} 次打卡</small>
                                    </span>
                                </a>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="card tight recruit-card">
                <div class="card-title"><h3>🤝 招募 / 合作</h3></div>
                <p class="small muted">找同桌、组队自习、活动合作都可以放在这里；有想法欢迎通过「意见反馈」告诉我们。</p>
                <a class="link small" href="${ctx}/message?box=feedback">去反馈 →</a>
            </div>

            <div class="card tight">
                <div class="card-title"><h3>⚡ 快捷入口</h3></div>
                <div class="quick-links">
                    <a href="${ctx}/room/create">＋ 创建自习室</a>
                    <a href="${ctx}/goal/create">＋ 发起目标</a>
                    <a href="${ctx}/discover?action=create">✍️ 发动态</a>
                </div>
            </div>
        </aside>
    </div>

    <c:set var="onlineNow" value="${empty applicationScope.onlineCount or applicationScope.onlineCount lt 0 ? 0 : applicationScope.onlineCount}"/>
    <section class="yq-stats" data-reveal aria-label="此刻的一起吧">
        <div class="yq-stat">
            <b class="num" data-count="${onlineNow}" data-online-stat>${onlineNow}</b>
            <span>此刻在线的人</span>
        </div>
        <div class="yq-stat">
            <b class="num" data-count="${fn:length(rooms)}">${fn:length(rooms)}</b>
            <span>开放中的自习室</span>
        </div>
        <div class="yq-stat">
            <b class="num" data-count="${fn:length(goals)}">${fn:length(goals)}</b>
            <span>进行中的共享目标</span>
        </div>
    </section>
</div>

<script>
    (function () {
        var slides = document.querySelectorAll('.hero-goal-slide');
        var nav = document.getElementById('goalNav');
        var indexEl = document.getElementById('goalIndex');
        if (!slides.length || !nav) { return; }
        var current = 0;
        if (slides.length > 1) {
            nav.style.display = '';
            document.getElementById('goalPrev').addEventListener('click', function () { show(current - 1); });
            document.getElementById('goalNext').addEventListener('click', function () { show(current + 1); });
        }
        function show(next) {
            current = (next + slides.length) % slides.length;
            Array.prototype.forEach.call(slides, function (slide, i) {
                if (i === current) { slide.removeAttribute('hidden'); } else { slide.setAttribute('hidden', 'hidden'); }
            });
            if (indexEl) { indexEl.textContent = (current + 1) + '/' + slides.length; }
        }
    })();
</script>

<%@ include file="common/foot.jspf" %>
