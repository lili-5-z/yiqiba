<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="四象限日记 · 我的空间"/>
<c:set var="pageTheme" value="teatime"/>
<c:set var="pageBg" value="space"/>
<c:set var="activeNav" value="profile"/>
<%@ include file="common/header.jspf" %>

<div class="page space-page">
    <div class="space-layout">
        <%@ include file="common/spaceNav.jspf" %>

        <div class="space-main">
            <div class="diary-wrap">
                <section class="diary-main">
                    <div class="diary-head">
                        <div>
                            <h2>四象限日记</h2>
                            <p class="small muted diary-date-line">
                                ${diaryDate}${diaryDate eq todayStr ? ' · 今天' : ' · 历史记录'}
                                <c:if test="${not empty diary}">
                                    <span class="badge badge-secondary">已记录</span>
                                    <span class="tiny muted">上次保存 <fmt:formatDate value="${diary.updateTime}" pattern="yyyy-MM-dd HH:mm"/></span>
                                </c:if>
                            </p>
                        </div>
                        <div class="flex gap-10">
                            <c:if test="${diaryDate ne todayStr}">
                                <a class="btn btn-sm" href="${ctx}/space/diary?id=${ownerId}">回到今天</a>
                            </c:if>
                            <button class="btn btn-sm btn-primary" type="submit" form="diaryForm">保存这一天</button>
                        </div>
                    </div>

                    <form id="diaryForm" method="post" action="${ctx}/space/diary" autocomplete="off">
                        <input type="hidden" name="action" value="saveDiary">
                        <input type="hidden" name="date" value="${diaryDate}">
                        <div class="quad-grid">
                            <div class="quad q-meals">
                                <div class="quad-head">
                                    <span class="quad-ico">🍚</span>
                                    <div>
                                        <b>三餐饮食</b>
                                        <span class="tiny muted">今天吃了什么、喝了什么</span>
                                    </div>
                                    <span class="quad-no">01</span>
                                </div>
                                <p class="quad-tip">「别小看一顿饭的力量，它是你好好生活的见证。」</p>
                                <textarea name="meals" maxlength="2000"
                                          placeholder="早餐：&#10;午餐：&#10;晚餐：&#10;今天喝了几杯水…">${fn:escapeXml(diary.meals)}</textarea>
                            </div>

                            <div class="quad q-timeline">
                                <div class="quad-head">
                                    <span class="quad-ico">🕒</span>
                                    <div>
                                        <b>时间轴</b>
                                        <span class="tiny muted">一天的主线任务</span>
                                    </div>
                                    <span class="quad-no">02</span>
                                </div>
                                <p class="quad-tip">「用时间轴的方式呈现一天的主线任务，给记忆留下锚点。」</p>
                                <textarea name="timeline" maxlength="2000"
                                          placeholder="08:00 起床、早餐&#10;09:30 写完了需求文档&#10;14:00 和队友对了一遍接口&#10;22:00 读完一章书">${fn:escapeXml(diary.timeline)}</textarea>
                            </div>

                            <div class="quad q-murmurs">
                                <div class="quad-head">
                                    <span class="quad-ico">💭</span>
                                    <div>
                                        <b>碎碎念</b>
                                        <span class="tiny muted">情绪的出口</span>
                                    </div>
                                    <span class="quad-no">03</span>
                                </div>
                                <p class="quad-tip">「写今天的小确幸，或者小烦恼，让内耗有一个出口。」</p>
                                <textarea name="murmurs" maxlength="2000"
                                          placeholder="今天有点累，但把那个 bug 修掉的时候真的很爽…">${fn:escapeXml(diary.murmurs)}</textarea>
                            </div>

                            <div class="quad q-gratitude">
                                <div class="quad-head">
                                    <span class="quad-ico">🌿</span>
                                    <div>
                                        <b>感恩日记</b>
                                        <span class="tiny muted">训练积极心态</span>
                                    </div>
                                    <span class="quad-no">04</span>
                                </div>
                                <p class="quad-tip">「感恩朋友、家人、自己，以及一切让你感到幸福的事。」</p>
                                <textarea name="gratitude" maxlength="2000"
                                          placeholder="感谢室友带回来的那杯热奶茶；&#10;感谢自己今天没有放弃…">${fn:escapeXml(diary.gratitude)}</textarea>
                            </div>
                        </div>
                    </form>

                    <div class="diary-foot">
                        <span class="tiny muted">日记仅自己可见，可以随时回来续写。</span>
                        <span class="tiny muted">每个象限最多 2000 字</span>
                    </div>
                </section>

                <aside class="diary-side">
                    <div class="cal-panel">
                        <div class="cal-head">
                            <a class="cal-nav" href="${ctx}/space/diary?year=${calPrev.year}&month=${calPrev.monthValue}&date=${diaryDate}&id=${ownerId}" title="上个月">‹</a>
                            <b>${calYear} 年 ${calMonth} 月</b>
                            <a class="cal-nav" href="${ctx}/space/diary?year=${calNext.year}&month=${calNext.monthValue}&date=${diaryDate}&id=${ownerId}" title="下个月">›</a>
                        </div>
                        <div class="cal-grid cal-week">
                            <span>一</span><span>二</span><span>三</span><span>四</span><span>五</span><span>六</span><span>日</span>
                        </div>
                        <div class="cal-grid cal-days">
                            <c:forEach var="b" items="${blanks}"><span class="cal-blank"></span></c:forEach>
                            <c:forEach var="d" begin="1" end="${daysInMonth}">
                                <c:set var="ds" value="${calYear}-${calMonth lt 10 ? '0' : ''}${calMonth}-${d lt 10 ? '0' : ''}${d}"/>
                                <c:set var="isHas" value="${writtenDates.contains(ds)}"/>
                                <c:set var="isOn" value="${ds eq diaryDate}"/>
                                <a class="cal-day${isHas ? ' has' : ''}${isOn ? ' on' : ''}${ds eq todayStr ? ' today' : ''}"
                                   href="${ctx}/space/diary?year=${calYear}&month=${calMonth}&date=${ds}&id=${ownerId}"
                                   title="${ds}${isHas ? ' · 有记录' : ''}">${d}<span class="cal-dots"><c:if test="${isHas}"><i class="cal-dot cal-dot--has"></i></c:if><c:if test="${isOn}"><i class="cal-dot cal-dot--on"></i></c:if></span></a>
                            </c:forEach>
                        </div>
                        <div class="cal-legend tiny muted">
                            <span><i class="dot has"></i>有记录</span>
                            <span><i class="dot on"></i>当前查看</span>
                            <span><i class="dot today"></i>今天</span>
                        </div>
                        <c:if test="${empty diary}">
                            <div class="tiny muted mt-8">这一天还没有记录，写完点右上角保存即可。</div>
                        </c:if>
                    </div>

                    <div class="why-panel">
                        <blockquote class="why-quote">
                            人的记忆不是单线条的：只写情绪，容易忘记当时发生了什么；只记事实，又忽略了当时的感受。
                            从<strong>身体、事件、情绪</strong>三个维度去记录，可以很好地帮助我们还原回忆；
                            感恩日记则帮助我们建立积极的心态，从而更好地面对生活。
                        </blockquote>
                    </div>
                </aside>
            </div>
        </div>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
