<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="动态详情 · 一起吧"/>
<c:set var="pageTheme" value="vase"/>
<c:set var="pageBg" value="post-detail"/>
<c:set var="activeNav" value="discover"/>
<%@ include file="common/header.jspf" %>

<div class="page detail-page">
  <div class="detail-layout">
    <div class="detail-main">
    <article class="card detail-article">
        <a class="detail-back" href="${ctx}/discover" title="返回发现">
            <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor"
                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M15 18l-6-6 6-6"/>
            </svg>
            <span>返回</span>
        </a>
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
    </div><!-- /detail-main -->

    <aside class="detail-side">
        <!-- 关于作者 -->
        <section class="card side-card about-author">
            <h3 class="side-title">关于作者</h3>
            <a class="author-card-link" href="${ctx}/space?id=${post.user_id}" title="进入 TA 的空间">
                <c:choose>
                    <c:when test="${not empty post.author_avatar}">
                        <img class="avatar author-avatar" src="${ctx}${post.author_avatar}" alt="头像">
                    </c:when>
                    <c:otherwise>
                        <span class="avatar author-avatar">${fn:substring(post.author_name, 0, 1)}</span>
                    </c:otherwise>
                </c:choose>
                <div class="author-info">
                    <b><c:out value="${post.author_name}"/></b>
                    <small>发表于 <fmt:formatDate value="${post.create_time}" pattern="yyyy-MM-dd"/></small>
                </div>
            </a>
        </section>

        <!-- 标签云球 -->
        <section class="card side-card tag-cloud-card">
            <h3 class="side-title">标签云</h3>
            <div class="tag-sphere-stage" id="tagSphereStage">
                <div class="tag-sphere" id="tagSphere">
                    <c:forEach var="t" items="${tagCloud}">
                        <c:url var="tagUrl" value="/discover">
                            <c:param name="tag" value="${t.name}"/>
                        </c:url>
                        <a class="tag-sphere-item weight-${t.weight}" href="${tagUrl}"
                           data-tag="<c:out value='${t.name}'/>" title="<c:out value='${t.name}'/> · ${t.count} 篇">#<c:out value="${t.name}"/></a>
                    </c:forEach>
                </div>
            </div>
            <p class="tag-cloud-hint">点击标签查看相关动态</p>
        </section>

        <!-- 热门动态 -->
        <section class="card side-card hot-posts-card">
            <h3 class="side-title">🔥 热门动态</h3>
            <c:choose>
                <c:when test="${empty hotPosts}">
                    <div class="empty side-empty"><span class="emoji">🌱</span>还没有热门动态</div>
                </c:when>
                <c:otherwise>
                    <ul class="hot-list">
                        <c:forEach var="hp" items="${hotPosts}" varStatus="st">
                            <li class="hot-item">
                                <span class="hot-rank ${st.index < 3 ? 'top' : ''}">${st.index + 1}</span>
                                <a class="hot-link" href="${ctx}${hp.link}" title="<c:out value='${hp.title}'/>">
                                    <span class="hot-title"><c:out value="${empty hp.title ? hp.excerpt : hp.title}"/></span>
                                    <span class="hot-meta">
                                        <c:if test="${not empty hp.authorName}"><c:out value="${hp.authorName}"/> · </c:if>❤ ${hp.likeCount} &nbsp; 💬 ${hp.commentCount}
                                    </span>
                                </a>
                            </li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
        </section>
    </aside>
  </div>
</div>

<script>
    // 标签云球：斐波那契球面分布 + JS 逐帧投影。文字始终正向可读、背面淡出、点击准确；hover 暂停。
    (function () {
        var sphere = document.getElementById('tagSphere');
        var stage = document.getElementById('tagSphereStage');
        if (!sphere || !stage) { return; }
        var items = Array.prototype.slice.call(sphere.querySelectorAll('.tag-sphere-item'));
        var n = items.length;
        if (!n) { return; }

        var radius = Math.min(120, Math.max(80, (stage.clientWidth || 280) * 0.38));
        var golden = Math.PI * (3 - Math.sqrt(5));
        // 红橙黄绿青蓝紫七色轮换；字号仍由权重决定，颜色按序分配避免整片单色。
        var RAINBOW = ['#e5484d', '#f5761a', '#e8b216', '#2fa84f', '#12a5a5', '#3b7de8', '#9b59d0'];
        var pts = [];
        for (var i = 0; i < n; i++) {
            var y = n === 1 ? 0 : 1 - (i / (n - 1)) * 2;
            var r = Math.sqrt(Math.max(0, 1 - y * y));
            var theta = golden * i;
            var el = items[i];
            el.style.color = RAINBOW[i % RAINBOW.length];
            pts.push({ x: Math.cos(theta) * r, y: y, z: Math.sin(theta) * r, el: el });
        }

        // 绕倾斜轴旋转：若只绕 Y 轴，位于球极点的标签（x=z=0，如 #111111）会落在旋转轴上永远不动。
        // 采用 Rodrigues 旋转公式绕一条倾斜轴转动，极点标签也会画出小圆轨迹。
        var ax = 0.28, ay = 1, az = 0.36;
        var al = Math.sqrt(ax * ax + ay * ay + az * az);
        ax /= al; ay /= al; az /= al;

        var angle = 0.4, paused = false, raf;
        stage.addEventListener('mouseenter', function () { paused = true; });
        stage.addEventListener('mouseleave', function () { paused = false; });

        function render() {
            var cx = stage.clientWidth / 2, cy = stage.clientHeight / 2;
            var cos = Math.cos(angle), sin = Math.sin(angle);
            for (var i = 0; i < pts.length; i++) {
                var p = pts[i];
                // v' = v*cos + (k×v)*sin + k*(k·v)*(1-cos)
                var dot = ax * p.x + ay * p.y + az * p.z;
                var crx = ay * p.z - az * p.y;
                var cry = az * p.x - ax * p.z;
                var crz = ax * p.y - ay * p.x;
                var kd = dot * (1 - cos);
                var xr = p.x * cos + crx * sin + ax * kd;
                var yr = p.y * cos + cry * sin + ay * kd;
                var zr = p.z * cos + crz * sin + az * kd;
                var scale = 0.62 + ((zr + 1) / 2) * 0.72;   // 0.62 ~ 1.34
                var opacity = 0.32 + ((zr + 1) / 2) * 0.68; // 0.32 ~ 1
                var sx = cx + xr * radius;
                var sy = cy + yr * radius;
                p.el.style.transform = 'translate(-50%, -50%) translate(' + sx.toFixed(1) + 'px,' + sy.toFixed(1) + 'px) scale(' + scale.toFixed(3) + ')';
                p.el.style.opacity = opacity.toFixed(3);
                p.el.style.zIndex = String(Math.round((zr + 1) * 100));
            }
        }
        function tick() {
            if (!paused) { angle += 0.0045; }
            render();
            raf = window.requestAnimationFrame(tick);
        }
        render();
        raf = window.requestAnimationFrame(tick);
        document.addEventListener('visibilitychange', function () {
            if (document.hidden) { window.cancelAnimationFrame(raf); }
            else { raf = window.requestAnimationFrame(tick); }
        });
    })();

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
