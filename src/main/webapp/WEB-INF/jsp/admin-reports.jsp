<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="举报管理"/>
<c:set var="adminPageSub" value="处理用户举报与违规内容"/>
<c:set var="activeAdmin" value="reports"/>
<%@ include file="common/admin-header.jspf" %>

<div class="admin-grid-3 report-stats">
    <a class="admin-metric ${empty filterType ? 'active' : ''}" href="${ctx}/admin/reports"><small>全部</small><b class="num">${reportStats.total}</b></a>
    <a class="admin-metric ${filterType == 'ROOM' ? 'active' : ''}" href="${ctx}/admin/reports?type=ROOM"><small>房间</small><b class="num">${reportStats.room}</b></a>
    <a class="admin-metric ${filterType == 'POST' ? 'active' : ''}" href="${ctx}/admin/reports?type=POST"><small>动态</small><b class="num">${reportStats.post}</b></a>
    <a class="admin-metric ${filterType == 'COMMENT' ? 'active' : ''}" href="${ctx}/admin/reports?type=COMMENT"><small>评论</small><b class="num">${reportStats.comment}</b></a>
</div>

<div class="admin-toolbar">
    <div class="sub">当前显示 ${fn:length(reports)} 条记录</div>
    <form method="get" action="${ctx}/admin/reports" class="admin-filter-form">
        <c:if test="${not empty filterType}"><input type="hidden" name="type" value="${filterType}"></c:if>
        <select class="input" name="status">
            <option value="">全部状态</option>
            <option value="PENDING" ${filterStatus == 'PENDING' ? 'selected' : ''}>待处理</option>
            <option value="PROCESSING" ${filterStatus == 'PROCESSING' ? 'selected' : ''}>处理中</option>
            <option value="RESOLVED" ${filterStatus == 'RESOLVED' ? 'selected' : ''}>已处理</option>
            <option value="REJECTED" ${filterStatus == 'REJECTED' ? 'selected' : ''}>不成立</option>
            <option value="CLOSED" ${filterStatus == 'CLOSED' ? 'selected' : ''}>已关闭</option>
        </select>
        <button class="btn btn-secondary btn-sm" type="submit">筛选</button>
    </form>
</div>

<c:choose>
    <c:when test="${empty reports}"><div class="card admin-empty">暂无举报记录</div></c:when>
    <c:otherwise>
        <div class="report-list">
            <c:forEach var="rp" items="${reports}">
                <article class="card report-card">
                    <div class="report-card-head">
                        <div class="report-card-labels">
                            <strong class="report-category"><c:out value="${empty rp.category ? '其他' : rp.category}"/></strong>
                            <span class="badge badge-muted">
                                <c:choose>
                                    <c:when test="${rp.target_type == 'COMMENT'}">评论</c:when>
                                    <c:when test="${rp.target_type == 'POST'}">动态</c:when>
                                    <c:when test="${rp.target_type == 'ROOM'}">房间</c:when>
                                    <c:otherwise>用户</c:otherwise>
                                </c:choose>
                            </span>
                            <span class="badge ${rp.status == 'PENDING' || rp.status == 'PROCESSING' ? 'badge-warning' : (rp.status == 'RESOLVED' ? 'badge-secondary' : 'badge-muted')}">
                                <c:choose>
                                    <c:when test="${rp.status == 'PENDING'}">待处理</c:when>
                                    <c:when test="${rp.status == 'PROCESSING'}">处理中</c:when>
                                    <c:when test="${rp.status == 'RESOLVED'}">已处理</c:when>
                                    <c:when test="${rp.status == 'REJECTED'}">不成立</c:when>
                                    <c:otherwise>已关闭</c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                        <div class="report-meta">
                            <fmt:formatDate value="${rp.create_time}" pattern="yyyy-MM-dd HH:mm:ss"/>
                            <span> · 举报人 <a class="link" href="${ctx}/space?userId=${rp.reporter_id}" target="_blank" rel="noopener"><c:out value="${rp.reporter_name}"/></a></span>
                        </div>
                    </div>

                    <div class="report-target">
                        <span>目标：</span>
                        <c:choose>
                            <c:when test="${rp.target_type == 'COMMENT' && not empty rp.comment_post_id}">
                                <a class="link" href="${ctx}/discover?action=detail&id=${rp.comment_post_id}#comment-${rp.target_id}" target="_blank" rel="noopener"><c:out value="${empty rp.post_title ? '查看评论所属动态' : rp.post_title}"/></a>
                            </c:when>
                            <c:when test="${rp.target_type == 'POST' && not empty rp.post_title}">
                                <a class="link" href="${ctx}/discover?action=detail&id=${rp.target_id}" target="_blank" rel="noopener"><c:out value="${rp.post_title}"/></a>
                            </c:when>
                            <c:when test="${rp.target_type == 'ROOM' && not empty rp.room_title}">
                                <a class="link" href="${ctx}/room/detail?id=${rp.target_id}" target="_blank" rel="noopener"><c:out value="${rp.room_title}"/></a>
                            </c:when>
                            <c:when test="${rp.target_type == 'USER' && not empty rp.target_user_name}">
                                <a class="link" href="${ctx}/space?userId=${rp.target_id}" target="_blank" rel="noopener"><c:out value="${rp.target_user_name}"/></a>
                            </c:when>
                            <c:otherwise><span class="muted">#${rp.target_id} · 内容已删除或不可访问</span></c:otherwise>
                        </c:choose>
                    </div>

                    <div class="report-content">
                        <c:choose>
                            <c:when test="${rp.target_type == 'ROOM'}">房间简介：<c:out value="${empty rp.room_description ? '暂无简介' : rp.room_description}"/></c:when>
                            <c:when test="${rp.target_type == 'POST'}">动态标题：<c:out value="${empty rp.post_title ? '动态已删除或不可访问' : rp.post_title}"/></c:when>
                            <c:when test="${rp.target_type == 'COMMENT'}">评论内容：<c:out value="${empty rp.comment_content ? '评论已删除或不可访问' : rp.comment_content}"/></c:when>
                            <c:otherwise>用户昵称：<c:out value="${empty rp.target_user_name ? '用户不存在或已注销' : rp.target_user_name}"/></c:otherwise>
                        </c:choose>
                    </div>

                    <div class="report-reason"><strong>理由：</strong><c:out value="${rp.reason}"/></div>

                    <c:if test="${not empty rp.handle_time}">
                        <div class="report-result muted small">
                            处理人 <c:out value="${empty rp.handler_name ? '系统' : rp.handler_name}"/>
                            · <fmt:formatDate value="${rp.handle_time}" pattern="yyyy-MM-dd HH:mm:ss"/>
                            · 意见：<c:out value="${empty rp.handle_note ? '—' : rp.handle_note}"/>
                        </div>
                    </c:if>

                    <c:if test="${rp.status == 'PENDING' || rp.status == 'PROCESSING'}">
                        <form method="post" action="${ctx}/admin/report/handle" class="report-handle-form" data-confirm="确定提交该处理结果吗？成立后将删除动态/评论或封禁房间。">
                            <input type="hidden" name="id" value="${rp.report_id}">
                            <select class="input" name="status" aria-label="处理结果">
                                <option value="RESOLVED">成立（删除内容）</option>
                                <option value="REJECTED">不成立（保留内容）</option>
                                <option value="PROCESSING" ${rp.status == 'PROCESSING' ? 'selected' : ''}>标记处理中</option>
                                <option value="CLOSED">关闭</option>
                            </select>
                            <input class="input" name="note" value="${fn:escapeXml(rp.handle_note)}" placeholder="处理意见" maxlength="500">
                            <button class="btn btn-primary" type="submit">提交处理</button>
                        </form>
                    </c:if>
                </article>
            </c:forEach>
        </div>
    </c:otherwise>
</c:choose>

<%@ include file="common/admin-foot.jspf" %>
