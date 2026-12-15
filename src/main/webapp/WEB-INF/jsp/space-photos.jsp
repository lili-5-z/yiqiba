<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="照片墙 · ${fn:escapeXml(owner.nickname)} 的空间"/>
<c:set var="pageTheme" value="party"/>
<c:set var="pageBg" value="space"/>
<c:set var="activeNav" value="profile"/>
<%@ include file="common/header.jspf" %>

<div class="page space-page">
    <div class="space-layout">
        <%@ include file="common/spaceNav.jspf" %>
        <div class="space-main">
            <div class="section-head">
                <h2>🖼 照片墙</h2>
                <span class="sub">${isOwner ? '私密照片只有你自己可见' : 'TA 公开分享的照片'}</span>
            </div>

            <c:if test="${isOwner}">
                <div class="space-card">
                    <form class="space-inline-form" method="post" action="${ctx}/space/photos" enctype="multipart/form-data">
                        <input type="hidden" name="action" value="addPhoto">
                        <input type="file" name="photo" accept="image/*" required>
                        <input class="input" type="text" name="description" maxlength="60" placeholder="照片描述（可选）">
                        <label class="small"><input type="checkbox" name="public" checked> 公开</label>
                        <button class="btn btn-sm btn-primary" type="submit">上传照片</button>
                    </form>
                </div>
            </c:if>

            <div class="space-card">
                <c:choose>
                    <c:when test="${empty photos}">
                        <div class="empty"><span class="emoji">🖼</span>还没有照片${isOwner ? '，上传第一张吧。' : '。'}</div>
                    </c:when>
                    <c:otherwise>
                        <div class="photo-grid">
                            <c:forEach var="p" items="${photos}">
                                <figure class="photo-card">
                                    <a href="${ctx}${p.url}" target="_blank" rel="noopener">
                                        <img src="${ctx}${p.url}" alt="${fn:escapeXml(p.description)}" loading="lazy">
                                    </a>
                                    <figcaption>
                                        <span class="small"><c:out value="${empty p.description ? '（无描述）' : p.description}"/></span>
                                        <c:if test="${isOwner}">
                                            <span class="tiny ${p.publicFlag ? 'tag-ok' : 'tag-secret'}">${p.publicFlag ? '🌍 公开' : '🔒 私密'}</span>
                                        </c:if>
                                        <c:if test="${isOwner}">
                                            <span class="photo-ops">
                                                <form method="post" action="${ctx}/space/photos">
                                                    <input type="hidden" name="action" value="togglePhoto">
                                                    <input type="hidden" name="id" value="${p.photoId}">
                                                    <input type="hidden" name="public" value="${p.publicFlag ? '0' : '1'}">
                                                    <button class="btn btn-sm" type="submit">${p.publicFlag ? '设为私密' : '设为公开'}</button>
                                                </form>
                                                <form method="post" action="${ctx}/space/photos" data-confirm="确定删除这张照片？">
                                                    <input type="hidden" name="action" value="deletePhoto">
                                                    <input type="hidden" name="id" value="${p.photoId}">
                                                    <button class="btn btn-sm btn-danger" type="submit">删除</button>
                                                </form>
                                            </span>
                                        </c:if>
                                    </figcaption>
                                </figure>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
