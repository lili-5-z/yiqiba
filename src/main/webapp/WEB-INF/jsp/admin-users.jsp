<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="用户管理 · 一起吧"/>
<c:set var="activeNav" value="admin"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="section-head">
        <div>
            <h2>👥 用户管理</h2>
            <div class="sub">共 ${fn:length(users)} 位注册用户</div>
        </div>
        <div class="flex gap-10">
            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/dashboard">返回概览</a>
            <a class="btn btn-primary btn-sm" href="${ctx}/admin/export">导出 CSV</a>
        </div>
    </div>

    <div class="table-wrap">
        <table class="data">
            <thead>
            <tr>
                <th>ID</th><th>账号</th><th>昵称</th><th>学号</th><th>角色</th><th>认证状态</th><th>注册时间</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="u" items="${users}">
                <tr>
                    <td class="num">${u.user_id}</td>
                    <td>${u.username}</td>
                    <td><c:out value="${u.nickname}"/></td>
                    <td class="num">${empty u.student_no ? '—' : u.student_no}</td>
                    <td>
                        <c:choose>
                            <c:when test="${u.role == 'ADMIN'}"><span class="badge badge-danger">管理员</span></c:when>
                            <c:when test="${u.role == 'AUDITOR'}"><span class="badge badge-accent">审核员</span></c:when>
                            <c:otherwise><span class="badge badge-muted">普通用户</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${u.verify_status == 'APPROVED'}"><span class="badge badge-secondary">已认证</span></c:when>
                            <c:when test="${u.verify_status == 'REJECTED'}"><span class="badge badge-danger">已驳回</span></c:when>
                            <c:otherwise><span class="badge badge-warning">待认证</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td><fmt:formatDate value="${u.create_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
