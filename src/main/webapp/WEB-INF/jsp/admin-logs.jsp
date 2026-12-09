<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="操作日志"/>
<c:set var="adminPageSub" value="后台关键操作追溯"/>
<c:set var="activeAdmin" value="logs"/>
<%@ include file="common/admin-header.jspf" %>

<div class="section-head"><div><h2>后台操作日志</h2><div class="sub">显示最近 200 条记录</div></div></div>
<div class="card">
    <c:choose>
        <c:when test="${empty logs}"><div class="admin-empty">暂无操作记录</div></c:when>
        <c:otherwise>
            <div class="table-wrap"><table class="data">
                <thead><tr><th>ID</th><th>管理员</th><th>操作</th><th>对象类型</th><th>对象ID</th><th>详情</th><th>时间</th></tr></thead>
                <tbody><c:forEach var="l" items="${logs}">
                    <tr><td class="num">${l.log_id}</td><td>${l.admin_name}</td><td>${l.action}</td><td>${l.target_type}</td><td class="num">${l.target_id}</td><td class="admin-log-detail"><c:out value="${l.detail}"/></td><td><fmt:formatDate value="${l.create_time}" pattern="yyyy-MM-dd HH:mm:ss"/></td></tr>
                </c:forEach></tbody>
            </table></div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="common/admin-foot.jspf" %>
