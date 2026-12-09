<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="一起吧 · 陪伴式同步共伴平台"/>
<c:set var="activeNav" value="home"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="home-grid">
        <!-- 左栏：我的专注与快捷入口 -->
        <aside class="rail left">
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
                        <c:if test="${freshUser.verifyStatus != 'APPROVED'}">
                            <a class="btn btn-ghost btn-block mt-10" href="${ctx}/verify">完成实名认证 →</a>
                        </c:if>
                    </div>

                    <div class="card tight">
                        <div class="card-title">
                            <h3>🪑 我的自习室</h3>
                            <a class="link" href="${ctx}/room/list">全部</a>
                        </div>
                        <c:choose>
                            <c:when test="${empty myRooms}">
                                <div class="empty" style="padding:18px 6px;">
                                    <span class="emoji">🫧</span>
                                    还没有加入自习室<br>
                                    <a class="link" href="${ctx}/room/list">去找一间 →</a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="list">
                                    <c:forEach var="r" items="${myRooms}" end="4">
                                        <a class="list-item" href="${ctx}/room/detail?id=${r.room_id}">
                                            <span class="rank-no">${r.room_type == 'FOCUS' ? '🎯' : (r.room_type == 'MUSIC' ? '🎧' : (r.room_type == 'VIDEO' ? '🎬' : '📖'))}</span>
                                            <span class="grow">
                                                <b><c:out value="${r.title}"/></b>
                                                <small>${r.member_count} 人 · ${r.status == 'IN_PROGRESS' ? '进行中' : (r.status == 'APPROVED' ? '已通过' : (r.status == 'PENDING' ? '待审核' : '已结束'))}</small>
                                            </span>
                                        </a>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="card tight">
                        <div class="card-title"><h3>⚡ 快捷入口</h3></div>
                        <div class="flex" style="flex-direction:column;gap:8px;">
                            <a class="btn btn-ghost btn-block" href="${ctx}/room/create">＋ 创建自习室</a>
                            <a class="btn btn-ghost btn-block" href="${ctx}/goal/create">＋ 发起共享目标</a>
                            <a class="btn btn-ghost btn-block" href="${ctx}/discover?action=create">✍️ 去发布动态</a>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="card">
                        <div class="card-title"><h3>🌿 一起吧</h3></div>
                        <p class="muted small">登录后可以记录专注时长、加入自习室、参与共享目标打卡。</p>
                        <a class="btn btn-primary btn-block mt-16" href="${ctx}/login">登录 / 注册</a>
                    </div>
                    <div class="card tight">
                        <div class="card-title"><h3>💡 今日提示</h3></div>
                        <p class="muted small">先挑一间自习室坐下，25 分钟后再决定要不要继续。开始比坚持更容易。</p>
                    </div>
                </c:otherwise>
            </c:choose>
        </aside>

        <!-- 中栏：主内容 -->
        <main class="main-col">
            <section class="hero">
                <span class="badge badge-primary" style="width:fit-content;">☀️ 今天也有人和你一起</span>
                <h1 class="mt-10">找一间自习室，<br>把今天想做的事做完。</h1>
                <p>同步专注 · 共享目标 · 发现动态。安静地陪伴，也可以很热闹。</p>
                <div class="hero-actions">
                    <a class="btn btn-primary" href="${ctx}/room/list">进入自习室</a>
                    <a class="btn btn-ghost" href="${ctx}/goal/list">看看别人的目标</a>
                </div>
                <div class="hero-stat">
                    <div class="item"><b class="num">${applicationScope.onlineCount == null ? 0 : applicationScope.onlineCount}</b><span>此刻在线</span></div>
                    <div class="item"><b class="num">${fn:length(rooms)}</b><span>开放自习室</span></div>
                    <div class="item"><b class="num">${fn:length(goals)}</b><span>进行中目标</span></div>
                </div>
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
                            <c:forEach var="r" items="${rooms}" end="3">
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
                                <a class="note-card" href="${ctx}/discover?action=detail&id=${p.post_id}">
                                    <div class="note-head">
                                        <span class="avatar">${fn:substring(p.author_name, 0, 1)}</span>
                                        <div class="meta">
                                            <b><c:out value="${p.author_name}"/></b>
                                            <small><fmt:formatDate value="${p.create_time}" pattern="MM-dd HH:mm"/> · ${empty p.room_title ? '发现' : p.room_title}</small>
                                        </div>
                                        <span class="badge badge-secondary">已审核</span>
                                    </div>
                                    <div class="note-title"><c:out value="${p.title}"/></div>
                                    <div class="note-excerpt"><c:out value="${p.excerpt}"/></div>
                                    <div class="note-foot">
                                        <span>💬 ${p.comment_count}</span>
                                        <span>阅读全文 →</span>
                                    </div>
                                </a>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </section>
        </main>

        <!-- 右栏：目标与提示 -->
        <aside class="rail right">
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

            <div class="card tight">
                <div class="card-title"><h3>🌤️ 温馨提示</h3></div>
                <p class="small muted">
                    专注 25 分钟就起身活动一下；<br>
                    打卡断了也别自责，明天继续就好；<br>
                    遇到不舒服的内容，欢迎举报。
                </p>
                <div class="divider"></div>
                <div class="flex between small muted">
                    <span>在线伙伴</span>
                    <span class="num">${applicationScope.onlineCount == null ? 0 : applicationScope.onlineCount} 人</span>
                </div>
            </div>

            <div class="card tight">
                <div class="card-title"><h3>📌 平台规则</h3></div>
                <p class="small muted">
                    房间与动态发布后需审核；<br>
                    发布内容需完成实名认证；<br>
                    同一时间只能进行一段专注。
                </p>
            </div>
        </aside>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
