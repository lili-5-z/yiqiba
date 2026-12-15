<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="消息 · 一起吧"/>
<c:set var="pageTheme" value="teatime"/>
<c:set var="pageBg" value="message"/>
<c:set var="activeNav" value="messages"/>
<%@ include file="common/header.jspf" %>

<div class="page msg-page">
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
                                            <c:out value="${conv.preview}"/>
                                            <c:if test="${not conv.is_read && conv.to_id == sessionScope.loginUser.userId}">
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
                            <span class="flex gap-10" style="align-items:center;">
                                <c:if test="${unreadNotice > 0}">
                                    <form method="post" action="${ctx}/message">
                                        <input type="hidden" name="action" value="readNotices">
                                        <button class="btn btn-ghost btn-sm" type="submit">全部标为已读（${unreadNotice}）</button>
                                    </form>
                                </c:if>
                                <span class="badge badge-muted num">${fn:length(notices)}</span>
                            </span>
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
                                        <div class="notice-item ${not n.is_read ? 'unread' : ''}">
                                            <span class="notice-type notice-${n.type}">
                                                <c:choose>
                                                    <c:when test="${n.type == 'MENTION'}">@提及</c:when>
                                                    <c:when test="${n.type == 'AUDIT'}">审核</c:when>
                                                    <c:when test="${n.type == 'NUDGE'}">应援</c:when>
                                                    <c:when test="${n.type == 'ROOM'}">房间</c:when>
                                                    <c:otherwise>公告</c:otherwise>
                                                </c:choose>
                                            </span>
                                            <div class="notice-body">
                                                <c:if test="${n.type == 'SYSTEM'}">
                                                    <div class="flex gap-6" style="align-items:center;margin-bottom:4px;">
                                                        <strong><c:out value="${empty n.title ? '平台公告' : n.title}"/></strong>
                                                        <span class="badge ${n.level == 'URGENT' ? 'badge-danger' : (n.level == 'WARNING' ? 'badge-warning' : 'badge-muted')}">${n.level == 'URGENT' ? '紧急' : (n.level == 'WARNING' ? '重要' : '通知')}</span>
                                                    </div>
                                                </c:if>
                                                <c:choose>
                                                    <c:when test="${not empty n.link && n.type != 'SYSTEM'}">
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
                                                <c:if test="${not empty msg.content}">
                                                    <div class="chat-bubble ${mine ? 'me' : 'other'}"><c:out value="${msg.content}"/></div>
                                                </c:if>
                                                <c:if test="${msg.media_type == 'IMAGE' and not empty msg.media_url}">
                                                    <a href="${ctx}${msg.media_url}" target="_blank" rel="noopener">
                                                        <img class="chat-media-image" src="${ctx}${msg.media_url}" alt="图片消息" loading="lazy">
                                                    </a>
                                                </c:if>
                                                <c:if test="${not empty msg.audio_url}">
                                                    <audio class="chat-media-audio" controls preload="metadata"
                                                           src="${ctx}${msg.audio_url}"></audio>
                                                </c:if>
                                                <c:if test="${not empty msg.attachment_url}">
                                                    <a class="chat-media-file" href="${ctx}/message?action=download&id=${msg.message_id}">
                                                        <span>📎</span>
                                                        <span><c:out value="${msg.attachment_name}"/></span>
                                                        <small>下载</small>
                                                    </a>
                                                </c:if>
                                                <small class="chat-time"><fmt:formatDate value="${msg.create_time}" pattern="MM-dd HH:mm"/></small>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <form class="chat-form composer" method="post" action="${ctx}/message"
                              enctype="multipart/form-data" data-composer id="messageComposer">
                            <input type="hidden" name="action" value="send">
                            <input type="hidden" name="to" value="${chatUser.userId}">
                            <textarea class="input" name="content" rows="2" maxlength="500"
                                      placeholder="说点什么…可发图片、文件或语音" data-composer-input></textarea>
                            <div class="composer-preview" data-composer-preview hidden></div>
                            <div class="composer-bar">
                                <div class="composer-tools">
                                    <button class="composer-tool" type="button" data-composer-emoji>😊 表情</button>
                                    <label class="composer-tool">🖼 图片
                                        <input type="file" name="image" accept="image/jpeg,image/png,image/gif,image/webp"
                                               data-composer-image hidden>
                                    </label>
                                    <label class="composer-tool">📎 文件
                                        <input type="file" name="attachment" data-composer-file hidden>
                                    </label>
                                    <button class="composer-tool" type="button" data-composer-voice>🎙️ 语音</button>
                                </div>
                                <button class="btn btn-primary" type="submit">发送</button>
                            </div>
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

        var form = document.getElementById('messageComposer');
        if (form) {
            form.addEventListener('submit', function (evt) {
                evt.preventDefault();
                if (!window.YQBComposer.hasContent(form)) {
                    window.YQB.toast('写点内容，或添加图片/文件/语音', 'err');
                    return;
                }
                var btn = form.querySelector('button[type="submit"]');
                if (btn) { btn.disabled = true; btn.textContent = '发送中…'; }
                // 表单内有 name="action" 的隐藏域会覆盖 form.action 属性，必须取原始 action 属性
                fetch(form.getAttribute('action'), {
                    method: 'POST',
                    body: window.YQBComposer.build(form),
                    headers: { 'X-Requested-With': 'XMLHttpRequest' },
                    // 不自动跟随 302：让服务端 flash 提示保留到 reload 后的页面渲染
                    redirect: 'manual'
                }).then(function () {
                    window.location.reload();
                }).catch(function () {
                    if (btn) { btn.disabled = false; btn.textContent = '发送'; }
                    window.YQB.toast('发送失败，请检查网络', 'err');
                });
            });
        }
    })();
</script>

<%@ include file="common/foot.jspf" %>
