<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="留言板 · ${fn:escapeXml(owner.nickname)} 的空间"/>
<c:set var="pageTheme" value="teatime"/>
<c:set var="pageBg" value="space"/>
<c:set var="activeNav" value="profile"/>
<%@ include file="common/header.jspf" %>

<div class="page space-page">
    <div class="space-layout">
        <%@ include file="common/spaceNav.jspf" %>

        <div class="space-main">
            <div class="section-head">
                <h2>💬 留言板</h2>
                <span class="sub">共 ${fn:length(messages)} 条</span>
            </div>

            <c:if test="${not isOwner}">
                <div class="space-card board-composer">
                    <form class="board-form" method="post" action="${ctx}/space/messages">
                        <input type="hidden" name="action" value="addMessage">
                        <input type="hidden" name="ownerId" value="${ownerId}">
                        <textarea class="input board-input" name="content" rows="1" maxlength="300"
                                  required placeholder="留下点什么…（≤300 字）"></textarea>
                        <button class="btn btn-primary board-submit" type="submit">发布留言</button>
                    </form>
                </div>
            </c:if>

            <div class="space-card board-stage" id="boardStage">
                <c:choose>
                    <c:when test="${empty messages}">
                        <div class="board-empty">
                            <span class="emoji">💬</span>
                            <p>${isOwner ? '还没有留言，等待朋友来留言吧！' : '还没有留言，来抢沙发！'}</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="m" items="${messages}" varStatus="st">
                            <div class="board-note board-note-${st.index % 6}" data-note>
                                <div class="board-note-head">
                                    <span class="board-note-avatar">
                                        <c:choose>
                                            <c:when test="${not empty m.fromAvatar}">
                                                <img src="${ctx}${m.fromAvatar}" alt="">
                                            </c:when>
                                            <c:otherwise>${fn:substring(m.fromName, 0, 1)}</c:otherwise>
                                        </c:choose>
                                    </span>
                                    <b><c:out value="${m.fromName}"/></b>
                                    <span class="board-note-time"><fmt:formatDate value="${m.createTime}" pattern="yyyy-MM-dd HH:mm"/></span>
                                </div>
                                <div class="board-note-text"><c:out value="${m.content}"/></div>
                                <c:if test="${isOwner}">
                                    <form class="board-note-del" method="post" action="${ctx}/space/messages" data-confirm="确定删除这条留言？">
                                        <input type="hidden" name="action" value="deleteMessage">
                                        <input type="hidden" name="id" value="${m.messageId}">
                                        <button type="submit" title="删除留言">✕</button>
                                    </form>
                                </c:if>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<script>
    (function () {
        function shuffle(arr) {
            for (var i = arr.length - 1; i > 0; i--) {
                var j = Math.floor(Math.random() * (i + 1));
                var t = arr[i];
                arr[i] = arr[j];
                arr[j] = t;
            }
            return arr;
        }

        function layout() {
            var stage = document.getElementById('boardStage');
            if (!stage) { return; }
            var notes = Array.prototype.slice.call(stage.querySelectorAll('[data-note]'));
            if (!notes.length) { return; }
            var w = stage.clientWidth;
            if (w < 10) { return; }
            var cols = w >= 920 ? 4 : (w >= 640 ? 3 : 2);
            var rows = Math.ceil(notes.length / cols);
            var targetH = Math.max(460, rows * 168 + 50);
            stage.style.minHeight = targetH + 'px';
            var h = stage.clientHeight;

            var slots = [];
            for (var r = 0; r < rows; r++) {
                for (var c = 0; c < cols; c++) {
                    slots.push([c, r]);
                }
            }
            shuffle(slots);

            var cellW = w / cols;
            var cellH = (h - 40) / rows;
            notes.forEach(function (note, i) {
                var slot = slots[i % slots.length];
                note.style.maxWidth = Math.max(170, Math.min(cellW - 24, 300)) + 'px';
                var nw = note.offsetWidth || 200;
                var nh = note.offsetHeight || 86;
                var freeX = Math.max(12, cellW - nw - 16);
                var freeY = Math.max(8, cellH - nh - 20);
                var left = slot[0] * cellW + 8 + Math.random() * freeX;
                var top = slot[1] * cellH + 16 + Math.random() * freeY;
                var rot = (Math.random() * 8 - 4).toFixed(1);
                note.style.left = Math.max(8, Math.min(left, w - nw - 8)) + 'px';
                note.style.top = Math.max(8, Math.min(top, h - nh - 10)) + 'px';
                note.style.setProperty('--rot', rot + 'deg');
                note.style.animationDelay = (Math.random() * 3).toFixed(1) + 's';
                note.classList.add('placed');
            });
        }

        // 暴露最新布局函数，全局监听只绑定一次；局部切换后重新执行本脚本即可重新排布新便签
        window.__yqbBoardLayout = layout;

        if (!window.__yqbBoardBound) {
            window.__yqbBoardBound = true;
            var timer = null;
            window.addEventListener('resize', function () {
                clearTimeout(timer);
                timer = setTimeout(function () {
                    if (typeof window.__yqbBoardLayout === 'function') { window.__yqbBoardLayout(); }
                }, 120);
            });
            window.addEventListener('load', function () {
                var stage = document.getElementById('boardStage');
                if (stage && !stage.querySelector('.board-note.placed') && typeof window.__yqbBoardLayout === 'function') {
                    window.__yqbBoardLayout();
                }
            });
        }

        // 立即排布：局部切换不会再次触发 window.load，必须当场显示便签
        layout();
    })();
</script>

<%@ include file="common/foot.jspf" %>
