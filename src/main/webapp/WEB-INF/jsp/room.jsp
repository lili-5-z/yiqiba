<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="${room.title} · 一起吧"/>
<c:set var="pageTheme" value="tableware"/>
<c:set var="pageBg" value="rooms"/>
<c:set var="activeNav" value="rooms"/>
<c:set var="isOwner" value="${not empty sessionScope.loginUser && room.owner_id == sessionScope.loginUser.userId}"/>
<c:set var="isJoined" value="${isOwner || (not empty sessionScope.loginUser && room.joined == 1)}"/>
<c:set var="isAdmin" value="${not empty sessionScope.loginUser && sessionScope.loginUser.role == 'ADMIN'}"/>
<%@ include file="common/header.jspf" %>

<div class="page room-page" data-room-id="${room.room_id}">
    <c:if test="${room.status == 'REJECTED' && not empty room.reject_reason}">
        <div class="flash err">驳回理由：<c:out value="${room.reject_reason}"/></div>
    </c:if>
    <c:if test="${isOwner && (room.status == 'REJECTED' || room.status == 'PENDING')}">
        <div class="flash">
            房间${room.status == 'PENDING' ? '正在审核中' : '已被驳回'}，审核通过后其他用户才能加入。
            <a class="link" href="${ctx}/room/edit?id=${room.room_id}">${room.status == 'REJECTED' ? '编辑并重新提交' : '修改后重新提交'}</a>
        </div>
    </c:if>
    <c:if test="${isOwner}">
        <div class="room-owner-bar">
            <span class="room-owner-label">👑 这间房由你创建，可以随时修改信息或删除房间</span>
            <div class="room-owner-actions">
                <a class="btn btn-ghost btn-sm" href="${ctx}/room/edit?id=${room.room_id}">✎ 修改房间信息</a>
                <form method="post" action="${ctx}/room/delete" data-confirm="确定删除这个房间吗？成员、聊天、书架、歌单等数据会一并清除，且不可恢复。">
                    <input type="hidden" name="roomId" value="${room.room_id}">
                    <button class="btn btn-danger btn-sm" type="submit">删除房间</button>
                </form>
            </div>
        </div>
    </c:if>
    <c:choose>
        <%-- ==================== 专注自习房 ==================== --%>
        <c:when test="${room.room_type == 'FOCUS'}">
            <div class="focus-layout">
                <aside class="focus-rail">
                    <div class="card tight">
                        <div class="flex gap-10 mb-10" style="align-items:flex-start;">
                            <span class="room-icon" style="width:44px;height:44px;font-size:22px;">🎯</span>
                            <div style="min-width:0;">
                                <h2 style="font-size:17px;"><c:out value="${room.title}"/></h2>
                                <small class="muted"><a class="name-link" href="${ctx}/space?id=${room.owner_id}" title="进入 TA 的空间"><c:out value="${room.owner_name}"/></a> 的房间</small>
                            </div>
                        </div>
                        <div class="flex gap-6 wrap mb-10">
                            <span class="badge badge-primary">专注自习</span>
                            <c:choose>
                                <c:when test="${room.status == 'IN_PROGRESS'}"><span class="badge badge-secondary">进行中</span></c:when>
                                <c:when test="${room.status == 'APPROVED'}"><span class="badge badge-accent">待开始</span></c:when>
                                <c:when test="${room.status == 'PENDING'}"><span class="badge badge-warning">审核中</span></c:when>
                                <c:when test="${room.status == 'REJECTED'}"><span class="badge badge-danger">已驳回</span></c:when>
                                <c:otherwise><span class="badge badge-muted">已结束</span></c:otherwise>
                            </c:choose>
                        </div>
                        <p class="small muted"><c:out value="${room.description}"/></p>
                        <div class="hint mt-10">
                            <fmt:formatDate value="${room.start_time}" pattern="MM-dd HH:mm"/> 至
                            <fmt:formatDate value="${room.end_time}" pattern="MM-dd HH:mm"/>
                        </div>
                    </div>

                    <div class="card tight members-card">
                        <div class="card-title">
                            <h3>👥 房间成员</h3>
                            <span class="room-member-stats">
                                <span class="live-online" data-online-room="${room.room_id}"><i class="dot"></i><span data-online-text>-- 人在线</span></span>
                                <span class="badge badge-muted num">${room.member_count}/${room.max_members}</span>
                            </span>
                        </div>
                        <c:choose>
                            <c:when test="${empty members}">
                                <div class="empty" style="padding:14px 4px;"><span class="emoji">🫧</span>还没有成员</div>
                            </c:when>
                            <c:otherwise>
                                <div class="member-list-scroll">
                                    <c:forEach var="m" items="${members}">
                                        <a class="member-row" href="${ctx}/space?id=${m.user_id}" title="进入 TA 的空间">
                                            <span class="avatar" style="width:30px;height:30px;font-size:12px;">${fn:substring(m.nickname, 0, 1)}</span>
                                            <span class="grow">
                                                <b><c:out value="${m.nickname}"/></b>
                                                <small>
                                                    <c:choose>
                                                        <c:when test="${m.user_id == room.owner_id}">房主</c:when>
                                                        <c:otherwise><fmt:formatDate value="${m.join_time}" pattern="MM-dd"/> 加入</c:otherwise>
                                                    </c:choose>
                                                </small>
                                            </span>
                                        </a>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="card tight">
                        <div class="card-title"><h3>⏱️ 今日专注</h3></div>
                        <div class="focus-stats">
                            <div><b class="num">${empty focusToday ? 0 : focusToday.rounds}</b><small>轮</small></div>
                            <div><b class="num">${empty focusToday ? 0 : focusToday.minutes}</b><small>分钟</small></div>
                        </div>
                        <p class="hint mt-10">每完成一轮就累加到分钟数（提前结束按实际时长记），每天 00:00 清零。</p>
                    </div>
                </aside>

                <main class="focus-main">
                    <div class="card focus-center">
                        <div class="focus-tabs">
                            <button class="tab-btn active" type="button" data-focus-tab="board">🖍️ 共享白板</button>
                            <button class="tab-btn" type="button" data-focus-tab="chat">💬 房间聊天</button>
                            <span class="grow"></span>
                            <span class="badge badge-muted">${room.member_count} 人在房间</span>
                        </div>

                        <div class="focus-panel active" data-focus-panel="board">
                            <div class="wb-toolbar">
                                <span class="wb-colors">
                                    <button type="button" class="wb-color active" data-color="#2B2A27" style="--c:#2B2A27;"></button>
                                    <button type="button" class="wb-color" data-color="#D9534F" style="--c:#D9534F;"></button>
                                    <button type="button" class="wb-color" data-color="#C98A16" style="--c:#C98A16;"></button>
                                    <button type="button" class="wb-color" data-color="#4A9D7C" style="--c:#4A9D7C;"></button>
                                    <button type="button" class="wb-color" data-color="#5B7CFA" style="--c:#5B7CFA;"></button>
                                </span>
                                <span class="wb-widths">
                                    <button type="button" class="wb-width active" data-width="2">细</button>
                                    <button type="button" class="wb-width" data-width="5">中</button>
                                    <button type="button" class="wb-width" data-width="9">粗</button>
                                </span>
                                <span class="grow"></span>
                                <button class="btn btn-ghost btn-sm" type="button" id="wbClearBtn">🧽 清空白板</button>
                            </div>
                            <div class="wb-canvas-wrap" id="wbWrap">
                                <canvas id="wbCanvas"></canvas>
                            </div>
                            <p class="hint">白板内容会同步给房间内所有人，可用于一起写解题思路、列计划。</p>
                        </div>

                        <div class="focus-panel" data-focus-panel="chat">
                            <div class="room-chat" data-room-chat data-room="${room.room_id}">
                                <div class="room-chat-list" data-room-chat-list></div>
                                <form class="room-chat-form composer" data-room-chat-form
                                      method="post" action="${ctx}/room/chat/send"
                                      enctype="multipart/form-data" data-composer>
                                    <input type="hidden" name="roomId" value="${room.room_id}">
                                    <textarea class="input" name="content" maxlength="500" rows="2" data-room-chat-input
                                              data-composer-input placeholder="和房间里的人说点什么…可发图片、文件或语音"></textarea>
                                    <div class="composer-preview" data-composer-preview hidden></div>
                                    <div class="composer-bar">
                                        <div class="composer-tools">
                                            <button class="composer-tool" type="button" data-composer-emoji>😊 表情</button>
                                            <label class="composer-tool">🖼 图片
                                                <input type="file" name="image"
                                                       accept="image/jpeg,image/png,image/gif,image/webp"
                                                       data-composer-image hidden>
                                            </label>
                                            <label class="composer-tool">📎 文件
                                                <input type="file" name="attachment" data-composer-file hidden>
                                            </label>
                                            <button class="composer-tool" type="button" data-composer-voice>🎙️ 语音</button>
                                        </div>
                                        <button class="btn btn-primary btn-sm" type="submit">发送</button>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>
                </main>

                <aside class="focus-rail right">
                    <div class="card side-switch-card">
                        <div class="side-tabs">
                            <button type="button" class="side-tab active" data-side-tab="pomo">🍅 番茄钟</button>
                            <button type="button" class="side-tab" data-side-tab="locker">🗄️ 储物柜</button>
                        </div>

                        <div class="side-panel active" data-side-panel="pomo">
                            <div class="pomo-ring">
                                <div class="pomo-time num" id="pomoClock">25:00</div>
                                <small class="muted">番茄钟 · 本轮 <span id="pomoPlanText">25</span> 分钟</small>
                            </div>
                            <div class="pomo-plan">
                                <label for="pomoMinutes">本轮时长</label>
                                <div class="pomo-plan-row">
                                    <input class="input pomo-plan-input" id="pomoMinutes" type="number"
                                           min="1" max="180" step="1" value="25" inputmode="numeric"
                                           aria-label="本轮专注分钟数">
                                    <select class="input pomo-plan-select" id="pomoPreset" aria-label="常用时长">
                                        <option value="15">15 分钟</option>
                                        <option value="25">25 分钟</option>
                                        <option value="45">45 分钟</option>
                                        <option value="60">60 分钟</option>
                                        <option value="">自定义</option>
                                    </select>
                                </div>
                            </div>
                            <div class="pomo-actions">
                                <button class="btn btn-primary btn-sm" type="button" id="pomoStartBtn">开始专注</button>
                                <button class="btn btn-ghost btn-sm" type="button" id="pomoPauseBtn" disabled>暂停</button>
                                <button class="btn btn-danger btn-sm" type="button" id="pomoEndBtn" disabled>结束</button>
                            </div>
                            <p class="hint text-center">${not empty activeFocus && activeFocus.roomId != room.room_id ? '你正在另一间房专注，先结束那边的专注吧。' : '每轮时长可自定义（1-180 分钟），结束后自动累加到今日专注。'}</p>
                        </div>

                        <div class="side-panel" data-side-panel="locker">
                            <c:if test="${not empty sessionScope.loginUser}">
                                <form class="locker-upload" method="post" action="${ctx}/room/locker/upload" enctype="multipart/form-data">
                                    <input type="hidden" name="roomId" value="${room.room_id}">
                                    <input class="locker-file" type="file" name="file" required>
                                    <button class="btn btn-primary btn-sm" type="submit">⬆ 上传文件</button>
                                    <span class="hint">支持文档、图片、压缩包、音视频，单个不超过 20MB</span>
                                </form>
                            </c:if>
                            <c:choose>
                                <c:when test="${empty lockerFiles}">
                                    <div class="empty" style="padding:24px 4px;">
                                        <span class="emoji">🗄️</span>储物柜还是空的
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="locker-list">
                                        <c:forEach var="f" items="${lockerFiles}">
                                            <div class="locker-item">
                                                <a class="locker-name" href="${ctx}/room/locker/download?id=${f.file_id}" title="下载">
                                                    📎 <c:out value="${f.original_name}"/>
                                                </a>
                                                <div class="locker-meta">
                                                    <span>
                                                        <c:choose>
                                                            <c:when test="${f.file_size >= 1048576}">
                                                                <fmt:formatNumber value="${f.file_size / 1048576}" maxFractionDigits="1"/> MB
                                                            </c:when>
                                                            <c:otherwise>
                                                                <fmt:formatNumber value="${f.file_size / 1024}" maxFractionDigits="0"/> KB
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                    <span><a class="name-link" href="${ctx}/space?id=${f.user_id}" title="进入 TA 的空间"><c:out value="${f.nickname}"/></a></span>
                                                    <span><fmt:formatDate value="${f.create_time}" pattern="MM-dd HH:mm"/></span>
                                                    <span>⬇ ${f.download_count}</span>
                                                </div>
                                                <div class="locker-actions">
                                                    <a class="link" href="${ctx}/room/locker/download?id=${f.file_id}">下载</a>
                                                    <c:if test="${f.user_id == sessionScope.loginUser.userId || isOwner}">
                                                        <form method="post" action="${ctx}/room/locker/delete"
                                                              onsubmit="return confirm('确定删除该文件吗？');" style="margin:0;">
                                                            <input type="hidden" name="id" value="${f.file_id}">
                                                            <input type="hidden" name="roomId" value="${room.room_id}">
                                                            <button class="link-btn" type="submit">删除</button>
                                                        </form>
                                                    </c:if>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <div class="card tight">
                        <div class="form-actions" style="flex-direction:column;align-items:stretch;">
                            <c:choose>
                                <c:when test="${empty sessionScope.loginUser}">
                                    <a class="btn btn-primary" href="${ctx}/login">登录后加入</a>
                                </c:when>
                                <c:when test="${isOwner}">
                                    <c:if test="${room.status == 'APPROVED'}">
                                        <button class="btn btn-secondary" id="roomStartBtn">开始房间</button>
                                    </c:if>
                                    <c:if test="${room.status == 'IN_PROGRESS'}">
                                        <button class="btn btn-danger" id="roomEndBtn">结束房间</button>
                                    </c:if>
                                </c:when>
                                <c:when test="${isJoined}">
                                    <button class="btn btn-ghost" id="leaveBtn">退出房间</button>
                                </c:when>
                                <c:when test="${room.status == 'APPROVED' || room.status == 'IN_PROGRESS'}">
                                    <button class="btn btn-primary" id="joinBtn">加入房间</button>
                                </c:when>
                            </c:choose>
                            <c:if test="${not empty sessionScope.loginUser && !isOwner}">
                                <button class="btn btn-ghost btn-sm" id="reportBtn">举报房间</button>
                            </c:if>
                        </div>
                    </div>
                </aside>
            </div>
        </c:when>

        <%-- ==================== 一起说话（语音房） ==================== --%>
        <c:when test="${room.room_type == 'VOICE'}">
            <div class="voice-layout">
                <main class="main-col">
                    <div class="detail-hero voice-hero">
                        <div class="topic">
                            <span class="room-icon" style="width:54px;height:54px;font-size:26px;">🎙️</span>
                            <div class="grow">
                                <div class="flex gap-6 wrap mb-10">
                                    <span class="badge badge-primary">一起说话</span>
                                    <c:choose>
                                        <c:when test="${room.status == 'IN_PROGRESS'}"><span class="badge badge-secondary">进行中</span></c:when>
                                        <c:when test="${room.status == 'APPROVED'}"><span class="badge badge-accent">待开始</span></c:when>
                                        <c:when test="${room.status == 'PENDING'}"><span class="badge badge-warning">审核中</span></c:when>
                                        <c:when test="${room.status == 'REJECTED'}"><span class="badge badge-danger">已驳回</span></c:when>
                                        <c:otherwise><span class="badge badge-muted">已结束</span></c:otherwise>
                                    </c:choose>
                                    <c:if test="${isOwner}"><span class="badge badge-warning">我是房主</span></c:if>
                                </div>
                                <h1><c:out value="${room.title}"/></h1>
                                <div class="desc"><c:out value="${room.description}"/></div>
                            </div>
                        </div>
                        <div class="meta-grid">
                            <div class="meta-box"><small>房主</small><b><a class="name-link" href="${ctx}/space?id=${room.owner_id}" title="进入 TA 的空间"><c:out value="${room.owner_name}"/></a></b></div>
                            <div class="meta-box"><small>成员</small><b class="num">${room.member_count}/${room.max_members}</b></div>
                            <div class="meta-box"><small>开始时间</small><b><fmt:formatDate value="${room.start_time}" pattern="MM-dd HH:mm"/></b></div>
                            <div class="meta-box"><small>结束时间</small><b><fmt:formatDate value="${room.end_time}" pattern="MM-dd HH:mm"/></b></div>
                        </div>
                        </div>
                    </div>

                    <div class="card">
                        <div class="card-title">
                            <h3>🎙️ 语音交流</h3>
                            <span class="hint">点击「录语音」发送一段语音消息，房间里的人都能听到</span>
                        </div>
                        <div class="room-chat" data-room-chat data-room="${room.room_id}">
                            <div class="room-chat-list" data-room-chat-list></div>
                            <form class="room-chat-form composer" data-room-chat-form
                                  method="post" action="${ctx}/room/chat/send"
                                  enctype="multipart/form-data" data-composer>
                                <input type="hidden" name="roomId" value="${room.room_id}">
                                <textarea class="input" name="content" maxlength="500" rows="2" data-room-chat-input
                                          data-composer-input placeholder="先打个招呼，或发图片、文件、语音…"></textarea>
                                <div class="composer-preview" data-composer-preview hidden></div>
                                <div class="composer-bar">
                                    <div class="composer-tools">
                                        <button class="composer-tool" type="button" data-composer-emoji>😊 表情</button>
                                        <label class="composer-tool">🖼 图片
                                            <input type="file" name="image"
                                                   accept="image/jpeg,image/png,image/gif,image/webp"
                                                   data-composer-image hidden>
                                        </label>
                                        <label class="composer-tool">📎 文件
                                            <input type="file" name="attachment" data-composer-file hidden>
                                        </label>
                                        <button class="composer-tool" type="button" data-composer-voice>🎙️ 语音</button>
                                    </div>
                                    <button class="btn btn-primary btn-sm" type="submit">发送</button>
                                </div>
                            </form>
                        </div>
                    </div>

                    <div class="form-actions mt-24">
                        <c:choose>
                            <c:when test="${empty sessionScope.loginUser}">
                                <a class="btn btn-primary" href="${ctx}/login">登录后加入</a>
                            </c:when>
                            <c:when test="${isOwner}">
                                <c:if test="${room.status == 'APPROVED'}">
                                    <button class="btn btn-secondary" id="roomStartBtn">开始房间</button>
                                </c:if>
                                <c:if test="${room.status == 'IN_PROGRESS'}">
                                    <button class="btn btn-danger" id="roomEndBtn">结束房间</button>
                                </c:if>
                            </c:when>
                            <c:when test="${isJoined}">
                                <button class="btn btn-ghost" id="leaveBtn">退出房间</button>
                            </c:when>
                            <c:when test="${room.status == 'APPROVED' || room.status == 'IN_PROGRESS'}">
                                <button class="btn btn-primary" id="joinBtn">加入房间</button>
                            </c:when>
                        </c:choose>
                        <c:if test="${not empty sessionScope.loginUser && !isOwner}">
                            <button class="btn btn-ghost btn-sm" id="reportBtn">举报房间</button>
                        </c:if>
                    </div>
                </main>

                <aside class="rail">
                    <div class="card">
                        <div class="card-title">
                            <h3>👥 房间成员</h3>
                            <span class="room-member-stats">
                                <span class="live-online" data-online-room="${room.room_id}"><i class="dot"></i><span data-online-text>-- 人在线</span></span>
                                <span class="badge badge-muted num">${room.member_count}/${room.max_members}</span>
                            </span>
                        </div>
                        <c:choose>
                            <c:when test="${empty members}">
                                <div class="empty" style="padding:16px 4px;"><span class="emoji">🫧</span>还没有成员</div>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="m" items="${members}">
                                    <a class="member-row" href="${ctx}/space?id=${m.user_id}" title="进入 TA 的空间">
                                        <span class="avatar" style="width:32px;height:32px;font-size:13px;">${fn:substring(m.nickname, 0, 1)}</span>
                                        <span class="grow">
                                            <b><c:out value="${m.nickname}"/></b>
                                            <small>
                                                <c:choose>
                                                    <c:when test="${m.user_id == room.owner_id}">房主</c:when>
                                                    <c:otherwise><fmt:formatDate value="${m.join_time}" pattern="MM-dd"/> 加入</c:otherwise>
                                                </c:choose>
                                            </small>
                                        </span>
                                    </a>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </aside>
            </div>
        </c:when>

        <%-- ==================== 共读：书架 + 阅读器 两层界面 ==================== --%>
        <c:when test="${room.room_type == 'READ'}">
            <div class="theater-mode read-mode" id="theaterMode">
                <%-- 顶部信息条：与媒体房同款，可展开房间信息 --%>
                <div class="theater-top" id="theaterTop">
                    <div class="tt-line">
                        <button class="tt-toggle" type="button" id="theaterToggle" title="展开/收起房间信息">⌄</button>
                        <span class="tt-icon">📖</span>
                        <b class="tt-title"><c:out value="${room.title}"/></b>
                        <span class="badge badge-secondary">${room.status == 'IN_PROGRESS' ? '进行中' : (room.status == 'APPROVED' ? '已发布' : room.status)}</span>
                        <span class="tt-owner"><a class="name-link" href="${ctx}/space?id=${room.owner_id}" title="进入 TA 的空间"><c:out value="${room.owner_name}"/></a> 的房间</span>
                        <span class="tt-dots" title="${room.member_count} 位成员">
                            <c:forEach var="m" items="${members}" begin="0" end="7">
                                <a class="tt-dot" href="${ctx}/space?id=${m.user_id}" title="进入 ${fn:escapeXml(m.nickname)} 的空间">${fn:substring(m.nickname, 0, 1)}</a>
                            </c:forEach>
                        </span>
                        <span class="tt-spacer"></span>
                        <span class="tt-actions">
                            <c:choose>
                                <c:when test="${empty sessionScope.loginUser}">
                                    <a class="btn btn-primary btn-sm" href="${ctx}/login">登录后加入</a>
                                </c:when>
                                <c:when test="${isOwner}">
                                    <c:if test="${room.status == 'APPROVED'}"><button class="btn btn-secondary btn-sm" id="roomStartBtn">开始房间</button></c:if>
                                    <c:if test="${room.status == 'IN_PROGRESS'}"><button class="btn btn-danger btn-sm" id="roomEndBtn">结束房间</button></c:if>
                                </c:when>
                                <c:when test="${isJoined}"><button class="btn btn-ghost btn-sm" id="leaveBtn">退出房间</button></c:when>
                                <c:when test="${room.status == 'APPROVED' || room.status == 'IN_PROGRESS'}"><button class="btn btn-primary btn-sm" id="joinBtn">加入房间</button></c:when>
                            </c:choose>
                            <button class="btn btn-ghost btn-sm" type="button" id="micToggle" title="只广播状态，语音请另开微信群/QQ">🎤 关</button>
                            <c:if test="${not empty sessionScope.loginUser && !isOwner}">
                                <button class="btn btn-ghost btn-sm" id="reportBtn">举报</button>
                            </c:if>
                        </span>
                    </div>
                    <c:if test="${not empty room.reject_reason}">
                        <div class="form-error mt-10"><c:out value="${room.reject_reason}"/></div>
                    </c:if>
                    <div class="tt-extra">
                        <div class="tt-extra-grid">
                            <div>
                                <div class="tt-sub">房间简介</div>
                                <p class="small muted"><c:out value="${room.description}"/></p>
                                <div class="tt-sub mt-10">房间说明</div>
                                <p class="small muted">创建于 <fmt:formatDate value="${room.create_time}" pattern="yyyy-MM-dd HH:mm"/> · ${room.member_count}/${room.max_members} 人 · <fmt:formatDate value="${room.start_time}" pattern="MM-dd HH:mm"/> 至 <fmt:formatDate value="${room.end_time}" pattern="MM-dd HH:mm"/></p>
                            </div>
                            <div>
                                <div class="tt-sub">房间成员</div>
                                <div class="tt-member-list">
                                    <c:forEach var="m" items="${members}">
                                        <a class="member-row" href="${ctx}/space?id=${m.user_id}" title="进入 TA 的空间">
                                            <span class="avatar" style="width:26px;height:26px;font-size:11px;">${fn:substring(m.nickname, 0, 1)}</span>
                                            <span class="grow"><b><c:out value="${m.nickname}"/></b>
                                                <small><c:choose><c:when test="${m.user_id == room.owner_id}">房主</c:when><c:otherwise><fmt:formatDate value="${m.join_time}" pattern="MM-dd"/> 加入</c:otherwise></c:choose></small>
                                            </span>
                                        </a>
                                    </c:forEach>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="theater-stage">
                    <%-- 第一层：书架（书墙 + 标签筛选 + 上传） --%>
                    <section class="bookshelf" id="bookshelf">
                        <div class="shelf-head">
                            <h3>📚 书架</h3>
                            <div class="shelf-tags" id="shelfTags"></div>
                            <span class="tt-spacer"></span>
                            <c:if test="${not empty sessionScope.loginUser}">
                                <button class="btn btn-primary btn-sm" type="button" id="bookAddBtn"
                                        title="上传 PDF/TXT 或填外部直链；房主直接上架，成员上传后经房主审核通过即全员可见">＋ 添加书籍</button>
                            </c:if>
                        </div>
                        <div class="book-wall" id="bookWall">
                            <div class="hint">正在加载书架…</div>
                        </div>
                        <p class="hint shelf-tip">默认自由阅读：各读各的，停在各自上次的位置。房主点「🔗 同步阅读」后全员对齐页码，可随时「离开同步」，不会被硬拽。成员也能上传书籍，房主审核通过后全员可见。</p>
                    </section>

                    <%-- 第二层：阅读器 --%>
                    <section class="reader hidden" id="readerView">
                        <div class="reader-head">
                            <button class="btn btn-ghost btn-sm" type="button" id="backShelfBtn">← 返回书架</button>
                            <b id="readerTitle" class="reader-title">《…》</b>
                            <span class="badge badge-muted" id="readerKindBadge">PDF</span>
                            <span class="tt-spacer"></span>
                            <span class="badge badge-muted hidden" id="readSyncBadge"></span>
                            <button class="btn btn-ghost btn-sm hidden" type="button" id="readLeaveBtn" title="暂时不跟随带读，不会被硬拽">🚪 离开同步</button>
                            <button class="btn btn-secondary btn-sm hidden" type="button" id="readSyncBtn" title="开启后全员对齐页码，可移交替读">🔗 同步阅读：关</button>
                            <button class="btn btn-ghost btn-sm" type="button" id="readerFullBtn" title="全屏沉浸阅读，再点一次或按 Esc 退出">⛶ 全屏</button>
                        </div>
                        <div class="reader-body">
                            <div class="reader-main">
                                <div id="mediaBox" class="reader-media">
                                    <div class="sync-stage reader-stage" id="readerStage">
                                        <div class="reader-empty" id="readerEmpty">从书架选一本书开始阅读</div>
                                        <canvas id="pdfCanvas" class="hidden"></canvas>
                                        <div id="txtBody" class="txt-body hidden"></div>
                                    </div>
                                    <div class="dm-layer" id="dmLayer"></div>
                                </div>
                                <div class="reader-foot">
                                    <button class="btn btn-ghost btn-sm" type="button" id="pagePrev">← 上一页</button>
                                    <span class="num" id="pageInfo">P1/1</span>
                                    <button class="btn btn-ghost btn-sm" type="button" id="pageNext">下一页 →</button>
                                    <span class="tt-spacer"></span>
                                    <span class="hint" id="readerHint">自由阅读中，进度只保存在你自己这边。</span>
                                </div>

                                <%-- 弹幕条：与媒体房同款，stage 用 readerStage --%>
                                <div class="danmaku-bar" id="danmakuBar">
                                    <input class="input dm-input" id="danmakuInput" maxlength="100"
                                           placeholder="${not empty sessionScope.loginUser ? '和同伴聊聊这一段…' : '登录后才能发弹幕'}">
                                    <button class="btn btn-primary btn-sm" type="button" id="danmakuSend">发送</button>
                                    <span class="dm-quick">
                                        <button type="button" class="dm-quick-btn" data-text="+1">+1</button>
                                        <button type="button" class="dm-quick-btn" data-text="🔥">🔥</button>
                                        <button type="button" class="dm-quick-btn" data-text="📖">📖</button>
                                        <button type="button" class="dm-quick-btn" data-text="❤️">❤️</button>
                                        <button type="button" class="dm-quick-btn" data-text="😂">😂</button>
                                    </span>
                                    <button class="btn btn-ghost btn-sm" type="button" id="danmakuToggle">💬 记录</button>
                                    <button class="btn btn-ghost btn-sm" type="button" id="danmakuSwitch" title="开关画面上的弹幕">弹幕：开</button>
                                </div>
                                <div class="danmaku-list hidden" id="danmakuList"></div>
                            </div>

                            <aside class="reader-side">
                                <div class="card tight">
                                    <div class="card-title"><h3>📝 我的笔记</h3></div>
                                    <textarea class="input notes-area" id="myNotes" placeholder="写点读书笔记，只保存在你自己的浏览器里，不会共享"></textarea>
                                </div>
                                <div class="card tight">
                                    <div class="card-title">
                                        <h3>📊 成员阅读进度</h3>
                                        <button class="btn btn-ghost btn-sm" type="button" id="progressRefresh">刷新</button>
                                    </div>
                                    <div id="memberProgress" class="member-progress"><div class="hint">打开一本书后显示</div></div>
                                </div>
                            </aside>
                        </div>
                    </section>
                </div>
            </div>

            <%-- 添加书籍小模态 --%>
            <div class="modal-mask hidden" id="bookModal">
                <div class="modal-box">
                    <div class="card-title"><h3>＋ 添加书籍</h3></div>
                    <form id="bookForm">
                        <div class="field">
                            <label>书名 *</label>
                            <input class="input" id="bookTitle" maxlength="100" placeholder="例如：乡土中国" required>
                        </div>
                        <div class="field">
                            <label>作者（选填）</label>
                            <input class="input" id="bookAuthor" maxlength="100" placeholder="例如：费孝通">
                        </div>
                        <div class="field">
                            <label>标签（选填，逗号分隔）</label>
                            <input class="input" id="bookTags" maxlength="200" placeholder="例如：论文,社会学,已读完">
                        </div>
                        <div class="field">
                            <label>上传文件（PDF / TXT / MD，20MB 内）或填外部直链，二选一</label>
                            <input type="file" id="bookFile" accept=".pdf,.txt,.md">
                            <input class="input mt-10" id="bookUrl" maxlength="300" placeholder="或外部直链 https://…/book.pdf">
                        </div>
                        <div class="form-actions">
                            <button class="btn btn-ghost" type="button" id="bookCancel">取消</button>
                            <button class="btn btn-primary" type="submit">上架</button>
                        </div>
                    </form>
                </div>
            </div>
        </c:when>

        <%-- ==================== 听歌 / 观影 ==================== --%>
        <c:otherwise>
            <div class="theater-mode" id="theaterMode">
                <%-- 顶部信息条：默认收起，只留一行；点箭头展开房间信息 --%>
                <div class="theater-top" id="theaterTop">
                    <div class="tt-line">
                        <button class="tt-toggle" type="button" id="theaterToggle" title="展开/收起房间信息">⌄</button>
                        <span class="tt-icon">${room.room_type == 'MUSIC' ? '🎧' : (room.room_type == 'VIDEO' ? '🎬' : '📖')}</span>
                        <b class="tt-title"><c:out value="${room.title}"/></b>
                        <span class="badge badge-secondary">${room.status == 'IN_PROGRESS' ? '进行中' : (room.status == 'APPROVED' ? '已发布' : room.status)}</span>
                        <span class="tt-owner"><a class="name-link" href="${ctx}/space?id=${room.owner_id}" title="进入 TA 的空间"><c:out value="${room.owner_name}"/></a> 的房间</span>
                        <span class="tt-dots" title="${room.member_count} 位成员">
                            <c:forEach var="m" items="${members}" begin="0" end="7">
                                <a class="tt-dot" href="${ctx}/space?id=${m.user_id}" title="进入 ${fn:escapeXml(m.nickname)} 的空间">${fn:substring(m.nickname, 0, 1)}</a>
                            </c:forEach>
                        </span>
                        <span class="tt-spacer"></span>
                        <span class="tt-actions">
                            <c:choose>
                                <c:when test="${empty sessionScope.loginUser}">
                                    <a class="btn btn-primary btn-sm" href="${ctx}/login">登录后加入</a>
                                </c:when>
                                <c:when test="${isOwner}">
                                    <c:if test="${room.status == 'APPROVED'}"><button class="btn btn-secondary btn-sm" id="roomStartBtn">开始房间</button></c:if>
                                    <c:if test="${room.status == 'IN_PROGRESS'}"><button class="btn btn-danger btn-sm" id="roomEndBtn">结束房间</button></c:if>
                                </c:when>
                                <c:when test="${isJoined}"><button class="btn btn-ghost btn-sm" id="leaveBtn">退出房间</button></c:when>
                                <c:when test="${room.status == 'APPROVED' || room.status == 'IN_PROGRESS'}"><button class="btn btn-primary btn-sm" id="joinBtn">加入房间</button></c:when>
                            </c:choose>
                            <c:if test="${isOwner}">
                                <button class="btn btn-ghost btn-sm" type="button" id="changeContentBtn" title="换片/换歌">🔄 ${room.room_type == 'MUSIC' ? '换歌' : '换片'}</button>
                            </c:if>
                            <c:if test="${room.room_type == 'MUSIC'}">
                                <button class="btn btn-ghost btn-sm" type="button" id="queueBtn">🎵 歌单</button>
                            </c:if>
                            <button class="btn btn-ghost btn-sm" type="button" id="micToggle" title="只广播状态，语音请另开微信群/QQ">🎤 关</button>
                            <c:if test="${not empty sessionScope.loginUser && !isOwner}">
                                <button class="btn btn-ghost btn-sm" id="reportBtn">举报</button>
                            </c:if>
                        </span>
                    </div>
                    <c:if test="${not empty room.reject_reason}">
                        <div class="form-error mt-10"><c:out value="${room.reject_reason}"/></div>
                    </c:if>
                    <div class="tt-extra">
                        <div class="tt-extra-grid">
                            <div>
                                <div class="tt-sub">房间简介</div>
                                <p class="small muted"><c:out value="${room.description}"/></p>
                                <div class="tt-sub mt-10">房间说明</div>
                                <p class="small muted">创建于 <fmt:formatDate value="${room.create_time}" pattern="yyyy-MM-dd HH:mm"/> · ${room.member_count}/${room.max_members} 人 · <fmt:formatDate value="${room.start_time}" pattern="MM-dd HH:mm"/> 至 <fmt:formatDate value="${room.end_time}" pattern="MM-dd HH:mm"/></p>
                            </div>
                            <div>
                                <div class="tt-sub">房间成员</div>
                                <div class="tt-member-list">
                                    <c:forEach var="m" items="${members}">
                                        <a class="member-row" href="${ctx}/space?id=${m.user_id}" title="进入 TA 的空间">
                                            <span class="avatar" style="width:26px;height:26px;font-size:11px;">${fn:substring(m.nickname, 0, 1)}</span>
                                            <span class="grow"><b><c:out value="${m.nickname}"/></b>
                                                <small><c:choose><c:when test="${m.user_id == room.owner_id}">房主</c:when><c:otherwise><fmt:formatDate value="${m.join_time}" pattern="MM-dd"/> 加入</c:otherwise></c:choose></small>
                                            </span>
                                        </a>
                                    </c:forEach>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <%-- 听歌房：歌单侧栏（点歌 / 投票 / 房主切歌） --%>
                <c:if test="${room.room_type == 'MUSIC'}">
                    <div class="queue-panel hidden" id="queuePanel">
                        <div class="queue-head">
                            <b>🎵 歌单</b>
                            <button class="btn btn-ghost btn-sm" type="button" id="queueClose">✕</button>
                        </div>
                        <div class="queue-add">
                            <input class="input" id="queueUrl" placeholder="音频直链或网易云歌曲链接">
                            <input class="input" id="queueTitle" placeholder="歌名（选填）">
                            <button class="btn btn-primary btn-sm" type="button" id="queueAddBtn">＋ 点歌</button>
                        </div>
                        <div class="queue-upload">
                            <label class="btn btn-ghost btn-sm upload-label" for="queueFile">⬆ 上传本地音频</label>
                            <input type="file" id="queueFile" accept=".mp3,.m4a,.wav,.aac,.flac,.ogg" class="hidden">
                            <span class="hint small">上传后进入歌单，可同步听</span>
                        </div>
                        <c:if test="${isAdmin}">
                        <div class="queue-auth">
                            <button class="btn btn-ghost btn-sm" type="button" id="neteaseAuthBtn">🔑 网易云授权</button>
                            <span class="hint small" id="neteaseAuthState"></span>
                        </div>
                        </c:if>
                        <div class="queue-list" id="queueList"></div>
                        <p class="hint">同一链接只能点一次；成员可投票，房主按票数切歌。
                            <b>个人开发者账号无法使用网易云直连播放</b>（官方只提供 ncm-cli），请用「上传本地音频」实现同步；仅厂商入驻应用可申请播放地址 API。</p>
                    </div>
                </c:if>

                <%-- 主体：播放器铺满剩余空间 --%>
                <div class="theater-stage">
                    <section class="player sync-player">
                        <div class="flex between wrap gap-10 theater-player-head">
                            <div>
                                <div class="muted small">当前同步内容</div>
                                <b>${empty room.content_title ? '未设置内容' : room.content_title}</b>
                            </div>
                            <div class="flex gap-10" style="align-items:center;">
                                <span class="badge badge-muted" id="syncBadge">准备中</span>
                                <div class="time num" id="playerClock">00:00</div>
                            </div>
                        </div>
                        <div class="progress ${room.room_type == 'READ' ? 'accent' : ''} mt-10" style="height:9px;">
                            <i id="playerBar" style="width:0%"></i>
                        </div>
                        <c:if test="${not empty room.content_ref}">
                            <div id="mediaBox" class="mt-16"
                                 data-ref="<c:out value='${room.content_ref}'/>"
                                 data-owner="${isOwner ? '1' : '0'}"
                                 data-login="${not empty sessionScope.loginUser ? '1' : '0'}">
                                <div class="hint">正在载入内容…</div>
                            </div>
                            <div class="row mt-10 wrap gap-10">
                                <a id="openContent" class="btn btn-ghost btn-sm" target="_blank" rel="noopener"
                                   href="<c:out value='${room.content_ref}'/>">在新窗口打开内容</a>
                                <span class="hint" id="syncHint">
                                    <c:choose>
                                        <c:when test="${isOwner}">你的播放、暂停和拖动会实时同步给房间内所有人。</c:when>
                                        <c:otherwise>画面与进度由控场者控制，可点击「申请控场」接管。</c:otherwise>
                                    </c:choose>
                                </span>
                            </div>
                        </c:if>
                        <c:if test="${empty room.content_ref}">
                            <div class="hint mt-10">房主还没有设置内容链接。</div>
                        </c:if>

                        <%-- 弹幕条：上层飘字 + 底部输入 + 可展开最近 50 条；可通过「弹幕」开关隐藏 --%>
                        <div class="danmaku-bar" id="danmakuBar">
                            <input class="input dm-input" id="danmakuInput" maxlength="100"
                                   placeholder="${not empty sessionScope.loginUser ? '发条弹幕一起讨论…' : '登录后才能发弹幕'}">
                            <button class="btn btn-primary btn-sm" type="button" id="danmakuSend">发送</button>
                            <span class="dm-quick">
                                <button type="button" class="dm-quick-btn" data-text="+1">+1</button>
                                <button type="button" class="dm-quick-btn" data-text="🔥">🔥</button>
                                <button type="button" class="dm-quick-btn" data-text="🕯️">🕯️</button>
                                <button type="button" class="dm-quick-btn" data-text="❤️">❤️</button>
                                <button type="button" class="dm-quick-btn" data-text="😂">😂</button>
                            </span>
                            <button class="btn btn-ghost btn-sm" type="button" id="danmakuToggle">💬 记录</button>
                            <button class="btn btn-ghost btn-sm" type="button" id="danmakuSwitch" title="开关画面上的弹幕">弹幕：开</button>
                        </div>
                        <div class="danmaku-list hidden" id="danmakuList"></div>
                    </section>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<c:if test="${room.room_type == 'READ'}">
    <script src="${ctx}/static/vendor/pdfjs/pdf.min.js"></script>
</c:if>
<script src="${ctx}/static/vendor/qrious/qrious.min.js"></script>
<script>
    document.addEventListener('DOMContentLoaded', function () {
        // 影院模式：顶部信息条默认收起，点箭头展开
        var theaterToggle = document.getElementById('theaterToggle');
        if (theaterToggle) {
            var top = document.getElementById('theaterTop');
            var pageEl = document.querySelector('.page');
            if (pageEl) { pageEl.classList.add('page-theater'); }
            theaterToggle.addEventListener('click', function () {
                var collapsed = top.classList.toggle('collapsed');
                theaterToggle.textContent = collapsed ? '⌄' : '⌃';
            });
        }
        var ctxRoomId = ${room.room_id};
        var isOwner = ${isOwner ? 'true' : 'false'};
        var isLogin = ${not empty sessionScope.loginUser ? 'true' : 'false'};
        var roomType = '${room.room_type}';
        var playing = ${room.playing == 1 ? 'true' : 'false'};
        var progressSec = Number('${room.live_progress}');

        function bind(id, fn) {
            var el = document.getElementById(id);
            if (el) { el.addEventListener('click', fn); }
        }

        // ---------- 通用房间操作 ----------
        bind('joinBtn', function () {
            YQB.post('/room/join', { roomId: ctxRoomId }).then(function (res) {
                YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                if (res.code === 0) { setTimeout(function () { location.reload(); }, 600); }
            });
        });
        bind('leaveBtn', function () {
            if (!YQB.confirmAction('确定退出这个房间吗？')) { return; }
            YQB.post('/room/leave', { roomId: ctxRoomId }).then(function (res) {
                YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                if (res.code === 0) { setTimeout(function () { location.reload(); }, 600); }
            });
        });
        bind('roomStartBtn', function () {
            YQB.post('/room/start', { roomId: ctxRoomId }).then(function (res) {
                YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                if (res.code === 0) { setTimeout(function () { location.reload(); }, 600); }
            });
        });
        bind('roomEndBtn', function () {
            if (!YQB.confirmAction('结束后房间将归档，确定吗？')) { return; }
            YQB.post('/room/end', { roomId: ctxRoomId }).then(function (res) {
                YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                if (res.code === 0) { setTimeout(function () { location.reload(); }, 600); }
            });
        });
        bind('reportBtn', function () {
            YQBComposer.prompt({
                title: '举报房间',
                hint: '请选择举报标签，并填写具体描述。',
                categories: ['色情低俗', '垃圾广告', '人身攻击', '违法违规', '侵权抄袭', '其他'],
                placeholder: '请填写具体描述',
                confirmText: '提交举报',
                maxLength: 200
            }).then(function (data) {
                if (!data) { return; }
                YQB.post('/room/report', { targetId: ctxRoomId, category: data.category, reason: data.reason }).then(function (res) {
                    YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                });
            });
        });

        // ---------- 专注房：番茄钟 ----------
        if (roomType === 'FOCUS') {
            var MIN_PLAN = 1;
            var MAX_PLAN = 180;
            var DEFAULT_PLAN = 25;
            var startEpoch = ${not empty activeFocus && activeFocus.roomId == room.room_id ? activeFocus.startTime.time : 0};
            var serverPlan = ${not empty activeFocus && activeFocus.roomId == room.room_id && not empty activeFocus.planMinutes ? activeFocus.planMinutes : 0};
            var remain = 0;
            var running = false;
            var timer = null;
            var planMinutes = DEFAULT_PLAN;
            var clock = document.getElementById('pomoClock');
            var startBtn = document.getElementById('pomoStartBtn');
            var pauseBtn = document.getElementById('pomoPauseBtn');
            var endBtn = document.getElementById('pomoEndBtn');
            var minutesInput = document.getElementById('pomoMinutes');
            var presetSelect = document.getElementById('pomoPreset');
            var planText = document.getElementById('pomoPlanText');

            function clampPlan(value) {
                var n = parseInt(value, 10);
                if (isNaN(n)) { return DEFAULT_PLAN; }
                return Math.min(MAX_PLAN, Math.max(MIN_PLAN, n));
            }
            function storedPlan() {
                try {
                    var v = parseInt(localStorage.getItem('yqb.pomo.minutes'), 10);
                    return isNaN(v) ? 0 : v;
                } catch (e) {
                    return 0;
                }
            }
            function savePlan(value) {
                try { localStorage.setItem('yqb.pomo.minutes', String(value)); } catch (e) { /* 隐私模式下忽略 */ }
            }
            function renderPomo() {
                if (!clock) { return; }
                var s = Math.max(0, Math.round(remain));
                clock.textContent = (s / 60 < 10 ? '0' : '') + Math.floor(s / 60) + ':' + (s % 60 < 10 ? '0' : '') + (s % 60);
            }
            function syncPlanText() {
                if (planText) { planText.textContent = planMinutes; }
            }
            function setPlan(value) {
                planMinutes = clampPlan(value);
                if (minutesInput) { minutesInput.value = planMinutes; }
                if (presetSelect) { presetSelect.value = String(planMinutes); }                syncPlanText();
                if (startEpoch === 0) {
                    remain = planMinutes * 60;
                    renderPomo();
                }
            }
            function stopTimer() {
                if (timer) { clearInterval(timer); timer = null; }
            }
            function setRunning(value) {
                running = value;
                var locked = value || startEpoch > 0;
                if (startBtn) { startBtn.disabled = value; }
                if (pauseBtn) { pauseBtn.disabled = !value; }
                if (endBtn) { endBtn.disabled = !value && startEpoch === 0; }
                if (minutesInput) { minutesInput.disabled = locked; }
                if (presetSelect) { presetSelect.disabled = locked; }
                if (value && !timer) {
                    timer = setInterval(function () {
                        remain -= 1;
                        if (remain <= 0) {
                            remain = 0;
                            renderPomo();
                            stopTimer();
                            finishRound();
                            return;
                        }
                        renderPomo();
                    }, 1000);
                }
            }
            function finishRound() {
                YQB.post('/focus/end', {}).then(function (res) {
                    YQB.toast(res.code === 0 ? (res.msg || '完成一轮番茄钟，已记录专注时长') : res.msg,
                            res.code === 0 ? 'ok' : 'err');
                    setTimeout(function () { location.reload(); }, 900);
                });
            }

            if (startEpoch > 0) {
                // 有进行中的专注：时长以服务端记录为准，刷新后继续倒计时
                setPlan(serverPlan || DEFAULT_PLAN);
                remain = planMinutes * 60 - Math.floor((Date.now() - startEpoch) / 1000);
                if (remain <= 0) {
                    remain = 0;
                    renderPomo();
                    finishRound();
                } else {
                    renderPomo();
                    setRunning(true);
                }
            } else {
                setPlan(storedPlan() || DEFAULT_PLAN);
                setRunning(false);
            }

            if (!isLogin) {
                if (startBtn) { startBtn.disabled = true; }
                if (pauseBtn) { pauseBtn.disabled = true; }
                if (endBtn) { endBtn.disabled = true; }
                if (minutesInput) { minutesInput.disabled = true; }
                if (presetSelect) { presetSelect.disabled = true; }
            }

            if (minutesInput) {
                minutesInput.addEventListener('change', function () {
                    if (running || startEpoch > 0) { return; }
                    setPlan(minutesInput.value);
                    savePlan(planMinutes);
                });
            }
            if (presetSelect) {
                presetSelect.addEventListener('change', function () {
                    if (running || startEpoch > 0 || !presetSelect.value) { return; }
                    setPlan(presetSelect.value);
                    savePlan(planMinutes);
                });
            }

            bind('pomoStartBtn', function () {
                if (startEpoch === 0) {
                    planMinutes = clampPlan(minutesInput ? minutesInput.value : planMinutes);
                    savePlan(planMinutes);
                    YQB.post('/focus/start', { roomId: ctxRoomId, minutes: planMinutes }).then(function (res) {
                        if (res.code !== 0) { YQB.toast(res.msg, 'err'); return; }
                        startEpoch = Date.now();
                        if (minutesInput) { minutesInput.value = planMinutes; }
                        syncPlanText();
                        remain = planMinutes * 60;
                        renderPomo();
                        setRunning(true);
                        YQB.toast('开始专注，' + planMinutes + ' 分钟后自动结束', 'ok');
                    });
                } else {
                    // 暂停后继续：按服务端开始时间重新对齐，避免暂停期间时钟漂移
                    remain = planMinutes * 60 - Math.floor((Date.now() - startEpoch) / 1000);
                    if (remain <= 0) {
                        remain = 0;
                        renderPomo();
                        finishRound();
                        return;
                    }
                    renderPomo();
                    setRunning(true);
                }
            });
            bind('pomoPauseBtn', function () {
                stopTimer();
                setRunning(false);
                if (pauseBtn) { pauseBtn.disabled = true; }
                if (endBtn) { endBtn.disabled = false; }
            });
            bind('pomoEndBtn', function () {
                if (!YQB.confirmAction('提前结束这一轮专注吗？已进行的时间会记入今日专注。')) { return; }
                YQB.post('/focus/end', {}).then(function (res) {
                    YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                    if (res.code === 0) { setTimeout(function () { location.reload(); }, 700); }
                });
            });

            // 跨过 00:00 自动刷新，「今日专注」按自然日清零
            (function scheduleMidnightRefresh() {
                var now = new Date();
                var next = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1, 0, 0, 5);
                setTimeout(function () { location.reload(); }, next.getTime() - now.getTime());
            })();

            // 专注房页签
            document.querySelectorAll('[data-focus-tab]').forEach(function (btn) {
                btn.addEventListener('click', function () {
                    var target = btn.getAttribute('data-focus-tab');
                    document.querySelectorAll('[data-focus-tab]').forEach(function (b) {
                        b.classList.toggle('active', b === btn);
                    });
                    document.querySelectorAll('[data-focus-panel]').forEach(function (panel) {
                        panel.classList.toggle('active', panel.getAttribute('data-focus-panel') === target);
                    });
                    if (target === 'board' && window.__wbResize) { window.__wbResize(); }
                });
            });

            // 右侧番茄钟 / 储物柜切换
            document.querySelectorAll('[data-side-tab]').forEach(function (btn) {
                btn.addEventListener('click', function () {
                    var target = btn.getAttribute('data-side-tab');
                    document.querySelectorAll('[data-side-tab]').forEach(function (b) {
                        b.classList.toggle('active', b === btn);
                    });
                    document.querySelectorAll('[data-side-panel]').forEach(function (panel) {
                        panel.classList.toggle('active', panel.getAttribute('data-side-panel') === target);
                    });
                });
            });

            if (isLogin) {
                initWhiteboard();
            }
        }

        // ---------- 房间聊天（专注房与语音房） ----------
        var chatBoxes = document.querySelectorAll('[data-room-chat]');
        if (chatBoxes.length && isLogin) {
            Array.prototype.forEach.call(chatBoxes, function (box) { initRoomChat(box); });
        }

        // 影院顶栏：换片 / 麦克风状态（语音本身请用户自开微信群/QQ）
        var changeBtn = document.getElementById('changeContentBtn');
        if (changeBtn) {
            changeBtn.addEventListener('click', function () {
                var box = document.getElementById('mediaBox');
                var current = box ? (box.getAttribute('data-ref') || '') : '';
                if (roomType !== 'VIDEO') {
                    var ref = window.prompt(roomType === 'MUSIC'
                        ? '输入新的歌曲：音频直链（.mp3/.m4a/.wav/.aac/.flac/.ogg）或网易云歌曲链接：'
                        : '输入新的视频：媒体直链或 B 站视频链接 / BV 号：', current);
                    if (!ref || !ref.trim()) { return; }
                    var title = window.prompt('内容名称（选填）：', '') || '';
                    YQB.post('/room/content', { roomId: ctxRoomId, contentRef: ref.trim(), contentTitle: title })
                        .then(function (res) {
                            if (res.code !== 0) { YQB.toast(res.msg, 'err'); return; }
                            YQB.toast('已换片，正在同步给房间…', 'ok');
                        });
                    return;
                }
                openVideoChangeModal(current);
            });
        }

        /** 观影房换片弹窗：既支持贴直链/B站链接，也支持直接选择本地视频上传。 */
        function openVideoChangeModal(current) {
            var mask = document.createElement('div');
            mask.className = 'social-modal-mask';
            var dialog = document.createElement('div');
            dialog.className = 'social-modal';
            dialog.style.maxWidth = '460px';

            var head = document.createElement('div');
            head.className = 'social-modal-head';
            var heading = document.createElement('h3');
            heading.textContent = '换片 · 视频链接或本地视频';
            var closeBtn = document.createElement('button');
            closeBtn.type = 'button';
            closeBtn.className = 'social-modal-close';
            closeBtn.textContent = '×';
            closeBtn.title = '关闭';
            head.appendChild(heading);
            head.appendChild(closeBtn);
            dialog.appendChild(head);

            var hint = document.createElement('p');
            hint.className = 'social-modal-hint';
            hint.textContent = '粘贴视频直链 / B 站链接 / BV 号，或直接上传本地视频。本地视频支持 mp4、webm，单个不超过 500MB，选完文件会自动上传并切换。';
            dialog.appendChild(hint);

            var urlLabel = document.createElement('label');
            urlLabel.className = 'small muted';
            urlLabel.textContent = '视频直链 / B 站链接 / BV 号';
            var urlInput = document.createElement('input');
            urlInput.type = 'text';
            urlInput.className = 'input';
            urlInput.placeholder = 'https://...mp4 或 BV1xx...';
            urlInput.value = current;
            urlInput.style.cssText = 'width:100%;margin:6px 0 10px;';
            dialog.appendChild(urlLabel);
            dialog.appendChild(urlInput);

            var titleLabel = document.createElement('label');
            titleLabel.className = 'small muted';
            titleLabel.textContent = '内容名称（选填）';
            var titleInput = document.createElement('input');
            titleInput.type = 'text';
            titleInput.className = 'input';
            titleInput.maxLength = 100;
            titleInput.placeholder = '上传本地视频时选填，默认使用文件名';
            titleInput.style.cssText = 'width:100%;margin:6px 0 12px;';
            dialog.appendChild(titleLabel);
            dialog.appendChild(titleInput);

            var uploadRow = document.createElement('div');
            uploadRow.style.cssText = 'display:flex;align-items:center;gap:10px;flex-wrap:wrap;';
            var uploadBtn = document.createElement('button');
            uploadBtn.type = 'button';
            uploadBtn.className = 'btn btn-secondary btn-sm';
            uploadBtn.textContent = '📁 上传本地视频';
            var fileInput = document.createElement('input');
            fileInput.type = 'file';
            fileInput.accept = 'video/mp4,video/webm,.mp4,.webm';
            fileInput.style.display = 'none';
            var fileInfo = document.createElement('span');
            fileInfo.className = 'small muted';
            fileInfo.textContent = '支持 mp4 / webm，≤500MB';
            uploadRow.appendChild(uploadBtn);
            uploadRow.appendChild(fileInput);
            uploadRow.appendChild(fileInfo);
            dialog.appendChild(uploadRow);

            var prog = document.createElement('div');
            prog.className = 'progress mt-10';
            prog.style.cssText = 'height:7px;display:none;';
            var bar = document.createElement('i');
            bar.style.width = '0%';
            prog.appendChild(bar);
            dialog.appendChild(prog);

            var statusEl = document.createElement('div');
            statusEl.className = 'small muted';
            statusEl.style.cssText = 'margin-top:6px;display:none;';
            dialog.appendChild(statusEl);

            var foot = document.createElement('div');
            foot.className = 'social-modal-foot';
            foot.style.cssText = 'margin-top:14px;';
            var cancelBtn = document.createElement('button');
            cancelBtn.type = 'button';
            cancelBtn.className = 'btn btn-ghost btn-sm';
            cancelBtn.textContent = '取消';
            var submitBtn = document.createElement('button');
            submitBtn.type = 'button';
            submitBtn.className = 'btn btn-primary btn-sm';
            submitBtn.textContent = '确定换片';
            foot.appendChild(cancelBtn);
            foot.appendChild(submitBtn);
            dialog.appendChild(foot);

            mask.appendChild(dialog);
            document.body.appendChild(mask);

            var uploading = false;
            function sizeText(bytes) {
                if (bytes >= 1048576) { return (bytes / 1048576).toFixed(1) + ' MB'; }
                return Math.max(1, Math.round(bytes / 1024)) + ' KB';
            }
            function showStatus(text, isError) {
                statusEl.style.display = 'block';
                statusEl.textContent = text;
                statusEl.style.color = isError ? 'var(--danger, #c0392b)' : '';
            }
            function resetControls() {
                uploading = false;
                uploadBtn.disabled = false;
                submitBtn.disabled = false;
                closeBtn.disabled = false;
                cancelBtn.disabled = false;
            }
            function closeModal() {
                if (uploading) { return; }
                document.removeEventListener('keydown', onKey);
                mask.remove();
            }
            function onKey(evt) {
                if (evt.key === 'Escape') { closeModal(); }
            }
            document.addEventListener('keydown', onKey);
            closeBtn.addEventListener('click', closeModal);
            cancelBtn.addEventListener('click', closeModal);
            mask.addEventListener('click', function (evt) {
                if (evt.target === mask) { closeModal(); }
            });

            function uploadFile(file) {
                if (uploading) { return; }
                uploading = true;
                uploadBtn.disabled = true;
                submitBtn.disabled = true;
                closeBtn.disabled = true;
                cancelBtn.disabled = true;
                prog.style.display = 'block';
                bar.style.width = '0%';
                showStatus('准备上传…', false);

                var fd = new FormData();
                fd.append('roomId', ctxRoomId);
                fd.append('file', file);
                var title = titleInput.value.trim();
                if (title) { fd.append('contentTitle', title); }

                var xhr = new XMLHttpRequest();
                xhr.open('POST', YQB.ctx + '/room/video/upload', true);
                xhr.setRequestHeader('X-Requested-With', 'XMLHttpRequest');
                xhr.setRequestHeader('Accept', 'application/json');
                xhr.upload.onprogress = function (evt) {
                    if (!evt.lengthComputable) { return; }
                    var pct = Math.min(99, Math.round(evt.loaded / evt.total * 100));
                    bar.style.width = pct + '%';
                    showStatus('正在上传 ' + pct + '%…', false);
                };
                xhr.onload = function () {
                    var res = null;
                    try { res = JSON.parse(xhr.responseText); } catch (err) { res = null; }
                    if (!res) {
                        resetControls();
                        showStatus('上传失败（HTTP ' + xhr.status + '），可能文件超过大小限制', true);
                        YQB.toast('上传失败，请确认文件未超过 500MB', 'err');
                        fileInput.value = '';
                        return;
                    }
                    if (res.code !== 0) {
                        resetControls();
                        showStatus(res.msg || '上传失败', true);
                        YQB.toast(res.msg || '上传失败', 'err');
                        fileInput.value = '';
                        return;
                    }
                    bar.style.width = '100%';
                    showStatus('上传完成，正在切换…', false);
                    uploading = false;
                    YQB.toast('本地视频已上传，正在换片…', 'ok');
                    setTimeout(function () {
                        mask.remove();
                        location.reload();
                    }, 700);
                };
                xhr.onerror = function () {
                    resetControls();
                    showStatus('网络异常，上传失败，请重试', true);
                    YQB.toast('网络异常，上传失败', 'err');
                    fileInput.value = '';
                };
                xhr.send(fd);
            }

            uploadBtn.addEventListener('click', function () {
                if (!uploading) { fileInput.click(); }
            });
            fileInput.addEventListener('change', function () {
                var file = fileInput.files && fileInput.files[0];
                if (!file) { return; }
                var name = file.name || '';
                if (!/\.(mp4|webm)$/i.test(name)) {
                    YQB.toast('只支持 mp4 / webm 格式的视频', 'err');
                    fileInput.value = '';
                    return;
                }
                if (file.size > 500 * 1024 * 1024) {
                    YQB.toast('视频不能超过 500MB（当前 ' + sizeText(file.size) + '），请压缩后再上传', 'err');
                    fileInput.value = '';
                    return;
                }
                fileInfo.textContent = name + '（' + sizeText(file.size) + '）';
                uploadFile(file);
            });

            submitBtn.addEventListener('click', function () {
                if (uploading) { return; }
                var ref = urlInput.value.trim();
                if (!ref) {
                    YQB.toast('请填写视频链接，或上传本地视频', 'err');
                    urlInput.focus();
                    return;
                }
                submitBtn.disabled = true;
                YQB.post('/room/content', {
                    roomId: ctxRoomId,
                    contentRef: ref,
                    contentTitle: titleInput.value.trim()
                }).then(function (res) {
                    submitBtn.disabled = false;
                    if (res.code !== 0) {
                        YQB.toast(res.msg, 'err');
                        return;
                    }
                    YQB.toast('已换片，正在同步给房间…', 'ok');
                    document.removeEventListener('keydown', onKey);
                    mask.remove();
                    setTimeout(function () { location.reload(); }, 800);
                }).catch(function () {
                    submitBtn.disabled = false;
                    YQB.toast('换片失败，请检查网络', 'err');
                });
            });
        }
        var micBtn = document.getElementById('micToggle');
        if (micBtn) {
            var micOn = false;
            micBtn.addEventListener('click', function () {
                micOn = !micOn;
                micBtn.textContent = micOn ? '🎤 开' : '🎤 关';
                if (window.__roomSendRaw) {
                    window.__roomSendRaw('MIC_STATE', { mic: micOn });
                }
            });
        }

        /** 听歌房歌单面板：点歌去重、一人一票、房主按票数切歌。 */
        function initQueuePanel() {
            var panel = document.getElementById('queuePanel');
            var btn = document.getElementById('queueBtn');
            var closeBtn = document.getElementById('queueClose');
            var listEl = document.getElementById('queueList');
            var urlEl = document.getElementById('queueUrl');
            var titleEl = document.getElementById('queueTitle');
            var addBtn = document.getElementById('queueAddBtn');
            if (!panel || !btn || !listEl) { return; }
            var qMe = Number('${not empty sessionScope.loginUser ? sessionScope.loginUser.userId : 0}');
            var qLogged = document.getElementById('mediaBox')
                && document.getElementById('mediaBox').getAttribute('data-login') === '1';
            function esc(s) {
                return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
                    return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
                });
            }

            function render(list) {
                if (!Array.isArray(list)) { return; }
                listEl.innerHTML = '';
                if (!list.length) {
                    listEl.innerHTML = '<div class="hint">歌单还是空的，来点第一首吧。</div>';
                    return;
                }
                list.forEach(function (row) {
                    var item = document.createElement('div');
                    item.className = 'queue-row';
                    var title = row.title || row.media_url || '未命名';
                    var voted = Number(row.voted) === 1;
                    var mine = Number(row.added_by) === qMe;
                    item.innerHTML = '<div class="queue-row-head"><b title="' + esc(title) + '">'
                        + esc(title) + '</b><span class="badge badge-muted">' + Number(row.votes || 0) + ' 票</span></div>'
                        + '<div class="queue-row-sub">' + esc(row.added_name || '') + ' 点歌</div>'
                        + '<div class="queue-row-actions"></div>';
                    var actions = item.querySelector('.queue-row-actions');
                    if (qLogged && !isOwner) {
                        var vote = document.createElement('button');
                        vote.className = 'btn btn-ghost btn-sm';
                        vote.type = 'button';
                        vote.textContent = voted ? '✓ 已投票' : '👍 投票';
                        vote.addEventListener('click', function () {
                            YQB.post('/room/queue/vote', {
                                roomId: ctxRoomId, queueId: row.id, cancel: voted ? '1' : '0'
                            }).then(function (res) {
                                YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                                if (res.code === 0) { load(); }
                            });
                        });
                        actions.appendChild(vote);
                    }
                    if (isOwner) {
                        var cut = document.createElement('button');
                        cut.className = 'btn btn-primary btn-sm';
                        cut.type = 'button';
                        cut.textContent = '▶ 切到这首';
                        cut.addEventListener('click', function () {
                            if (!window.confirm('确认切到《' + title + '》并同步给全房间？')) { return; }
                            YQB.post('/room/content', {
                                roomId: ctxRoomId, contentRef: row.media_url, contentTitle: title
                            }).then(function (res) { YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err'); });
                        });
                        actions.appendChild(cut);
                    }
                    if (qLogged && (isOwner || mine)) {
                        var del = document.createElement('button');
                        del.className = 'btn btn-ghost btn-sm';
                        del.type = 'button';
                        del.textContent = '移除';
                        del.addEventListener('click', function () {
                            YQB.post('/room/queue/remove', { roomId: ctxRoomId, queueId: row.id })
                                .then(function (res) {
                                    YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                                    if (res.code === 0) { load(); }
                                });
                        });
                        actions.appendChild(del);
                    }
                    listEl.appendChild(item);
                });
            }
            window.__refreshQueue = render;
            function load() {
                fetch(YQB.ctx + '/room/queue/list?roomId=' + ctxRoomId, {
                    headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
                }).then(function (r) { return r.json(); }).then(function (res) {
                    if (res.code === 0) { render(res.data); }
                }).catch(function () {});
            }
            btn.addEventListener('click', function () {
                panel.classList.remove('hidden');
                load();
            });
            closeBtn.addEventListener('click', function () { panel.classList.add('hidden'); });
            addBtn.addEventListener('click', function () {
                var url = urlEl.value.trim();
                if (!url) { YQB.toast('请填歌曲链接', 'err'); return; }
                YQB.post('/room/queue/add', {
                    roomId: ctxRoomId, mediaUrl: url, title: titleEl.value.trim()
                }).then(function (res) {
                    YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                    if (res.code === 0) { urlEl.value = ''; titleEl.value = ''; load(); }
                });
            });

            // 本地音频上传进歌单：走站内直链，可共享时间轴同步
            var fileEl = document.getElementById('queueFile');
            if (fileEl) {
                fileEl.addEventListener('change', function () {
                    var file = fileEl.files && fileEl.files[0];
                    if (!file) { return; }
                    var form = new FormData();
                    form.append('file', file);
                    form.append('roomId', ctxRoomId);
                    form.append('title', (titleEl.value.trim() || file.name.replace(/\.[^.]+$/, '')));
                    YQB.toast('正在上传…', 'ok');
                    fetch(YQB.ctx + '/room/music/upload', {
                        method: 'POST', body: form,
                        headers: { 'X-Requested-With': 'XMLHttpRequest' }
                    }).then(function (r) { return r.json(); }).then(function (res) {
                        YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                        if (res.code === 0) { fileEl.value = ''; titleEl.value = ''; load(); }
                    }).catch(function () { YQB.toast('上传失败', 'err'); });
                });
            }

            initNeteaseAuth();
        }

        /** 管理员网易云授权：配置凭证（可选）+ 扫码登录，token 存服务端内存。 */
        function initNeteaseAuth() {
            var btn = document.getElementById('neteaseAuthBtn');
            var state = document.getElementById('neteaseAuthState');
            if (!btn) { return; }
            function refreshState() {
                fetch(YQB.ctx + '/room/netease/status', {
                    headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
                }).then(function (r) { return r.json(); }).then(function (res) {
                    if (res.code !== 0 || !state) { return; }
                    var d = res.data || {};
                    state.textContent = d.userToken ? '已授权（仅厂商应用可用）' : (d.configured ? '待扫码' : '未配置');
                }).catch(function () {});
            }
            refreshState();

            btn.addEventListener('click', function () {
                var box = document.createElement('div');
                box.className = 'modal-mask';
                box.innerHTML = '<div class="modal-card" style="max-width:420px;">'
                    + '<div class="flex between"><b>🔑 网易云授权</b>'
                    + '<button type="button" class="btn btn-ghost btn-sm" id="naClose">✕</button></div>'
                    + '<p class="hint small">仅<b>厂商入驻</b>应用可通过此授权调用播放地址 API。'
                    + '个人开发者账号即使扫码成功，官方也会拒绝播放地址接口，请改用「上传本地音频」。</p>'
                    + '<p class="hint small">凭证只存内存、不落盘；服务重启后需重新配置与扫码。</p>'
                    + '<input class="input" id="naAppId" placeholder="AppID（已预置可留空）">'
                    + '<input class="input" id="naKey" type="password" placeholder="PrivateKey（已预置可留空）">'
                    + '<div id="naQr" class="na-qr"><button type="button" class="btn btn-primary btn-sm" id="naStart">获取二维码</button></div>'
                    + '<p class="hint small" id="naTip"></p>'
                    + '</div>';
                document.body.appendChild(box);
                var close = box.querySelector('#naClose');
                var start = box.querySelector('#naStart');
                var qr = box.querySelector('#naQr');
                var tip = box.querySelector('#naTip');
                var pollTimer = null;
                close.addEventListener('click', function () {
                    if (pollTimer) { clearInterval(pollTimer); }
                    box.remove();
                });
                start.addEventListener('click', function () {
                    var appId = box.querySelector('#naAppId').value.trim();
                    var key = box.querySelector('#naKey').value.trim();
                    var begin = function () {
                        start.disabled = true;
                        tip.textContent = '正在获取二维码…';
                        fetch(YQB.ctx + '/room/netease/qrcode', {
                            headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
                        }).then(function (r) { return r.json(); }).then(function (res) {
                            if (res.code !== 0) {
                                tip.textContent = res.msg || '获取二维码失败';
                                start.disabled = false;
                                return;
                            }
                            var d = res.data;
                            qr.innerHTML = '';
                            var wrap = document.createElement('div');
                            wrap.className = 'na-qr-box';
                            qr.appendChild(wrap);
                            // 官方返回的是登录短链（如 https://163cn.tv/xxx），不是图片，必须本地生成二维码
                            if (/^data:image\//i.test(d.qrCodeUrl) || /\.(png|jpe?g|gif)(\?|$)/i.test(d.qrCodeUrl)) {
                                var img = document.createElement('img');
                                img.className = 'na-qr-img';
                                img.alt = '扫码二维码';
                                img.src = d.qrCodeUrl;
                                wrap.appendChild(img);
                            } else {
                                var canvas = document.createElement('canvas');
                                canvas.className = 'na-qr-img';
                                canvas.width = 220;
                                canvas.height = 220;
                                wrap.appendChild(canvas);
                                try {
                                    new QRious({
                                        element: canvas, value: d.qrCodeUrl, size: 220, level: 'M',
                                        background: '#ffffff', foreground: '#111111'
                                    });
                                } catch (e) {
                                    wrap.removeChild(canvas);
                                    tip.textContent = '二维码生成失败，请用手机浏览器打开：' + d.qrCodeUrl;
                                }
                            }
                            var sub = document.createElement('p');
                            sub.className = 'hint small';
                            sub.appendChild(document.createTextNode('请用网易云 App 扫码；也可在手机浏览器打开 '));
                            var link = document.createElement('a');
                            link.href = d.qrCodeUrl;
                            link.target = '_blank';
                            link.rel = 'noopener';
                            link.textContent = d.qrCodeUrl;
                            sub.appendChild(link);
                            sub.appendChild(document.createTextNode(' 登录。'));
                            wrap.appendChild(sub);
                            if (pollTimer) { clearInterval(pollTimer); }
                            pollTimer = setInterval(function () {
                                fetch(YQB.ctx + '/room/netease/qrpoll?key=' + encodeURIComponent(d.key), {
                                    headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
                                }).then(function (r) { return r.json(); }).then(function (pr) {
                                    if (pr.code !== 0) { tip.textContent = pr.msg || '轮询失败'; return; }
                                    var s = pr.data || {};
                                    if (s.status === 'SUCCESS') {
                                        clearInterval(pollTimer); pollTimer = null;
                                        tip.textContent = s.message || '授权成功';
                                        refreshState();
                                        // 授权后重新装载当前歌曲，让网易云链接走直链强同步
                                        setTimeout(function () { location.reload(); }, 1200);
                                    } else if (s.status === 'EXPIRED') {
                                        clearInterval(pollTimer); pollTimer = null;
                                        tip.textContent = s.message || '二维码已过期，请重新获取';
                                        start.disabled = false;
                                    } else if (s.message) {
                                        tip.textContent = s.message;
                                    }
                                }).catch(function () {});
                            }, 3000);
                        }).catch(function () {
                            tip.textContent = '获取二维码失败'; start.disabled = false;
                        });
                    };
                    if (appId || key) {
                        YQB.post('/room/netease/configure', { appId: appId, privateKey: key })
                            .then(function (res) {
                                if (res.code !== 0) { tip.textContent = res.msg; return; }
                                begin();
                            });
                    } else {
                        begin();
                    }
                });
            });
        }

        // ---------- 媒体房：共享同一条时间轴；共读房：书架 + 阅读器 ----------
        if (roomType === 'MUSIC' || roomType === 'VIDEO') {
            initSyncPlayer();
            initDanmaku();
        }
        if (roomType === 'MUSIC') { initQueuePanel(); }
        if (roomType === 'READ') {
            initReader();
        }

        /**
         * 房主是唯一时间源：他的 play/pause/seek 变成信令；
         * 观众把自己对到「锚点 + 服务端时间差」上，播放中按误差微调倍速兜住漂移。
         */
        function initSyncPlayer() {
            var mediaBox = document.getElementById('mediaBox');
            if (!mediaBox) { return; }
            var ref = (mediaBox.getAttribute('data-ref') || '').trim();
            var openBtn = document.getElementById('openContent');
            var bar = document.getElementById('playerBar');
            var clockEl = document.getElementById('playerClock');
            var badge = document.getElementById('syncBadge');
            var hintEl = document.getElementById('syncHint');
            var owner = mediaBox.getAttribute('data-owner') === '1';
            var logged = mediaBox.getAttribute('data-login') === '1';
            if (!ref) { return; }

            var DRIFT_SOFT = 0.15;   // 超过这个误差开始微调倍速
            var DRIFT_HARD = 0.9;    // 超过这个误差直接跳，别让观众慢慢追
            var RATE_FAST = 1.08;
            var RATE_SLOW = 0.92;

            var media = null;
            var cover = null;
            var unlocked = !logged || owner;
            var state = { position: 0, playing: false, at: 0, version: -1, rate: 1 };
            var clockOffset = 0;
            var calibrated = false;
            var ws = null;
            var wsReady = false;
            var retryDelay = 2000;
            var retryTimer = null;
            var heartbeat = null;
            var leaving = false;
            var lastMessageAt = 0;
            var coWatch = false;      // B 站同片共看 / 外站音乐共听：只发令，不同步进度
            var musicMode = false;    // 外部音乐平台链接（共听文案与共看不同）
            var bvid = '';
            var countdownEl = null;
            var countdownTimer = null;
            var controllerId = null;  // 当前控场者 userId（STATE/SYNC/CONTROLLER 帧刷新）
            var ownerId = null;
            var controlHandlersBound = false;
            var neteaseResolved = false;  // 网易云直链解析成功（失败要回退官方播放器）
            var neteaseError = '';       // 保留真实失败原因，避免被“同曲共听”文案覆盖

            function escapeAttr(s) {
                return String(s).replace(/&/g, '&amp;').replace(/"/g, '&quot;')
                    .replace(/</g, '&lt;').replace(/>/g, '&gt;');
            }

            function setBadge(text, tone) {
                if (!badge) { return; }
                badge.textContent = text;
                badge.className = 'badge ' + (tone === 'ok' ? 'badge-secondary'
                    : (tone === 'warn' ? 'badge-warning' : 'badge-muted'));
            }

            function mediaSource(url) {
                var isMusic = roomType === 'MUSIC';
                var m = url.match(/^bilibili:(BV[0-9A-Za-z]+)$/i)
                    || url.match(/bilibili\.com\/video\/(BV[0-9A-Za-z]+)/i)
                    || url.match(/bvid=(BV[0-9A-Za-z]+)/i);
                if (m) { return isMusic ? null : { kind: 'bilibili', bvid: m[1] }; }
                // 站内上传路径（/static/uploads/... 可能带应用名）按扩展名识别音频/视频，
                // 播放器会在 buildMedia 里自动补应用名前缀，这里不能因为不是 http 开头就拒绝。
                var siteMedia = url.match(/^(\/[A-Za-z0-9_-]+)?\/static\/uploads\/[^\s]+\.(mp4|m4v|webm|ogv|mp3|m4a|wav|aac|flac|ogg)([?#].*)?$/i);
                if (siteMedia) {
                    var siteExt = siteMedia[2].toLowerCase();
                    var siteAudioExt = ['mp3', 'm4a', 'wav', 'aac', 'flac', 'ogg'];
                    return { kind: siteAudioExt.indexOf(siteExt) >= 0 ? 'audio' : 'video' };
                }
                if (!/^https?:\/\//i.test(url)) { return null; }
                // 听歌房只认音频直链与网易云歌曲链接
                if (isMusic) {
                    if (/\.(mp3|m4a|wav|aac|flac|ogg)([?#].*)?$/i.test(url)) { return { kind: 'audio' }; }
                    m = url.match(/music\.163\.com[^\s]*?[?&]id=(\d+)/i)
                        || url.match(/music\.163\.com\/song\/(\d+)/i);
                    return m ? { kind: 'netease', songId: m[1] } : null;
                }
                if (/\.(mp4|m4v|webm|ogv)([?#].*)?$/i.test(url)) { return { kind: 'video' }; }
                if (/\.(mp3|m4a|wav|aac|flac|ogg)([?#].*)?$/i.test(url)) { return { kind: 'audio' }; }
                return null;
            }

            function renderUnsupported() {
                setBadge('不支持', 'warn');
                mediaBox.innerHTML = '<div class="sync-blocked">'
                    + '<b>这个内容无法一起观看/收听</b>'
                    + '<p class="small muted">支持这样填：媒体直链（.mp4 / .webm / .mp3，完整同步）、'
                    + 'B 站视频链接 / BV 号（同片共看）；听歌房还可贴酷狗 / QQ音乐 / 网易云 / 汽水的分享链接（同曲共听）。当前地址不符合以上任何一种。</p>'
                    + '<p class="small muted" style="word-break:break-all;">' + escapeAttr(ref) + '</p>'
                    + '</div>';
                if (bar) { bar.style.width = '0%'; }
                if (clockEl) { clockEl.textContent = '00:00'; }
                if (hintEl) { hintEl.textContent = '该内容只支持在新窗口打开，不参与房间同步。'; }
            }

            function buildMedia(src) {
                var stage = document.createElement('div');
                stage.className = 'sync-stage';

                if (src.kind === 'bilibili') {
                    // 同片共看：跨域 iframe 拿不到进度，退而求其次——共享"发令"而不是共享时间轴
                    coWatch = true;
                    bvid = src.bvid;
                    var frame = document.createElement('iframe');
                    frame.src = 'https://player.bilibili.com/player.html?bvid=' + encodeURIComponent(bvid)
                        + '&autoplay=0&high_quality=1&isOutside=true';
                    frame.setAttribute('scrolling', 'no');
                    frame.setAttribute('frameborder', 'no');
                    frame.setAttribute('allowfullscreen', 'true');
                    frame.setAttribute('referrerpolicy', 'no-referrer');
                    mediaBox.innerHTML = '';
                    mediaBox.appendChild(stage);
                    stage.appendChild(frame);

                    var cobar = document.createElement('div');
                    cobar.className = 'co-watch-bar';
                    cobar.innerHTML = '<span class="co-watch-tip" id="coWatchTip">同片共看：画面无法自动同步，房主发令后大家同时操作。</span>';
                    stage.appendChild(cobar);
                    if (logged) {
                        var startBtn = document.createElement('button');
                        startBtn.className = 'btn btn-secondary btn-sm';
                        startBtn.type = 'button';
                        startBtn.textContent = '▶ 发起一起开始';
                        startBtn.addEventListener('click', function () {
                            if (!amController()) { YQB.toast('只有控场者可以发令', 'err'); return; }
                            sendSignal('PLAY');
                        });
                        var pauseBtn = document.createElement('button');
                        pauseBtn.className = 'btn btn-ghost btn-sm';
                        pauseBtn.type = 'button';
                        pauseBtn.textContent = '⏸ 通知暂停';
                        pauseBtn.addEventListener('click', function () {
                            if (!amController()) { YQB.toast('只有控场者可以发令', 'err'); return; }
                            sendSignal('PAUSE');
                        });
                        cobar.appendChild(startBtn);
                        cobar.appendChild(pauseBtn);
                    }

                    countdownEl = document.createElement('div');
                    countdownEl.className = 'sync-countdown hidden';
                    stage.appendChild(countdownEl);
                    return stage;
                }

                if (src.kind === 'netease' || src.kind === 'musicLink') {
                    // 外部音乐平台：版权保护无法同步进度，做「同曲共听」——发令倒计时，各自打开播放
                    coWatch = true;
                    musicMode = true;
                    mediaBox.innerHTML = '';
                    mediaBox.appendChild(stage);

                    if (src.kind === 'netease') {
                        // 网易云官方外链播放器可以内嵌（拿不到进度，只当展示）
                        var nframe = document.createElement('iframe');
                        nframe.className = 'netease-frame';
                        nframe.src = 'https://music.163.com/outchain/player?type=song&id='
                            + encodeURIComponent(src.songId) + '&auto=0&height=86';
                        nframe.setAttribute('frameborder', 'no');
                        nframe.setAttribute('scrolling', 'no');
                        stage.appendChild(nframe);
                    } else {
                        var linkCard = document.createElement('div');
                        linkCard.className = 'sync-blocked music-link-card';
                        linkCard.innerHTML = '<b>🎵 ' + escapeAttr(src.platform) + '链接</b>'
                            + '<p class="small muted">这类平台有版权保护，不能在房间里直接播放或同步进度。'
                            + '点「复制链接」，房主发令倒计时结束后大家同时打开播放。</p>'
                            + '<p class="small muted" style="word-break:break-all;">' + escapeAttr(ref) + '</p>';
                        var copyBtn = document.createElement('button');
                        copyBtn.className = 'btn btn-secondary btn-sm';
                        copyBtn.type = 'button';
                        copyBtn.textContent = '📋 复制链接';
                        copyBtn.addEventListener('click', function () {
                            var done = function () { copyBtn.textContent = '✓ 已复制'; };
                            var fallback = function () {
                                var ta = document.createElement('textarea');
                                ta.value = ref;
                                document.body.appendChild(ta);
                                ta.select();
                                try { document.execCommand('copy'); done(); } catch (e) {}
                                ta.remove();
                            };
                            if (navigator.clipboard && navigator.clipboard.writeText) {
                                navigator.clipboard.writeText(ref).then(done, fallback);
                            } else { fallback(); }
                        });
                        var openA = document.createElement('a');
                        openA.className = 'btn btn-ghost btn-sm';
                        openA.target = '_blank';
                        openA.rel = 'noopener';
                        openA.href = ref;
                        openA.textContent = '↗ 新窗口打开';
                        linkCard.appendChild(copyBtn);
                        linkCard.appendChild(openA);
                        stage.appendChild(linkCard);
                    }

                    var listenBar = document.createElement('div');
                    listenBar.className = 'co-watch-bar';
                    listenBar.innerHTML = '<span class="co-watch-tip" id="coWatchTip">播放器已内嵌在上方，点它的播放键即可听；房主发令后大家倒数一起点，进度各自控制。</span>';
                    stage.appendChild(listenBar);
                    if (logged) {
                        var listenStart = document.createElement('button');
                        listenStart.className = 'btn btn-secondary btn-sm';
                        listenStart.type = 'button';
                        listenStart.textContent = '▶ 发起一起开始';
                        listenStart.addEventListener('click', function () {
                            if (!amController()) { YQB.toast('只有控场者可以发令', 'err'); return; }
                            sendSignal('PLAY');
                        });
                        var listenPause = document.createElement('button');
                        listenPause.className = 'btn btn-ghost btn-sm';
                        listenPause.type = 'button';
                        listenPause.textContent = '⏸ 通知暂停';
                        listenPause.addEventListener('click', function () {
                            if (!amController()) { YQB.toast('只有控场者可以发令', 'err'); return; }
                            sendSignal('PAUSE');
                        });
                        listenBar.appendChild(listenStart);
                        listenBar.appendChild(listenPause);
                    }

                    countdownEl = document.createElement('div');
                    countdownEl.className = 'sync-countdown hidden';
                    stage.appendChild(countdownEl);
                    return stage;
                }

                media = document.createElement(src.kind === 'audio' ? 'audio' : 'video');
                media.id = 'syncMedia';
                media.preload = 'auto';
                media.playsInline = true;
                media.setAttribute('playsinline', 'playsinline');
                // 站内上传路径补应用名前缀，否则浏览器会解析到域名根而 404
                media.src = (/^(\/[A-Za-z0-9_-]+)?\/static\/uploads\//i.test(ref)
                    && ref.indexOf(YQB.ctx + '/') !== 0)
                    ? (YQB.ctx + ref) : ref;
                // 房主与未登录访客保留原生控制条；观众不给控制权，避免擅自拖动
                media.controls = owner || !logged;
                if (src.kind === 'audio' && !media.controls) {
                    stage.className += ' sync-audio';
                }
                mediaBox.innerHTML = '';
                mediaBox.appendChild(stage);
                stage.appendChild(media);

                if (logged && !owner) {
                    cover = document.createElement('div');
                    cover.className = 'sync-cover';
                    cover.innerHTML = '<b>点击加入' + (src.kind === 'audio' ? '一起听' : '一起看') + '</b>'
                        + '<small>画面与进度由房主控制</small>';
                    stage.appendChild(cover);
                    cover.addEventListener('click', function () {
                        unlocked = true;
                        hideCover();
                        follow();
                        ping();
                    });
                }
                return stage;
            }

            function showCover(text) {
                if (!cover) { return; }
                if (text) {
                    cover.innerHTML = '<b>点击继续同步</b><small>' + escapeAttr(text) + '</small>';
                }
                cover.classList.remove('hidden');
            }

            function hideCover() {
                if (cover) { cover.classList.add('hidden'); }
            }

            function tune(rate) {
                if (!media) { return; }
                try {
                    if (Math.abs(media.playbackRate - rate) > 0.001) { media.playbackRate = rate; }
                } catch (e) { /* 某些浏览器对 rate 有限制，忽略 */ }
            }

            function calibrate(serverTime) {
                if (!serverTime) { return; }
                var diff = Number(serverTime) - Date.now();
                // 小幅抖动不动，避免每次消息都把时钟拽一下
                if (!calibrated || Math.abs(diff - clockOffset) > 800) {
                    clockOffset = diff;
                    calibrated = true;
                }
            }

            function serverNow() {
                return Date.now() + clockOffset;
            }

            function targetNow() {
                if (!state.playing) { return state.position; }
                return state.position + Math.max(0, serverNow() - state.at) / 1000;
            }

            function applyState(msg) {
                var version = Number(msg.version || 0);
                if (version > 0 && version <= state.version) { return; }
                if (version > 0) { state.version = version; }
                state.position = Number(msg.position || 0);
                state.playing = msg.playing === true;
                state.at = Number(msg.serverTime || serverNow());
                state.rate = Number(msg.rate || 1) || 1;
                if (msg.controllerId != null) { controllerId = Number(msg.controllerId); }
                if (msg.ownerId != null) { ownerId = Number(msg.ownerId); }
                updateControllerUI();

                if (coWatch) {
                    applyCoWatch();
                    return;
                }

                if (owner) {
                    // 房主刷新或重连后接回上一次的进度，但不替用户按下播放
                    if (media && media.readyState >= 1) {
                        var resume = state.playing ? targetNow() : state.position;
                        if (resume > 0 && Math.abs(media.currentTime - resume) > 3) {
                            media.currentTime = Math.min(resume, media.duration || resume);
                        }
                    }
                    return;
                }
                follow();
            }

            // ---------- 控场权：申请 / 移交 / 收回 ----------
            function myId() {
                return Number('${not empty sessionScope.loginUser ? sessionScope.loginUser.userId : 0}');
            }

            function amController() {
                if (controllerId == null) { return owner; }
                return controllerId === myId();
            }

            function sendControl(action, targetId) {
                if (!ws || ws.readyState !== 1) { YQB.toast('连接未就绪，稍后再试', 'err'); return; }
                var payload = { action: action };
                if (targetId != null) { payload.targetId = targetId; }
                ws.send(JSON.stringify(payload));
            }

            // 供顶栏麦克风开关广播 MIC_STATE / SPEAKING
            window.__roomSendRaw = function (action, extra) {
                if (!ws || ws.readyState !== 1) { return; }
                var payload = { action: action };
                if (extra) {
                    Object.keys(extra).forEach(function (key) { payload[key] = extra[key]; });
                }
                ws.send(JSON.stringify(payload));
            };

            /** 从右侧成员列表解析 (userId, nickname)，供移交控场选择。 */
            function memberOptions() {
                var out = [];
                document.querySelectorAll('.member-row').forEach(function (row) {
                    var m = (row.getAttribute('href') || '').match(/space\?id=(\d+)/);
                    if (!m) { return; }
                    var nameEl = row.querySelector('b');
                    out.push({ id: Number(m[1]), name: nameEl ? nameEl.textContent : ('用户' + m[1]) });
                });
                return out;
            }

            function updateControllerUI() {
                var bar = document.getElementById('controllerBar');
                // 控场者动态获得原生控制条（同片共看 iframe 除外）
                if (media && !coWatch) {
                    media.controls = owner || !logged || amController();
                }
                if (media && amController() && !coWatch) {
                    attachControlHandlers();
                    buildRateControl();
                }
                if (!bar) { return; }
                var meId = myId();
                var isCtrl = amController();
                var ctrlName = '房主';
                if (controllerId != null && controllerId !== ownerId) {
                    var found = memberOptions().filter(function (m) { return m.id === controllerId; })[0];
                    ctrlName = found ? found.name : ('用户' + controllerId);
                }
                bar.innerHTML = '';
                var info = document.createElement('span');
                info.className = 'ctrl-info';
                info.textContent = isCtrl ? '你现在控场中' : ('🎥 控场：' + ctrlName);
                bar.appendChild(info);

                if (!logged) { return; }
                if (!isCtrl) {
                    var ask = document.createElement('button');
                    ask.type = 'button';
                    ask.className = 'btn btn-ghost btn-sm';
                    ask.textContent = '🙋 申请控场';
                    ask.addEventListener('click', function () { sendControl('CONTROLLER_REQUEST'); });
                    bar.appendChild(ask);
                }
                if (isOwner && controllerId != null && controllerId !== ownerId) {
                    var reclaim = document.createElement('button');
                    reclaim.type = 'button';
                    reclaim.className = 'btn btn-ghost btn-sm';
                    reclaim.textContent = '✋ 收回控场';
                    reclaim.addEventListener('click', function () { sendControl('CONTROLLER_RECLAIM'); });
                    bar.appendChild(reclaim);
                }
                if (isCtrl) {
                    var members = memberOptions().filter(function (m) { return m.id !== meId; });
                    if (members.length) {
                        var select = document.createElement('select');
                        select.className = 'input ctrl-select';
                        members.forEach(function (m) {
                            var opt = document.createElement('option');
                            opt.value = m.id;
                            opt.textContent = m.name;
                            select.appendChild(opt);
                        });
                        var give = document.createElement('button');
                        give.type = 'button';
                        give.className = 'btn btn-ghost btn-sm';
                        give.textContent = '➡ 移交控场';
                        give.addEventListener('click', function () {
                            sendControl('CONTROLLER_TRANSFER', Number(select.value));
                        });
                        bar.appendChild(select);
                        bar.appendChild(give);
                    }
                    if (controllerId != null && controllerId !== ownerId) {
                        var back = document.createElement('button');
                        back.type = 'button';
                        back.className = 'btn btn-ghost btn-sm';
                        back.textContent = '⬅ 交还房主';
                        back.addEventListener('click', function () { sendControl('CONTROLLER_TRANSFER', ownerId); });
                        bar.appendChild(back);
                    }
                }
            }

            /** 控场者变更后：观众成员拿到原生控制条与事件监听。 */
            function attachControlHandlers() {
                if (controlHandlersBound || !media) { return; }
                controlHandlersBound = true;
                media.addEventListener('play', function () { if (amController()) { sendSignal('PLAY'); } });
                media.addEventListener('pause', function () {
                    if (amController() && !leaving) { sendSignal('PAUSE'); }
                });
                media.addEventListener('seeked', function () { if (amController()) { sendSignal('SEEK'); } });
                media.addEventListener('ended', function () { if (amController()) { sendSignal('PAUSE'); } });
            }

            /** 同片共看 / 同曲共听：把"房主发了令"翻译成全房间都能看见的动作提示。 */
            function applyCoWatch() {
                if (state.playing) {
                    runCountdown(musicMode ? '▶ 现在点播放键一起听！' : '▶ 现在按下播放！');
                    var tip = document.getElementById('coWatchTip');
                    if (tip) { tip.textContent = musicMode
                        ? '倒数结束后，一起点上方内嵌播放器的播放键（进度各自控制）。'
                        : '房主发起了同步开始，倒计时结束后一起点播放。'; }
                } else {
                    var pauseTip = document.getElementById('coWatchTip');
                    if (pauseTip) { pauseTip.textContent = musicMode
                        ? '房主已发暂停令，请暂停你的音乐。'
                        : '房主已发暂停令，请暂停你的视频。'; }
                }
            }

            function runCountdown(doneText) {
                if (!countdownEl) { return; }
                var n = 3;
                countdownEl.classList.remove('hidden');
                countdownEl.textContent = n;
                if (countdownTimer) { clearInterval(countdownTimer); }
                countdownTimer = setInterval(function () {
                    n -= 1;
                    if (n <= 0) {
                        clearInterval(countdownTimer);
                        countdownTimer = null;
                        countdownEl.textContent = doneText;
                        setTimeout(function () { countdownEl.classList.add('hidden'); }, 6000);
                    } else {
                        countdownEl.textContent = n;
                    }
                }, 1000);
            }

            function follow() {
                if (!media || !isFinite(media.duration) || media.duration <= 0) { return; }
                if (owner) { return; }
                var target = Math.max(0, Math.min(targetNow(), media.duration - 0.05));
                var diff = target - media.currentTime;
                // 倍速态阈值放宽：1.5x/2x 下解码抖动更大，太敏感会来回抽
                var softDrift = state.rate !== 1 ? 1.0 : DRIFT_SOFT;
                var hardDrift = state.rate !== 1 ? 2.0 : DRIFT_HARD;
                var base = state.rate || 1;

                if (state.playing) {
                    if (!unlocked) { showCover('点一下画面即可开始同步播放'); return; }
                    if (Math.abs(diff) > hardDrift) {
                        // 只在偏差明显时硬跳，避免每隔两秒画面抽一下
                        if (media.readyState >= 2) { media.currentTime = target; }
                        tune(base);
                    } else if (Math.abs(diff) > softDrift) {
                        tune(diff > 0 ? base * RATE_FAST : base * RATE_SLOW);
                    } else {
                        tune(base);
                    }
                    if (media.paused) {
                        var p = media.play();
                        if (p && p.catch) {
                            p.catch(function () { showCover('浏览器需要你点一下才允许播放'); });
                        }
                    }
                } else {
                    tune(base);
                    if (!media.paused) { media.pause(); }
                    if (Math.abs(diff) > hardDrift && media.readyState >= 2) { media.currentTime = target; }
                }
            }

            function renderMeta() {
                if (!media) { return; }
                var cur = media.currentTime || 0;
                var dur = media.duration;
                if (bar) {
                    bar.style.width = (isFinite(dur) && dur > 0 ? (cur / dur * 100) : 0) + '%';
                }
                if (clockEl) {
                    clockEl.textContent = YQB.formatClock(cur)
                        + (isFinite(dur) && dur > 0 ? ' / ' + YQB.formatClock(dur) : '');
                }
            }

            function sendSignal(action, extra) {
                if (!logged || leaving) { return; }
                var position = media ? (media.currentTime || 0) : 0;
                var payload = { action: action, position: position };
                if (extra) {
                    Object.keys(extra).forEach(function (key) { payload[key] = extra[key]; });
                }
                if (ws && ws.readyState === 1) {
                    ws.send(JSON.stringify(payload));
                    return;
                }
                // 长连接没建立时退回 HTTP，至少让后来的人看到正确进度
                YQB.post('/room/control', {
                    roomId: ctxRoomId,
                    progress: Math.round(position),
                    playing: (media && !media.paused) ? 1 : 0
                });
            }

            function ping() {
                if (ws && ws.readyState === 1) {
                    ws.send(JSON.stringify({ action: 'PING' }));
                }
            }

            function scheduleReconnect() {
                if (retryTimer || !logged) { return; }
                retryTimer = setTimeout(function () {
                    retryTimer = null;
                    connect();
                }, retryDelay);
                retryDelay = Math.min(retryDelay * 2, 15000);
            }

            function connect() {
                if (!logged) {
                    setBadge(isLogin ? '未加入房间' : '未登录', '');
                    return;
                }
                var proto = location.protocol === 'https:' ? 'wss:' : 'ws:';
                var url = proto + '//' + location.host + YQB.ctx + '/ws/player/' + ctxRoomId;
                try {
                    ws = new WebSocket(url);
                } catch (e) {
                    scheduleReconnect();
                    return;
                }
                ws.onopen = function () {
                    wsReady = true;
                    retryDelay = 2000;
                    // 服务端可能重建过时间线（版本号从 0 重新开始），重连时不能沿用旧序号
                    state.version = -1;
                    setBadge('已连接', 'ok');
                    ping();
                    if (heartbeat) { clearInterval(heartbeat); }
                    heartbeat = setInterval(ping, 30000);
                };
                ws.onmessage = function (event) {
                    var msg;
                    try { msg = JSON.parse(event.data); } catch (e) { return; }
                    if (!msg) { return; }
                    lastMessageAt = Date.now();
                    if (msg.serverTime) { calibrate(msg.serverTime); }
                    if (msg.type === 'STATE' || msg.type === 'SYNC') {
                        applyState(msg);
                    } else if (msg.type === 'CHAT') {
                        // 聊天帧：交给弹幕层（发送走 HTTP，这里只管实时展示）
                        if (window.__danmakuPush) {
                            window.__danmakuPush(msg);
                        }
                    } else if (msg.type === 'CONTROLLER') {
                        controllerId = Number(msg.controllerId);
                        updateControllerUI();
                        YQB.toast(amController() ? '控场权已交给你' : '控场权已变更', 'ok');
                    } else if (msg.type === 'CONTROLLER_REQUEST') {
                        if (amController() && Number(msg.userId) !== myId()
                            && window.confirm((msg.nickname || '有人') + ' 申请控场，同意吗？')) {
                            sendControl('CONTROLLER_APPROVE', Number(msg.userId));
                        }
                    } else if (msg.type === 'VIDEO_CHANGE' || msg.type === 'SONG_CHANGE') {
                        YQB.toast(msg.type === 'SONG_CHANGE' ? '房主切歌了，正在同步新歌曲…' : '控场者换片了，正在同步新内容…', 'ok');
                        setTimeout(function () { location.reload(); }, 1200);
                    } else if (msg.type === 'QUEUE_CHANGE') {
                        if (window.__refreshQueue) { window.__refreshQueue(msg.queue); }
                    } else if (msg.type === 'DENIED') {
                        YQB.toast(msg.message || '没有操作权限', 'err');
                    }
                };
                ws.onclose = function (event) {
                    wsReady = false;
                    if (heartbeat) { clearInterval(heartbeat); heartbeat = null; }
                    if (event && (event.reason === 'LOGIN_REQUIRED' || event.code === 1008)) {
                        // 服务端没认出场上的登录态：不重连（重连也会被拒），退到轮询兜底
                        setBadge('降级为轮询同步', 'warn');
                        return;
                    }
                    setBadge('重连中', 'warn');
                    scheduleReconnect();
                };
                ws.onerror = function () { /* onclose 里统一处理重连 */ };
            }

            // ------- 装载 -------
            var src = mediaSource(ref);
            if (!src) {
                renderUnsupported();
                if (openBtn) { openBtn.href = ref; }
                return;
            }

            // 网易云：先向服务端请求官方解析的音频直链；成功走同一条时间轴强同步，
            // 未配置凭证 / 版权受限 / 直链被拒时回退官方 outchain 播放器（同曲共听）。
            if (src.kind === 'netease') {
                var originalRef = ref;
                var songId = src.songId;
                setBadge('解析中', '');
                if (hintEl) { hintEl.textContent = '正在解析网易云歌曲，请稍候…'; }
                fetch(YQB.ctx + '/room/music/resolve?roomId=' + ctxRoomId
                        + '&ref=' + encodeURIComponent(originalRef), {
                    headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
                }).then(function (r) { return r.json(); }).then(function (res) {
                    if (res.code === 0 && res.data && res.data.url) {
                        ref = res.data.url;
                        src = { kind: 'audio' };
                        neteaseResolved = true;
                        if (hintEl) { hintEl.textContent = '已解析在线直链，进度由控场者同步。'; }
                    } else {
                        neteaseError = (res && res.msg) ? res.msg : '未能解析网易云播放直链';
                        if (/300|未授权当前接口|个人开发者/.test(neteaseError)) {
                            neteaseError = '个人开发者账号不支持网易云播放地址 API，请改用「上传本地音频」同步';
                        }
                        if (hintEl) { hintEl.textContent = neteaseError + '。当前仅回退官方播放器，进度无法同步。'; }
                        setBadge('无法同步', 'warn');
                        YQB.toast(neteaseError, 'err');
                    }
                    mount();
                }).catch(function () {
                    neteaseError = '请求网易云解析接口失败';
                    if (hintEl) { hintEl.textContent = neteaseError + '。当前仅回退官方播放器，进度无法同步。'; }
                    setBadge('无法同步', 'warn');
                    YQB.toast(neteaseError, 'err');
                    mount();
                });
            } else {
                mount();
            }

            function mount() {
                buildMedia(src);

                // 直链可能是防盗链音频，浏览器加载失败就退回官方外链播放器
                if (neteaseResolved && media) {
                    media.addEventListener('error', function () {
                        if (!neteaseResolved) { return; }
                        neteaseResolved = false;
                        ref = originalRef;
                        var fb = document.createElement('iframe');
                        fb.className = 'netease-frame';
                        fb.src = 'https://music.163.com/outchain/player?type=song&id='
                            + encodeURIComponent(songId) + '&auto=0&height=86';
                        fb.setAttribute('frameborder', 'no');
                        fb.setAttribute('scrolling', 'no');
                        mediaBox.innerHTML = '';
                        mediaBox.appendChild(fb);
                        coWatch = true;
                        musicMode = true;
                        neteaseError = '直链在当前网络无法播放';
                        setBadge('无法同步', 'warn');
                        if (hintEl) { hintEl.textContent = neteaseError + '，已回退官方播放器；进度无法同步。'; }
                        YQB.toast(neteaseError, 'err');
                    });
                }

                if (coWatch) {
                    // 同片共看：没有本地 media 元素可驱动，徽标和提示都切到共看语义
                    if (src.kind === 'netease' || src.kind === 'musicLink') {
                        setBadge(neteaseError ? '无法同步' : '同曲共听', neteaseError ? 'warn' : 'ok');
                    } else {
                        setBadge('同片共看', 'ok');
                    }
                    if (hintEl && !neteaseResolved) {
                        if (src.kind === 'netease' || src.kind === 'musicLink') {
                            hintEl.textContent = neteaseError
                                ? neteaseError + '。请到网易云开放平台为当前 AppID 开通「获取歌曲播放url / 播放地址API」权限；也可改用「上传本地音频」实现同步。'
                                : '播放器已内嵌在上方，直接点播放键即可听；点「发起一起开始」可让大家倒数后一起点（进度各自控制）。';
                        } else {
                            hintEl.textContent = owner
                                ? '点击「发起一起开始」，全房间会出现 3 秒倒计时，届时一起点播放。'
                                : '房主发令后会出现倒计时，届时一起点播放。';
                        }
                    }
                    if (openBtn && src.kind === 'bilibili') {
                        openBtn.href = 'https://www.bilibili.com/video/' + encodeURIComponent(bvid);
                    }
                    if (bar) { bar.style.width = '0%'; }
                    if (clockEl && src.kind !== 'netease' && src.kind !== 'musicLink') { clockEl.textContent = '共看'; }
                    buildControllerBar();
                } else {
                    media.addEventListener('timeupdate', renderMeta);
                    media.addEventListener('loadedmetadata', function () {
                        renderMeta();
                        if (owner) {
                            // 房主刷新后接回上一次的进度（不替他按下播放）
                            if (state.position > 0.5 && Math.abs(media.currentTime - state.position) > 1) {
                                media.currentTime = Math.min(state.position, media.duration || state.position);
                            }
                            return;
                        }
                        follow();
                    });
                    media.addEventListener('canplay', function () {
                        if (!owner) { follow(); }
                    });

                    if (owner) {
                        attachControlHandlers();
                        if (hintEl) { hintEl.textContent = '你的播放、暂停和拖动会实时同步给房间内所有人。'; }
                    } else if (logged) {
                        if (hintEl) { hintEl.textContent = '画面与进度由控场者控制，可点击「申请控场」接管。'; }
                    }
                    if (openBtn) { openBtn.href = ref; }
                    buildControllerBar();
                    buildRateControl();
                }
            }

            /** 控场条：显示当前控场者 + 申请/移交/收回按钮（媒体房通用）。 */
            function buildControllerBar() {
                if (document.getElementById('controllerBar')) { return; }
                var playerEl = mediaBox.closest('.player');
                if (!playerEl) { return; }
                var bar = document.createElement('div');
                bar.id = 'controllerBar';
                bar.className = 'controller-bar';
                // 影院模式：控场条挂在顶部细条的右侧成员区旁
                var topLine = document.querySelector('.tt-line');
                if (topLine) {
                    topLine.insertBefore(bar, topLine.querySelector('.tt-actions'));
                } else {
                    playerEl.insertBefore(bar, mediaBox);
                }
                updateControllerUI();
            }

            /** 倍速：只有控场者能改，房间内所有人跟着切（倍速态纠偏阈值放宽）。 */
            function buildRateControl() {
                if (!media || !amController()) { return; }
                var playerEl = mediaBox.closest('.player');
                if (!playerEl || document.getElementById('rateSelect')) { return; }
                var wrap = document.createElement('span');
                wrap.className = 'rate-ctrl';
                var label = document.createElement('span');
                label.className = 'hint';
                label.textContent = '倍速';
                var select = document.createElement('select');
                select.id = 'rateSelect';
                select.className = 'input ctrl-select';
                [0.5, 1, 1.25, 1.5, 2].forEach(function (r) {
                    var opt = document.createElement('option');
                    opt.value = r;
                    opt.textContent = r + 'x';
                    select.appendChild(opt);
                });
                select.addEventListener('change', function () {
                    sendSignal('RATE_CHANGE', { rate: Number(select.value) });
                });
                wrap.appendChild(label);
                wrap.appendChild(select);
                var row = document.getElementById('openContent') ? document.getElementById('openContent').parentNode : null;
                if (row) { row.appendChild(wrap); }
            }

            // 关页面/刷新时浏览器会补一个 pause 事件，别把它当成"房主暂停了"
            window.addEventListener('beforeunload', function () { leaving = true; });

            connect();

            // 播放中周期性对表：靠倍速微调吃掉解码与网络造成的漂移
            setInterval(function () {
                if (!owner && state.playing) { follow(); }
            }, 2000);

            // 兜底轮询：长连接健康时几乎不产生请求；一旦房主那边断了（观众本身 WS 还活着），
            // 这里靠数据库把进度追回来，不至于整套同步静默失效。
            if (logged) {
                setInterval(function () {
                    if (wsReady && Date.now() - lastMessageAt < 12000) { return; }
                    YQB.post('/room/sync', { roomId: ctxRoomId }).then(function (res) {
                        if (res.code !== 0 || !res.data) { return; }
                        var serverTime = Number(res.data.server_time || Date.now());
                        calibrate(serverTime);
                        var live = Number(res.data.live_progress || 0);
                        var playing = Number(res.data.playing) === 1;
                        if (coWatch) {
                            // 共看模式只关心令：开始/暂停状态变化时给一次提示
                            if (playing !== state.playing) {
                                state.playing = playing;
                                applyCoWatch();
                            }
                            return;
                        }
                        if (playing === state.playing && Math.abs(live - targetNow()) < 2.5) { return; }
                        state.position = live;
                        state.playing = playing;
                        state.at = serverTime;
                        if (!owner) { follow(); }
                    });
                }, 5000);
            }

            // 手机切后台、切 WiFi 回来时立刻补一次
            document.addEventListener('visibilitychange', function () {
                if (!document.hidden && !owner) { follow(); }
            });
        }


        // ---------- 共享白板 ----------
        function initWhiteboard() {
            var canvas = document.getElementById('wbCanvas');
            var wrap = document.getElementById('wbWrap');
            if (!canvas || !wrap) { return; }
            var ctx = canvas.getContext('2d');
            var strokes = [];
            var lastStrokeId = 0;
            var current = null;
            var color = '#2B2A27';
            var width = 2;
            var poller = null;

            function resize() {
                var rect = wrap.getBoundingClientRect();
                canvas.width = Math.max(1, Math.floor(rect.width));
                canvas.height = Math.max(1, Math.floor(rect.height));
                redraw();
            }

            function drawStroke(stroke) {
                var pts = stroke.points || [];
                if (!pts.length) { return; }
                ctx.strokeStyle = stroke.color || '#2B2A27';
                ctx.lineWidth = stroke.width || 2;
                ctx.lineCap = 'round';
                ctx.lineJoin = 'round';
                ctx.beginPath();
                ctx.moveTo(pts[0][0] * canvas.width, pts[0][1] * canvas.height);
                for (var i = 1; i < pts.length; i++) {
                    ctx.lineTo(pts[i][0] * canvas.width, pts[i][1] * canvas.height);
                }
                ctx.stroke();
            }

            function redraw() {
                ctx.clearRect(0, 0, canvas.width, canvas.height);
                strokes.forEach(drawStroke);
                if (current) { drawStroke(current); }
            }

            function pointOf(evt) {
                var rect = canvas.getBoundingClientRect();
                var x = (evt.clientX - rect.left) / rect.width;
                var y = (evt.clientY - rect.top) / rect.height;
                return [Math.max(0, Math.min(1, Number(x.toFixed(4)))), Math.max(0, Math.min(1, Number(y.toFixed(4))))];
            }

            canvas.addEventListener('pointerdown', function (evt) {
                if (!isLogin) { YQB.toast('登录后即可在白板上书写', 'err'); return; }
                evt.preventDefault();
                canvas.setPointerCapture(evt.pointerId);
                current = { points: [pointOf(evt)], color: color, width: width };
                redraw();
            });
            canvas.addEventListener('pointermove', function (evt) {
                if (!current) { return; }
                current.points.push(pointOf(evt));
                redraw();
            });
            function finish() {
                if (!current) { return; }
                var stroke = current;
                current = null;
                strokes.push(stroke);
                redraw();
                YQB.post('/room/stroke/add', {
                    roomId: ctxRoomId,
                    color: stroke.color,
                    width: stroke.width,
                    points: JSON.stringify(stroke.points)
                }).then(function (res) {
                    if (res.code !== 0) { YQB.toast(res.msg, 'err'); }
                });
            }
            canvas.addEventListener('pointerup', finish);
            canvas.addEventListener('pointerleave', finish);

            document.querySelectorAll('.wb-color').forEach(function (btn) {
                btn.addEventListener('click', function () {
                    color = btn.getAttribute('data-color');
                    document.querySelectorAll('.wb-color').forEach(function (b) { b.classList.toggle('active', b === btn); });
                });
            });
            document.querySelectorAll('.wb-width').forEach(function (btn) {
                btn.addEventListener('click', function () {
                    width = Number(btn.getAttribute('data-width'));
                    document.querySelectorAll('.wb-width').forEach(function (b) { b.classList.toggle('active', b === btn); });
                });
            });
            bind('wbClearBtn', function () {
                if (!YQB.confirmAction('确定清空所有人的白板内容吗？')) { return; }
                YQB.post('/room/stroke/clear', { roomId: ctxRoomId }).then(function (res) {
                    if (res.code === 0) {
                        strokes = [];
                        lastStrokeId = 0;
                        redraw();
                        YQB.toast('白板已清空', 'ok');
                    } else {
                        YQB.toast(res.msg, 'err');
                    }
                });
            });

            function loadStrokes() {
                fetch(YQB.ctx + '/room/stroke/list?roomId=' + ctxRoomId + '&after=' + lastStrokeId, {
                    headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
                }).then(function (r) { return r.json(); }).then(function (res) {
                    if (res.code !== 0 || !res.data) { return; }
                    var added = false;
                    res.data.forEach(function (row) {
                        if (row.stroke_id <= lastStrokeId) { return; }
                        lastStrokeId = row.stroke_id;
                        var pts = [];
                        try { pts = JSON.parse(row.points); } catch (e) { pts = []; }
                        strokes.push({ points: pts, color: row.color, width: row.width });
                        added = true;
                    });
                    if (added) { redraw(); }
                }).catch(function () {});
            }

            window.__wbResize = resize;
            window.addEventListener('resize', resize);
            resize();
            loadStrokes();
            poller = setInterval(loadStrokes, 2500);
        }

        // ---------- 房间聊天与语音消息 ----------
        function initRoomChat(box) {
            var list = box.querySelector('[data-room-chat-list]');
            var form = box.querySelector('[data-room-chat-form]');
            var input = box.querySelector('[data-room-chat-input]');
            var roomId = box.getAttribute('data-room');
            var lastId = 0;
            var me = '${not empty sessionScope.loginUser ? sessionScope.loginUser.userId : 0}';

            function timeText(value) {
                var d = typeof value === 'number' ? new Date(value) : new Date(String(value).replace(' ', 'T'));
                if (isNaN(d.getTime())) { return ''; }
                function pad(n) { return (n < 10 ? '0' : '') + n; }
                return pad(d.getHours()) + ':' + pad(d.getMinutes());
            }

            function append(row) {
                var rowEl = document.createElement('div');
                rowEl.className = 'room-chat-row' + (String(row.user_id) === String(me) ? ' me' : '');
                var head = document.createElement('div');
                head.className = 'room-chat-head';
                var name = document.createElement(row.user_id ? 'a' : 'b');
                if (row.user_id) {
                    name.className = 'room-chat-name';
                    name.href = YQB.ctx + '/space?id=' + row.user_id;
                    name.title = '进入 TA 的空间';
                }
                name.textContent = row.nickname || '同伴';
                var time = document.createElement('small');
                time.textContent = timeText(row.create_time);
                head.appendChild(name);
                head.appendChild(time);
                rowEl.appendChild(head);

                if (row.content) {
                    var bubble = document.createElement('div');
                    bubble.className = 'room-chat-bubble';
                    bubble.textContent = row.content;
                    rowEl.appendChild(bubble);
                }
                if (row.media_url) {
                    var imageLink = document.createElement('a');
                    imageLink.href = YQB.ctx + row.media_url;
                    imageLink.target = '_blank';
                    imageLink.rel = 'noopener';
                    var image = document.createElement('img');
                    image.className = 'room-chat-image';
                    image.src = YQB.ctx + row.media_url;
                    image.alt = '图片消息';
                    image.loading = 'lazy';
                    imageLink.appendChild(image);
                    rowEl.appendChild(imageLink);
                }
                if (row.attachment_url) {
                    var fileLink = document.createElement('a');
                    fileLink.className = 'room-chat-file';
                    fileLink.href = YQB.ctx + '/room/chat/download?id=' + row.chat_id;
                    var fileIco = document.createElement('span');
                    fileIco.textContent = '📎';
                    var fileName = document.createElement('span');
                    fileName.textContent = row.attachment_name || '附件';
                    var fileOp = document.createElement('small');
                    fileOp.textContent = '下载';
                    fileLink.appendChild(fileIco);
                    fileLink.appendChild(fileName);
                    fileLink.appendChild(fileOp);
                    rowEl.appendChild(fileLink);
                }
                if (row.audio_url) {
                    var audio = document.createElement('audio');
                    audio.controls = true;
                    audio.preload = 'metadata';
                    audio.src = YQB.ctx + row.audio_url;
                    rowEl.appendChild(audio);
                }
                list.appendChild(rowEl);
                list.scrollTop = list.scrollHeight;
            }

            function loadChat() {
                fetch(YQB.ctx + '/room/chat/list?roomId=' + roomId + '&after=' + lastId, {
                    headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
                }).then(function (r) { return r.json(); }).then(function (res) {
                    if (res.code !== 0 || !res.data) { return; }
                    res.data.forEach(function (row) {
                        if (row.chat_id <= lastId) { return; }
                        lastId = row.chat_id;
                        append(row);
                    });
                }).catch(function () {});
            }

            if (form) {
                form.addEventListener('submit', function (evt) {
                    evt.preventDefault();
                    if (!window.YQBComposer.hasContent(form)) {
                        YQB.toast('写点内容，或添加图片/文件/语音', 'err');
                        return;
                    }
                    var btn = form.querySelector('button[type="submit"]');
                    if (btn) { btn.disabled = true; btn.textContent = '发送中…'; }
                    var fd = window.YQBComposer.build(form);
                    fetch(YQB.ctx + '/room/chat/send', {
                        method: 'POST',
                        body: fd,
                        headers: { 'X-Requested-With': 'XMLHttpRequest', 'Accept': 'application/json' }
                    }).then(function (r) { return r.json(); }).then(function (res) {
                        if (btn) { btn.disabled = false; btn.textContent = '发送'; }
                        if (res.code !== 0) {
                            YQB.toast(res.msg, 'err');
                            return;
                        }
                        window.YQBComposer.reset(form);
                        loadChat();
                    }).catch(function () {
                        if (btn) { btn.disabled = false; btn.textContent = '发送'; }
                        YQB.toast('消息发送失败，请检查网络', 'err');
                    });
                });
            }

            loadChat();
            setInterval(loadChat, 3000);
        }

        // ---------- 弹幕条（媒体房共用）：上层飘字 + 底部输入 + 可展开最近 50 条 ----------
        function initDanmaku() {
            var bar = document.getElementById('danmakuBar');
            if (!bar) { return; }
            var input = document.getElementById('danmakuInput');
            var sendBtn = document.getElementById('danmakuSend');
            var toggleBtn = document.getElementById('danmakuToggle');
            var listEl = document.getElementById('danmakuList');
            var listLoaded = false;
            var danmakuOn = true;
            var me = '${not empty sessionScope.loginUser ? sessionScope.loginUser.userId : 0}';

            function stageEl() {
                var box = document.getElementById('mediaBox');
                if (!box) { return null; }
                // 共读阅读器有专门的弹幕浮层（不随正文滚动），媒体房直接飘在画面上
                return box.querySelector('.dm-layer') || box.querySelector('.sync-stage');
            }

            /** 上层弹幕：从右往左飘一条，随机高度，自己发的描边高亮。 */
            function floatItem(text, mine) {
                var stage = stageEl();
                if (!stage || !text || !danmakuOn) { return; }
                var item = document.createElement('span');
                item.className = 'dm-item' + (mine ? ' mine' : '');
                item.textContent = text;
                item.style.top = (12 + Math.random() * 55) + '%';
                item.style.animationDuration = (7 + Math.random() * 3) + 's';
                stage.appendChild(item);
                setTimeout(function () { item.remove(); }, 10500);
            }

            function appendToList(frame) {
                if (!listEl || listEl.classList.contains('hidden')) { return; }
                var row = document.createElement('div');
                row.className = 'dm-row' + (String(frame.userId) === String(me) ? ' me' : '');
                var b = document.createElement(frame.userId ? 'a' : 'b');
                if (frame.userId) {
                    b.className = 'dm-name';
                    b.href = YQB.ctx + '/space?id=' + frame.userId;
                    b.title = '进入 TA 的空间';
                }
                b.textContent = frame.nickname || '同伴';
                var span = document.createElement('span');
                span.textContent = frame.content || '';
                row.appendChild(b);
                row.appendChild(span);
                listEl.appendChild(row);
                while (listEl.children.length > 50) { listEl.removeChild(listEl.firstChild); }
                listEl.scrollTop = listEl.scrollHeight;
            }

            // 自己刚发出的弹幕：本地已经飘过一次，WS 回推时不重复显示
            var selfEcho = {};

            function markSelf(text) {
                var now = Date.now();
                for (var key in selfEcho) {
                    if (selfEcho[key] < now) { delete selfEcho[key]; }
                }
                selfEcho[text] = now + 5000;
            }

            // WS 聊天帧入口（initSyncPlayer 的 onmessage 调用）
            window.__danmakuPush = function (frame) {
                var own = String(frame.userId) === String(me);
                if (own && selfEcho[frame.content] && selfEcho[frame.content] > Date.now()) {
                    delete selfEcho[frame.content];
                    appendToList(frame);
                    return;
                }
                floatItem(frame.content, own);
                appendToList(frame);
            };

            function send() {
                if (!isLogin) { YQB.toast('登录后才能发弹幕', 'err'); return; }
                var text = (input.value || '').trim();
                if (!text) { return; }
                YQB.post('/room/chat/send', { roomId: ctxRoomId, content: text }).then(function (res) {
                    if (res.code !== 0) { YQB.toast(res.msg, 'err'); return; }
                    input.value = '';
                    markSelf(text);
                    floatItem(text, true);
                });
            }

            var switchBtn = document.getElementById('danmakuSwitch');
            if (switchBtn) {
                switchBtn.addEventListener('click', function () {
                    danmakuOn = !danmakuOn;
                    switchBtn.textContent = danmakuOn ? '弹幕：开' : '弹幕：关';
                    if (!danmakuOn) {
                        document.querySelectorAll('.dm-layer .dm-item, .sync-stage .dm-item').forEach(function (el) { el.remove(); });
                    }
                });
            }

            sendBtn.addEventListener('click', send);
            input.addEventListener('keydown', function (evt) {
                if (evt.key === 'Enter') { evt.preventDefault(); send(); }
            });
            bar.querySelectorAll('.dm-quick-btn').forEach(function (btn) {
                btn.addEventListener('click', function () {
                    if (!isLogin) { YQB.toast('登录后才能发弹幕', 'err'); return; }
                    YQB.post('/room/chat/send', { roomId: ctxRoomId, content: btn.getAttribute('data-text') })
                        .then(function (res) {
                            if (res.code !== 0) { YQB.toast(res.msg, 'err'); return; }
                            markSelf(btn.getAttribute('data-text'));
                            floatItem(btn.getAttribute('data-text'), true);
                        });
                });
            });

            toggleBtn.addEventListener('click', function () {
                var hidden = listEl.classList.toggle('hidden');
                toggleBtn.textContent = hidden ? '💬 记录' : '⬆ 收起';
                if (!hidden && !listLoaded) {
                    listLoaded = true;
                    fetch(YQB.ctx + '/room/chat/list?roomId=' + ctxRoomId + '&after=0', {
                        headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
                    }).then(function (r) { return r.json(); }).then(function (res) {
                        if (res.code !== 0 || !res.data) { return; }
                        // 只保留最近 50 条
                        res.data.slice(-50).forEach(function (row) {
                            appendToList({ userId: row.user_id, nickname: row.nickname, content: row.content });
                        });
                    }).catch(function () {});
                }
            });
        }

        // ---------- 共读房：书架（第一层）+ 阅读器（第二层） ----------
        function initReader() {
            var shelfEl = document.getElementById('bookshelf');
            var wallEl = document.getElementById('bookWall');
            var tagsEl = document.getElementById('shelfTags');
            var readerEl = document.getElementById('readerView');
            var stage = document.getElementById('readerStage');
            var canvas = document.getElementById('pdfCanvas');
            var txtBody = document.getElementById('txtBody');
            var emptyEl = document.getElementById('readerEmpty');
            var titleEl = document.getElementById('readerTitle');
            var kindBadge = document.getElementById('readerKindBadge');
            var pageInfo = document.getElementById('pageInfo');
            var prevBtn = document.getElementById('pagePrev');
            var nextBtn = document.getElementById('pageNext');
            var syncBtn = document.getElementById('readSyncBtn');
            var leaveBtn = document.getElementById('readLeaveBtn');
            var syncBadge = document.getElementById('readSyncBadge');
            var hintEl = document.getElementById('readerHint');
            var notesEl = document.getElementById('myNotes');
            var progressEl = document.getElementById('memberProgress');
            var modal = document.getElementById('bookModal');
            var meId = '${not empty sessionScope.loginUser ? sessionScope.loginUser.userId : 0}';
            var controllerId = 0;

            var books = [];
            var activeTag = '';
            var book = null;          // 当前打开的书
            var pdfDoc = null;
            var pageNum = 1;
            var txtLoaded = false;
            var syncOn = false;       // 服务端的同步阅读开关
            var syncBookId = null;    // 当前同步的书
            var syncAnchorType = 'PAGE';
            var syncAnchor = 0;
            var leftSync = false;     // 我主动离开了同步（不硬拽）
            var anchorTimer = null;
            var reportTimer = null;
            var noteTimer = null;
            var hintTimer = null;
            var resizeTimer = null;

            initDanmaku();

            function escapeHtml(s) {
                return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
                    return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
                });
            }
            function amController() { return isOwner || Number(controllerId) === Number(meId); }
            function bookId() { return book ? Number(book.book_id) : 0; }
            function following() { return syncOn && syncBookId === bookId(); }

            // ---- WS：共读信令（READ_SYNC / READ_ANCHOR / READ_LEAVE / CHAT / CONTROLLER） ----
            var ws = null;
            function connect() {
                try {
                    ws = new WebSocket((location.protocol === 'https:' ? 'wss://' : 'ws://')
                        + location.host + '${ctx}/ws/player/' + ctxRoomId);
                } catch (e) { return; }
                ws.onopen = function () {
                    window.__roomSendRaw = function (action, extra) {
                        if (ws && ws.readyState === 1) {
                            var payload = extra || {};
                            payload.action = action;
                            ws.send(JSON.stringify(payload));
                        }
                    };
                };
                ws.onmessage = function (evt) {
                    var msg;
                    try { msg = JSON.parse(evt.data); } catch (e) { return; }
                    if (msg.type === 'READ_SYNC') { handleSyncFrame(msg); return; }
                    if (msg.type === 'READ_ANCHOR') { handleAnchorFrame(msg); return; }
                    if (msg.type === 'READ_LEAVE') {
                        if (Number(msg.userId) !== Number(meId)) {
                            YQB.toast((msg.nickname || '同伴') + (msg.leaving ? ' 暂时离开了同步阅读' : ' 回到了同步阅读'));
                        }
                        return;
                    }
                    if (msg.type === 'CHAT') { if (window.__danmakuPush) { window.__danmakuPush(msg); } return; }
                    if (msg.type === 'CONTROLLER' || msg.type === 'STATE') {
                        controllerId = Number(msg.controllerId || 0);
                        updateButtons();
                    }
                };
                ws.onclose = function () {
                    window.__roomSendRaw = null;
                    setTimeout(connect, 3000);
                };
            }
            if (isLogin) { connect(); }

            // ---- 书架 ----
            function loadShelf() {
                fetch(YQB.ctx + '/room/book/list?roomId=' + ctxRoomId, { headers: { 'Accept': 'application/json' } })
                    .then(function (r) { return r.json(); })
                    .then(function (res) {
                        if (res.code !== 0 || !res.data) {
                            wallEl.innerHTML = '<div class="hint">' + escapeHtml(res.msg || '书架加载失败，刷新页面重试') + '</div>';
                            return;
                        }
                        books = res.data.books || [];
                        var st = res.data.readState || {};
                        syncOn = st.syncOn === true;
                        syncBookId = st.bookId ? Number(st.bookId) : null;
                        syncAnchorType = st.anchorType || 'PAGE';
                        syncAnchor = Number(st.anchor || 0);
                        renderTags();
                        renderWall();
                        updateButtons();
                    })
                    .catch(function () {
                        wallEl.innerHTML = '<div class="hint">书架加载失败，刷新页面重试</div>';
                    });
            }

            function visibleBooks() {
                return books.filter(function (b) {
                    var st = b.status || 'APPROVED';
                    if (st === 'REJECTED') { return false; }
                    // 待审核的书：审核者（控场者/房主）和上传者本人可见
                    if (st === 'PENDING') {
                        return amController() || Number(b.added_by) === Number(meId);
                    }
                    return true;
                });
            }

            function renderTags() {
                var set = [];
                visibleBooks().forEach(function (b) {
                    String(b.tags || '').split(/[,，]/).forEach(function (t) {
                        t = t.trim();
                        if (t && set.indexOf(t) < 0) { set.push(t); }
                    });
                });
                var html = '<button type="button" class="shelf-tag' + (activeTag === '' ? ' active' : '') + '" data-tag="">全部</button>';
                set.forEach(function (t) {
                    html += '<button type="button" class="shelf-tag' + (activeTag === t ? ' active' : '') + '" data-tag="' + escapeHtml(t) + '">#' + escapeHtml(t) + '</button>';
                });
                tagsEl.innerHTML = html;
                tagsEl.querySelectorAll('.shelf-tag').forEach(function (btn) {
                    btn.addEventListener('click', function () {
                        activeTag = btn.getAttribute('data-tag');
                        renderTags();
                        renderWall();
                    });
                });
            }

            function renderWall() {
                var list = visibleBooks().filter(function (b) {
                    return !activeTag || String(b.tags || '').indexOf(activeTag) >= 0;
                });
                if (!list.length) {
                    wallEl.innerHTML = '<div class="empty" style="padding:40px 4px;"><span class="emoji">📚</span>书架还是空的，点右上角「添加书籍」上传 PDF/TXT 或填外部直链（成员上传后由房主审核）</div>';
                    return;
                }
                wallEl.innerHTML = '';
                list.forEach(function (b) {
                    var t = String(b.title || '');
                    var hue = 0;
                    for (var i = 0; i < t.length; i++) { hue = (hue * 31 + t.charCodeAt(i)) % 360; }
                    var pending = (b.status || 'APPROVED') === 'PENDING';
                    var card = document.createElement('div');
                    card.className = 'book-card' + (pending ? ' pending' : '');
                    card.innerHTML = '<div class="book-cover" style="background:linear-gradient(155deg,hsl(' + hue + ',42%,76%),hsl(' + ((hue + 46) % 360) + ',48%,50%));"><span>' + escapeHtml(t.charAt(0) || '书') + '</span></div>'
                        + '<div class="book-meta"><b title="' + escapeHtml(t) + '">' + escapeHtml(t) + '</b>'
                        + '<small>' + escapeHtml(b.author || '佚名') + ' · ' + escapeHtml(b.file_type) + '</small>'
                        + '<div class="book-tags">' + escapeHtml(b.tags || '').split(/[,，]/).filter(Boolean).slice(0, 3).map(function (x) { return '<i>#' + escapeHtml(x) + '</i>'; }).join('')
                        + (pending ? '<i class="badge-pending">' + (amController() ? '待审核' : '待房主审核') + '</i>' : '') + '</div></div>'
                        + '<div class="book-actions"><button type="button" class="btn btn-primary btn-sm book-open">📖 阅读</button>'
                        + (pending && amController() ? '<button type="button" class="btn btn-secondary btn-sm book-approve" title="审核通过，全员可见">✓</button><button type="button" class="btn btn-ghost btn-sm book-reject" title="拒绝上架">✗</button>'
                            : ((isOwner || Number(b.added_by) === Number(meId)) ? '<button type="button" class="btn btn-ghost btn-sm book-del">下架</button>' : '')) + '</div>';
                    card.querySelector('.book-open').addEventListener('click', function () { openBook(b); });
                    var approveBtn = card.querySelector('.book-approve');
                    if (approveBtn) {
                        approveBtn.addEventListener('click', function () { reviewBook(b, true); });
                    }
                    var rejectBtn = card.querySelector('.book-reject');
                    if (rejectBtn) {
                        rejectBtn.addEventListener('click', function () { reviewBook(b, false); });
                    }
                    var del = card.querySelector('.book-del');
                    if (del) {
                        del.addEventListener('click', function () {
                            if (!YQB.confirmAction('下架《' + t + '》？成员的阅读进度会一并清掉。')) { return; }
                            YQB.post('/room/book/delete', { roomId: ctxRoomId, bookId: b.book_id })
                                .then(function (res) {
                                    YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                                    if (res.code === 0) { loadShelf(); }
                                });
                        });
                    }
                    wallEl.appendChild(card);
                });
            }

            function reviewBook(b, approve) {
                YQB.post('/room/book/review', { roomId: ctxRoomId, bookId: b.book_id, approve: approve ? 'true' : 'false' })
                    .then(function (res) {
                        YQB.toast(res.msg + (approve ? '：《' + b.title + '》已对全员可见' : ''), res.code === 0 ? 'ok' : 'err');
                        if (res.code === 0) { loadShelf(); }
                    });
            }

            // ---- 添加书籍 ----
            document.getElementById('bookAddBtn').addEventListener('click', function () {
                if (!isLogin) { YQB.toast('登录后才能添加书籍', 'err'); return; }
                modal.classList.remove('hidden');
            });
            document.getElementById('bookCancel').addEventListener('click', function () { modal.classList.add('hidden'); });
            document.getElementById('bookForm').addEventListener('submit', function (evt) {
                evt.preventDefault();
                var title = document.getElementById('bookTitle').value.trim();
                var file = document.getElementById('bookFile').files[0];
                var url = document.getElementById('bookUrl').value.trim();
                if (!title) { YQB.toast('请填书名', 'err'); return; }
                if (!file && !url) { YQB.toast('请选择上传文件或填外部直链', 'err'); return; }
                var fd = new FormData();
                fd.append('roomId', ctxRoomId);
                fd.append('title', title);
                fd.append('author', document.getElementById('bookAuthor').value);
                fd.append('tags', document.getElementById('bookTags').value);
                if (file) { fd.append('file', file); }
                if (url) { fd.append('fileUrl', url); }
                fetch(YQB.ctx + '/room/book/add', { method: 'POST', body: fd })
                    .then(function (r) { return r.json(); })
                    .then(function (res) {
                        if (res.code !== 0) { YQB.toast(res.msg || '上架失败', 'err'); return; }
                        YQB.toast('已上架到书架', 'ok');
                        modal.classList.add('hidden');
                        document.getElementById('bookForm').reset();
                        loadShelf();
                    })
                    .catch(function () { YQB.toast('上架失败', 'err'); });
            });

            // ---- 阅读器 ----
            function openBook(b) {
                book = b;
                shelfEl.classList.add('hidden');
                readerEl.classList.remove('hidden');
                if (pdfDoc) { try { pdfDoc.destroy(); } catch (e) {} pdfDoc = null; }
                txtBody.innerHTML = '';
                txtBody.classList.add('hidden');
                canvas.classList.add('hidden');
                txtLoaded = false;
                pageNum = 1;
                prevBtn.disabled = false;
                nextBtn.disabled = false;
                titleEl.textContent = '《' + b.title + '》';
                kindBadge.textContent = b.file_type === 'PDF' ? 'PDF' : 'TXT';
                leftSync = false;
                leaveBtn.textContent = '🚪 离开同步';
                loadNotes();
                if (b.file_type === 'PDF') {
                    if (window.pdfjsLib) { openPdf(b); }
                    else {
                        emptyEl.textContent = 'PDF 渲染组件加载失败，请刷新页面重试';
                        emptyEl.classList.remove('hidden');
                    }
                } else {
                    openTxt(b);
                }
                refreshProgress();
            }

            function localPos() {
                try {
                    return JSON.parse(localStorage.getItem('yqb_read_' + ctxRoomId + '_' + bookId())) || {};
                } catch (e) { return {}; }
            }
            function saveLocal(pos) {
                try {
                    var old = localPos();
                    for (var k in pos) { old[k] = pos[k]; }
                    localStorage.setItem('yqb_read_' + ctxRoomId + '_' + bookId(), JSON.stringify(old));
                } catch (e) {}
            }

            /** 站内上传路径 /static/uploads/... 需补应用名，外链原样使用。 */
            function assetUrl(url) {
                var u = String(url || '');
                if (/^https?:\/\//i.test(u) || u.indexOf(YQB.ctx + '/') === 0) { return u; }
                if (u.indexOf('/static/uploads/') === 0) { return YQB.ctx + u; }
                return u;
            }

            function openPdf(b) {
                pdfjsLib.GlobalWorkerOptions.workerSrc = YQB.ctx + '/static/vendor/pdfjs/pdf.worker.min.js';
                emptyEl.textContent = '正在打开 PDF…';
                emptyEl.classList.remove('hidden');
                pdfjsLib.getDocument(assetUrl(b.file_url)).promise.then(function (doc) {
                    if (book !== b) { try { doc.destroy(); } catch (e) {} return; }
                    pdfDoc = doc;
                    emptyEl.classList.add('hidden');
                    canvas.classList.remove('hidden');
                    var target = 1;
                    var pos = localPos();
                    if (following() && !leftSync && syncAnchorType === 'PAGE' && syncAnchor > 0) {
                        target = Math.round(syncAnchor);
                    } else if (pos.page > 0) {
                        target = pos.page;
                    }
                    renderPage(target);
                }).catch(function () {
                    emptyEl.textContent = 'PDF 打开失败，检查文件是否还在或直链能否访问';
                    emptyEl.classList.remove('hidden');
                });
            }

            function renderPage(n) {
                if (!pdfDoc || !book) { return; }
                n = Math.max(1, Math.min(n, pdfDoc.numPages));
                pdfDoc.getPage(n).then(function (page) {
                    if (!pdfDoc) { return; }
                    var base = page.getViewport({ scale: 1 });
                    var maxScale = readerEl.classList.contains('reader-fullscreen') ? 3 : 1.7;
                    var scale = Math.min(maxScale, Math.max(0.4, (stage.clientWidth - 28) / base.width));
                    var viewport = page.getViewport({ scale: scale });
                    canvas.width = viewport.width;
                    canvas.height = viewport.height;
                    page.render({ canvasContext: canvas.getContext('2d'), viewport: viewport });
                    pageNum = n;
                    pageInfo.textContent = 'P' + n + '/' + pdfDoc.numPages;
                    saveLocal({ page: n });
                    reportProgress('PAGE', n, pdfDoc.numPages);
                    if (amController() && following() && !leftSync) { pushAnchor('PAGE', n); }
                });
            }

            function openTxt(b) {
                emptyEl.textContent = '正在打开文本…';
                emptyEl.classList.remove('hidden');
                fetch(assetUrl(b.file_url)).then(function (r) {
                    if (!r.ok) { throw new Error('HTTP ' + r.status); }
                    return r.text();
                }).then(function (text) {
                    if (book !== b) { return; }
                    txtBody.innerHTML = '';
                    text.split(/\n/).forEach(function (line) {
                        var p = document.createElement('p');
                        p.textContent = line;
                        txtBody.appendChild(p);
                    });
                    txtLoaded = true;
                    emptyEl.classList.add('hidden');
                    txtBody.classList.remove('hidden');
                    prevBtn.disabled = true;
                    nextBtn.disabled = true;
                    pageInfo.textContent = '文本';
                    var pos = localPos();
                    var pct = following() && !leftSync && syncAnchorType === 'SCROLL' ? syncAnchor : (pos.pct || 0);
                    setTimeout(function () { if (pct > 0) { scrollToPct(pct); } reportProgress('SCROLL', pct, null); }, 80);
                }).catch(function () {
                    emptyEl.textContent = '文本打开失败，检查文件是否还在或直链能否访问';
                    emptyEl.classList.remove('hidden');
                });
            }

            function scrollPct() {
                var max = stage.scrollHeight - stage.clientHeight;
                return max <= 0 ? 0 : Math.round(stage.scrollTop / max * 1000) / 10;
            }
            function scrollToPct(pct) {
                var max = stage.scrollHeight - stage.clientHeight;
                stage.scrollTop = max * Math.max(0, Math.min(100, pct)) / 100;
            }
            stage.addEventListener('scroll', function () {
                if (!book || book.file_type !== 'TXT' || !txtLoaded) { return; }
                var pct = scrollPct();
                saveLocal({ pct: pct });
                if (amController() && following() && !leftSync) { pushAnchor('SCROLL', pct); }
                reportProgress('SCROLL', pct, null);
            });

            prevBtn.addEventListener('click', function () { renderPage(pageNum - 1); });
            nextBtn.addEventListener('click', function () { renderPage(pageNum + 1); });
            document.addEventListener('keydown', function (evt) {
                if (book && book.file_type === 'PDF' && !readerEl.classList.contains('hidden')
                    && evt.target.tagName !== 'INPUT' && evt.target.tagName !== 'TEXTAREA') {
                    if (evt.key === 'ArrowLeft') { renderPage(pageNum - 1); }
                    if (evt.key === 'ArrowRight') { renderPage(pageNum + 1); }
                }
            });
            window.addEventListener('resize', function () {
                if (book && book.file_type === 'PDF' && pdfDoc) {
                    clearTimeout(resizeTimer);
                    resizeTimer = setTimeout(function () { renderPage(pageNum); }, 250);
                }
            });

            // ---- 全屏沉浸阅读 ----
            var fullBtn = document.getElementById('readerFullBtn');
            function setFullscreen(on) {
                readerEl.classList.toggle('reader-fullscreen', on);
                if (fullBtn) { fullBtn.textContent = on ? '⛶ 退出全屏' : '⛶ 全屏'; }
                document.body.classList.toggle('reader-is-fullscreen', on);
                if (on && readerEl.requestFullscreen) {
                    readerEl.requestFullscreen().catch(function () {});
                } else if (!on && document.fullscreenElement && document.exitFullscreen) {
                    document.exitFullscreen().catch(function () {});
                }
                // 布局变化后重绘 PDF（TXT 靠 CSS 自适应，无需重绘）
                clearTimeout(resizeTimer);
                resizeTimer = setTimeout(function () {
                    if (book && book.file_type === 'PDF' && pdfDoc) { renderPage(pageNum); }
                }, 260);
            }
            if (fullBtn) {
                fullBtn.addEventListener('click', function () {
                    setFullscreen(!readerEl.classList.contains('reader-fullscreen'));
                });
            }
            // Esc 退出浏览器原生全屏时，同步移除沉浸样式
            document.addEventListener('fullscreenchange', function () {
                if (!document.fullscreenElement && readerEl.classList.contains('reader-fullscreen')) {
                    setFullscreen(false);
                }
            });

            document.getElementById('backShelfBtn').addEventListener('click', function () {
                if (readerEl.classList.contains('reader-fullscreen')) { setFullscreen(false); }
                readerEl.classList.add('hidden');
                shelfEl.classList.remove('hidden');
                if (pdfDoc) { try { pdfDoc.destroy(); } catch (e) {} pdfDoc = null; }
                txtBody.innerHTML = '';
                book = null;
                loadShelf();
            });

            // ---- 同步阅读 ----
            syncBtn.addEventListener('click', function () {
                if (!book) { YQB.toast('先从书架打开一本书再开同步', 'err'); return; }
                var next = !syncOn;
                var payload = { on: next };
                if (next) {
                    payload.bookId = bookId();
                    payload.anchorType = book.file_type === 'PDF' ? 'PAGE' : 'SCROLL';
                    payload.anchor = book.file_type === 'PDF' ? pageNum : scrollPct();
                    leftSync = false;
                    leaveBtn.textContent = '🚪 离开同步';
                }
                if (window.__roomSendRaw) { window.__roomSendRaw('READ_SYNC', payload); }
                else { YQB.toast('连接未就绪，稍后再试', 'err'); }
            });

            leaveBtn.addEventListener('click', function () {
                leftSync = !leftSync;
                leaveBtn.textContent = leftSync ? '🔁 重新同步' : '🚪 离开同步';
                if (window.__roomSendRaw) { window.__roomSendRaw('READ_LEAVE', { leaving: leftSync }); }
                if (!leftSync && following()) { jumpTo(syncAnchorType, syncAnchor); }
                updateButtons();
            });

            function handleSyncFrame(msg) {
                var was = syncOn;
                syncOn = msg.on === true;
                syncBookId = msg.bookId ? Number(msg.bookId) : null;
                syncAnchorType = msg.anchorType || 'PAGE';
                syncAnchor = Number(msg.anchor || 0);
                updateButtons();
                if (!syncOn) {
                    if (was) { YQB.toast((msg.nickname || '房主') + ' 关闭了同步阅读，大家自由阅读'); }
                    return;
                }
                if (Number(msg.userId) !== Number(meId)) {
                    YQB.toast((msg.nickname || '房主') + ' 开启了同步阅读「' + bookTitleOf(syncBookId) + '」');
                }
                if (following() && !leftSync && !amController() && book) { jumpTo(syncAnchorType, syncAnchor); }
            }
            function bookTitleOf(id) {
                for (var i = 0; i < books.length; i++) {
                    if (Number(books[i].book_id) === id) { return books[i].title; }
                }
                return '';
            }
            function handleAnchorFrame(msg) {
                if (!msg.userId || Number(msg.userId) === Number(meId)) { return; }
                syncAnchorType = msg.anchorType || 'PAGE';
                syncAnchor = Number(msg.anchor || 0);
                if (!following() || leftSync || amController()) { return; }
                jumpTo(syncAnchorType, syncAnchor);
            }
            function jumpTo(type, value) {
                if (!book) { return; }
                if (type === 'PAGE' && pdfDoc) {
                    renderPage(Math.round(value));
                    hintFlash('同步阅读中 · 已跟到 P' + Math.round(value));
                }
                if (type === 'SCROLL' && txtLoaded) {
                    scrollToPct(value);
                    hintFlash('同步阅读中 · 已跟到 ' + value + '%');
                }
            }
            function pushAnchor(type, value) {
                if (anchorTimer) { return; }
                anchorTimer = setTimeout(function () {
                    anchorTimer = null;
                    if (window.__roomSendRaw) { window.__roomSendRaw('READ_ANCHOR', { anchorType: type, anchor: value }); }
                }, 300);
            }
            function updateButtons() {
                var can = amController();
                syncBtn.classList.toggle('hidden', !can);
                syncBtn.textContent = syncOn ? '🔗 同步阅读：开' : '🔗 同步阅读：关';
                if (book) {
                    var on = following();
                    syncBadge.classList.toggle('hidden', !on);
                    syncBadge.textContent = on ? (leftSync ? '已离开同步 · 点「重新同步」跟上' : '同步阅读中') : '';
                    leaveBtn.classList.toggle('hidden', !on);
                    hintFlash(hintText());
                } else {
                    syncBadge.classList.add('hidden');
                    leaveBtn.classList.add('hidden');
                }
            }
            function hintText() {
                if (following()) { return leftSync ? '你已离开同步，正在自由阅读。点「重新同步」跟回带读进度。' : '同步阅读中，页码跟随带读者。'; }
                return '自由阅读中，进度只保存在你自己这边。';
            }
            function hintFlash(text) {
                if (!hintEl) { return; }
                hintEl.textContent = text;
                clearTimeout(hintTimer);
                hintTimer = setTimeout(function () { hintEl.textContent = hintText(); }, 4000);
            }

            // ---- 进度上报与成员进度条 ----
            function reportProgress(type, value, total) {
                if (!isLogin || !book) { return; }
                if (reportTimer) { return; }
                reportTimer = setTimeout(function () {
                    reportTimer = null;
                    var fd = new FormData();
                    fd.append('roomId', ctxRoomId);
                    fd.append('bookId', bookId());
                    fd.append('anchorType', type);
                    fd.append('anchor', value);
                    if (total) { fd.append('pageTotal', total); }
                    fetch(YQB.ctx + '/room/read/progress', { method: 'POST', body: fd }).catch(function () {});
                }, 2000);
            }
            function refreshProgress() {
                if (!book || !isLogin) { return; }
                fetch(YQB.ctx + '/room/read/progress?roomId=' + ctxRoomId + '&bookId=' + bookId(), {
                    headers: { 'Accept': 'application/json' }
                }).then(function (r) { return r.json(); }).then(function (res) {
                    if (res.code !== 0 || !res.data || !book) { return; }
                    var rows = res.data;
                    var maxPage = pdfDoc ? pdfDoc.numPages : (rows.length && rows[0].page_total ? Number(rows[0].page_total) : 0);
                    progressEl.innerHTML = '';
                    if (!rows.length) {
                        progressEl.innerHTML = '<div class="hint">还没有人上报进度</div>';
                        return;
                    }
                    rows.forEach(function (p) {
                        var isPage = p.anchor_type === 'PAGE';
                        var val = Number(p.anchor_value || 0);
                        var pct = isPage && maxPage ? Math.round(val / maxPage * 100) : Math.min(100, val);
                        var row = document.createElement('div');
                        row.className = 'mp-row' + (String(p.user_id) === String(meId) ? ' me' : '');
                        row.innerHTML = '<div class="mp-head"><b>' + escapeHtml(p.nickname || '同伴') + '</b>'
                            + '<span class="num">' + (isPage ? 'P' + Math.round(val) + (maxPage ? '/' + maxPage : '') : val + '%') + '</span></div>'
                            + '<div class="mp-bar"><i style="width:' + Math.max(3, Math.min(100, pct)) + '%"></i></div>';
                        progressEl.appendChild(row);
                    });
                }).catch(function () {});
            }
            setInterval(refreshProgress, 6000);
            document.getElementById('progressRefresh').addEventListener('click', refreshProgress);

            // ---- 我的笔记（仅本地） ----
            function loadNotes() {
                try { notesEl.value = localStorage.getItem('yqb_note_' + ctxRoomId + '_' + bookId()) || ''; } catch (e) { notesEl.value = ''; }
            }
            notesEl.addEventListener('input', function () {
                clearTimeout(noteTimer);
                noteTimer = setTimeout(function () {
                    try { localStorage.setItem('yqb_note_' + ctxRoomId + '_' + bookId(), notesEl.value); } catch (e) {}
                }, 400);
            });

            loadShelf();
        }
    });
</script>

<%@ include file="common/foot.jspf" %>
