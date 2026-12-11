<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="内容审核"/>
<c:set var="adminPageSub" value="统一审核房间与发现动态"/>
<c:set var="activeAdmin" value="content"/>
<%@ include file="common/admin-header.jspf" %>

<div class="card admin-audit-filter">
    <form method="get" action="${ctx}/admin/content" class="toolbar-form">
        <label for="audit-type">内容分类</label>
        <select class="input" id="audit-type" name="type">
            <option value="">全部分类</option>
            <option value="ROOM" ${filterType == 'ROOM' ? 'selected' : ''}>房间</option>
            <option value="POST" ${filterType == 'POST' ? 'selected' : ''}>动态</option>
        </select>
        <label for="audit-status">审核状态</label>
        <select class="input" id="audit-status" name="status">
            <option value="">全部状态</option>
            <option value="PENDING" ${filterStatus == 'PENDING' ? 'selected' : ''}>待审核</option>
            <option value="REVIEWED" ${filterStatus == 'REVIEWED' ? 'selected' : ''}>已审核</option>
        </select>
        <button class="btn btn-secondary btn-sm" type="submit">查询</button>
        <a class="btn btn-ghost btn-sm" href="${ctx}/admin/content?type=&status=">重置</a>
    </form>
</div>

<div class="muted small" style="margin:0 0 8px 2px;">当前 ${fn:length(items)} 条记录，共 ${pendingCount} 条内容待审核</div>
<div class="card">
    <c:choose>
        <c:when test="${empty items}">
            <div class="admin-empty">当前筛选条件下暂无内容</div>
        </c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table class="data">
                    <thead><tr><th>分类</th><th>ID</th><th>内容</th><th>发布人</th><th>状态</th><th>提交时间</th><th>操作</th></tr></thead>
                    <tbody>
                    <c:forEach var="item" items="${items}">
                        <tr>
                            <td><span class="badge ${item.content_type == 'ROOM' ? 'badge-primary' : 'badge-secondary'}">${item.content_type == 'ROOM' ? '房间' : '动态'}</span></td>
                            <td class="num">${item.content_id}</td>
                            <td class="admin-audit-content">
                                <a class="link" href="${ctx}${item.detail_url}" target="_blank"><c:out value="${item.title}"/></a>
                                <c:if test="${not empty item.summary}"><div class="tiny muted"><c:out value="${fn:substring(item.summary, 0, 100)}"/></div></c:if>
                                <c:if test="${not empty item.reject_reason}"><div class="tiny muted">驳回理由：<c:out value="${item.reject_reason}"/></div></c:if>
                            </td>
                            <td><c:out value="${item.author_name}"/></td>
                            <td>
                                <span class="badge ${item.status == 'PENDING' ? 'badge-warning' : (item.status == 'REJECTED' || item.status == 'BANNED' ? 'badge-danger' : 'badge-muted')}">
                                    ${item.status == 'PENDING' ? '待审核' : (item.status == 'APPROVED' ? '已通过' : (item.status == 'REJECTED' ? '已驳回' : (item.status == 'IN_PROGRESS' ? '进行中' : (item.status == 'BANNED' ? '已封禁' : '已归档'))))}
                                </span>
                            </td>
                            <td><fmt:formatDate value="${item.create_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td>
                                <c:choose>
                                    <c:when test="${item.status == 'PENDING' && item.content_type == 'ROOM'}">
                                        <div class="admin-actions">
                                            <form method="post" action="${ctx}/admin/room/audit">
                                                <input type="hidden" name="id" value="${item.content_id}"><input type="hidden" name="pass" value="1"><input type="hidden" name="from" value="content">
                                                <button class="btn btn-secondary btn-sm" type="submit">通过</button>
                                            </form>
                                            <form method="post" action="${ctx}/admin/room/audit" class="flex gap-6" data-confirm="确定驳回该房间吗？">
                                                <input type="hidden" name="id" value="${item.content_id}"><input type="hidden" name="pass" value="0"><input type="hidden" name="from" value="content">
                                                <input class="input btn-sm" name="reason" placeholder="驳回理由" required style="width:120px;padding:5px 8px;">
                                                <button class="btn btn-danger btn-sm" type="submit">驳回</button>
                                            </form>
                                        </div>
                                    </c:when>
                                    <c:when test="${item.status == 'PENDING'}">
                                        <div class="admin-actions">
                                            <form method="post" action="${ctx}/admin/content/pass">
                                                <input type="hidden" name="id" value="${item.content_id}">
                                                <button class="btn btn-secondary btn-sm" type="submit">通过</button>
                                            </form>
                                            <form method="post" action="${ctx}/admin/content/reject" class="flex gap-6" data-confirm="确定驳回这条动态吗？">
                                                <input type="hidden" name="id" value="${item.content_id}">
                                                <input class="input btn-sm" name="reason" placeholder="驳回理由" required style="width:120px;padding:5px 8px;">
                                                <button class="btn btn-danger btn-sm" type="submit">驳回</button>
                                            </form>
                                        </div>
                                    </c:when>
                                    <c:otherwise><span class="muted small">已处理</span></c:otherwise>
                                </c:choose>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="common/admin-foot.jspf" %>
