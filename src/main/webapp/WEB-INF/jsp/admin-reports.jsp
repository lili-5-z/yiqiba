<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="举报管理"/>
<c:set var="adminPageSub" value="处理用户举报与违规房间"/>
<c:set var="activeAdmin" value="reports"/>
<%@ include file="common/admin-header.jspf" %>

<div class="admin-toolbar">
    <div><h2 style="margin:0;">举报记录</h2><div class="sub">当前显示 ${fn:length(reports)} 条记录</div></div>
    <form method="get" action="${ctx}/admin/reports">
        <select class="input" name="status">
            <option value="">全部状态</option>
            <option value="PENDING" ${filterStatus == 'PENDING' ? 'selected' : ''}>待处理</option>
            <option value="RESOLVED" ${filterStatus == 'RESOLVED' ? 'selected' : ''}>已处理</option>
            <option value="REJECTED" ${filterStatus == 'REJECTED' ? 'selected' : ''}>已驳回</option>
        </select>
        <button class="btn btn-secondary btn-sm" type="submit">筛选</button>
    </form>
</div>

<div class="card">
    <c:choose>
        <c:when test="${empty reports}"><div class="admin-empty">暂无举报记录</div></c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table class="data">
                    <thead><tr><th>ID</th><th>举报人</th><th>对象类型</th><th>对象</th><th>原因</th><th>状态</th><th>时间</th><th>操作</th></tr></thead>
                    <tbody>
                    <c:forEach var="rp" items="${reports}">
                        <tr>
                            <td class="num">${rp.report_id}</td>
                            <td><c:out value="${rp.reporter_name}"/></td>
                            <td>
                                <c:choose>
                                    <c:when test="${rp.target_type == 'COMMENT'}">评论</c:when>
                                    <c:when test="${rp.target_type == 'POST'}">动态</c:when>
                                    <c:when test="${rp.target_type == 'ROOM'}">房间</c:when>
                                    <c:when test="${rp.target_type == 'USER'}">用户</c:when>
                                    <c:otherwise>${rp.target_type}</c:otherwise>
                                </c:choose>
                            </td>
                            <td style="max-width:280px;white-space:normal;">
                                <c:choose>
                                    <c:when test="${rp.target_type == 'COMMENT'}">
                                        <a class="link" href="${ctx}/discover?action=detail&id=${rp.comment_post_id}"
                                           target="_blank">#${rp.target_id} · <c:out value="${rp.comment_content}"/></a>
                                    </c:when>
                                    <c:otherwise><span class="num">#${rp.target_id}</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td style="max-width:280px;white-space:normal;"><c:out value="${rp.reason}"/></td>
                            <td><span class="badge ${rp.status == 'PENDING' ? 'badge-warning' : (rp.status == 'RESOLVED' ? 'badge-secondary' : 'badge-muted')}">${rp.status == 'PENDING' ? '待处理' : (rp.status == 'RESOLVED' ? '已处理' : '已驳回')}</span></td>
                            <td><fmt:formatDate value="${rp.create_time}" pattern="MM-dd HH:mm"/></td>
                            <td>
                                <c:if test="${rp.status == 'PENDING'}">
                                    <div class="admin-actions">
                                        <form method="post" action="${ctx}/admin/report/handle"><input type="hidden" name="id" value="${rp.report_id}"><input type="hidden" name="status" value="RESOLVED"><button class="btn btn-secondary btn-sm">标记已处理</button></form>
                                        <form method="post" action="${ctx}/admin/report/handle"><input type="hidden" name="id" value="${rp.report_id}"><input type="hidden" name="status" value="REJECTED"><button class="btn btn-ghost btn-sm">驳回举报</button></form>
                                        <c:if test="${rp.target_type == 'ROOM'}">
                                            <form method="post" action="${ctx}/admin/report/ban" class="flex gap-6" data-confirm="确定封禁该房间吗？">
                                                <input type="hidden" name="id" value="${rp.report_id}"><input type="hidden" name="roomId" value="${rp.target_id}">
                                                <input class="input btn-sm" name="reason" placeholder="封禁理由" required style="width:130px;padding:5px 8px;">
                                                <button class="btn btn-danger btn-sm">封禁房间</button>
                                            </form>
                                        </c:if>
                                        <c:if test="${rp.target_type == 'COMMENT'}">
                                            <form method="post" action="${ctx}/admin/report/delete-comment" data-confirm="确定删除这条评论吗？">
                                                <input type="hidden" name="id" value="${rp.report_id}">
                                                <input type="hidden" name="commentId" value="${rp.target_id}">
                                                <input type="hidden" name="postId" value="${rp.comment_post_id}">
                                                <button class="btn btn-danger btn-sm">删除评论</button>
                                            </form>
                                        </c:if>
                                    </div>
                                </c:if>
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
