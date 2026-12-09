<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="内容审核"/>
<c:set var="adminPageSub" value="审核用户发布的发现动态"/>
<c:set var="activeAdmin" value="content"/>
<%@ include file="common/admin-header.jspf" %>

<div class="section-head">
    <div><h2>待审核动态</h2><div class="sub">共 ${fn:length(posts)} 条动态等待处理</div></div>
    <a class="btn btn-ghost btn-sm" href="${ctx}/discover" target="_blank">查看前台发现页</a>
</div>

<div class="card">
    <c:choose>
        <c:when test="${empty posts}">
            <div class="admin-empty"><span class="emoji">✅</span><p>暂无待审核动态</p></div>
        </c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table class="data">
                    <thead><tr><th>ID</th><th>作者</th><th>正文</th><th>媒体</th><th>提交时间</th><th>操作</th></tr></thead>
                    <tbody>
                    <c:forEach var="p" items="${posts}">
                        <tr>
                            <td class="num">${p.post_id}</td>
                            <td><c:out value="${p.author_name}"/></td>
                            <td style="max-width:420px;white-space:normal;"><c:out value="${fn:substring(p.content_text, 0, 120)}"/></td>
                            <td>${empty p.media_type ? '—' : p.media_type}</td>
                            <td><fmt:formatDate value="${p.create_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td>
                                <div class="admin-actions">
                                    <form method="post" action="${ctx}/admin/content/pass">
                                        <input type="hidden" name="id" value="${p.post_id}">
                                        <button class="btn btn-secondary btn-sm" type="submit">通过</button>
                                    </form>
                                    <form method="post" action="${ctx}/admin/content/reject" class="flex gap-6" data-confirm="确定驳回这条动态吗？">
                                        <input type="hidden" name="id" value="${p.post_id}">
                                        <input class="input btn-sm" name="reason" placeholder="驳回理由" required style="width:140px;padding:5px 8px;">
                                        <button class="btn btn-danger btn-sm" type="submit">驳回</button>
                                    </form>
                                </div>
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
