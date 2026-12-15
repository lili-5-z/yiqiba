<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="${goal.title} · 共享目标"/>
<c:set var="pageTheme" value="outing"/>
<c:set var="pageBg" value="goals"/>
<c:set var="activeNav" value="goals"/>
<c:set var="isCreator" value="${not empty sessionScope.loginUser && goal.creator_id == sessionScope.loginUser.userId}"/>
<c:set var="isJoined" value="${not empty sessionScope.loginUser && goal.joined == 1}"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="detail-grid">
        <main class="main-col">
            <section class="detail-hero">
                <a class="detail-back" href="${ctx}/goal/list" title="返回目标列表"
                   onclick="if(history.length>1){history.back();return false;}">
                    <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor"
                         stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M15 18l-6-6 6-6"/>
                    </svg>
                    <span>返回</span>
                </a>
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
                    <div class="meta-box"><small>发起人</small><b><a class="name-link" href="${ctx}/space?id=${goal.creator_id}" title="进入 TA 的空间"><c:out value="${goal.creator_name}"/></a></b></div>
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
                    <c:if test="${not empty goal.room_id}">
                        <div class="flex between gap-10 wrap mt-16" style="align-items:center;">
                            <div class="small muted">🎧 这个目标配有专属的专注自习房间，进房和伙伴一起专注。</div>
                            <a class="btn btn-ghost btn-sm" href="${ctx}/room/detail?id=${goal.room_id}">进入专注自习房间</a>
                        </div>
                    </c:if>
                </div>
            </section>

            <section class="card daily-loop" id="dailyLoop" data-goal="${goal.goal_id}"
                     data-today="${todayStr}" data-joined="${isJoined}">
                <div class="card-title">
                    <h3>🌙 每日闭环</h3>
                    <span class="badge badge-muted">打卡 · 待办 · 晚间总结</span>
                </div>
                <c:choose>
                    <c:when test="${isJoined}">
                        <div class="day-view-head">
                            <div class="flex gap-6" style="align-items:center;">
                                <b id="dayTitle">今天</b>
                                <span class="badge badge-muted" id="dayCheckinBadge">未打卡</span>
                            </div>
                            <button class="btn btn-ghost btn-sm" type="button" id="backTodayBtn" style="display:none;">回到今天</button>
                        </div>

                        <div class="todo-add" id="todoAddRow">
                            <input class="input" id="todoInput" maxlength="100" placeholder="今天要做的一件小事，按回车添加">
                            <button class="btn btn-primary btn-sm" type="button" id="todoAddBtn">添加待办</button>
                        </div>
                        <ul class="todo-list" id="todoList"></ul>

                        <div class="summary-box">
                            <label class="muted small" for="summaryInput">晚间总结</label>
                            <textarea class="input" id="summaryInput" maxlength="1000" rows="3"
                                      placeholder="睡前回顾：今天完成了什么？哪里可以更好？"></textarea>
                            <div class="flex between" style="align-items:center;">
                                <small class="muted" id="summaryTip">仅自己可见</small>
                                <button class="btn btn-secondary btn-sm" type="button" id="summarySaveBtn">保存总结</button>
                            </div>
                        </div>

                        <div class="heatmap">
                            <div class="heatmap-head">
                                <b>${heatLabel} 活跃地图</b>
                                <span class="heatmap-nav">
                                    <a class="btn btn-ghost btn-sm" href="${ctx}/goal/detail?id=${goal.goal_id}&date=${heatPrev}">上一月</a>
                                    <a class="btn btn-ghost btn-sm" href="${ctx}/goal/detail?id=${goal.goal_id}&date=${heatNext}">下一月</a>
                                </span>
                            </div>
                            <div class="heatmap-grid">
                                <span>一</span><span>二</span><span>三</span><span>四</span><span>五</span><span>六</span><span>日</span>
                                <c:forEach var="i" begin="1" end="${heatFirstWeekday - 1}">
                                    <span class="heat-cell heat-blank"></span>
                                </c:forEach>
                                <c:forEach var="cell" items="${heatmap}">
                                    <button type="button" class="heat-cell heat-lv-${cell.level}${cell.date == todayStr ? ' today' : ''}"
                                            data-date="${cell.date}" title="${cell.date}">${cell.day}</button>
                                </c:forEach>
                            </div>
                            <p class="muted small heatmap-tip">浅绿为已打卡，颜色越深表示当天完成的待办越多；点任意一天可回看当天的打卡、待办和总结。</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="empty" style="padding:22px;">
                            <span class="emoji">🌙</span>加入目标后，就能每天记录待办、写晚间总结，并在这里看到自己的活跃热力图
                        </div>
                    </c:otherwise>
                </c:choose>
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
                                        <td><a class="name-link" href="${ctx}/space?id=${b.user_id}" title="进入 TA 的空间"><c:out value="${b.nickname}"/></a></td>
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
                                <a class="member-main" href="${ctx}/space?id=${m.user_id}" title="进入 TA 的空间">
                                    <span class="avatar" style="width:32px;height:32px;font-size:13px;">${fn:substring(m.nickname, 0, 1)}</span>
                                    <span class="grow">
                                        <b><c:out value="${m.nickname}"/></b>
                                        <small>最长连续 ${m.max_streak} 天</small>
                                    </span>
                                </a>
                                <c:if test="${isJoined and m.user_id != sessionScope.loginUser.userId}">
                                    <button class="btn btn-ghost btn-sm nudge-btn" type="button"
                                            data-to="${m.user_id}" data-name="${fn:escapeXml(m.nickname)}">鼓励</button>
                                </c:if>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="card" id="nudgeWall" data-goal="${goal.goal_id}" data-muted="${nudgeMuted}">
                <div class="card-title">
                    <h3>🎉 应援墙</h3>
                    <c:if test="${isJoined}">
                        <button class="btn btn-ghost btn-sm" type="button" id="nudgeMuteBtn">
                            ${nudgeMuted ? '已关闭接收' : '接收提醒中'}
                        </button>
                    </c:if>
                </div>
                <c:choose>
                    <c:when test="${empty nudges}">
                        <div class="empty" style="padding:14px 4px;"><span class="emoji">📣</span>还没有人打气，先给队友送一个吧</div>
                    </c:when>
                    <c:otherwise>
                        <ul class="nudge-list">
                            <c:forEach var="n" items="${nudges}">
                                <li class="nudge-item">
                                    <span class="nudge-sticker">
                                        <c:choose>
                                            <c:when test="${n.sticker == 'CHEER'}">💪 加油</c:when>
                                            <c:when test="${n.sticker == 'STEADY'}">🌿 稳住</c:when>
                                            <c:otherwise>🚀 冲刺</c:otherwise>
                                        </c:choose>
                                    </span>
                                    <div class="nudge-body">
                                        <small>
                                            <c:out value="${n.from_name}"/> → <c:out value="${n.to_name}"/> ·
                                            <fmt:formatDate value="${n.create_time}" pattern="MM-dd HH:mm"/>
                                        </small>
                                        <c:if test="${not empty n.content}">
                                            <p><c:out value="${n.content}"/></p>
                                        </c:if>
                                    </div>
                                </li>
                            </c:forEach>
                        </ul>
                    </c:otherwise>
                </c:choose>
                <p class="muted small nudge-tip">每天最多提醒同一位队友 3 次；不想收到时可一键关闭。</p>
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

        // ---------- 互相提醒 / 鼓励徽章墙 ----------
        var nudgeWall = document.getElementById('nudgeWall');

        function openNudgeModal(toId, toName) {
            var mask = document.createElement('div');
            mask.className = 'social-modal-mask';
            var dialog = document.createElement('div');
            dialog.className = 'social-modal nudge-modal';
            var head = document.createElement('div');
            head.className = 'social-modal-head';
            var title = document.createElement('h3');
            title.textContent = '给 ' + toName + ' 打气';
            var close = document.createElement('button');
            close.type = 'button';
            close.className = 'social-modal-close';
            close.textContent = '×';
            head.appendChild(title);
            head.appendChild(close);
            dialog.appendChild(head);

            var picks = document.createElement('div');
            picks.className = 'nudge-picks';
            var chosen = 'CHEER';
            [{ code: 'CHEER', label: '💪 加油' },
                { code: 'STEADY', label: '🌿 稳住' },
                { code: 'SPRINT', label: '🚀 冲刺' }].forEach(function (item) {
                var pick = document.createElement('button');
                pick.type = 'button';
                pick.className = 'nudge-pick' + (item.code === chosen ? ' active' : '');
                pick.textContent = item.label;
                pick.addEventListener('click', function () {
                    chosen = item.code;
                    Array.prototype.forEach.call(picks.children, function (b) { b.classList.remove('active'); });
                    pick.classList.add('active');
                });
                picks.appendChild(pick);
            });
            dialog.appendChild(picks);

            var input = document.createElement('textarea');
            input.className = 'input social-modal-input';
            input.rows = 3;
            input.maxLength = 100;
            input.placeholder = '加一句提醒，比如：明早 7 点背政治';
            dialog.appendChild(input);

            var foot = document.createElement('div');
            foot.className = 'social-modal-foot';
            var cancel = document.createElement('button');
            cancel.type = 'button';
            cancel.className = 'btn btn-ghost btn-sm';
            cancel.textContent = '取消';
            var ok = document.createElement('button');
            ok.type = 'button';
            ok.className = 'btn btn-primary btn-sm';
            ok.textContent = '发送';
            foot.appendChild(cancel);
            foot.appendChild(ok);
            dialog.appendChild(foot);
            mask.appendChild(dialog);
            document.body.appendChild(mask);
            setTimeout(function () { input.focus(); }, 30);

            function shut() { mask.remove(); }
            close.addEventListener('click', shut);
            cancel.addEventListener('click', shut);
            mask.addEventListener('click', function (evt) { if (evt.target === mask) { shut(); } });
            ok.addEventListener('click', function () {
                ok.disabled = true;
                YQB.post('/goal/nudge', {
                    goalId: goalId, toId: toId, sticker: chosen, content: input.value
                }).then(function (res) {
                    ok.disabled = false;
                    YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                    if (res.code === 0) {
                        shut();
                        setTimeout(function () { location.reload(); }, 500);
                    }
                });
            });
        }

        Array.prototype.forEach.call(document.querySelectorAll('.nudge-btn'), function (btn) {
            btn.addEventListener('click', function () {
                openNudgeModal(btn.getAttribute('data-to'), btn.getAttribute('data-name') || '队友');
            });
        });
        var nudgeMuteBtn = document.getElementById('nudgeMuteBtn');
        if (nudgeMuteBtn && nudgeWall) {
            nudgeMuteBtn.addEventListener('click', function () {
                var muted = nudgeWall.getAttribute('data-muted') === 'true';
                YQB.post('/goal/nudge/mute', { goalId: goalId, muted: muted ? 0 : 1 }).then(function (res) {
                    YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                    if (res.code === 0) { setTimeout(function () { location.reload(); }, 400); }
                });
            });
        }

        var loop = document.getElementById('dailyLoop');
        if (!loop || loop.getAttribute('data-joined') !== 'true') { return; }

        var today = loop.getAttribute('data-today');
        var current = today;
        var dayTitle = document.getElementById('dayTitle');
        var checkinBadge = document.getElementById('dayCheckinBadge');
        var todoAddRow = document.getElementById('todoAddRow');
        var todoInput = document.getElementById('todoInput');
        var todoList = document.getElementById('todoList');
        var summaryInput = document.getElementById('summaryInput');
        var summarySaveBtn = document.getElementById('summarySaveBtn');
        var summaryTip = document.getElementById('summaryTip');
        var backTodayBtn = document.getElementById('backTodayBtn');
        var heatCells = document.querySelectorAll('#dailyLoop .heat-cell[data-date]');

        function dayLabel(date) {
            if (date === today) { return '今天'; }
            var parts = date.split('-');
            return parts[1] + '月' + parts[2] + '日';
        }

        function show(el, visible) {
            if (el) { el.style.display = visible ? '' : 'none'; }
        }

        function renderDay(data) {
            var checked = !!data.checkedIn;
            checkinBadge.textContent = checked ? '已打卡' : '未打卡';
            checkinBadge.className = 'badge ' + (checked ? 'badge-secondary' : 'badge-muted');

            todoList.innerHTML = '';
            if (!data.todos || !data.todos.length) {
                var empty = document.createElement('li');
                empty.className = 'todo-empty';
                empty.textContent = data.editable ? '还没有待办，先写下今天要做的一件小事' : '这天没有待办记录';
                todoList.appendChild(empty);
            } else {
                data.todos.forEach(function (todo) {
                    var item = document.createElement('li');
                    item.className = 'todo-item' + (todo.done ? ' done' : '');
                    var box = document.createElement('input');
                    box.type = 'checkbox';
                    box.checked = !!todo.done;
                    box.disabled = !data.editable;
                    box.addEventListener('change', function () { toggleTodo(todo.todo_id, box.checked); });
                    var text = document.createElement('span');
                    text.textContent = todo.content;
                    item.appendChild(box);
                    item.appendChild(text);
                    todoList.appendChild(item);
                });
            }

            summaryInput.value = data.summary || '';
            summaryInput.readOnly = !data.editable;
            show(todoAddRow, data.editable);
            show(summarySaveBtn, data.editable);
            show(backTodayBtn, !data.editable);
            summaryTip.textContent = data.editable ? '仅自己可见' : '历史记录只读';
        }

        function loadDay(date) {
            current = date;
            dayTitle.textContent = dayLabel(date);
            Array.prototype.forEach.call(heatCells, function (cell) {
                cell.classList.toggle('active', cell.getAttribute('data-date') === date);
            });
            fetch(YQB.ctx + '/goal/day?id=' + goalId + '&date=' + encodeURIComponent(date), {
                headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
            }).then(function (r) { return r.json(); }).then(function (res) {
                if (res.code !== 0) { YQB.toast(res.msg, 'err'); return; }
                renderDay(res.data);
            }).catch(function () {});
        }

        function toggleTodo(todoId, done) {
            YQB.post('/goal/todo/toggle', {
                goalId: goalId, date: current, todoId: todoId, done: done ? 1 : 0
            }).then(function (res) {
                if (res.code !== 0) { YQB.toast(res.msg, 'err'); }
                loadDay(current);
            });
        }

        function addTodo() {
            var text = todoInput.value.trim();
            if (!text) { YQB.toast('先写点待办内容', 'err'); return; }
            YQB.post('/goal/todo/add', { goalId: goalId, date: current, content: text }).then(function (res) {
                YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err');
                if (res.code === 0) {
                    todoInput.value = '';
                    loadDay(current);
                }
            });
        }

        var addBtn = document.getElementById('todoAddBtn');
        if (addBtn) { addBtn.addEventListener('click', addTodo); }
        if (todoInput) {
            todoInput.addEventListener('keydown', function (evt) {
                if (evt.key === 'Enter') { evt.preventDefault(); addTodo(); }
            });
        }
        if (summarySaveBtn) {
            summarySaveBtn.addEventListener('click', function () {
                YQB.post('/goal/summary', {
                    goalId: goalId, date: current, summary: summaryInput.value
                }).then(function (res) { YQB.toast(res.msg, res.code === 0 ? 'ok' : 'err'); });
            });
        }
        if (backTodayBtn) {
            backTodayBtn.addEventListener('click', function () { loadDay(today); });
        }
        Array.prototype.forEach.call(heatCells, function (cell) {
            cell.addEventListener('click', function () { loadDay(cell.getAttribute('data-date')); });
        });

        loadDay(today);
    });
</script>

<%@ include file="common/foot.jspf" %>
