<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="归档 · ${fn:escapeXml(owner.nickname)} 的空间"/>
<c:set var="pageTheme" value="vase"/>
<c:set var="pageBg" value="space"/>
<c:set var="activeNav" value="profile"/>
<%@ include file="common/header.jspf" %>

<div class="page space-page">
    <div class="space-layout">
        <%@ include file="common/spaceNav.jspf" %>
        <div class="space-main">
            <div class="section-head">
                <h2>🗂 归档</h2>
                <span class="sub">说说都会按时间归档到这里</span>
            </div>

            <div class="space-card">
                <c:choose>
                    <c:when test="${empty archiveItems}">
                        <div class="empty"><span class="emoji">🗂</span>还没有可归档的内容。</div>
                    </c:when>
                    <c:otherwise>
                        <div class="archive-timeline">
                            <c:set var="prevMonth" value="__none__"/>
                            <c:forEach var="a" items="${archiveItems}">
                                <c:if test="${a.month ne prevMonth}">
                                    <c:set var="prevMonth" value="${a.month}"/>
                                    <div class="archive-month">${a.month}</div>
                                </c:if>
                                <div class="archive-row">
                                    <span class="archive-day">${a.day}</span>
                                    <span class="archive-tag">说说</span>
                                    <a href="${ctx}/space/moments?id=${ownerId}"><c:out value="${a.title}"/></a>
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
