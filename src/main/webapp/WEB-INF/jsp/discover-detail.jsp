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
    </article>

    <section class="card detail-comments">
        <h3 class="section-title" style="margin-top:0;">💬 评论 <span class="num">${fn:length(comments)}</span></h3>

        <c:choose>
            <c:when test="${empty comments}">
                <div class="empty" style="padding:20px;"><span class="emoji">🌱</span>还没有评论，来说两句吧</div>
            </c:when>
            <c:otherwise>
                <div class="comment-list">
                    <c:forEach var="cm" items="${comments}">
                        <div class="comment-item">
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
                                </div>
                                <div class="comment-content"><c:out value="${cm.content}"/></div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>

        <div class="comment-form-wrap">
            <c:choose>
                <c:when test="${not empty sessionScope.loginUser}">
                    <form class="comment-form" method="post" action="${ctx}/discover">
                        <input type="hidden" name="action" value="comment">
                        <input type="hidden" name="postId" value="${post.post_id}">
                        <textarea class="input comment-input" name="content" maxlength="300" rows="3"
                                  placeholder="写下你的评论…" required></textarea>
                        <div class="comment-form-foot">
                            <span class="muted small">友善交流，最多 300 字</span>
                            <button class="btn btn-primary btn-sm" type="submit">发表评论</button>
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

<%@ include file="common/foot.jspf" %>
