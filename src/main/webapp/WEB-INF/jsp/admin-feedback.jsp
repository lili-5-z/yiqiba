<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="反馈管理"/>
<c:set var="adminPageSub" value="查看与处理用户反馈"/>
<c:set var="activeAdmin" value="feedback"/>
<%@ include file="common/admin-header.jspf" %>

<div class="section-head"><div><h2>用户反馈</h2><div class="sub">显示最近 100 条反馈，待处理反馈优先</div></div></div>
<div class="card">
    <c:choose>
        <c:when test="${empty feedbacks}"><div class="admin-empty">暂无用户反馈</div></c:when>
        <c:otherwise>
            <div class="table-wrap"><table class="data">
                <thead><tr><th>ID</th><th>用户</th><th>内容</th><th>状态 / 回复</th><th>提交时间</th><th>处理</th></tr></thead>
                <tbody><c:forEach var="fb" items="${feedbacks}">
                    <tr>
                        <td class="num">${fb.feedback_id}</td>
                        <td><c:out value="${fb.nickname}"/></td>
                        <td style="max-width:380px;white-space:normal;"><c:out value="${fb.content}"/></td>
                        <td><span class="badge ${fb.status == 'HANDLED' ? 'badge-secondary' : 'badge-warning'}">${fb.status == 'HANDLED' ? '已处理' : '待处理'}</span><c:if test="${not empty fb.reply}"><div class="small muted" style="margin-top:5px;">回复：<c:out value="${fb.reply}"/></div></c:if></td>
                        <td><fmt:formatDate value="${fb.create_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td><c:if test="${fb.status != 'HANDLED'}"><form method="post" action="${ctx}/admin/feedback/handle" class="flex gap-6" style="margin:0;"><input type="hidden" name="id" value="${fb.feedback_id}"><input class="input" name="reply" maxlength="500" placeholder="回复（可选）" style="width:160px;"><button class="btn btn-secondary btn-sm">标记已处理</button></form></c:if></td>
                    </tr>
                </c:forEach></tbody>
            </table></div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="common/admin-foot.jspf" %>
