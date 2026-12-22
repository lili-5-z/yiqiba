<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="公告管理"/>
<c:set var="adminPageSub" value="发布与维护全体公告"/>
<c:set var="activeAdmin" value="notices"/>
<%@ include file="common/admin-header.jspf" %>

<div class="admin-grid-2 admin-notice-grid">
    <div class="card">
        <h3 class="section-title" style="margin-top:0;">发布新公告</h3>
        <form method="post" action="${ctx}/admin/notices/publish" class="form-grid">
            <div class="field"><label for="notice-title">标题</label><input class="input" id="notice-title" name="title" maxlength="100" required placeholder="请输入公告标题"></div>
            <div class="field"><label for="notice-content">内容</label><textarea class="input" id="notice-content" name="content" maxlength="500" rows="6" required placeholder="所有用户都能在消息中心看到"></textarea></div>
            <div class="field"><label for="notice-level">级别</label><select class="input" id="notice-level" name="level"><option value="INFO">通知</option><option value="WARNING">重要</option><option value="URGENT">紧急</option></select></div>
            <button class="btn btn-primary btn-block" type="submit">发布公告</button>
        </form>
    </div>

    <div class="card">
        <div class="card-title">
            <h3>公告列表</h3>
            <span class="badge badge-muted">共 ${fn:length(notices)} 条</span>
        </div>
        <c:choose>
            <c:when test="${empty notices}"><div class="admin-empty">暂无公告</div></c:when>
            <c:otherwise>
                <div class="notice-card-list"><c:forEach var="n" items="${notices}">
                    <article class="notice-card">
                        <div class="notice-card-head">
                            <h3><span class="notice-k">标题：</span><c:out value="${empty n.title ? '平台公告' : n.title}"/></h3>
                            <form method="post" action="${ctx}/admin/notices/delete" data-confirm="确定删除这条公告吗？">
                                <input type="hidden" name="id" value="${n.notice_id}">
                                <span class="notice-k">操作：</span><button class="btn btn-danger btn-sm">删除</button>
                            </form>
                        </div>
                        <div class="notice-card-meta">
                            <span><span class="notice-k">级别：</span><span class="badge ${n.level == 'URGENT' ? 'badge-danger' : (n.level == 'WARNING' ? 'badge-warning' : 'badge-muted')}">${n.level == 'URGENT' ? '紧急' : (n.level == 'WARNING' ? '重要' : '通知')}</span></span>
                            <span><span class="notice-k">发布时间：</span><fmt:formatDate value="${n.create_time}" pattern="yyyy-MM-dd HH:mm"/></span>
                        </div>
                        <p class="notice-card-body"><span class="notice-k">内容：</span><c:out value="${n.content}"/></p>
                    </article>
                </c:forEach></div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<%@ include file="common/admin-foot.jspf" %>
