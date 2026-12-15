<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="发起共享目标 · 一起吧"/>
<c:set var="pageTheme" value="outing"/>
<c:set var="pageBg" value="goals"/>
<c:set var="activeNav" value="goals"/>
<%@ include file="common/header.jspf" %>

<div class="page page-narrow">
    <div class="section-head">
        <div>
            <h2>＋ 发起共享目标</h2>
            <div class="sub">设置一个人数上限，邀请伙伴一起坚持，每天只能打卡一次。</div>
        </div>
        <a class="btn btn-ghost btn-sm" href="${ctx}/goal/list">返回列表</a>
    </div>

    <div class="card">
        <form class="form-grid" method="post" action="${ctx}/goal/create">
            <div class="field">
                <label for="title">目标名称</label>
                <input class="input" id="title" name="title" maxlength="100" placeholder="例如：30 天早起挑战" required>
            </div>
            <div class="field">
                <label for="description">目标说明</label>
                <textarea class="input" id="description" name="description" maxlength="300" style="min-height:90px;"
                          placeholder="说清楚每天要做什么、怎样算完成"></textarea>
            </div>
            <div class="form-row">
                <div class="field">
                    <label for="maxMembers">人数上限（2-200）</label>
                    <input class="input" id="maxMembers" type="number" name="maxMembers" value="20" min="2" max="200" required>
                </div>
                <div class="field">
                    <label for="startDate">开始日期</label>
                    <input class="input" id="startDate" type="date" name="startDate" required>
                </div>
            </div>
            <div class="field">
                <label for="endDate">截止日期</label>
                <input class="input" id="endDate" type="date" name="endDate" required>
            </div>
            <div class="form-actions">
                <button class="btn btn-primary" type="submit">创建目标</button>
                <a class="btn btn-ghost" href="${ctx}/goal/list">取消</a>
            </div>
        </form>
    </div>
</div>

<script>
    (function () {
        function pad(n) { return (n < 10 ? '0' : '') + n; }
        function fmt(d) { return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()); }
        var now = new Date();
        document.getElementById('startDate').value = fmt(now);
        document.getElementById('endDate').value = fmt(new Date(now.getTime() + 29 * 24 * 3600 * 1000));
    })();
</script>

<%@ include file="common/foot.jspf" %>
