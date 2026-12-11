<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="动态详情 · 一起吧"/>
<c:set var="activeNav" value="discover"/>
<%@ include file="common/header.jspf" %>

<div class="page detail-page">
    <a class="link detail-back" href="${ctx}/discover">← 返回发现</a>

    <article class="card detail-article">
        <header class="detail-head">
            <a class="post-author-link" href="${ctx}/space?id=${post.user_id}" title="进入 TA 的空间">
                <c:choose>
                    <c:when test="${not empty post.author_avatar}">
                        <img class="avatar avatar-img" src="${ctx}${post.author_avatar}" alt="头像">
                    </c:when>
                    <c:otherwise>
                        <span class="avatar">${fn:substring(post.author_name, 0, 1)}</span>
                    </c:otherwise>
                </c:choose>
                <div class="post-author-meta">
                    <b><c:out value="${post.author_name}"/></b>
                    <small><fmt:formatDate value="${post.create_time}" pattern="yyyy-MM-dd HH:mm"/></small>
                </div>
            </a>
        </header>

        <c:if test="${not empty post.title}">
            <h1 class="detail-title"><c:out value="${post.title}"/></h1>
        </c:if>

        <c:if test="${not empty post.category or not empty post.tagList or not empty post.room_title}">
            <div class="post-meta detail-meta">
                <c:if test="${not empty post.category}">
                    <span class="post-cat"><c:out value="${post.category}"/></span>
                </c:if>
                <c:forEach var="tag" items="${post.tagList}">
                    <span class="post-chip">#<c:out value="${tag}"/></span>
                </c:forEach>
                <c:if test="${not empty post.room_title}">
                    <a class="room-chip" href="${ctx}/room/detail?id=${post.room_id}">🪑 <c:out value="${post.room_title}"/></a>
                </c:if>
            </div>
        </c:if>

        <div class="detail-body">
            <c:choose>
                <c:when test="${post.contentIsHtml}">
                    <div class="post-richtext">${post.contentHtml}</div>
                </c:when>
                <c:otherwise>
                    <p class="post-text">${post.contentHtml}</p>
                </c:otherwise>
            </c:choose>
        </div>

        <c:if test="${not empty post.media_url}">
            <c:choose>
                <c:when test="${post.media_type == 'VIDEO'}">
                    <video class="detail-media" controls preload="metadata" src="${ctx}${post.media_url}"></video>
                </c:when>
                <c:otherwise>
                    <img class="detail-media" src="${ctx}${post.media_url}" alt="配图">
                </c:otherwise>
            </c:choose>
        </c:if>

        <c:if test="${not empty post.attachment_url}">
            <a class="post-file" href="${ctx}/discover?action=download&id=${post.post_id}" title="下载附件">
                <svg viewBox="0 0 24 24" width="16" height="16" fill="none"
                     stroke="currentColor" stroke-width="2" stroke-linecap="round">
                    <path d="M21 11.5 12.5 20a5 5 0 0 1-7-7l8-8a3.5 3.5 0 0 1 5 5l-8 8a2 2 0 0 1-3-3l7.5-7.5"/>
                </svg>
                <span class="post-file-name"><c:out value="${post.attachment_name}"/></span>
                <span class="post-file-op">下载</span>
            </a>
        </c:if>
        <div class="detail-actions">
            <button class="post-act ${post.my_like > 0 ? 'active' : ''}" type="button"
                    data-post-like="${post.post_id}" title="点赞">
                <span class="post-act-ico" data-like-ico>${post.my_like > 0 ? '❤️' : '🤍'}</span>
                <span data-like-count>${post.like_count}</span>
            </button>
            <button class="post-act ${post.my_favorite > 0 ? 'active' : ''}" type="button"
                    data-post-favorite="${post.post_id}" title="收藏">
                <span class="post-act-ico" data-favorite-ico>${post.my_favorite > 0 ? '⭐' : '☆'}</span>
                <span data-favorite-count>${post.favorite_count}</span>
            </button>
            <span class="post-comment-count">💬 ${fn:length(comments)}</span>

            <c:if test="${not empty sessionScope.loginUser and sessionScope.loginUser.userId != post.user_id}">
                <button class="btn btn-ghost btn-sm" type="button" id="post-report" data-post-id="${post.post_id}">举报</button>
            </c:if>
            <c:if test="${not empty sessionScope.loginUser and sessionScope.loginUser.userId == post.user_id}">
                <div class="detail-owner-acts">
                    <a class="btn btn-ghost btn-sm" href="${ctx}/discover?action=edit&id=${post.post_id}">编辑</a>
                    <button class="btn btn-danger btn-sm" type="button"
                            id="post-delete" data-post-id="${post.post_id}">删除</button>
                </div>
            </c:if>
        </div>
    </article>

    <section class="card detail-comments">
        <c:set var="isPostAuthor" value="${not empty sessionScope.loginUser and sessionScope.loginUser.userId == post.user_id}"/>
        <c:set var="isAdmin" value="${not empty sessionScope.loginUser and sessionScope.loginUser.role == 'ADMIN'}"/>
        <c:set var="canPin" value="${isPostAuthor}"/>
        <h3 class="section-title" style="margin-top:0;">💬 评论 <span class="num">${fn:length(comments)}</span></h3>

        <c:choose>
            <c:when test="${empty comments}">
                <div class="empty" style="padding:20px;"><span class="emoji">🌱</span>还没有评论，来说两句吧</div>
            </c:when>
            <c:otherwise>
                <div class="comment-list" id="commentList">
                    <c:forEach var="cm" items="${comments}">
                        <c:set var="canDelete" value="${isPostAuthor or isAdmin or (not empty sessionScope.loginUser and sessionScope.loginUser.userId == cm.user_id)}"/>
                        <div class="comment-item ${cm.pinned ? 'pinned' : ''}" id="comment-${cm.comment_id}" data-comment-id="${cm.comment_id}">
                            <a class="comment-avatar" href="${ctx}/space?id=${cm.user_id}">
                                <c:choose>
                                    <c:when test="${not empty cm.author_avatar}">
                                        <img class="avatar avatar-img" src="${ctx}${cm.author_avatar}" alt="头像">
                                    </c:when>
                                    <c:otherwise>
                                        <span class="avatar">${fn:substring(cm.author_name, 0, 1)}</span>
                                    </c:otherwise>
                                </c:choose>
                            </a>
                            <div class="comment-main">
                                <div class="comment-meta">
                                    <b><c:out value="${cm.author_name}"/></b>
                                    <small><fmt:formatDate value="${cm.create_time}" pattern="MM-dd HH:mm"/></small>
                                    <c:if test="${cm.pinned}">
                                        <span class="comment-pin-badge">📌 置顶</span>
                                    </c:if>
                                </div>
                                <c:if test="${not empty cm.content}">
                                    <div class="comment-content"><c:out value="${cm.content}"/></div>
                                </c:if>
                                <c:if test="${not empty cm.media_url}">
                                    <img class="comment-image" src="${ctx}${cm.media_url}" alt="评论图片" loading="lazy">
                                </c:if>
                                <c:if test="${not empty cm.attachment_url}">
                                    <a class="comment-file" href="${ctx}/discover?action=downloadComment&id=${cm.comment_id}">
                                        <span>📎</span>
                                        <span class="comment-file-name"><c:out value="${cm.attachment_name}"/></span>
                                        <span class="comment-file-op">下载</span>
                                    </a>
                                </c:if>
                                <div class="comment-actions">
                                    <button class="comment-action ${cm.my_like > 0 ? 'liked' : ''}" type="button"
                                            data-comment-like data-count="${cm.like_count}">
                                        <span class="comment-like-ico">${cm.my_like > 0 ? '❤️' : '🤍'}</span>
                                        <span class="comment-like-count">${cm.like_count}</span>
                                    </button>
                                    <button class="comment-action" type="button" data-comment-report>举报</button>
                                    <c:if test="${canPin}">
                                        <button class="comment-action" type="button"
                                                data-comment-pin data-pinned="${cm.pinned}">
                                            ${cm.pinned ? '取消置顶' : '置顶'}
                                        </button>
                                    </c:if>
                                    <c:if test="${canDelete}">
                                        <button class="comment-action danger" type="button" data-comment-delete>删除</button>
                                    </c:if>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>

        <div class="comment-form-wrap">
            <c:choose>
                <c:when test="${not empty sessionScope.loginUser}">
                    <form class="comment-form composer" method="post" action="${ctx}/discover"
                          enctype="multipart/form-data" data-composer>
                        <input type="hidden" name="action" value="comment">
                        <input type="hidden" name="postId" value="${post.post_id}">
                        <textarea class="input comment-input" name="content" maxlength="300" rows="3"
                                  placeholder="写下你的评论…可上传图片或文件" data-composer-input></textarea>
                        <div class="composer-preview" data-composer-preview hidden></div>
                        <div class="comment-form-foot composer-bar">
                            <div class="composer-tools">
                                <button class="composer-tool" type="button" data-composer-emoji>😊 表情</button>
                                <label class="composer-tool">🖼 图片
                                    <input type="file" name="image" accept="image/jpeg,image/png,image/gif,image/webp"
                                           data-composer-image hidden>
                                </label>
                                <label class="composer-tool">📎 文件
                                    <input type="file" name="attachment" data-composer-file hidden>
                                </label>
                            </div>
                            <div class="composer-submit">
                                <span class="muted small">友善交流，最多 300 字</span>
                                <button class="btn btn-primary btn-sm" type="submit">发表评论</button>
                            </div>
                        </div>
                    </form>
                </c:when>
                <c:otherwise>
                    <div class="comment-login-tip">
                        <span>登录后即可参与评论</span>
                        <a class="btn btn-primary btn-sm"
                           href="${ctx}/login?redirect=%2Fdiscover%3Faction%3Ddetail%26id%3D${post.post_id}">去登录 →</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </section>
</div>

<script>
    document.addEventListener('DOMContentLoaded', function () {
        window.YQB.bindPostActions({
            guest: ${empty sessionScope.loginUser},
            loginUrl: '${ctx}/login?redirect=%2Fdiscover%3Faction%3Ddetail%26id%3D${post.post_id}'
        });
    });

    (function () {
        var postId = '${post.post_id}';
        var form = document.querySelector('.comment-form[data-composer]');
        if (form) {
            form.addEventListener('submit', function (evt) {
                if (!window.YQBComposer.hasContent(form)) {
                    evt.preventDefault();
                    window.YQB.toast('写点内容，或添加图片/文件', 'err');
                }
            });
        }

        var list = document.getElementById('commentList');
        if (!list) { return; }

        function refresh() { window.location.reload(); }

        list.addEventListener('click', function (evt) {
            var item = evt.target.closest('[data-comment-id]');
            if (!item) { return; }
            var commentId = item.getAttribute('data-comment-id');

            var like = evt.target.closest('[data-comment-like]');
            if (like) {
                if (like.disabled) { return; }
                like.disabled = true;
                window.YQB.post('/discover', {
                    action: 'comment/like', postId: postId, commentId: commentId
                }).then(function (res) {
                    like.disabled = false;
                    if (res.code !== 0) { window.YQB.toast(res.msg, 'err'); return; }
                    like.classList.toggle('liked', !!res.data.liked);
                    like.querySelector('.comment-like-ico').textContent = res.data.liked ? '❤️' : '🤍';
                    like.querySelector('.comment-like-count').textContent = res.data.count;
                });
                return;
            }

            var pin = evt.target.closest('[data-comment-pin]');
            if (pin) {
                var next = pin.getAttribute('data-pinned') === 'true' ? 0 : 1;
                window.YQB.post('/discover', {
                    action: 'comment/pin', postId: postId, commentId: commentId, pinned: next
                }).then(function (res) {
                    window.YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                    if (res.code === 0) { refresh(); }
                });
                return;
            }

            var del = evt.target.closest('[data-comment-delete]');
            if (del) {
                if (!window.confirm('确定删除这条评论吗？')) { return; }
                window.YQB.post('/discover', {
                    action: 'comment/delete', postId: postId, commentId: commentId
                }).then(function (res) {
                    window.YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                    if (res.code === 0) { refresh(); }
                });
                return;
            }

            var report = evt.target.closest('[data-comment-report]');
            if (report) {
                window.YQBComposer.prompt({
                    title: '举报评论',
                    hint: '请选择举报标签，并说明这条评论的问题。',
                    categories: ['色情低俗', '垃圾广告', '人身攻击', '违法违规', '侵权抄袭', '其他'],
                    placeholder: '请填写具体描述',
                    confirmText: '提交举报',
                    maxLength: 200
                }).then(function (data) {
                    if (!data) { return; }
                    window.YQB.post('/discover', {
                        action: 'comment/report', commentId: commentId, category: data.category, reason: data.reason
                    }).then(function (res) {
                        window.YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                    });
                });
            }
        });
    })();

    // 举报动态
    var postReportBtn = document.getElementById('post-report');
    if (postReportBtn) {
        postReportBtn.addEventListener('click', function () {
            window.YQBComposer.prompt({
                title: '举报动态',
                hint: '请选择举报标签，并说明这条动态的问题。',
                categories: ['色情低俗', '垃圾广告', '人身攻击', '违法违规', '侵权抄袭', '其他'],
                placeholder: '请填写具体描述',
                confirmText: '提交举报',
                maxLength: 200
            }).then(function (data) {
                if (!data) { return; }
                window.YQB.post('/discover', {
                    action: 'post/report', postId: postReportBtn.getAttribute('data-post-id'), category: data.category, reason: data.reason
                }).then(function (res) {
                    window.YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                });
            });
        });
    }

    // 作者删除自己的动态
    var deleteBtn = document.getElementById('post-delete');
    if (deleteBtn) {
        deleteBtn.addEventListener('click', function () {
            if (!window.confirm('确定删除这条动态吗？动态下的评论、点赞和收藏会一并删除，且无法恢复。')) {
                return;
            }
            deleteBtn.disabled = true;
            window.YQB.post('/discover', {
                action: 'post/delete',
                postId: deleteBtn.getAttribute('data-post-id')
            }).then(function (res) {
                if (res.code === 0) {
                    window.YQB.toast(res.msg, 'ok');
                    window.location.href = '${ctx}/discover';
                } else {
                    deleteBtn.disabled = false;
                    window.YQB.toast(res.msg || '删除失败', 'err');
                }
            }).catch(function () {
                deleteBtn.disabled = false;
                window.YQB.toast('删除失败，请稍后重试', 'err');
            });
        });
    }
</script>

<%@ include file="common/foot.jspf" %>
