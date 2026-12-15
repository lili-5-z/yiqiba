<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="共享目标 · 一起吧"/>
<c:set var="pageTheme" value="outing"/>
<c:set var="pageBg" value="goals"/>
<c:set var="activeNav" value="goals"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="section-head">
        <div style="display:flex;align-items:center;gap:14px;flex-wrap:wrap;">
            <h2 style="white-space:nowrap;">🎯 共享目标</h2>
            <form class="flex gap-6" method="get" action="${ctx}/goal/list" style="margin:0;">
                <c:if test="${filter == 'mine'}"><input type="hidden" name="filter" value="mine"></c:if>
                <input class="input" name="keyword" value="${fn:escapeXml(keyword)}"
                       placeholder="搜索目标名称或说明" style="width:240px;">
                <button class="btn btn-ghost btn-sm" type="submit">搜索</button>
            </form>
            <c:choose>
                <c:when test="${empty sessionScope.loginUser}">
                    <a class="btn btn-ghost btn-sm goal-mine-toggle" href="${ctx}/login?redirect=%2Fgoal%2Flist%3Ffilter%3Dmine" title="登录后查看我的目标">🎯 我的目标</a>
                </c:when>
                <c:otherwise>
                    <c:url var="mineToggle" value="/goal/list">
                        <c:param name="filter" value="${filter == 'mine' ? 'all' : 'mine'}"/>
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                    </c:url>
                    <a class="btn btn-ghost btn-sm goal-mine-toggle ${filter == 'mine' ? 'active' : ''}" href="${mineToggle}" title="只看我创建的和我加入的目标">🎯 我的目标</a>
                </c:otherwise>
            </c:choose>
        </div>
        <c:if test="${not empty sessionScope.loginUser}">
            <a class="btn btn-primary btn-sm" href="${ctx}/goal/create">＋ 发起目标</a>
        </c:if>
    </div>

    <!-- 顶部展示区：左侧三屏轮播（个人长期目标 / 今日热门目标 / 励志故事），右侧我的待办 -->
    <section class="goal-showcase">
        <div class="goal-carousel" id="goalCarousel">
            <div class="carousel-track" id="carouselTrack">

                <!-- 屏1：个人自定义长期目标 -->
                <div class="carousel-slide slide-lgoal">
                    <c:choose>
                        <c:when test="${empty sessionScope.loginUser}">
                            <div class="slide-placeholder">
                                <span class="slide-placeholder-icon">🌱</span>
                                <h3>写下属于你的长期目标</h3>
                                <p>登录后可以设置文字或上传图片，让目标每天提醒你。</p>
                                <a class="btn btn-primary btn-sm" href="${ctx}/login">去登录</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <c:choose>
                                <c:when test="${not empty myLongGoal}">
                                    <c:if test="${not empty myLongGoal.image_url}">
                                        <img class="slide-lgoal-img" src="${ctx}${myLongGoal.image_url}" alt="我的长期目标">
                                    </c:if>
                                    <div class="slide-lgoal-body">
                                        <span class="kind-tag">我的长期目标</span>
                                        <h3><c:out value="${myLongGoal.title}"/></h3>
                                        <c:if test="${not empty myLongGoal.content}">
                                            <p><c:out value="${myLongGoal.content}"/></p>
                                        </c:if>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="slide-placeholder">
                                        <span class="slide-placeholder-icon">🌱</span>
                                        <h3>还没有设置长期目标</h3>
                                        <p>写下一句话，或上传一张图，作为你坚持的理由。</p>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                            <button type="button" class="slide-edit-btn" id="longGoalEditBtn">
                                ${empty myLongGoal ? '＋ 设置目标' : '编辑'}
                            </button>
                            <form class="long-goal-form" id="longGoalForm" enctype="multipart/form-data">
                                <input class="input" name="title" placeholder="目标名称（例如：每天早点睡）" value="${fn:escapeXml(myLongGoal.title)}" maxlength="60">
                                <textarea class="input" name="content" rows="2" placeholder="写点给自己的话（可选）" maxlength="500">${fn:escapeXml(myLongGoal.content)}</textarea>
                                <input class="input" type="file" name="image" accept="image/jpeg,image/png,image/gif,image/webp">
                                <div class="long-goal-form-actions">
                                    <button class="btn btn-primary btn-sm" type="submit">保存</button>
                                    <button class="btn btn-ghost btn-sm" type="button" id="longGoalCancel">取消</button>
                                </div>
                            </form>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- 屏2：每天轮换的热门目标 -->
                <div class="carousel-slide slide-hotgoal">
                    <c:choose>
                        <c:when test="${not empty hotGoal}">
                            <span class="kind-tag">今日热门目标</span>
                            <h3><c:out value="${hotGoal.title}"/></h3>
                            <p><c:out value="${hotGoal.description}"/></p>
                            <div class="slide-stats">
                                <span>👥 <c:out value="${hotGoal.member_count}"/> 人参与</span>
                                <span>🏁 <c:out value="${hotGoal.today_checkins}"/> 人今日打卡</span>
                            </div>
                            <a class="btn btn-primary btn-sm" href="${ctx}/goal/detail?id=${hotGoal.goal_id}">去看看 →</a>
                        </c:when>
                        <c:otherwise>
                            <div class="slide-placeholder">
                                <span class="slide-placeholder-icon">🔥</span>
                                <h3>暂无热门目标</h3>
                                <p>发起一个目标，成为今天的主角。</p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- 屏3：每天轮换的励志故事 -->
                <div class="carousel-slide slide-story">
                    <span class="kind-tag">今日励志故事</span>
                    <h3><c:out value="${dailyStory.title}"/></h3>
                    <p class="story-text"><c:out value="${dailyStory.content}"/></p>
                </div>

            </div>
            <button class="carousel-arrow carousel-prev" type="button" aria-label="上一屏">‹</button>
            <button class="carousel-arrow carousel-next" type="button" aria-label="下一屏">›</button>
            <div class="carousel-dots" id="carouselDots">
                <span class="carousel-dot active" data-index="0"></span>
                <span class="carousel-dot" data-index="1"></span>
                <span class="carousel-dot" data-index="2"></span>
            </div>
        </div>

        <aside class="goal-todo-panel">
            <div class="todo-panel-head">
                <h3>✅ 我的待办</h3>
                <span class="muted small">${todayStr}</span>
            </div>
            <c:choose>
                <c:when test="${empty sessionScope.loginUser}">
                    <div class="todo-empty">登录后查看你在目标房间里写的待办。</div>
                </c:when>
                <c:when test="${empty myTodos}">
                    <div class="todo-empty">今天还没有待办，去目标房间写一条吧。</div>
                </c:when>
                <c:otherwise>
                    <ul class="goal-todo-list">
                        <c:forEach var="t" items="${myTodos}">
                            <li class="goal-todo-item ${t.done == '1' ? 'done' : ''}">
                                <input type="checkbox" data-goal="${t.goal_id}" data-todo="${t.todo_id}"
                                       ${t.done == '1' ? 'checked' : ''}>
                                <span class="todo-content"><c:out value="${t.content}"/></span>
                                <span class="todo-goal"><c:out value="${t.goal_title}"/></span>
                            </li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
            <div class="todo-panel-foot">
                <a class="link" href="${ctx}/goal/list">查看全部目标 →</a>
            </div>
        </aside>
    </section>

    <c:if test="${empty goals}">
        <div class="card">
            <div class="empty">
                <span class="emoji">🌱</span>
                还没有共享目标，发起第一个吧。<br>
                <a class="link" href="${ctx}/goal/create">＋ 发起目标</a>
            </div>
        </div>
    </c:if>

    <div class="room-grid">
        <c:forEach var="g" items="${goals}" begin="${(empty keyword and filter != 'mine') ? 6 : 0}">
            <a class="goal-card" href="${ctx}/goal/detail?id=${g.goal_id}">
                <div class="goal-top">
                    <span class="goal-emoji">${g.title.contains('早起') ? '🌅' : (g.title.contains('单词') ? '📚' : (g.title.contains('运动') ? '🏃' : (g.title.contains('读') ? '📖' : '🌱')))}</span>
                    <div class="grow">
                        <div class="flex between gap-6">
                            <div class="room-title"><c:out value="${g.title}"/></div>
                            <span class="badge ${g.status == 'IN_PROGRESS' ? 'badge-secondary' : (g.status == 'FULL' ? 'badge-warning' : 'badge-muted')}">
                                ${g.status == 'IN_PROGRESS' ? '进行中' : (g.status == 'FULL' ? '已满员' : '已结束')}
                            </span>
                        </div>
                        <div class="muted small">发起人 <c:out value="${g.creator_name}"/></div>
                    </div>
                </div>
                <div class="room-desc"><c:out value="${g.description}"/></div>
                <div class="goal-stats">
                    <div class="item"><b class="num">${g.member_count}</b><span>参与人数</span></div>
                    <div class="item"><b class="num">${g.today_checkins}</b><span>今日打卡</span></div>
                    <div class="item"><b class="num"><fmt:formatDate value="${g.end_date}" pattern="MM-dd"/></b><span>截止日期</span></div>
                </div>
                <div class="room-meta">
                    <span class="who">🏁 <fmt:formatDate value="${g.start_date}" pattern="yyyy-MM-dd"/> 开始</span>
                    <span class="num">${g.member_count}/${g.max_members}</span>
                </div>
            </a>
        </c:forEach>
    </div>
</div>

<script>
(function () {
    var ctx = window.__CTX__ || '';
    var track = document.getElementById('carouselTrack');
    var dots = document.querySelectorAll('.carousel-dot');
    var slides = document.querySelectorAll('.carousel-slide');
    var index = 0;
    var timer = null;

    function show(i) {
        index = (i + slides.length) % slides.length;
        if (track) { track.style.transform = 'translateX(' + (-index * 100) + '%)'; }
        Array.prototype.forEach.call(dots, function (d, di) {
            d.classList.toggle('active', di === index);
        });
    }
    function play() {
        stop();
        timer = setInterval(function () { show(index + 1); }, 5000);
    }
    function stop() { if (timer) { clearInterval(timer); timer = null; } }

    var carousel = document.getElementById('goalCarousel');
    if (carousel) {
        carousel.addEventListener('mouseenter', stop);
        carousel.addEventListener('mouseleave', play);
        var prev = carousel.querySelector('.carousel-prev');
        var next = carousel.querySelector('.carousel-next');
        if (prev) { prev.addEventListener('click', function () { show(index - 1); play(); }); }
        if (next) { next.addEventListener('click', function () { show(index + 1); play(); }); }
        Array.prototype.forEach.call(dots, function (d) {
            d.addEventListener('click', function () { show(parseInt(d.getAttribute('data-index'), 10)); play(); });
        });
        play();
    }

    // 个人长期目标：编辑表单展开 / 取消 / 提交（含图片上传）
    var editBtn = document.getElementById('longGoalEditBtn');
    var form = document.getElementById('longGoalForm');
    var cancelBtn = document.getElementById('longGoalCancel');
    if (editBtn && form) {
        editBtn.addEventListener('click', function () {
            form.classList.add('open');
            editBtn.style.display = 'none';
            stop();
        });
        if (cancelBtn) {
            cancelBtn.addEventListener('click', function () {
                form.classList.remove('open');
                editBtn.style.display = '';
                play();
            });
        }
        form.addEventListener('submit', function (e) {
            e.preventDefault();
            var btn = form.querySelector('button[type="submit"]');
            btn.disabled = true;
            fetch(ctx + '/goal/long-goal/save', {
                method: 'POST',
                body: new FormData(form),
                headers: { 'X-Requested-With': 'XMLHttpRequest', 'Accept': 'application/json' }
            }).then(function (r) { return r.json(); }).then(function (res) {
                if (res.code !== 0) {
                    if (window.YQB) { window.YQB.toast(res.msg, 'err'); }
                    btn.disabled = false;
                    return;
                }
                location.reload();
            }).catch(function () {
                if (window.YQB) { window.YQB.toast('保存失败，请重试', 'err'); }
                btn.disabled = false;
            });
        });
    }

    // 待办勾选：复用目标详情的后端接口
    Array.prototype.forEach.call(document.querySelectorAll('.goal-todo-item input[type="checkbox"]'), function (box) {
        box.addEventListener('change', function () {
            if (!window.YQB) { return; }
            var item = box.closest('.goal-todo-item');
            window.YQB.post('/goal/todo/toggle', {
                goalId: box.getAttribute('data-goal'),
                todoId: box.getAttribute('data-todo'),
                date: '${todayStr}',
                done: box.checked ? 1 : 0
            }).then(function (res) {
                if (res.code !== 0) {
                    window.YQB.toast(res.msg, 'err');
                    box.checked = !box.checked;
                    return;
                }
                item.classList.toggle('done', box.checked);
            });
        });
    });
})();
</script>

<%@ include file="common/foot.jspf" %>
