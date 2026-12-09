<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="公告管理"/>
<c:set var="adminPageSub" value="发布与维护全体公告"/>
<c:set var="activeAdmin" value="notices"/>
<%@ include file="common/admin-header.jspf" %>

<div class="admin-grid-2">
    <div class="card">
        <h3 class="section-title" style="margin-top:0;">发布全体公告</h3>
        <form method="post" action="${ctx}/admin/notices/publish" class="admin-toolbar" style="display:block;">
            <div class="field"><label for="notice-content">公告内容</label><textarea class="input" id="notice-content" name="content" maxlength="500" rows="4" required placeholder="所有用户都能在消息中心看到"></textarea></div>
            <div class="field"><label for="notice-link">跳转链接（可选）</label><input class="input" id="notice-link" name="link" maxlength="300" placeholder="/discover"></div>
            <button class="btn btn-primary btn-sm" type="submit">发布公告</button>
        </form>
    </div>
    <div class="admin-metric"><small>已发布公告</small><b class="num">${fn:length(notices)}</b><p class="muted">删除公告后，用户消息中心将不再显示该条全局公告。</p></div>
</div>

<h3 class="section-title">公告历史</h3>
<div class="card">
    <c:choose>
        <c:when test="${empty notices}"><div class="admin-empty">暂无公告</div></c:when>
        <c:otherwise>
            <div class="table-wrap"><table class="data">
                <thead><tr><th>ID</th><th>内容</th><th>跳转链接</th><th>发布时间</th><th>操作</th></tr></thead>
                <tbody><c:forEach var="n" items="${notices}">
                    <tr><td class="num">${n.notice_id}</td><td style="max-width:460px;white-space:normal;"><c:out value="${n.content}"/></td><td><c:out value="${empty n.link ? '—' : n.link}"/></td><td><fmt:formatDate value="${n.create_time}" pattern="yyyy-MM-dd HH:mm"/></td><td><form method="post" action="${ctx}/admin/notices/delete" data-confirm="确定删除这条公告吗？"><input type="hidden" name="id" value="${n.notice_id}"><button class="btn btn-danger btn-sm">删除</button></form></td></tr>
                </c:forEach></tbody>
            </table></div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="common/admin-foot.jspf" %>
