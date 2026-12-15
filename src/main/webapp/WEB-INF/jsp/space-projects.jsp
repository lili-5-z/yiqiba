<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="项目 · ${fn:escapeXml(owner.nickname)} 的空间"/>
<c:set var="pageTheme" value="outing"/>
<c:set var="pageBg" value="space"/>
<c:set var="activeNav" value="profile"/>
<%@ include file="common/header.jspf" %>

<div class="page space-page">
    <div class="space-layout">
        <%@ include file="common/spaceNav.jspf" %>
        <div class="space-main">
            <div class="section-head">
                <h2>🚀 个人展示项目</h2>
                <span class="sub">放一些做过的项目或作品链接</span>
            </div>

            <c:if test="${isOwner}">
                <div class="space-card">
                    <form class="space-inline-form" method="post" action="${ctx}/space/projects">
                        <input type="hidden" name="action" value="addProject">
                        <input class="input" type="text" name="name" maxlength="50" required placeholder="项目名称">
                        <input class="input" type="text" name="url" required placeholder="https:// 链接">
                        <input class="input" type="text" name="description" maxlength="120" placeholder="一句话介绍（可选）">
                        <button class="btn btn-sm btn-primary" type="submit">添加项目</button>
                    </form>
                </div>
            </c:if>

            <div class="space-card">
                <c:choose>
                    <c:when test="${empty projects}">
                        <div class="empty"><span class="emoji">🚀</span>还没有展示项目${isOwner ? '，添加一个吧。' : '。'}</div>
                    </c:when>
                    <c:otherwise>
                        <div class="proj-grid">
                            <c:forEach var="p" items="${projects}">
                                <div class="proj-card">
                                    <div class="between">
                                        <b>🧩 <c:out value="${p.name}"/></b>
                                        <c:if test="${isOwner}">
                                            <form method="post" action="${ctx}/space/projects" data-confirm="确定删除这个项目？">
                                                <input type="hidden" name="action" value="deleteProject">
                                                <input type="hidden" name="id" value="${p.projectId}">
                                                <button class="btn btn-sm btn-ghost" type="submit">删除</button>
                                            </form>
                                        </c:if>
                                    </div>
                                    <p class="small muted mt-8"><c:out value="${empty p.description ? '（无介绍）' : p.description}"/></p>
                                    <a class="small proj-link" href="${p.url}" target="_blank" rel="noopener nofollow"><c:out value="${p.url}"/> ↗</a>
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
