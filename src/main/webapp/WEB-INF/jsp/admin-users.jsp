<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="用户管理"/>
<c:set var="adminPageSub" value="查询用户、管理状态与账号安全"/>
<c:set var="activeAdmin" value="users"/>
<%@ include file="common/admin-header.jspf" %>

<div class="card" style="margin-bottom:16px;">
    <form method="get" action="${ctx}/admin/users" class="admin-filter-form admin-user-filter">
        <span class="badge badge-muted" style="flex:none;">共 ${total} 个账号</span>
        <input class="input" name="keyword" value="${fn:escapeXml(filterKeyword)}" placeholder="账号 / 昵称 / 邮箱">
        <select class="input" name="role" aria-label="用户角色">
            <option value="">全部角色</option>
            <option value="USER" ${filterRole == 'USER' ? 'selected' : ''}>普通用户</option>
            <option value="AUDITOR" ${filterRole == 'AUDITOR' ? 'selected' : ''}>审核员</option>
            <option value="ADMIN" ${filterRole == 'ADMIN' ? 'selected' : ''}>管理员</option>
        </select>
        <select class="input" name="status" aria-label="用户状态">
            <option value="">全部状态</option>
            <option value="ENABLED" ${filterStatus == 'ENABLED' ? 'selected' : ''}>正常</option>
            <option value="DISABLED" ${filterStatus == 'DISABLED' ? 'selected' : ''}>已禁用</option>
        </select>
        <button class="btn btn-secondary btn-sm">筛选</button>
        <a class="btn btn-primary btn-sm" href="${ctx}/admin/export">导出用户 CSV</a>
    </form>
</div>

<div class="card">
    <div class="table-wrap">
        <table class="data">
            <thead><tr><th>ID</th><th>账号</th><th>昵称</th><th>邮箱</th><th>角色</th><th>状态</th><th>注册时间</th><th>最后登录</th><th>操作</th></tr></thead>
            <tbody>
            <c:choose>
                <c:when test="${empty users}"><tr><td colspan="9" class="admin-empty">没有匹配的用户</td></tr></c:when>
                <c:otherwise>
                    <c:forEach var="u" items="${users}">
                        <tr>
                            <td class="num">${u.user_id}</td>
                            <td>${u.username}</td>
                            <td><c:out value="${u.nickname}"/></td>
                            <td><c:out value="${empty u.email ? '—' : u.email}"/></td>
                            <td><span class="badge ${u.role == 'ADMIN' ? 'badge-danger' : (u.role == 'AUDITOR' ? 'badge-warning' : 'badge-muted')}">${u.role == 'ADMIN' ? '管理员' : (u.role == 'AUDITOR' ? '审核员' : '普通用户')}</span></td>
                            <td><span class="admin-status"><i class="admin-status-dot ${u.status == 'ENABLED' ? 'on' : 'off'}"></i>${u.status == 'ENABLED' ? '正常' : '已禁用'}</span></td>
                            <td><fmt:formatDate value="${u.create_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td><c:choose><c:when test="${not empty u.last_login}"><fmt:formatDate value="${u.last_login}" pattern="yyyy-MM-dd HH:mm"/></c:when><c:otherwise>—</c:otherwise></c:choose></td>
                            <td>
                                <c:if test="${u.user_id != sessionScope.loginUser.userId}">
                                    <div class="admin-actions">
                                        <form method="post" action="${ctx}/admin/user/role" class="flex gap-6">
                                            <input type="hidden" name="id" value="${u.user_id}">
                                            <select class="input btn-sm" name="role" style="width:96px;padding:5px 8px;">
                                                <option value="USER" ${u.role == 'USER' ? 'selected' : ''}>普通用户</option>
                                                <option value="AUDITOR" ${u.role == 'AUDITOR' ? 'selected' : ''}>审核员</option>
                                                <option value="ADMIN" ${u.role == 'ADMIN' ? 'selected' : ''}>管理员</option>
                                            </select>
                                            <button class="btn btn-ghost btn-sm">改角色</button>
                                        </form>
                                        <form method="post" action="${ctx}/admin/user/status">
                                            <input type="hidden" name="id" value="${u.user_id}">
                                            <input type="hidden" name="status" value="${u.status == 'ENABLED' ? 'DISABLED' : 'ENABLED'}">
                                            <button class="btn ${u.status == 'ENABLED' ? 'btn-ghost' : 'btn-secondary'} btn-sm">${u.status == 'ENABLED' ? '禁用' : '启用'}</button>
                                        </form>
                                        <form method="post" action="${ctx}/admin/user/reset-password" data-confirm="确定将该用户密码重置为 123456 吗？">
                                            <input type="hidden" name="id" value="${u.user_id}"><button class="btn btn-ghost btn-sm">重置密码</button>
                                        </form>
                                        <form method="post" action="${ctx}/admin/user/delete" data-confirm="确定物理删除该账号吗？动态和评论会保留，私人数据会清理。">
                                            <input type="hidden" name="id" value="${u.user_id}"><button class="btn btn-danger btn-sm">删除</button>
                                        </form>
                                    </div>
                                </c:if>
                                <c:if test="${u.user_id == sessionScope.loginUser.userId}"><span class="muted">当前账号</span></c:if>
                            </td>
                        </tr>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
            </tbody>
        </table>
    </div>
    <div class="admin-pagination">
        <c:if test="${page > 1}"><a class="btn btn-ghost btn-sm" href="${ctx}/admin/users?page=${page - 1}&keyword=${fn:escapeXml(filterKeyword)}&role=${filterRole}&status=${filterStatus}">上一页</a></c:if>
        <span class="muted">第 ${page} / ${pages} 页</span>
        <c:if test="${page < pages}"><a class="btn btn-ghost btn-sm" href="${ctx}/admin/users?page=${page + 1}&keyword=${fn:escapeXml(filterKeyword)}&role=${filterRole}&status=${filterStatus}">下一页</a></c:if>
    </div>
</div>

<%@ include file="common/admin-foot.jspf" %>
