<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="敏感词库"/>
<c:set var="adminPageSub" value="维护内容安全过滤规则"/>
<c:set var="activeAdmin" value="sensitive"/>
<%@ include file="common/admin-header.jspf" %>

<div class="page">
    <div class="section-head">
        <div>
            <h2>🛡️ 敏感词库</h2>
            <div class="sub">低危命中进入待审、中危自动打码、高危直接拦截</div>
        </div>
        <div class="flex gap-10 wrap">
            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/audit">前往审核</a>
            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/dashboard">返回概览</a>
        </div>
    </div>

    <div class="admin-stats">
        <div class="admin-stat">
            <span class="emoji">📚</span>
            <b class="num">${stats.total}</b>
            <span>全部敏感词</span>
        </div>
        <div class="admin-stat">
            <span class="emoji">🚫</span>
            <b class="num">${stats.high}</b>
            <span>高危（禁止发布）</span>
        </div>
        <div class="admin-stat">
            <span class="emoji">🟡</span>
            <b class="num">${stats.medium}</b>
            <span>中危（自动打码）</span>
        </div>
        <div class="admin-stat">
            <span class="emoji">⚪</span>
            <b class="num">${stats.low}</b>
            <span>低危（进入待审）</span>
        </div>
    </div>

    <div class="card">
        <div class="flex gap-10 wrap" style="align-items:center;">
            <form class="toolbar-form" method="get" action="${ctx}/admin/sensitive">
                <select class="input" name="level" style="width:150px;">
                    <option value="">全部等级</option>
                    <option value="HIGH" ${filterLevel == 'HIGH' ? 'selected' : ''}>高危</option>
                    <option value="MEDIUM" ${filterLevel == 'MEDIUM' ? 'selected' : ''}>中危</option>
                    <option value="LOW" ${filterLevel == 'LOW' ? 'selected' : ''}>低危</option>
                </select>
                <input class="input" type="text" name="keyword" value="${fn:escapeXml(filterKeyword)}"
                       placeholder="搜索敏感词" style="max-width:220px;">
                <button class="btn btn-secondary btn-sm" type="submit">查询</button>
            </form>
            <form method="post" action="${ctx}/admin/sensitive/reload">
                <button class="btn btn-ghost btn-sm" type="submit">重新加载词库</button>
            </form>
        </div>
    </div>

    <div class="card">
        <h3 class="section-title" style="margin-top:0;">＋ 新增敏感词</h3>
        <form class="toolbar-form" method="post" action="${ctx}/admin/sensitive/add">
            <input class="input" type="text" name="word" maxlength="50" placeholder="敏感词" required style="max-width:220px;">
            <select class="input" name="level" style="width:150px;">
                <option value="LOW">低危（待审）</option>
                <option value="MEDIUM">中危（打码）</option>
                <option value="HIGH">高危（拦截）</option>
            </select>
            <input class="input" type="text" name="category" maxlength="20" placeholder="分类（可选）" style="max-width:180px;">
            <button class="btn btn-primary btn-sm" type="submit">添加</button>
        </form>
    </div>

    <div class="table-wrap">
        <table class="data">
            <thead><tr><th>ID</th><th>敏感词</th><th>等级</th><th>分类</th><th>创建时间</th><th>操作</th></tr></thead>
            <tbody>
            <c:choose>
                <c:when test="${empty words}">
                    <tr><td colspan="6"><div class="empty" style="padding:22px;"><span class="emoji">🔍</span>没有匹配的敏感词</div></td></tr>
                </c:when>
                <c:otherwise>
                    <c:forEach var="w" items="${words}">
                        <tr>
                            <td class="num">${w.wordId}</td>
                            <td><c:out value="${w.word}"/></td>
                            <td>
                                <span class="badge ${w.level == 'HIGH' ? 'badge-danger' : (w.level == 'MEDIUM' ? 'badge-warning' : 'badge-muted')}">
                                    ${w.level == 'HIGH' ? '高危' : (w.level == 'MEDIUM' ? '中危' : '低危')}
                                </span>
                            </td>
                            <td><c:out value="${empty w.category ? '—' : w.category}"/></td>
                            <td><fmt:formatDate value="${w.createTime}" pattern="MM-dd HH:mm"/></td>
                            <td>
                                <form method="post" action="${ctx}/admin/sensitive/delete" data-confirm="确定删除该敏感词？">
                                    <input type="hidden" name="id" value="${w.wordId}">
                                    <button class="btn btn-danger btn-sm" type="submit">删除</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
            </tbody>
        </table>
    </div>
</div>

<%@ include file="common/admin-foot.jspf" %>
