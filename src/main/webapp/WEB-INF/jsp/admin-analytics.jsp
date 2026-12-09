<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="数据分析"/>
<c:set var="adminPageSub" value="新增、活跃与专注趋势"/>
<c:set var="activeAdmin" value="analytics"/>
<%@ include file="common/admin-header.jspf" %>

<div class="admin-toolbar">
    <div><h2 style="margin:0;">平台数据分析</h2><div class="sub">按自然日统计，数据来自业务表实时聚合</div></div>
    <div class="admin-actions">
        <a class="btn ${analytics.days == 7 ? 'btn-primary' : 'btn-ghost'} btn-sm" href="${ctx}/admin/analytics?days=7">近 7 天</a>
        <a class="btn ${analytics.days == 30 ? 'btn-primary' : 'btn-ghost'} btn-sm" href="${ctx}/admin/analytics?days=30">近 30 天</a>
    </div>
</div>

<div class="admin-grid-3">
    <div class="admin-metric"><small>近 ${analytics.days} 天活跃用户</small><b class="num">${analytics.activeUsers}</b></div>
    <div class="admin-metric"><small>累计专注时长</small><b class="num">${analytics.focusMinutes}</b><span class="delta">分钟</span></div>
    <div class="admin-metric"><small>当前统计范围</small><b class="num">${analytics.days}</b><span class="delta">天</span></div>
</div>

<div class="admin-grid-2">
    <div class="admin-chart-card"><h3>新增用户</h3><p>注册时间落在统计区间内的用户数</p><div class="admin-chart" id="chartUsers"></div></div>
    <div class="admin-chart-card"><h3>新增房间</h3><p>每日创建的房间数量</p><div class="admin-chart" id="chartRooms"></div></div>
    <div class="admin-chart-card"><h3>新增动态</h3><p>每日发布的动态数量</p><div class="admin-chart" id="chartPosts"></div></div>
    <div class="admin-chart-card"><h3>专注时长</h3><p>每日已完成专注的分钟合计</p><div class="admin-chart" id="chartFocus"></div></div>
</div>

<script>
(function () {
    var series = {
        users: [<c:forEach var="x" items="${analytics.userSeries}" varStatus="s">{day:'${x.day}',value:${x.count}}${s.last ? '' : ','}</c:forEach>],
        rooms: [<c:forEach var="x" items="${analytics.roomSeries}" varStatus="s">{day:'${x.day}',value:${x.count}}${s.last ? '' : ','}</c:forEach>],
        posts: [<c:forEach var="x" items="${analytics.postSeries}" varStatus="s">{day:'${x.day}',value:${x.count}}${s.last ? '' : ','}</c:forEach>],
        focus: [<c:forEach var="x" items="${analytics.focusSeries}" varStatus="s">{day:'${x.day}',value:${x.count}}${s.last ? '' : ','}</c:forEach>]
    };
    function render(id, data, color) {
        var box = document.getElementById(id);
        if (!box) { return; }
        if (!data.length) { box.innerHTML = '<div class="admin-empty">该时间段暂无数据</div>'; return; }
        var max = Math.max.apply(null, data.map(function (x) { return Number(x.value); }).concat([1]));
        box.innerHTML = '<div style="display:flex;align-items:flex-end;gap:8px;height:210px;padding-top:10px;">' + data.map(function (x) {
            var h = Math.max(3, Math.round(Number(x.value) / max * 175));
            return '<div style="flex:1;min-width:18px;display:flex;flex-direction:column;align-items:center;justify-content:flex-end;height:100%;">' +
                '<small class="num" style="margin-bottom:5px;">' + Number(x.value) + '</small>' +
                '<div style="width:100%;max-width:42px;height:' + h + 'px;background:' + color + ';border-radius:7px 7px 3px 3px;opacity:.85;"></div>' +
                '<small class="muted" style="margin-top:7px;transform:rotate(-35deg);white-space:nowrap;">' + String(x.day).slice(5) + '</small></div>';
        }).join('') + '</div>';
    }
    render('chartUsers', series.users, 'var(--primary)');
    render('chartRooms', series.rooms, 'var(--accent)');
    render('chartPosts', series.posts, 'var(--secondary)');
    render('chartFocus', series.focus, 'var(--warning)');
})();
</script>

<%@ include file="common/admin-foot.jspf" %>
