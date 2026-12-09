<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="发现 · 一起吧"/>
<c:set var="activeNav" value="discover"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="section-head">
        <div>
            <h2>✨ 发现</h2>
            <div class="sub">图文与视频里的真实成长记录，点开卡片阅读全文</div>
        </div>
        <c:choose>
            <c:when test="${not empty sessionScope.loginUser}">
                <a class="btn btn-primary btn-sm" href="${ctx}/discover?action=create">＋ 发布动态</a>
            </c:when>
            <c:otherwise>
                <a class="btn btn-primary btn-sm" href="${ctx}/login">登录后发布</a>
            </c:otherwise>
        </c:choose>
    </div>

    <c:choose>
        <c:when test="${empty feed}">
            <div class="card">
                <div class="empty">
                    <span class="emoji">🌱</span>
                    还没有内容，去发布第一条吧
                </div>
            </div>
        </c:when>
        <c:otherwise>
            <div class="discover-grid">
                <c:forEach var="item" items="${feed}">
                    <div class="post-card" onclick="location.href='${ctx}${item.link}'">
                        <div class="post-author">
                            <a class="post-author-link" href="${ctx}/space?id=${item.authorId}"
                               title="进入 TA 的空间" onclick="event.stopPropagation()">
                                <c:choose>
                                    <c:when test="${not empty item.authorAvatar}">
                                        <img class="avatar avatar-img" src="${ctx}${item.authorAvatar}" alt="头像">
                                    </c:when>
                                    <c:otherwise>
                                        <span class="avatar">${fn:substring(item.authorName, 0, 1)}</span>
                                    </c:otherwise>
                                </c:choose>
                                <div class="post-author-meta">
                                    <b><c:out value="${item.authorName}"/></b>
                                    <small><fmt:formatDate value="${item.createTime}" pattern="MM-dd HH:mm"/></small>
                                </div>
                            </a>
                        </div>

                        <c:if test="${not empty item.title}">
                            <h3 class="post-title"><c:out value="${item.title}"/></h3>
                        </c:if>

                        <c:if test="${not empty item.category or not empty item.tags or not empty item.roomTitle}">
                            <div class="post-meta">
                                <c:if test="${not empty item.category}">
                                    <span class="post-cat"><c:out value="${item.category}"/></span>
                                </c:if>
                                <c:forEach var="tag" items="${item.tags}">
                                    <span class="post-chip">#<c:out value="${tag}"/></span>
                                </c:forEach>
                                <c:if test="${not empty item.roomTitle}">
                                    <a class="room-chip" href="${ctx}/room/detail?id=${item.roomId}"
                                       onclick="event.stopPropagation()">🪑 <c:out value="${item.roomTitle}"/></a>
                                </c:if>
                            </div>
                        </c:if>

                        <c:if test="${not empty item.excerpt}">
                            <p class="post-excerpt"><c:out value="${item.excerpt}"/></p>
                        </c:if>

                        <c:if test="${not empty item.mediaUrl}">
                            <c:choose>
                                <c:when test="${item.mediaType == 'VIDEO'}">
                                    <video class="post-media" controls preload="metadata"
                                           onclick="event.stopPropagation()"
                                           src="${ctx}${item.mediaUrl}"></video>
                                </c:when>
                                <c:otherwise>
                                    <img class="post-media" src="${ctx}${item.mediaUrl}" alt="配图">
                                </c:otherwise>
                            </c:choose>
                        </c:if>

                        <c:if test="${not empty item.attachmentUrl}">
                            <a class="post-file" href="${ctx}/discover?action=download&id=${item.id}"
                               title="下载附件" onclick="event.stopPropagation()">
                                <svg viewBox="0 0 24 24" width="15" height="15" fill="none"
                                     stroke="currentColor" stroke-width="2" stroke-linecap="round">
                                    <path d="M21 11.5 12.5 20a5 5 0 0 1-7-7l8-8a3.5 3.5 0 0 1 5 5l-8 8a2 2 0 0 1-3-3l7.5-7.5"/>
                                </svg>
                                <span class="post-file-name"><c:out value="${item.attachmentName}"/></span>
                                <span class="post-file-op">下载</span>
                            </a>
                        </c:if>

                        <div class="post-card-foot">
                            <span class="post-comment-count">💬 ${item.commentCount}</span>
                            <span class="post-more">阅读全文 →</span>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="common/foot.jspf" %>
