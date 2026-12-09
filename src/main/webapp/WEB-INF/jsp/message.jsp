<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="消息 · 一起吧"/>
<c:set var="activeNav" value="messages"/>
<%@ include file="common/header.jspf" %>

<div class="page msg-page">
    <div class="section-head">
        <div>
            <h2>💬 消息</h2>
            <div class="sub">公告、反馈与私信都在这里</div>
        </div>
        <c:if test="${box == 'notice' && unreadNotice > 0}">
            <form method="post" action="${ctx}/message">
                <input type="hidden" name="action" value="readNotices">
                <button class="btn btn-ghost btn-sm" type="submit">全部标为已读（${unreadNotice}）</button>
            </form>
        </c:if>
    </div>

    <div class="msg-layout">
        <aside class="msg-side">
            <div class="card msg-card">
                <h3 class="msg-title">会话</h3>
                <div class="conv-list">
                    <a class="conv-item ${box == 'notice' ? 'active' : ''}" href="${ctx}/message?box=notice">
                        <span class="conv-ico">📢</span>
                        <div class="conv-meta">
                            <div class="conv-top">
                                <b>平台公告</b>
                                <c:if test="${unreadNotice > 0}">
                                    <small class="conv-badge num">${unreadNotice}</small>
                                </c:if>
                            </div>
                            <div class="conv-last">
                                公告、@提及与审核结果
                                <c:if test="${unreadNotice > 0}"><span class="dot-unread"></span></c:if>
                            </div>
                        </div>
                    </a>
                    <a class="conv-item ${box == 'feedback' ? 'active' : ''}" href="${ctx}/message?box=feedback">
                        <span class="conv-ico">💡</span>
                        <div class="conv-meta">
                            <div class="conv-top"><b>意见反馈</b></div>
                            <div class="conv-last">告诉我们哪里可以做得更好</div>
                        </div>
                    </a>
                </div>

                <div class="divider"></div>
                <div class="msg-sub">私信 <span class="badge badge-muted num">${fn:length(conversations)}</span></div>
                <c:choose>
                    <c:when test="${empty conversations}">
                        <div class="empty msg-side-empty">
                            <span class="emoji">📭</span>还没有私信
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="conv-list">
                            <c:forEach var="conv" items="${conversations}">
                                <a class="conv-item ${activeTo == conv.other_id ? 'active' : ''}"
                                   href="${ctx}/message?to=${conv.other_id}">
                                    <c:choose>
                                        <c:when test="${not empty conv.other_avatar}">
                                            <img class="avatar avatar-img" src="${ctx}${conv.other_avatar}" alt="头像">
                                        </c:when>
                                        <c:otherwise>
                                            <span class="avatar">${fn:substring(conv.other_name, 0, 1)}</span>
                                        </c:otherwise>
                                    </c:choose>
                                    <div class="conv-meta">
                                        <div class="conv-top">
                                            <b><c:out value="${conv.other_name}"/></b>
                                            <small><fmt:formatDate value="${conv.create_time}" pattern="MM-dd HH:mm"/></small>
                                        </div>
                                        <div class="conv-last">
                                            <c:out value="${conv.content}"/>
                                            <c:if test="${conv.is_read == 0 && conv.to_id == sessionScope.loginUser.userId}">
                                                <span class="dot-unread"></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </a>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </aside>

        <section class="msg-main">
            <c:choose>
                <c:when test="${box == 'notice'}">
                    <div class="card msg-detail-card">
                        <div class="card-title">
                            <h3>📢 平台公告</h3>
                            <span class="badge badge-muted num">${fn:length(notices)}</span>
                        </div>
                        <div class="msg-body">
                        <c:choose>
                            <c:when test="${empty notices}">
                                <div class="empty msg-empty-state">
                                    <span class="emoji">🔔</span>暂时没有通知
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="notice-list full">
                                    <c:forEach var="n" items="${notices}">
                                        <div class="notice-item ${n.is_read == 0 ? 'unread' : ''}">
                                            <span class="notice-type notice-${n.type}">
                                                <c:choose>
                                                    <c:when test="${n.type == 'MENTION'}">@提及</c:when>
                                                    <c:when test="${n.type == 'AUDIT'}">审核</c:when>
                                                    <c:otherwise>公告</c:otherwise>
                                                </c:choose>
                                            </span>
                                            <div class="notice-body">
                                                <c:choose>
                                                    <c:when test="${not empty n.link}">
                                                        <a class="link" href="${ctx}${n.link}"><c:out value="${n.content}"/></a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:out value="${n.content}"/>
                                                    </c:otherwise>
                                                </c:choose>
                                                <small><fmt:formatDate value="${n.create_time}" pattern="MM-dd HH:mm"/></small>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                        </div>
                    </div>
                </c:when>

                <c:when test="${box == 'feedback'}">
                    <div class="card msg-detail-card">
                        <div class="card-title"><h3>💡 意见反馈</h3></div>
                        <div class="msg-body">
                        <p class="hint">遇到问题或有想增加的功能，都可以告诉我们。提交后可在这里查看处理状态。</p>
                        <form class="feedback-form" method="post" action="${ctx}/message">
                            <input type="hidden" name="action" value="feedback">
                            <textarea class="input" name="content" rows="5" minlength="5" maxlength="1000"
                                      placeholder="请描述你的建议或遇到的问题（5-1000 字）" required></textarea>
                            <button class="btn btn-primary" type="submit">提交反馈</button>
                        </form>

                        <div class="divider"></div>
                        <h4 class="msg-sub">我的反馈</h4>
                        <c:choose>
                            <c:when test="${empty feedbacks}">
                                <div class="empty msg-empty-state">
                                    <span class="emoji">🌿</span>还没有提交过反馈
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="feedback-list">
                                    <c:forEach var="fb" items="${feedbacks}">
                                        <div class="feedback-item">
                                            <div class="feedback-top">
                                                <span class="badge ${fb.status == 'HANDLED' ? 'badge-secondary' : 'badge-warning'}">
                                                    ${fb.status == 'HANDLED' ? '已处理' : '待处理'}
                                                </span>
                                                <small class="muted"><fmt:formatDate value="${fb.create_time}" pattern="yyyy-MM-dd HH:mm"/></small>
                                            </div>
                                            <div class="feedback-text"><c:out value="${fb.content}"/></div>
                                            <c:if test="${not empty fb.reply}">
                                                <div class="feedback-reply">管理员回复：<c:out value="${fb.reply}"/></div>
                                            </c:if>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                        </div>
                    </div>
                </c:when>

                <c:when test="${not empty chatUser}">
                    <div class="card chat-card">
                        <div class="chat-head">
                            <a class="flex gap-10" href="${ctx}/space?id=${chatUser.userId}" title="进入 TA 的空间"
                               style="align-items:center;">
                                <c:choose>
                                    <c:when test="${not empty chatUser.avatar}">
                                        <img class="avatar avatar-img" src="${ctx}${chatUser.avatar}" alt="头像">
                                    </c:when>
                                    <c:otherwise>
                                        <span class="avatar">${fn:substring(chatUser.nickname, 0, 1)}</span>
                                    </c:otherwise>
                                </c:choose>
                                <span>
                                    <b><c:out value="${chatUser.nickname}"/></b>
                                    <small class="muted" style="display:block;">与 TA 的私信</small>
                                </span>
                            </a>
                            <a class="btn btn-ghost btn-sm" href="${ctx}/space?id=${chatUser.userId}">进入空间</a>
                        </div>

                        <div class="chat-body" id="chatBody">
                            <c:choose>
                                <c:when test="${empty messages}">
                                    <div class="empty" style="padding:26px;">
                                        <span class="emoji">👋</span>还没有消息，打个招呼吧
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="msg" items="${messages}">
                                        <c:set var="mine" value="${msg.from_id == sessionScope.loginUser.userId}"/>
                                        <div class="chat-row ${mine ? 'me' : 'other'}">
                                            <a href="${ctx}/space?id=${mine ? sessionScope.loginUser.userId : chatUser.userId}">
                                                <c:choose>
                                                    <c:when test="${mine}">
                                                        <c:choose>
                                                            <c:when test="${not empty sessionScope.loginUser.avatar}">
                                                                <img class="avatar avatar-img" src="${ctx}${sessionScope.loginUser.avatar}" alt="头像">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="avatar">${fn:substring(sessionScope.loginUser.nickname, 0, 1)}</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:choose>
                                                            <c:when test="${not empty chatUser.avatar}">
                                                                <img class="avatar avatar-img" src="${ctx}${chatUser.avatar}" alt="头像">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="avatar">${fn:substring(chatUser.nickname, 0, 1)}</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:otherwise>
                                                </c:choose>
                                            </a>
                                            <div class="chat-bubble-wrap">
                                                <div class="chat-bubble ${mine ? 'me' : 'other'}"><c:out value="${msg.content}"/></div>
                                                <small class="chat-time"><fmt:formatDate value="${msg.create_time}" pattern="MM-dd HH:mm"/></small>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <form class="chat-form" method="post" action="${ctx}/message">
                            <input type="hidden" name="action" value="send">
                            <input type="hidden" name="to" value="${chatUser.userId}">
                            <textarea class="input" name="content" rows="2" maxlength="500"
                                      placeholder="说点什么…（@昵称 可提醒对方）" required></textarea>
                            <button class="btn btn-primary" type="submit">发送</button>
                        </form>
                    </div>
                </c:when>

                <c:otherwise>
                    <div class="card msg-detail-card">
                        <div class="card-title">
                            <h3>消息中心</h3>
                            <span class="badge badge-muted">公告 · 反馈 · 私信</span>
                        </div>
                        <div class="msg-body msg-body-center">
                            <div class="empty msg-empty-state">
                                <span class="emoji">💬</span>
                                从左侧选择公告、反馈或一位同伴开始
                            </div>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>
    </div>
</div>

<script>
    (function () {
        var body = document.getElementById('chatBody');
        if (body) {
            body.scrollTop = body.scrollHeight;
        }
    })();
</script>

<%@ include file="common/foot.jspf" %>
