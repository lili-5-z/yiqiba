<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="${empty editRoom ? '创建房间' : '编辑房间'} · 一起吧"/>
<c:set var="pageTheme" value="tableware"/>
<c:set var="pageBg" value="rooms"/>
<c:set var="activeNav" value="rooms"/>
<c:set var="initType" value="${not empty editRoom ? editRoom.room_type : (not empty param.roomType ? param.roomType : (not empty param.type ? param.type : 'FOCUS'))}"/>
<%@ include file="common/header.jspf" %>
<c:set var="formAction" value="${ctx}/room/create"/>
<c:if test="${not empty editRoom}"><c:set var="formAction" value="${ctx}/room/update"/></c:if>
<c:set var="resubmit" value="${not empty editRoom and (editRoom.status == 'PENDING' or editRoom.status == 'REJECTED')}"/>
<c:set var="editDescText" value="${resubmit ? '修改后会重新提交审核，通过后其他用户才能加入。' : '修改后立即生效，房间当前状态不变。'}"/>
<c:set var="saveLabel" value="${resubmit ? '保存并重新提交审核' : '保存修改'}"/>
<c:set var="startValue" value="${param.startTime}"/>
<c:set var="endValue" value="${param.endTime}"/>
<c:if test="${empty startValue && not empty editRoom}"><c:set var="startValue"><fmt:formatDate value="${editRoom.start_time}" pattern="yyyy-MM-dd'T'HH:mm"/></c:set></c:if>
<c:if test="${empty endValue && not empty editRoom}"><c:set var="endValue"><fmt:formatDate value="${editRoom.end_time}" pattern="yyyy-MM-dd'T'HH:mm"/></c:set></c:if>

<div class="page page-narrow">
    <div class="section-head">
        <div>
            <h2 id="createTitle">${empty editRoom ? '＋ 创建房间' : '✎ 编辑房间'}</h2>
            <div class="sub" id="createDesc">${empty editRoom ? '创建后即可发布；房间信息命中风控词时会进入人工审核。' : editDescText}</div>
        </div>
        <a class="btn btn-ghost btn-sm" href="${ctx}/room/list">返回列表</a>
    </div>

    <c:if test="${not empty editRoom.reject_reason}">
        <div class="flash err">驳回理由：<c:out value="${editRoom.reject_reason}"/></div>
    </c:if>

    <c:if test="${not empty errorMessage}">
        <div class="flash err">${errorMessage}</div>
    </c:if>

    <div class="card">
        <form class="form-grid" method="post" action="${formAction}">
            <c:if test="${not empty editRoom}"><input type="hidden" name="roomId" value="${editRoom.room_id}"></c:if>
            <div class="form-row">
                <div class="field">
                    <label for="roomType">房间类型</label>
                    <select class="input" id="roomType" name="roomType" required>
                        <option value="FOCUS" ${initType eq 'FOCUS' ? 'selected' : ''}>🎯 专注自习</option>
                        <option value="MUSIC" ${initType eq 'MUSIC' ? 'selected' : ''}>🎧 一起听歌</option>
                        <option value="VIDEO" ${initType eq 'VIDEO' ? 'selected' : ''}>🎬 一起观影</option>
                        <option value="READ" ${initType eq 'READ' ? 'selected' : ''}>📖 一起共读</option>
                        <option value="VOICE" ${initType eq 'VOICE' ? 'selected' : ''}>🎙️ 一起说话</option>
                    </select>
                </div>
                <div class="field">
                    <label for="maxMembers">人数上限（2-200）</label>
                    <input class="input" id="maxMembers" type="number" name="maxMembers"
                           value="${not empty param.maxMembers ? param.maxMembers : (not empty editRoom ? editRoom.max_members : 30)}" min="2" max="200" required>
                </div>
            </div>
            <div class="field">
                <label for="title">房间名称</label>
                <input class="input" id="title" name="title" maxlength="100"
                       value="${not empty param.title ? param.title : (not empty editRoom ? editRoom.title : '')}"
                       placeholder="例如：考研英语 · 安静禁聊自习室" required>
            </div>
            <div class="field">
                <label for="description">房间简介</label>
                <textarea class="input" id="description" name="description" maxlength="300" style="min-height:90px;"
                          placeholder="说说这间房的节奏和规则，让同伴知道是否适合自己">${not empty param.description ? param.description : (not empty editRoom ? editRoom.description : '')}</textarea>
            </div>
            <div class="form-row">
                <div class="field">
                    <label for="startTime">开始时间</label>
                    <input class="input" id="startTime" type="datetime-local" name="startTime" value="${startValue}" required>
                </div>
                <div class="field">
                    <label for="endTime">结束时间</label>
                    <input class="input" id="endTime" type="datetime-local" name="endTime" value="${endValue}" required>
                </div>
            </div>

            <div class="field" id="contentFields">
                <label id="contentTitleLabel" for="contentTitle">当前内容名称（选填）</label>
                <input class="input" id="contentTitle" name="contentTitle" maxlength="100"
                       value="${not empty param.contentTitle ? param.contentTitle : (not empty editRoom ? editRoom.content_title : '')}"
                       placeholder="例如：海上钢琴师 / 人类简史">
                <div class="hint" id="contentHint"></div>
                <input class="input mt-10" id="contentRef" name="contentRef" maxlength="300"
                       value="${not empty param.contentRef ? param.contentRef : (not empty editRoom ? editRoom.content_ref : '')}"
                       placeholder="">
            </div>
            <div class="hint hidden" id="noContentHint"></div>

            <div class="form-actions">
                <button class="btn btn-primary" type="submit">${empty editRoom ? '发布房间' : saveLabel}</button>
                <a class="btn btn-ghost" href="${ctx}/room/list">取消</a>
            </div>
        </form>
    </div>
</div>

<script>
    (function () {
        var typeEl = document.getElementById('roomType');
        var titleEl = document.getElementById('createTitle');
        var descEl = document.getElementById('createDesc');
        var contentFields = document.getElementById('contentFields');
        var noContentHint = document.getElementById('noContentHint');
        var contentTitleLabel = document.getElementById('contentTitleLabel');
        var contentTitle = document.getElementById('contentTitle');
        var contentHint = document.getElementById('contentHint');
        var contentRef = document.getElementById('contentRef');
        var form = contentRef.form;
        var EDIT_MODE = ${not empty editRoom ? 'true' : 'false'};
        var EDIT_DESC = descEl.textContent;

        // 每种房型自己的标题、说明、字段文案与提示，切换时同步改
        var CONFIG = {
            FOCUS: {
                title: '＋ 创建专注自习室',
                desc: '安静自习房：进房直接开始计时专注，不需要填写任何片源链接。',
                content: false,
                noContent: '✅ 自习房不需要片源链接，进房后点「开始专注」即可。'
            },
            MUSIC: {
                title: '＋ 创建一起听歌房',
                desc: '唱片机房：房主放歌大家同步听，成员点歌投票。',
                content: true,
                titleLabel: '首播歌曲名（选填）',
                titlePlaceholder: '例如：晴天 / 海底',
                hint: '<b>听歌链接只支持两种：</b>① <b>音频直链</b>（.mp3 / .m4a / .wav / .aac / .flac / .ogg），房主播放、暂停、拖动全员完整同步；'
                    + '② <b>网易云歌曲链接</b>（内嵌网易云官方播放器，同曲共听，房主发令后大家各自点播放）。'
                    + '<br>注意：听歌房不要填 .mp4 视频直链、B 站链接或其他平台分享链接。',
                placeholder: 'https://.../song.mp3 或 https://music.163.com/song?id=歌曲ID'
            },
            VIDEO: {
                title: '＋ 创建一起观影房',
                desc: '影院房：大屏共享播放器，弹幕一起吐槽剧情。',
                content: true,
                titleLabel: '影片名（选填）',
                titlePlaceholder: '例如：海上钢琴师',
                hint: '支持两种填法：<b>① 媒体直链</b>（.mp4 / .webm / .ogv，完整同步，画面由房主控制）；'
                    + '<b>② B 站视频链接或 BV 号</b>（同片共看：房间内嵌播放器，房主发令后大家同时点播放）。',
                placeholder: 'https://.../movie.mp4 或 https://www.bilibili.com/video/BV... 或 BV号'
            },
            READ: {
                title: '＋ 创建一起共读房',
                desc: '书架房：创建后先建书架，房主上传 PDF/TXT，成员可自由读或开启同步阅读。',
                content: false,
                noContent: '✅ 共读房不用填书链：进房后在「书架」上传 PDF / TXT 或填外部直链，支持页码同步共读。'
            },
            VOICE: {
                title: '＋ 创建一起说话房',
                desc: '语音白板房：创建后直接进房边说边画，语音由成员自开微信群 / QQ。',
                content: false,
                noContent: '✅ 语音房不需要片源链接：进房后直接用共享白板，说话时头像亮圈。'
            }
        };

        function applyType(type) {
            var cfg = CONFIG[type] || CONFIG.FOCUS;
            if (EDIT_MODE) {
                titleEl.textContent = '✎ 编辑房间';
                descEl.textContent = EDIT_DESC;
            } else {
                titleEl.textContent = cfg.title;
                descEl.textContent = cfg.desc + '命中风控词时会进入人工审核。';
            }
            contentFields.classList.toggle('hidden', !cfg.content);
            noContentHint.classList.toggle('hidden', cfg.content);
            noContentHint.innerHTML = cfg.content ? '' : cfg.noContent;
            if (!cfg.content) {
                if (!EDIT_MODE) { contentRef.value = ''; }   // 新建时清掉无意义字段；编辑时保留原值
                return;
            }
            contentTitleLabel.textContent = cfg.titleLabel;
            contentTitle.placeholder = cfg.titlePlaceholder;
            contentHint.innerHTML = cfg.hint;
            contentRef.placeholder = cfg.placeholder;
        }

        typeEl.addEventListener('change', function () { applyType(typeEl.value); });
        applyType(typeEl.value);

        var start = document.getElementById('startTime');
        var end = document.getElementById('endTime');
        function pad(n) { return (n < 10 ? '0' : '') + n; }
        function fmt(d) {
            return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()) + 'T' + pad(d.getHours()) + ':' + pad(d.getMinutes());
        }
        var now = new Date();
        // 失败回显时保留用户已填的时间，只有空着才给默认值
        if (!start.value) { start.value = fmt(new Date(now.getTime() + 30 * 60000)); }
        if (!end.value) { end.value = fmt(new Date(now.getTime() + 7 * 24 * 3600 * 1000)); }

        form.addEventListener('submit', function (evt) {
            var type = typeEl.value;
            if (!CONFIG[type].content) { return; }
            var ref = contentRef.value.trim();
            if (type === 'VIDEO' && !ref) {
                evt.preventDefault();
                window.alert('视频房间需要填写视频链接');
                return;
            }
            // 从输入里识别内容：用户可能直接贴分享文案 / 嵌入代码（含空格）
            var audio = /https?:\/\/[^\s"']+\.(mp3|m4a|wav|aac|flac|ogg)([?#][^\s"']*)?/i.test(ref);
            var video = /https?:\/\/[^\s"']+\.(mp4|m4v|webm|ogv)([?#][^\s"']*)?/i.test(ref);
            var bili = (/bilibili/i.test(ref) && /BV[0-9A-Za-z]{10}/i.test(ref))
                || /^bilibili:BV[0-9A-Za-z]{10}$/i.test(ref)
                || /^BV[0-9A-Za-z]{10}$/i.test(ref);
            // 听歌房只认音频直链或含歌曲 id 的网易云链接
            var netease = /music\.163\.com[^\s"']*?(?:[?&]id=|\/song\/)(\d+)/i.test(ref);
            var okFill = type === 'MUSIC' ? (audio || netease) : (video || bili);
            if (ref && !okFill) {
                evt.preventDefault();
                window.alert(type === 'MUSIC'
                    ? '听歌房只支持：音频直链（.mp3/.m4a/.wav/.aac/.flac/.ogg）或网易云歌曲链接（music.163.com/song?id=...）'
                    : '观影房支持：视频直链（.mp4/.webm/.ogv）或 B 站视频链接 / BV 号');
            }
        });
    })();
</script>

<%@ include file="common/foot.jspf" %>
