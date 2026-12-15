<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="说说 · ${fn:escapeXml(owner.nickname)} 的空间"/>
<c:set var="pageTheme" value="party"/>
<c:set var="pageBg" value="space"/>
<c:set var="activeNav" value="profile"/>
<%@ include file="common/header.jspf" %>

<div class="page space-page">
    <div class="space-layout">
        <%@ include file="common/spaceNav.jspf" %>
        <div class="space-main">
            <div class="section-head">
                <h2>💭 说说</h2>
                <span class="sub">记录此刻的想法</span>
            </div>

            <c:if test="${isOwner}">
                <div class="space-card">
                    <form method="post" action="${ctx}/space/moments" enctype="multipart/form-data">
                        <input type="hidden" name="action" value="addMoment">
                        <textarea class="input" name="content" rows="3" maxlength="500" required
                                  placeholder="此刻的想法…（≤500 字）"></textarea>
                        <div class="moment-form-row mt-8">
                            <input class="input moment-loc" type="text" name="location" maxlength="20" placeholder="定位（可选）">
                            <select class="input" name="weather">
                                <option value="">天气（可选）</option>
                                <option>晴</option><option>多云</option><option>阴</option><option>小雨</option>
                                <option>雨</option><option>雷阵雨</option><option>雪</option><option>雾</option><option>大风</option>
                            </select>
                            <input class="input moment-temp" type="text" name="temp" maxlength="8" placeholder="温度（可选）">
                            <input class="input" type="text" name="tags" maxlength="80" placeholder="# 标签，逗号分隔（可选）">
                        </div>
                        <div class="between mt-8">
                            <input type="file" name="images" accept="image/*" multiple>
                            <button class="btn btn-sm btn-primary" type="submit">发布说说</button>
                        </div>
                    </form>
                </div>
            </c:if>

            <div class="space-card">
                <c:choose>
                    <c:when test="${empty moments}">
                        <div class="empty"><span class="emoji">💭</span>还没有说说${isOwner ? '，发第一条吧。' : '。'}</div>
                    </c:when>
                    <c:otherwise>
                        <div class="moment-list">
                            <c:forEach var="m" items="${moments}">
                                <div class="moment-item">
                                    <div class="moment-head">
                                        <span class="tiny muted"><fmt:formatDate value="${m.createTime}" pattern="yyyy-MM-dd HH:mm"/></span>
                                        <c:if test="${not empty m.location or not empty m.weather or not empty m.temp}">
                                            <span class="moment-where">|
                                                <c:if test="${not empty m.location}">
                                                    <svg class="moment-pin" viewBox="0 0 24 24" width="13" height="13"
                                                         fill="none" stroke="currentColor" stroke-width="2"
                                                         stroke-linecap="round" aria-hidden="true">
                                                        <path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/>
                                                        <circle cx="12" cy="10" r="3"/>
                                                    </svg>
                                                    <c:out value="${m.location}"/>
                                                </c:if>
                                                <c:if test="${not empty m.weather}"><c:out value="${m.weather}"/></c:if>
                                                <c:if test="${not empty m.temp}"><c:out value="${m.temp}"/>℃</c:if>
                                            </span>
                                        </c:if>
                                    </div>
                                    <p class="small mt-8 space-moment-text"><c:out value="${m.content}"/></p>
                                    <c:if test="${not empty m.images}">
                                        <div class="moment-imgs ${fn:length(fn:split(m.images, ',')) eq 1 ? 'single' : ''}">
                                            <c:forEach var="img" items="${fn:split(m.images, ',')}">
                                                <a href="${ctx}${img}" target="_blank" rel="noopener">
                                                    <img src="${ctx}${img}" alt="说说配图" loading="lazy">
                                                </a>
                                            </c:forEach>
                                        </div>
                                    </c:if>
                                    <c:if test="${not empty m.tags}">
                                        <div class="moment-tags">
                                            <c:forEach var="t" items="${fn:split(m.tags, ',')}"><span># <c:out value="${t}"/></span></c:forEach>
                                        </div>
                                    </c:if>
                                    <c:if test="${isOwner}">
                                        <form method="post" action="${ctx}/space/moments" class="mt-8" data-confirm="确定删除这条说说？">
                                            <input type="hidden" name="action" value="deleteMoment">
                                            <input type="hidden" name="id" value="${m.momentId}">
                                            <button class="btn btn-sm btn-ghost" type="submit">删除</button>
                                        </form>
                                    </c:if>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
