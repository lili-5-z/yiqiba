<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="敏感词库"/>
<c:set var="adminPageSub" value="维护内容安全过滤规则"/>
<c:set var="activeAdmin" value="sensitive"/>
<%@ include file="common/admin-header.jspf" %>

<c:set var="editing" value="${not empty editWord}"/>
<div class="sensitive-page">
    <div class="admin-stats sensitive-stats">
        <div class="admin-stat"><b class="num">${stats.total}</b><span>全部敏感词</span></div>
        <div class="admin-stat"><b class="num">${stats.high}</b><span>高危（禁止发布）</span></div>
        <div class="admin-stat"><b class="num">${stats.medium}</b><span>中危（自动打码）</span></div>
        <div class="admin-stat"><b class="num">${stats.low}</b><span>低危（进入待审）</span></div>
    </div>

    <div class="sensitive-layout">
        <section class="card sensitive-add-card" id="sensitive-editor">
            <div class="card-title">
                <h3>${editing ? '编辑敏感词' : '新增敏感词'}</h3>
                <a class="link" href="${ctx}/admin/content">前往内容审核</a>
            </div>
            <form class="sensitive-add-form" method="post" action="${ctx}/admin/sensitive/${editing ? 'update' : 'add'}">
                <c:if test="${editing}"><input type="hidden" name="id" value="${editWord.wordId}"></c:if>
                <div class="field">
                    <label for="sensitive-word">敏感词</label>
                    <input class="input" id="sensitive-word" type="text" name="word" maxlength="50" value="${fn:escapeXml(editWord.word)}" placeholder="例如：代开发票" required>
                </div>
                <div class="field">
                    <label for="sensitive-level">等级</label>
                    <select class="input" id="sensitive-level" name="level">
                        <option value="LOW" ${editWord.level == 'LOW' ? 'selected' : ''}>低危（进入待审）</option>
                        <option value="MEDIUM" ${editWord.level == 'MEDIUM' ? 'selected' : ''}>中危（自动打码）</option>
                        <option value="HIGH" ${editWord.level == 'HIGH' ? 'selected' : ''}>高危（禁止发布）</option>
                    </select>
                </div>
                <div class="field">
                    <label for="sensitive-category">分类（可选）</label>
                    <input class="input" id="sensitive-category" type="text" name="category" maxlength="20" value="${fn:escapeXml(editWord.category)}" placeholder="例如：illegal">
                </div>
                <button class="btn btn-primary btn-block" type="submit">${editing ? '保存修改' : '保存词条'}</button>
                <c:if test="${editing}"><a class="btn btn-ghost btn-block" href="${ctx}/admin/sensitive">取消编辑</a></c:if>
            </form>
            <p class="hint">保存后词库自动更新。低危命中进入待审，中危自动打码，高危直接拦截。</p>
        </section>

        <section class="card sensitive-list-card">
            <div class="sensitive-list-head">
                <div><h3>词条列表</h3><div class="sub">当前显示 ${fn:length(words)} 条</div></div>
                <form class="sensitive-filter" method="get" action="${ctx}/admin/sensitive">
                    <select class="input" name="level" aria-label="敏感词等级">
                        <option value="">全部等级</option>
                        <option value="HIGH" ${filterLevel == 'HIGH' ? 'selected' : ''}>高危</option>
                        <option value="MEDIUM" ${filterLevel == 'MEDIUM' ? 'selected' : ''}>中危</option>
                        <option value="LOW" ${filterLevel == 'LOW' ? 'selected' : ''}>低危</option>
                    </select>
                    <input class="input" type="text" name="keyword" value="${fn:escapeXml(filterKeyword)}" placeholder="搜索敏感词" aria-label="搜索敏感词">
                    <button class="btn btn-secondary btn-sm" type="submit">查询</button>
                </form>
            </div>
            <div class="sensitive-list-scroll">
                <table class="data">
                    <thead><tr><th>词条</th><th>等级</th><th>分类</th><th>操作</th></tr></thead>
                    <tbody>
                    <c:choose>
                        <c:when test="${empty words}">
                            <tr><td colspan="4"><div class="admin-empty">没有匹配的敏感词</div></td></tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="w" items="${words}">
                                <tr>
                                    <td><c:out value="${w.word}"/></td>
                                    <td><span class="badge ${w.level == 'HIGH' ? 'badge-danger' : (w.level == 'MEDIUM' ? 'badge-warning' : 'badge-muted')}">${w.level == 'HIGH' ? '高危' : (w.level == 'MEDIUM' ? '中危' : '低危')}</span></td>
                                    <td><c:out value="${empty w.category ? '—' : w.category}"/></td>
                                    <td>
                                        <div class="admin-actions">
                                            <a class="btn btn-ghost btn-sm" href="${ctx}/admin/sensitive?edit=${w.wordId}#sensitive-editor">编辑</a>
                                            <form method="post" action="${ctx}/admin/sensitive/delete" data-confirm="确定删除该敏感词？">
                                                <input type="hidden" name="id" value="${w.wordId}">
                                                <button class="btn btn-danger btn-sm" type="submit">删除</button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                    </tbody>
                </table>
            </div>
        </section>
    </div>
</div>

<%@ include file="common/admin-foot.jspf" %>
