<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="${goal.title} · 共享目标"/>
<c:set var="activeNav" value="goals"/>
<c:set var="isCreator" value="${not empty sessionScope.loginUser && goal.creator_id == sessionScope.loginUser.userId}"/>
<c:set var="isJoined" value="${not empty sessionScope.loginUser && goal.joined == 1}"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="detail-grid">
        <main class="main-col">
            <section class="detail-hero">
                <div class="topic">
                    <span class="goal-emoji" style="width:56px;height:56px;font-size:27px;">🎯</span>
                    <div class="grow">
                        <div class="flex gap-6 wrap mb-10">
                            <span class="badge badge-primary">共享目标</span>
                            <span class="badge ${goal.status == 'IN_PROGRESS' ? 'badge-secondary' : (goal.status == 'FULL' ? 'badge-warning' : 'badge-muted')}">
                                ${goal.status == 'IN_PROGRESS' ? '进行中' : (goal.status == 'FULL' ? '已满员' : '已结束')}
                            </span>
                            <c:if test="${isCreator}"><span class="badge badge-warning">我发起的</span></c:if>
                        </div>
                        <h1><c:out value="${goal.title}"/></h1>
                        <div class="desc"><c:out value="${goal.description}"/></div>
                    </div>
                </div>

                <div class="meta-grid">
                    <div class="meta-box"><small>发起人</small><b><c:out value="${goal.creator_name}"/></b></div>
                    <div class="meta-box"><small>参与人数</small><b class="num">${goal.member_count}/${goal.max_members}</b></div>
                    <div class="meta-box"><small>开始日期</small><b><fmt:formatDate value="${goal.start_date}" pattern="MM-dd"/></b></div>
                    <div class="meta-box"><small>截止日期</small><b><fmt:formatDate value="${goal.end_date}" pattern="MM-dd"/></b></div>
                </div>

                <div class="player mt-24">
                    <div class="flex between gap-10 wrap">
                        <div>
                            <div class="muted small">我的连续打卡</div>
                            <b class="num" style="font-size:26px;">${empty myStreak ? 0 : myStreak} 天</b>
                        </div>
                        <c:choose>
                            <c:when test="${empty sessionScope.loginUser}">
                                <a class="btn btn-primary" href="${ctx}/login">登录后参与打卡</a>
                            </c:when>
                            <c:when test="${!isJoined}">
                                <button class="btn btn-primary" id="joinGoalBtn">加入目标</button>
                            </c:when>
                            <c:when test="${todayDone}">
                                <button class="btn btn-secondary" disabled>✅ 今天已打卡</button>
                            </c:when>
                            <c:otherwise>
                                <button class="btn btn-primary" id="checkinBtn">今日打卡</button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <p class="hint mt-10" style="margin-top:10px;">每天只能打卡一次；断签后连续天数会从 1 重新开始。</p>
                </div>
            </section>

            <section class="card">
                <div class="card-title">
                    <h3>🏆 连续打卡榜</h3>
                    <span class="badge badge-muted">共 ${fn:length(board)} 人</span>
                </div>
                <c:choose>
                    <c:when test="${empty board}">
                        <div class="empty" style="padding:20px;"><span class="emoji">🌱</span>还没有人打卡，来做第一个吧</div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-wrap">
                            <table class="data">
                                <thead>
                                <tr><th>排名</th><th>伙伴</th><th>当前连续</th><th>累计打卡</th><th>今日</th></tr>
                                </thead>
                                <tbody>
                                <c:forEach var="b" items="${board}" varStatus="st">
                                    <tr>
                                        <td class="num">${st.index + 1}</td>
                                        <td><c:out value="${b.nickname}"/></td>
                                        <td class="num">${b.max_streak} 天</td>
                                        <td class="num">${b.total_days} 次</td>
                                        <td>${b.today_done == 1 ? '✅' : '—'}</td>
                                    </tr>
                                </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </section>
        </main>

        <aside class="rail">
            <div class="card">
                <div class="card-title"><h3>👥 参与成员</h3></div>
                <c:choose>
                    <c:when test="${empty members}">
                        <div class="empty" style="padding:16px 4px;"><span class="emoji">🫧</span>还没有成员</div>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="m" items="${members}">
                            <div class="member-row">
                                <span class="avatar" style="width:32px;height:32px;font-size:13px;">${fn:substring(m.nickname, 0, 1)}</span>
                                <span class="grow">
                                    <b><c:out value="${m.nickname}"/></b>
                                    <small>最长连续 ${m.max_streak} 天</small>
                                </span>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="card tight">
                <div class="card-title"><h3>💡 坚持小贴士</h3></div>
                <p class="small muted">
                    把目标拆小一点，小到「不好意思不做」。<br>
                    固定时间打卡，比靠意志力更可靠。<br>
                    断签不可怕，回来继续就好。
                </p>
            </div>
        </aside>
    </div>
</div>

<script>
    document.addEventListener('DOMContentLoaded', function () {
        var goalId = ${goal.goal_id};
        function bind(id, fn) {
            var el = document.getElementById(id);
            if (el) { el.addEventListener('click', fn); }
        }
        bind('joinGoalBtn', function () {
            YQB.post('/goal/join', { goalId: goalId }).then(function (res) {
                YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                if (res.code === 0) { setTimeout(function () { location.reload(); }, 600); }
            });
        });
        bind('checkinBtn', function () {
            YQB.post('/checkin/do', { goalId: goalId }).then(function (res) {
                YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                if (res.code === 0) { setTimeout(function () { location.reload(); }, 900); }
            });
        });
    });
</script>

<%@ include file="common/foot.jspf" %>
