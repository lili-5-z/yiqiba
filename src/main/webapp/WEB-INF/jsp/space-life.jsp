<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="生活 · ${fn:escapeXml(owner.nickname)} 的空间"/>
<c:set var="pageTheme" value="picnic"/>
<c:set var="pageBg" value="space"/>
<c:set var="activeNav" value="profile"/>
<%@ include file="common/header.jspf" %>

<div class="page space-page">
    <div class="space-layout">
        <%@ include file="common/spaceNav.jspf" %>

        <div class="space-main">
            <div class="section-head">
                <h2>🎮 生活</h2>
                <span class="sub"><c:out value="${owner.nickname}"/> 的小天地</span>
            </div>

            <div class="space-card life-panel">
                <div class="life-toolbar">
                    <form class="life-filter-form" method="get" action="${ctx}/space/life">
                        <input type="hidden" name="id" value="${ownerId}">
                        <span class="tiny muted">分类</span>
                        <select class="input" name="group" onchange="this.form.submit()">
                            <option value="">全部</option>
                            <option value="游戏" ${selectedGroup eq '游戏' ? 'selected' : ''}>游戏</option>
                            <option value="电视" ${selectedGroup eq '电视' ? 'selected' : ''}>电视</option>
                            <option value="音乐" ${selectedGroup eq '音乐' ? 'selected' : ''}>音乐</option>
                        </select>
                        <noscript><button class="btn btn-sm btn-primary" type="submit">切换</button></noscript>
                    </form>

                    <c:if test="${isOwner and empty selectedItem}">
                        <form class="space-inline-form life-create-form" method="post" action="${ctx}/space/life" enctype="multipart/form-data">
                            <input type="hidden" name="action" value="addLife">
                            <select class="input" name="group">
                                <option value="游戏" ${selectedGroup eq '游戏' ? 'selected' : ''}>游戏</option>
                                <option value="电视" ${selectedGroup eq '电视' ? 'selected' : ''}>电视</option>
                                <option value="音乐" ${selectedGroup eq '音乐' ? 'selected' : ''}>音乐</option>
                            </select>
                            <input class="input" type="text" name="name" maxlength="30" required placeholder="条目名称…">
                            <input class="input" type="text" name="content" maxlength="2000" placeholder="一句话介绍（可选）">
                            <input type="file" name="images" accept="image/*" multiple>
                            <button class="btn btn-sm btn-primary" type="submit">创建条目</button>
                        </form>
                    </c:if>
                </div>

                <div class="life-panel-body">
                    <c:choose>
                        <c:when test="${empty selectedItem}">
                            <c:choose>
                                <c:when test="${empty lifeItems}">
                                    <div class="empty"><span class="emoji">🎮</span>${isOwner ? '创建第一个生活条目吧。' : '这里还没有内容。'}</div>
                                </c:when>
                                <c:otherwise>
                                    <div class="life-list">
                                        <c:forEach var="it" items="${lifeItems}">
                                            <c:if test="${empty selectedGroup or it.groupName eq selectedGroup}">
                                                <a class="life-list-item"
                                                   href="${ctx}/space/life?item=${it.lifeId}&group=${selectedGroup}&id=${ownerId}">
                                                    <span class="life-item-tag">${it.groupName}</span>
                                                    <span class="life-item-name"><c:out value="${it.name}"/></span>
                                                    <span class="tiny muted"><fmt:formatDate value="${it.updateTime}" pattern="yyyy-MM-dd"/></span>
                                                </a>
                                            </c:if>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </c:when>
                        <c:otherwise>
                            <div class="between">
                                <b><c:out value="${selectedItem.name}"/>
                                    <span class="tiny muted">（${selectedItem.groupName}）</span></b>
                                <span class="flex gap-10">
                                    <a class="btn btn-sm" href="${ctx}/space/life?group=${selectedItem.groupName}&id=${ownerId}">↩ 返回</a>
                                    <c:if test="${isOwner}">
                                        <form method="post" action="${ctx}/space/life" data-confirm="确定删除这个条目？">
                                            <input type="hidden" name="action" value="deleteLife">
                                            <input type="hidden" name="id" value="${selectedItem.lifeId}">
                                            <button class="btn btn-sm btn-ghost" type="submit">删除</button>
                                        </form>
                                    </c:if>
                                </span>
                            </div>
                            <p class="small mt-8 space-life-text"><c:out value="${selectedItem.content}"/></p>
                            <c:if test="${not empty selectedItem.images}">
                                <div class="life-imgs mt-8">
                                    <c:forEach var="img" items="${fn:split(selectedItem.images, ',')}">
                                        <a href="${ctx}${img}" target="_blank" rel="noopener">
                                            <img src="${ctx}${img}" alt="生活配图" loading="lazy">
                                        </a>
                                    </c:forEach>
                                </div>
                            </c:if>

                            <c:if test="${isOwner}">
                                <div class="life-edit-panel">
                                    <div class="card-title"><h3>✎ 编辑条目</h3></div>
                                    <form method="post" action="${ctx}/space/life" enctype="multipart/form-data">
                                        <input type="hidden" name="action" value="saveLife">
                                        <input type="hidden" name="id" value="${selectedItem.lifeId}">
                                        <textarea class="input" name="content" rows="8" maxlength="5000"
                                                  placeholder="写点介绍…"><c:out value="${selectedItem.content}"/></textarea>
                                        <div class="between mt-8">
                                            <input type="file" name="images" accept="image/*" multiple>
                                            <button class="btn btn-sm btn-primary" type="submit">保存</button>
                                        </div>
                                    </form>
                                </div>
                            </c:if>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
