<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="adminPageTitle" value="数据分析"/>
<c:set var="adminPageSub" value="观察平台增长、专注趋势与房间结构"/>
<c:set var="activeAdmin" value="analytics"/>
<%@ include file="common/admin-header.jspf" %>

<div class="admin-toolbar analytics-toolbar">
    <div><strong>运营趋势</strong><div class="sub">按自然日统计，包含今天；暂无数据的日期按 0 计</div></div>
    <div class="range-switch" aria-label="统计时间范围">
        <a class="${analytics.days == 7 ? 'active' : ''}" href="${ctx}/admin/analytics?days=7">近 7 天</a>
        <a class="${analytics.days == 30 ? 'active' : ''}" href="${ctx}/admin/analytics?days=30">近 30 天</a>
    </div>
</div>

<div class="analytics-kpis">
    <div class="analytics-kpi"><span>活跃用户</span><strong class="num">${analytics.activeUsers}</strong><small>近 ${analytics.days} 天有登录</small></div>
    <div class="analytics-kpi"><span>新增用户</span><strong class="num">${analytics.newUsers}</strong><small>区间内注册</small></div>
    <div class="analytics-kpi"><span>新增房间</span><strong class="num">${analytics.newRooms}</strong><small>区间内创建</small></div>
    <div class="analytics-kpi"><span>新增动态</span><strong class="num">${analytics.newPosts}</strong><small>区间内发布</small></div>
    <div class="analytics-kpi"><span>专注时长</span><strong class="num">${analytics.focusMinutes}</strong><small>分钟 · 区间内合计</small></div>
</div>

<section class="card analytics-chart-card growth-panel">
    <div class="analytics-chart-head">
        <div><span class="section-kicker">GROWTH</span><h3>平台增长趋势</h3><p>在同一天线中对比新增用户、房间与动态，观察内容生态变化。</p></div>
        <div class="chart-legend"><span><i style="background:var(--secondary)"></i>新增用户</span><span><i style="background:var(--primary)"></i>新增房间</span><span><i style="background:var(--accent)"></i>新增动态</span></div>
    </div>
    <div class="analytics-svg-chart" id="growthChart"></div>
</section>

<div class="analytics-secondary">
    <section class="card analytics-chart-card">
        <div class="analytics-chart-head"><div><span class="section-kicker">FOCUS</span><h3>专注时长趋势</h3><p>每日已完成专注的分钟合计，区间累计 <b class="num">${analytics.focusMinutes}</b> 分钟。</p></div></div>
        <div class="analytics-svg-chart compact" id="focusChart"></div>
    </section>
    <section class="card analytics-chart-card">
        <div class="analytics-chart-head"><div><span class="section-kicker">ROOM MIX</span><h3>房间类型占比</h3><p>按当前全部房间统计，了解用户偏好的共学方式。</p></div></div>
        <div class="room-mix" id="roomMix"></div>
    </section>
</div>

<script>
(function () {
    var range = ${analytics.days};
    var raw = {
        users: [<c:forEach var="x" items="${analytics.userSeries}" varStatus="s">{day:'${x.day}',value:${x.count}}${s.last ? '' : ','}</c:forEach>],
        rooms: [<c:forEach var="x" items="${analytics.roomSeries}" varStatus="s">{day:'${x.day}',value:${x.count}}${s.last ? '' : ','}</c:forEach>],
        posts: [<c:forEach var="x" items="${analytics.postSeries}" varStatus="s">{day:'${x.day}',value:${x.count}}${s.last ? '' : ','}</c:forEach>],
        focus: [<c:forEach var="x" items="${analytics.focusSeries}" varStatus="s">{day:'${x.day}',value:${x.count}}${s.last ? '' : ','}</c:forEach>]
    };
    var roomTypes = [<c:forEach var="x" items="${analytics.roomTypes}" varStatus="s">{type:'${x.room_type}',value:${x.count}}${s.last ? '' : ','}</c:forEach>];
    function pad(n) { return n < 10 ? '0' + n : String(n); }
    function fillDays(data) {
        var values = {};
        data.forEach(function (x) { values[x.day] = Number(x.value); });
        var result = [], today = new Date();
        today.setHours(12, 0, 0, 0);
        for (var i = range - 1; i >= 0; i--) {
            var d = new Date(today); d.setDate(today.getDate() - i);
            var day = d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
            result.push({ day: day, value: values[day] || 0 });
        }
        return result;
    }
    var days = fillDays([]);
    Object.keys(raw).forEach(function (key) { raw[key] = fillDays(raw[key]); });
    function n(value) { return Math.round(value * 100) / 100; }
    function renderTrend(id, sets, area) {
        var box = document.getElementById(id), w = 960, h = area ? 250 : 300;
        var m = { left: 46, right: 22, top: 24, bottom: 44 }, pw = w - m.left - m.right, ph = h - m.top - m.bottom;
        var max = 0;
        sets.forEach(function (set) { set.data.forEach(function (x) { max = Math.max(max, x.value); }); });
        max = max <= 5 ? 5 : Math.ceil(max / 5) * 5;
        function x(i) { return m.left + (days.length === 1 ? pw / 2 : i * pw / (days.length - 1)); }
        function y(value) { return m.top + ph - value / max * ph; }
        var html = '<svg viewBox="0 0 ' + w + ' ' + h + '" role="img" aria-label="运营趋势图" preserveAspectRatio="xMidYMid meet">';
        if (area) html += '<defs><linearGradient id="focusFill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="var(--secondary)" stop-opacity=".28"/><stop offset="1" stop-color="var(--secondary)" stop-opacity=".02"/></linearGradient></defs>';
        for (var g = 0; g <= 4; g++) {
            var gy = m.top + g * ph / 4, label = Math.round(max * (4 - g) / 4);
            html += '<line class="chart-grid-line" x1="' + m.left + '" y1="' + gy + '" x2="' + (w - m.right) + '" y2="' + gy + '"/><text class="chart-axis-label" x="' + (m.left - 12) + '" y="' + (gy + 4) + '" text-anchor="end">' + label + '</text>';
        }
        var step = Math.max(1, Math.ceil(days.length / 6));
        days.forEach(function (d, i) {
            if (i % step === 0 || i === days.length - 1) html += '<text class="chart-axis-label" x="' + n(x(i)) + '" y="' + (h - 14) + '" text-anchor="middle">' + d.day.slice(5).replace('-', '/') + '</text>';
        });
        sets.forEach(function (set) {
            var points = set.data.map(function (d, i) { return [x(i), y(d.value)]; });
            var path = points.map(function (p, i) { return (i ? 'L' : 'M') + n(p[0]) + ' ' + n(p[1]); }).join(' ');
            if (area && points.length) html += '<path d="' + path + ' L' + n(points[points.length - 1][0]) + ' ' + (m.top + ph) + ' L' + n(points[0][0]) + ' ' + (m.top + ph) + ' Z" fill="url(#focusFill)"/>';
            html += '<path d="' + path + '" fill="none" stroke="' + set.color + '" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>';
            set.data.forEach(function (d, i) {
                if (range === 7 || d.value > 0) html += '<circle cx="' + n(x(i)) + '" cy="' + n(y(d.value)) + '" r="4" fill="var(--surface)" stroke="' + set.color + '" stroke-width="2.5"><title>' + d.day + ' · ' + set.name + '：' + d.value + '</title></circle>';
            });
        });
        box.innerHTML = html + '</svg>';
    }
    renderTrend('growthChart', [
        { name: '新增用户', data: raw.users, color: 'var(--secondary)' },
        { name: '新增房间', data: raw.rooms, color: 'var(--primary)' },
        { name: '新增动态', data: raw.posts, color: 'var(--accent)' }
    ], false);
    renderTrend('focusChart', [{ name: '专注分钟', data: raw.focus, color: 'var(--secondary)' }], true);

    (function renderRoomMix() {
        var box = document.getElementById('roomMix');
        var names = { FOCUS: '专注自习', MUSIC: '一起听歌', VIDEO: '一起观影', READ: '一起共读', VOICE: '一起说话' };
        var colors = ['var(--secondary)', 'var(--primary)', 'var(--accent)', 'var(--warning)', '#B07D62'];
        var total = roomTypes.reduce(function (sum, x) { return sum + Number(x.value); }, 0);
        if (!total) { box.innerHTML = '<div class="admin-empty">暂无房间数据</div>'; return; }
        var c = 2 * Math.PI * 70, offset = 0, circles = '', legend = '';
        roomTypes.forEach(function (x, i) {
            var value = Number(x.value), fraction = value / total, name = names[x.type] || x.type;
            circles += '<circle cx="100" cy="100" r="70" fill="none" stroke="' + colors[i % colors.length] + '" stroke-width="24" stroke-dasharray="' + n(fraction * c) + ' ' + n(c) + '" stroke-dashoffset="' + n(-offset * c) + '" transform="rotate(-90 100 100)"><title>' + name + '：' + value + ' 个</title></circle>';
            legend += '<div><span><i style="background:' + colors[i % colors.length] + '"></i>' + name + '</span><strong class="num">' + value + '</strong></div>';
            offset += fraction;
        });
        box.innerHTML = '<div class="donut-wrap"><svg viewBox="0 0 200 200" role="img" aria-label="房间类型占比"><circle cx="100" cy="100" r="70" fill="none" stroke="var(--surface-2)" stroke-width="24"/>' + circles + '<text x="100" y="94" text-anchor="middle" class="donut-total">' + total + '</text><text x="100" y="119" text-anchor="middle" class="donut-label">全部房间</text></svg></div><div class="room-mix-legend">' + legend + '</div>';
    })();
})();
</script>

<%@ include file="common/admin-foot.jspf" %>
