<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="房间管理"/>
<c:set var="adminPageSub" value="房间巡检、审核与封禁"/>
<c:set var="activeAdmin" value="rooms"/>
<%@ include file="common/admin-header.jspf" %>

<div class="admin-toolbar">
    <div class="sub">当前显示 ${fn:length(rooms)} 个房间</div>
    <form method="get" action="${ctx}/admin/rooms" class="admin-filter-form">
        <input class="input" name="keyword" value="${fn:escapeXml(filterKeyword)}" placeholder="房间名 / 房主" style="width:190px;">
        <select class="input" name="status">
            <option value="">全部状态</option>
            <option value="PENDING" ${filterStatus == 'PENDING' ? 'selected' : ''}>待审核</option>
            <option value="APPROVED" ${filterStatus == 'APPROVED' ? 'selected' : ''}>已通过</option>
            <option value="IN_PROGRESS" ${filterStatus == 'IN_PROGRESS' ? 'selected' : ''}>进行中</option>
            <option value="BANNED" ${filterStatus == 'BANNED' ? 'selected' : ''}>已封禁</option>
            <option value="ARCHIVED" ${filterStatus == 'ARCHIVED' ? 'selected' : ''}>已归档</option>
            <option value="REJECTED" ${filterStatus == 'REJECTED' ? 'selected' : ''}>已驳回</option>
        </select>
        <button class="btn btn-secondary btn-sm">查询</button>
    </form>
</div>

<div class="card">
    <c:choose>
        <c:when test="${empty rooms}"><div class="admin-empty">没有匹配的房间</div></c:when>
        <c:otherwise>
            <div class="table-wrap"><table class="data">
                <thead><tr><th>ID</th><th>房间</th><th>类型</th><th>房主</th><th>成员</th><th>状态</th><th>创建时间</th><th>操作</th></tr></thead>
                <tbody><c:forEach var="r" items="${rooms}">
                    <tr>
                        <td class="num">${r.room_id}</td>
                        <td><a class="link" href="${ctx}/room/detail?id=${r.room_id}"><c:out value="${r.title}"/></a>
                            <c:if test="${not empty r.reject_reason}"><div class="tiny muted">${r.status == 'BANNED' ? '封禁' : '驳回'}：<c:out value="${r.reject_reason}"/></div></c:if>
                        </td>
                        <td>${r.room_type}</td>
                        <td><c:out value="${r.owner_name}"/></td>
                        <td class="num">${r.member_count}/${r.max_members}</td>
                        <td><span class="badge ${r.status == 'BANNED' ? 'badge-danger' : (r.status == 'PENDING' ? 'badge-warning' : 'badge-muted')}">${r.status == 'BANNED' ? '已封禁' : r.status}</span>
                            <c:if test="${r.status == 'BANNED'}"><div class="tiny muted"><c:choose><c:when test="${not empty r.ban_until}">至 <fmt:formatDate value="${r.ban_until}" pattern="MM-dd HH:mm"/></c:when><c:otherwise>永久封禁</c:otherwise></c:choose></div></c:if>
                        </td>
                        <td><fmt:formatDate value="${r.create_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td>
                            <div class="admin-actions">
                                <c:if test="${r.status == 'PENDING'}">
                                    <form method="post" action="${ctx}/admin/room/audit"><input type="hidden" name="id" value="${r.room_id}"><input type="hidden" name="pass" value="1"><button class="btn btn-secondary btn-sm">通过</button></form>
                                    <form method="post" action="${ctx}/admin/room/audit" class="flex gap-6" data-confirm="确定驳回该房间吗？"><input type="hidden" name="id" value="${r.room_id}"><input type="hidden" name="pass" value="0"><input class="input btn-sm" name="reason" placeholder="驳回理由" required style="width:120px;padding:5px 8px;"><button class="btn btn-danger btn-sm">驳回</button></form>
                                </c:if>
                                <c:if test="${r.status != 'BANNED'}">
                                    <form method="post" action="${ctx}/admin/room/status" class="room-ban-form" data-confirm="确定封禁该房间吗？"><input type="hidden" name="id" value="${r.room_id}"><input type="hidden" name="status" value="BANNED"><input class="input btn-sm" name="reason" placeholder="封禁原因（可选）" style="padding:5px 8px;"><input class="input btn-sm room-ban-time" type="datetime-local" name="banUntil" required aria-label="解封时间"><label class="room-ban-permanent"><input type="checkbox" name="permanent" value="1">永久封禁</label><button class="btn btn-danger btn-sm">封禁</button></form>
                                </c:if>
                                <c:if test="${r.status == 'BANNED' || r.status == 'ARCHIVED' || r.status == 'REJECTED'}">
                                    <form method="post" action="${ctx}/admin/room/status"><input type="hidden" name="id" value="${r.room_id}"><input type="hidden" name="status" value="APPROVED"><button class="btn btn-ghost btn-sm">恢复</button></form>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach></tbody>
            </table></div>
        </c:otherwise>
    </c:choose>
</div>

<script>
document.querySelectorAll('.room-ban-permanent input').forEach(function (box) {
    box.addEventListener('change', function () {
        var time = box.form.querySelector('.room-ban-time');
        time.disabled = box.checked;
        time.required = !box.checked;
    });
});
</script>

<%@ include file="common/admin-foot.jspf" %>
