<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="房间管理"/>
<c:set var="adminPageSub" value="房间巡检、审核与封禁"/>
<c:set var="activeAdmin" value="rooms"/>
<%@ include file="common/admin-header.jspf" %>

<div class="admin-toolbar">
    <div><h2 style="margin:0;">房间列表</h2><div class="sub">当前显示 ${fn:length(rooms)} 个房间</div></div>
    <form method="get" action="${ctx}/admin/rooms">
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
                        <td><a class="link" href="${ctx}/room/detail?id=${r.room_id}"><c:out value="${r.title}"/></a></td>
                        <td>${r.room_type}</td>
                        <td><c:out value="${r.owner_name}"/></td>
                        <td class="num">${r.member_count}/${r.max_members}</td>
                        <td><span class="badge ${r.status == 'BANNED' ? 'badge-danger' : (r.status == 'PENDING' ? 'badge-warning' : 'badge-muted')}">${r.status}</span></td>
                        <td><fmt:formatDate value="${r.create_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td>
                            <div class="admin-actions">
                                <c:if test="${r.status == 'PENDING'}">
                                    <form method="post" action="${ctx}/admin/room/status"><input type="hidden" name="id" value="${r.room_id}"><input type="hidden" name="status" value="APPROVED"><button class="btn btn-secondary btn-sm">通过</button></form>
                                </c:if>
                                <c:if test="${r.status != 'BANNED'}">
                                    <form method="post" action="${ctx}/admin/room/status" class="flex gap-6" data-confirm="确定封禁该房间吗？"><input type="hidden" name="id" value="${r.room_id}"><input type="hidden" name="status" value="BANNED"><input class="input btn-sm" name="reason" placeholder="封禁理由" required style="width:120px;padding:5px 8px;"><button class="btn btn-danger btn-sm">封禁</button></form>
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

<%@ include file="common/admin-foot.jspf" %>
