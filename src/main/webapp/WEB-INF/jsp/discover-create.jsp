<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="发布动态 · 一起吧"/>
<c:set var="activeNav" value="discover"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="card doc-card">
        <div class="doc-head">
            <div class="doc-head-main">
                <h2>发布动态</h2>
                <p class="sub">支持富文本排版，可插入图片、链接与附件，发布后按敏感词分级自动处理</p>
            </div>
            <a class="btn btn-ghost btn-sm" href="${ctx}/discover">返回发现</a>
        </div>

        <form class="doc-form" id="post-form" method="post" action="${ctx}/discover?action=publish"
              enctype="multipart/form-data">
            <div class="doc-field">
                <div class="doc-field-head">
                    <label for="post-title">标题 <span class="doc-label-hint">（2-100 字）</span></label>
                    <span class="doc-counter"><span id="title-count">0</span> / 100</span>
                </div>
                <input class="input doc-title" id="post-title" name="title" maxlength="100"
                       placeholder="给这篇文章起个名字" required>
            </div>

            <div class="doc-row">
                <div class="doc-field">
                    <label for="post-category">分类 <span class="doc-label-hint">（可下拉选择，也可直接输入新分类）</span></label>
                    <input class="input" id="post-category" name="category" list="post-category-options"
                           maxlength="40" placeholder="选择或输入分类名">
                    <datalist id="post-category-options">
                        <c:forEach var="cat" items="${categories}">
                            <option value="${fn:escapeXml(cat)}"></option>
                        </c:forEach>
                    </datalist>
                </div>

                <div class="doc-field">
                    <label for="post-tags">标签 <span class="doc-label-hint">（逗号分隔，最多 5 个）</span></label>
                    <input class="input" id="post-tags" name="tags" maxlength="120"
                           placeholder="Servlet, JSP, MongoDB">
                </div>
                <div class="doc-field" style="grid-column: 1 / -1;">
                    <label for="post-room">关联房间 <span class="doc-label-hint">（可选，发布后卡片会带房间入口）</span></label>
                    <select class="input" id="post-room" name="roomId">
                        <option value="">不关联房间</option>
                        <c:forEach var="rm" items="${myRooms}">
                            <option value="${rm.room_id}"><c:out value="${rm.title}"/></option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <div class="muted small" style="margin-top:-12px;">
                💡 也可以不选，直接在标签里填写房间名（如：#考研英语自习室），发布时会自动关联同名房间
            </div>

            <div class="doc-field">
                <div class="doc-field-head">
                    <label>正文 <span class="doc-label-hint">（10-50000 字，支持富文本）</span></label>
                    <span class="doc-counter"><span id="content-count">0</span> / 50000</span>
                </div>

                <div class="editor">
                    <div class="editor-toolbar" id="post-toolbar">
                        <button type="button" class="editor-tool" data-cmd="bold" title="加粗"><b>B</b></button>
                        <button type="button" class="editor-tool" data-cmd="italic" title="斜体"><i>I</i></button>
                        <button type="button" class="editor-tool" data-cmd="underline" title="下划线"><u>U</u></button>
                        <span class="editor-sep"></span>
                        <button type="button" class="editor-tool" data-cmd="formatBlock" data-val="h2" title="二级标题">H2</button>
                        <button type="button" class="editor-tool" data-cmd="formatBlock" data-val="h3" title="三级标题">H3</button>
                        <button type="button" class="editor-tool" data-cmd="formatBlock" data-val="p" title="正文段落">正文</button>
                        <span class="editor-sep"></span>
                        <button type="button" class="editor-tool" data-cmd="insertUnorderedList" title="无序列表">
                            <span class="editor-tool-dot">•</span> 列表
                        </button>
                        <button type="button" class="editor-tool" data-cmd="insertOrderedList" title="有序列表">1. 编号</button>
                        <button type="button" class="editor-tool" data-cmd="formatBlock" data-val="blockquote" title="引用">引用</button>
                        <button type="button" class="editor-tool" data-cmd="formatBlock" data-val="pre" title="代码块">代码块</button>
                        <span class="editor-sep"></span>
                        <button type="button" class="editor-tool" data-cmd="createLink" title="插入链接">
                            <svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M10 13a5 5 0 0 0 7 0l3-3a5 5 0 0 0-7-7l-1.5 1.5"/>
                                <path d="M14 11a5 5 0 0 0-7 0l-3 3a5 5 0 0 0 7 7l1.5-1.5"/>
                            </svg>
                            链接
                        </button>
                        <button type="button" class="editor-tool" data-cmd="insertImage" title="插入图片">
                            <svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor"
                                 stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect x="3" y="3" width="18" height="18" rx="2"/>
                                <circle cx="8.5" cy="8.5" r="1.5"/>
                                <path d="m21 15-5-5L5 21"/>
                            </svg>
                            插入图片
                        </button>
                        <button type="button" class="editor-tool" data-cmd="removeFormat" title="清除格式">清除格式</button>
                    </div>
                    <div class="editor-body" id="post-editor" contenteditable="true" role="textbox"
                         aria-multiline="true"
                         data-placeholder="正文"></div>
                    <textarea id="post-content" name="content" class="editor-hidden" tabindex="-1"
                              aria-hidden="true"></textarea>
                </div>
            </div>

            <div class="doc-row">
                <div class="doc-field">
                    <label for="post-media">图片 / 视频 <span class="doc-label-hint">（可选）</span></label>
                    <input class="input doc-file" id="post-media" type="file" name="media"
                           accept="image/jpeg,image/png,image/gif,image/webp,video/mp4,video/webm">
                    <div class="hint">图片 ≤ 5MB（jpg / png / gif / webp）；视频 ≤ 200MB（mp4 / webm）</div>
                </div>

                <div class="doc-field">
                    <label for="post-attachment">附件文件 <span class="doc-label-hint">（可选，发布后可下载）</span></label>
                    <input class="input doc-file" id="post-attachment" type="file" name="attachment"
                           accept=".pdf,.doc,.docx,.xls,.xlsx,.ppt,.pptx,.txt,.md,.csv,.zip,.rar,.7z">
                    <div class="hint">支持 pdf / word / excel / ppt / txt / md / 压缩包，单个 ≤ 20MB</div>
                </div>
            </div>

            <div class="doc-actions">
                <div class="doc-status" id="post-status">发布后按敏感词分级进入审核或直接展示</div>
                <div class="doc-actions-btns">
                    <a class="btn btn-ghost" href="${ctx}/discover">取消</a>
                    <button class="btn btn-primary" type="submit">发布</button>
                </div>
            </div>
        </form>
    </div>
</div>

<input type="file" id="editor-image-input" accept="image/jpeg,image/png,image/gif,image/webp" hidden>

<script>
(function () {
    var editor = document.getElementById('post-editor');
    var hidden = document.getElementById('post-content');
    var form = document.getElementById('post-form');
    var toolbar = document.getElementById('post-toolbar');
    var title = document.getElementById('post-title');
    var titleCount = document.getElementById('title-count');
    var contentCount = document.getElementById('content-count');
    var statusEl = document.getElementById('post-status');
    var imageInput = document.getElementById('editor-image-input');
    var mediaInput = document.getElementById('post-media');
    var attachmentInput = document.getElementById('post-attachment');
    var ctxPath = '${pageContext.request.contextPath}';
    var savedRange = null;
    if (!editor || !hidden || !form) {
        return;
    }

    function saveSelection() {
        var sel = window.getSelection();
        if (sel && sel.rangeCount && editor.contains(sel.anchorNode)) {
            savedRange = sel.getRangeAt(0).cloneRange();
        }
    }

    function restoreSelection() {
        if (!savedRange) {
            editor.focus();
            return;
        }
        var sel = window.getSelection();
        sel.removeAllRanges();
        sel.addRange(savedRange);
    }

    function plainLength() {
        var text = (editor.innerText || '').replace(/\u00a0/g, ' ');
        return text.replace(/\s+/g, ' ').trim().length;
    }

    function refresh() {
        contentCount.textContent = plainLength();
        titleCount.textContent = title.value.trim().length;
    }

    editor.addEventListener('input', refresh);
    title.addEventListener('input', refresh);
    refresh();

    toolbar.addEventListener('mousedown', function (e) {
        e.preventDefault();
    });

    toolbar.addEventListener('click', function (e) {
        var btn = e.target.closest('[data-cmd]');
        if (!btn) {
            return;
        }
        e.preventDefault();
        var cmd = btn.getAttribute('data-cmd');
        saveSelection();
        editor.focus();
        if (cmd === 'createLink') {
            var url = window.prompt('请输入链接地址（http:// 或 https:// 开头）', 'https://');
            if (!url) {
                return;
            }
            document.execCommand('createLink', false, url);
        } else if (cmd === 'insertImage') {
            imageInput.value = '';
            imageInput.click();
            return;
        } else {
            document.execCommand(cmd, false, btn.getAttribute('data-val') || null);
        }
        refresh();
    });

    imageInput.addEventListener('change', function () {
        var file = imageInput.files && imageInput.files[0];
        if (!file) {
            return;
        }
        if (!/^image\//.test(file.type)) {
            statusEl.textContent = '请选择图片文件（jpg / png / gif / webp）';
            return;
        }
        if (file.size > 5 * 1024 * 1024) {
            statusEl.textContent = '图片不能超过 5MB';
            return;
        }
        var data = new FormData();
        data.append('file', file);
        statusEl.textContent = '图片上传中…';
        fetch(ctxPath + '/discover?action=uploadImage', {
            method: 'POST',
            body: data,
            credentials: 'same-origin'
        }).then(function (resp) {
            return resp.json();
        }).then(function (json) {
            if (!json || json.code !== 0) {
                throw new Error((json && json.msg) || '图片上传失败');
            }
            restoreSelection();
            document.execCommand('insertImage', false, ctxPath + json.data.url);
            refresh();
            statusEl.textContent = '图片已插入';
        }).catch(function (err) {
            statusEl.textContent = err.message || '图片上传失败';
        });
    });

    function fileExt(name) {
        var idx = name.lastIndexOf('.');
        return idx < 0 ? '' : name.substring(idx + 1).toLowerCase();
    }

    // 发布前先校验文件类型与大小，避免上传超限被服务器断开却没有任何提示
    function checkFiles() {
        var videoExt = ['mp4', 'webm'];
        var imageExt = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
        var attachExt = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'md', 'csv', 'zip', 'rar', '7z'];
        var total = 0;
        if (mediaInput && mediaInput.files && mediaInput.files.length) {
            var media = mediaInput.files[0];
            var ext = fileExt(media.name);
            total += media.size;
            if (videoExt.indexOf(ext) >= 0) {
                if (media.size > 200 * 1024 * 1024) {
                    return '视频不能超过 200MB（当前 ' + (media.size / 1024 / 1024).toFixed(1) + 'MB），请压缩后再上传';
                }
            } else if (imageExt.indexOf(ext) >= 0) {
                if (media.size > 5 * 1024 * 1024) {
                    return '图片不能超过 5MB（当前 ' + (media.size / 1024 / 1024).toFixed(1) + 'MB）';
                }
            } else {
                return '“图片 / 视频”仅支持 jpg、png、gif、webp 图片或 mp4、webm 视频';
            }
        }
        if (attachmentInput && attachmentInput.files && attachmentInput.files.length) {
            var file = attachmentInput.files[0];
            total += file.size;
            if (attachExt.indexOf(fileExt(file.name)) < 0) {
                return '附件仅支持 pdf / word / excel / ppt / txt / md / 压缩包';
            }
            if (file.size > 20 * 1024 * 1024) {
                return '附件不能超过 20MB（当前 ' + (file.size / 1024 / 1024).toFixed(1) + 'MB）';
            }
        }
        if (total > 220 * 1024 * 1024) {
            return '视频与附件合计不能超过 220MB，请分开上传';
        }
        return null;
    }

    // 标签里填了房间名时，顺手把「关联房间」下拉选好，避免只识别一半
    var roomSelect = document.getElementById('post-room');
    var tagInput = document.getElementById('post-tags');
    function syncRoomByTags() {
        if (!roomSelect || !tagInput || roomSelect.value) {
            return;
        }
        var rooms = [];
        Array.prototype.forEach.call(roomSelect.options, function (opt) {
            if (opt.value) { rooms.push({ id: opt.value, name: opt.textContent.replace(/\s+/g, '').toLowerCase() }); }
        });
        var tags = tagInput.value.split(/[,，、;；]/);
        for (var i = 0; i < tags.length; i++) {
            var tag = tags[i].replace(/\s+/g, '').replace(/^[#＃]+/, '').toLowerCase();
            if (!tag) { continue; }
            for (var j = 0; j < rooms.length; j++) {
                if (rooms[j].name === tag) {
                    roomSelect.value = rooms[j].id;
                    return;
                }
            }
        }
    }
    if (tagInput) { tagInput.addEventListener('blur', syncRoomByTags); }

    form.addEventListener('submit', function (e) {
        hidden.value = editor.innerHTML.trim();        if (title.value.trim().length < 2) {
            e.preventDefault();
            statusEl.textContent = '标题至少 2 个字';
            title.focus();
            return;
        }
        if (plainLength() < 10) {
            e.preventDefault();
            statusEl.textContent = '正文至少 10 个字';
            editor.focus();
            return;
        }
        var fileError = checkFiles();
        if (fileError) {
            e.preventDefault();
            statusEl.textContent = fileError;
            return;
        }
        statusEl.textContent = '正在发布…';
    });
})();
</script>

<%@ include file="common/foot.jspf" %>
