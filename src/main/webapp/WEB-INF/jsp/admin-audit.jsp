<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="审核中心 · 一起吧"/>
<c:set var="activeNav" value="admin"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="section-head">
        <div>
            <h2>🔎 审核中心</h2>
            <div class="sub">实名认证、自习室、动态与举报处理</div>
        </div>
        <a class="btn btn-ghost btn-sm" href="${ctx}/admin/dashboard">返回概览</a>
    </div>

    <!-- 实名认证 -->
    <h3 class="section-title">🪪 待审核实名认证 <span class="badge badge-warning">${fn:length(verifies)}</span></h3>
    <c:choose>
        <c:when test="${empty verifies}">
            <div class="card"><div class="empty" style="padding:22px;"><span class="emoji">✅</span>暂无待审核认证</div></div>
        </c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table class="data">
                    <thead><tr><th>ID</th><th>账号</th><th>昵称</th><th>真实姓名</th><th>学号</th><th>提交时间</th><th>操作</th></tr></thead>
                    <tbody>
                    <c:forEach var="v" items="${verifies}">
                        <tr>
                            <td class="num">${v.verify_id}</td>
                            <td>${v.username}</td>
                            <td><c:out value="${v.nickname}"/></td>
                            <td><c:out value="${v.real_name}"/></td>
                            <td class="num">${v.student_no}</td>
                            <td><fmt:formatDate value="${v.create_time}" pattern="MM-dd HH:mm"/></td>
                            <td>
                                <div class="flex gap-6">
                                    <form method="post" action="${ctx}/admin/audit/pass">
                                        <input type="hidden" name="kind" value="verify">
                                        <input type="hidden" name="id" value="${v.verify_id}">
                                        <button class="btn btn-secondary btn-sm" type="submit">通过</button>
                                    </form>
                                    <form method="post" action="${ctx}/admin/audit/reject" class="flex gap-6"
                                          data-confirm="确定驳回该认证申请吗？">
                                        <input type="hidden" name="kind" value="verify">
                                        <input type="hidden" name="id" value="${v.verify_id}">
                                        <input class="input btn-sm" name="reason" placeholder="驳回理由" required style="width:130px;padding:5px 8px;">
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

    <!-- 自习室 -->
    <h3 class="section-title">🪑 待审核自习室 <span class="badge badge-warning">${fn:length(pendingRooms)}</span></h3>
    <c:choose>
        <c:when test="${empty pendingRooms}">
            <div class="card"><div class="empty" style="padding:22px;"><span class="emoji">✅</span>暂无待审核自习室</div></div>
        </c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table class="data">
                    <thead><tr><th>ID</th><th>名称</th><th>类型</th><th>房主</th><th>人数上限</th><th>开始时间</th><th>操作</th></tr></thead>
                    <tbody>
                    <c:forEach var="r" items="${pendingRooms}">
                        <tr>
                            <td class="num">${r.room_id}</td>
                            <td><a class="link" href="${ctx}/room/detail?id=${r.room_id}"><c:out value="${r.title}"/></a></td>
                            <td>${r.room_type}</td>
                            <td><c:out value="${r.owner_name}"/></td>
                            <td class="num">${r.max_members}</td>
                            <td><fmt:formatDate value="${r.start_time}" pattern="MM-dd HH:mm"/></td>
                            <td>
                                <div class="flex gap-6">
                                    <form method="post" action="${ctx}/admin/audit/pass">
                                        <input type="hidden" name="kind" value="room">
                                        <input type="hidden" name="id" value="${r.room_id}">
                                        <button class="btn btn-secondary btn-sm" type="submit">通过</button>
                                    </form>
                                    <form method="post" action="${ctx}/admin/audit/reject" class="flex gap-6"
                                          data-confirm="确定驳回该房间吗？">
                                        <input type="hidden" name="kind" value="room">
                                        <input type="hidden" name="id" value="${r.room_id}">
                                        <input class="input btn-sm" name="reason" placeholder="驳回理由" required style="width:130px;padding:5px 8px;">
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

    <!-- 发现动态 -->
    <h3 class="section-title">🖼️ 待审核动态 <span class="badge badge-warning">${fn:length(pendingPosts)}</span></h3>
    <c:choose>
        <c:when test="${empty pendingPosts}">
            <div class="card"><div class="empty" style="padding:22px;"><span class="emoji">✅</span>暂无待审核动态</div></div>
        </c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table class="data">
                    <thead><tr><th>ID</th><th>作者</th><th>正文节选</th><th>媒体</th><th>提交时间</th><th>操作</th></tr></thead>
                    <tbody>
                    <c:forEach var="p" items="${pendingPosts}">
                        <tr>
                            <td class="num">${p.post_id}</td>
                            <td><c:out value="${p.author_name}"/></td>
                            <td style="max-width:340px;overflow:hidden;text-overflow:ellipsis;"><c:out value="${fn:substring(p.content_text, 0, 50)}"/></td>
                            <td>${empty p.media_type ? '—' : p.media_type}</td>
                            <td><fmt:formatDate value="${p.create_time}" pattern="MM-dd HH:mm"/></td>
                            <td>
                                <div class="flex gap-6">
                                    <form method="post" action="${ctx}/admin/audit/pass">
                                        <input type="hidden" name="kind" value="post">
                                        <input type="hidden" name="id" value="${p.post_id}">
                                        <button class="btn btn-secondary btn-sm" type="submit">通过</button>
                                    </form>
                                    <form method="post" action="${ctx}/admin/audit/reject" class="flex gap-6"
                                          data-confirm="确定驳回该动态吗？">
                                        <input type="hidden" name="kind" value="post">
                                        <input type="hidden" name="id" value="${p.post_id}">
                                        <input class="input btn-sm" name="reason" placeholder="驳回理由" required style="width:130px;padding:5px 8px;">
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

    <!-- 举报 -->
    <h3 class="section-title">🚩 举报处理 <span class="badge badge-danger">${fn:length(reports)}</span></h3>
    <c:choose>
        <c:when test="${empty reports}">
            <div class="card"><div class="empty" style="padding:22px;"><span class="emoji">✅</span>暂无举报记录</div></div>
        </c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table class="data">
                    <thead><tr><th>ID</th><th>举报人</th><th>对象类型</th><th>对象ID</th><th>原因</th><th>状态</th><th>时间</th><th>操作</th></tr></thead>
                    <tbody>
                    <c:forEach var="rp" items="${reports}">
                        <tr>
                            <td class="num">${rp.report_id}</td>
                            <td><c:out value="${rp.reporter_name}"/></td>
                            <td>${rp.target_type}</td>
                            <td class="num">${rp.target_id}</td>
                            <td style="max-width:260px;white-space:normal;"><c:out value="${rp.reason}"/></td>
                            <td>
                                <span class="badge ${rp.status == 'PENDING' ? 'badge-warning' : (rp.status == 'RESOLVED' ? 'badge-secondary' : 'badge-muted')}">
                                    ${rp.status == 'PENDING' ? '待处理' : (rp.status == 'RESOLVED' ? '已处理' : '已驳回')}
                                </span>
                            </td>
                            <td><fmt:formatDate value="${rp.create_time}" pattern="MM-dd HH:mm"/></td>
                            <td>
                                <c:if test="${rp.status == 'PENDING'}">
                                    <div class="flex gap-6">
                                        <form method="post" action="${ctx}/admin/report/handle">
                                            <input type="hidden" name="id" value="${rp.report_id}">
                                            <input type="hidden" name="status" value="RESOLVED">
                                            <button class="btn btn-secondary btn-sm" type="submit">已处理</button>
                                        </form>
                                        <form method="post" action="${ctx}/admin/report/handle">
                                            <input type="hidden" name="id" value="${rp.report_id}">
                                            <input type="hidden" name="status" value="REJECTED">
                                            <button class="btn btn-ghost btn-sm" type="submit">驳回举报</button>
                                        </form>
                                        <c:if test="${rp.target_type == 'ROOM'}">
                                            <form method="post" action="${ctx}/admin/report/ban" class="flex gap-6"
                                                  data-confirm="确定封禁该房间吗？封禁后所有人无法进入。">
                                                <input type="hidden" name="id" value="${rp.report_id}">
                                                <input type="hidden" name="roomId" value="${rp.target_id}">
                                                <input class="input btn-sm" name="reason" placeholder="封禁理由" required style="width:130px;padding:5px 8px;">
                                                <button class="btn btn-danger btn-sm" type="submit">封禁房间</button>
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

<%@ include file="common/foot.jspf" %>
