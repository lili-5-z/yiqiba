<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="发布动态 · 一起吧"/>
<c:set var="pageTheme" value="vase"/>
<c:set var="pageBg" value="discover"/>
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
                    <label for="post-tags">标签 <span class="doc-label-hint">（逗号分隔，最多 5 个；填房间名如 #考研英语自习室 可自动关联同名房间）</span></label>
                    <input class="input" id="post-tags" name="tags" maxlength="120"
                           placeholder="Servlet, JSP, MongoDB">
                </div>
            </div>

            <div class="doc-field">
                <div class="doc-field-head">
                    <label>正文 <span class="doc-label-hint">（2-50000 字，支持富文本）</span></label>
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
                    <div class="hint">图片 ≤ 5MB（jpg / png / gif / webp）；视频 ≤ 500MB（mp4 / webm）</div>
                    <input type="hidden" name="mediaUrl" id="post-media-url" value="">
                    <input type="hidden" name="mediaType" id="post-media-type" value="">
                    <div class="hint post-upload-status" id="post-media-status" hidden>
                        <span id="post-media-status-text"></span>
                        <button type="button" class="post-upload-clear" id="post-media-clear" hidden>移除</button>
                    </div>
                    <div class="doc-upload-preview" id="post-media-preview" hidden></div>
                </div>

                <div class="doc-field">
                    <label for="post-attachment">附件文件 <span class="doc-label-hint">（可选，发布后可下载）</span></label>
                    <input class="input doc-file" id="post-attachment" type="file" name="attachment"
                           accept=".pdf,.doc,.docx,.xls,.xlsx,.ppt,.pptx,.txt,.md,.csv,.zip,.rar,.7z">
                    <div class="hint">支持 pdf / word / excel / ppt / txt / md / 压缩包，单个 ≤ 20MB</div>
                    <input type="hidden" name="attachmentUrl" id="post-attachment-url" value="">
                    <input type="hidden" name="attachmentName" id="post-attachment-name" value="">
                    <div class="hint post-upload-status" id="post-attachment-status" hidden>
                        <span id="post-attachment-status-text"></span>
                        <button type="button" class="post-upload-clear" id="post-attachment-clear" hidden>移除</button>
                    </div>
                </div>
            </div>

            <div class="doc-actions">
                <div class="doc-status" id="post-status">
                    <span id="post-status-text">发布后按敏感词分级进入审核或直接展示</span>
                    <span class="draft-tip" id="post-draft-tip" hidden>草稿已自动保存</span>
                </div>
                <div class="doc-actions-btns">
                    <a class="btn btn-ghost" href="${ctx}/discover">取消</a>
                    <button class="btn btn-ghost" type="button" id="post-save-draft"
                            title="保存当前表单，下次打开本页自动恢复（已选择的本地图片/视频/附件需重新选择）">保存草稿</button>
                    <button class="btn btn-ghost" type="button" id="post-clear">清空</button>
                    <button class="btn btn-primary" type="submit">发布</button>
                </div>
            </div>
        </form>
    </div>
    <input type="file" id="editor-image-input" accept="image/jpeg,image/png,image/gif,image/webp" hidden>
</div>

<script>
(function () {
    var editor = document.getElementById('post-editor');
    var hidden = document.getElementById('post-content');
    var form = document.getElementById('post-form');
    var toolbar = document.getElementById('post-toolbar');
    var title = document.getElementById('post-title');
    var titleCount = document.getElementById('title-count');
    var contentCount = document.getElementById('content-count');
    var statusEl = document.getElementById('post-status-text');
    var saveDraftBtn = document.getElementById('post-save-draft');
    var imageInput = document.getElementById('editor-image-input');
    var mediaInput = document.getElementById('post-media');
    var attachmentInput = document.getElementById('post-attachment');
    var categoryInput = document.getElementById('post-category');
    var draftTip = document.getElementById('post-draft-tip');
    var clearBtn = document.getElementById('post-clear');
    var mediaUrlField = document.getElementById('post-media-url');
    var mediaTypeField = document.getElementById('post-media-type');
    var mediaStatus = document.getElementById('post-media-status');
    var mediaStatusText = document.getElementById('post-media-status-text');
    var mediaClearBtn = document.getElementById('post-media-clear');
    var mediaPreview = document.getElementById('post-media-preview');
    var attachmentUrlField = document.getElementById('post-attachment-url');
    var attachmentNameField = document.getElementById('post-attachment-name');
    var attachmentStatus = document.getElementById('post-attachment-status');
    var attachmentStatusText = document.getElementById('post-attachment-status-text');
    var attachmentClearBtn = document.getElementById('post-attachment-clear');
    var mediaUploading = false;
    var attachmentUploading = false;
    var mediaUploadError = '';
    var attachmentUploadError = '';
    var mediaUploadedName = '';
    var mediaUploadedSize = 0;
    var attachmentUploadedName = '';
    var attachmentUploadedSize = 0;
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
            if (!imageInput) { return; }
            imageInput.value = '';
            imageInput.click();
            return;
        } else {
            document.execCommand(cmd, false, btn.getAttribute('data-val') || null);
        }
        refresh();
        if (typeof scheduleSave === 'function') { scheduleSave(); }
    });

    if (imageInput) imageInput.addEventListener('change', function () {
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
            if (typeof scheduleSave === 'function') { scheduleSave(); }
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
    function formatBytes(bytes) {
        if (!bytes && bytes !== 0) { return ''; }
        if (bytes >= 1024 * 1024) { return (bytes / 1024 / 1024).toFixed(1) + 'MB'; }
        if (bytes >= 1024) { return Math.round(bytes / 1024) + 'KB'; }
        return bytes + 'B';
    }

    function setUploadStatus(box, textEl, text, isError, showClear) {
        if (!box || !textEl) { return; }
        textEl.textContent = text;
        textEl.style.color = isError ? 'var(--danger, #c0392b)' : '';
        box.hidden = !text;
        var btn = box.querySelector('.post-upload-clear');
        if (btn) { btn.hidden = !showClear; }
    }

    function renderMediaPreview(url, type, name, size) {
        if (!mediaPreview) { return; }
        mediaPreview.innerHTML = '';
        if (!url) {
            mediaPreview.hidden = true;
            return;
        }
        var el;
        if (type === 'VIDEO') {
            el = document.createElement('video');
            el.controls = true;
            el.preload = 'metadata';
            el.src = ctxPath + url;
        } else {
            el = document.createElement('img');
            el.alt = name || '已上传图片';
            el.src = ctxPath + url;
        }
        mediaPreview.appendChild(el);
        mediaPreview.hidden = false;
    }

    function clearMediaSelection(silent) {
        if (mediaInput) { mediaInput.value = ''; }
        if (mediaUrlField) { mediaUrlField.value = ''; }
        if (mediaTypeField) { mediaTypeField.value = ''; }
        mediaUploadError = '';
        mediaUploading = false;
        mediaUploadedName = '';
        mediaUploadedSize = 0;
        renderMediaPreview('', '', '', 0);
        setUploadStatus(mediaStatus, mediaStatusText, '', false, false);
        if (!silent) { scheduleSave(); }
    }

    function setMediaUploaded(url, type, name, size) {
        if (mediaUrlField) { mediaUrlField.value = url; }
        if (mediaTypeField) { mediaTypeField.value = type; }
        mediaUploadError = '';
        mediaUploading = false;
        mediaUploadedName = name || '';
        mediaUploadedSize = size || 0;
        // 文件已经上传成功，清空原生文件框，提交表单时不再重复上传大视频
        if (mediaInput) { mediaInput.value = ''; }
        var label = type === 'VIDEO' ? '视频' : '图片';
        setUploadStatus(mediaStatus, mediaStatusText,
            label + '已上传：' + (name || '') + (size ? '（' + formatBytes(size) + '）' : '') + '，发布后显示', false, true);
        renderMediaPreview(url, type, name, size);
    }

    function renderAttachmentUploaded(url, name, size) {
        if (attachmentUrlField) { attachmentUrlField.value = url; }
        if (attachmentNameField) { attachmentNameField.value = name || ''; }
        attachmentUploadError = '';
        attachmentUploading = false;
        attachmentUploadedName = name || '';
        attachmentUploadedSize = size || 0;
        if (attachmentInput) { attachmentInput.value = ''; }
        setUploadStatus(attachmentStatus, attachmentStatusText,
            '附件已上传：' + (name || '') + (size ? '（' + formatBytes(size) + '）' : '') + '，发布后附在动态里', false, true);
    }

    function clearAttachmentSelection(silent) {
        if (attachmentInput) { attachmentInput.value = ''; }
        if (attachmentUrlField) { attachmentUrlField.value = ''; }
        if (attachmentNameField) { attachmentNameField.value = ''; }
        attachmentUploadError = '';
        attachmentUploading = false;
        attachmentUploadedName = '';
        attachmentUploadedSize = 0;
        setUploadStatus(attachmentStatus, attachmentStatusText, '', false, false);
        if (!silent) { scheduleSave(); }
    }

    function uploadWithProgress(url, formData, onProgress) {
        return new Promise(function (resolve, reject) {
            var xhr = new XMLHttpRequest();
            xhr.open('POST', ctxPath + url, true);
            xhr.withCredentials = true;
            xhr.upload.onprogress = function (ev) {
                if (ev.lengthComputable && onProgress) {
                    onProgress(Math.round(ev.loaded / ev.total * 100));
                }
            };
            xhr.onload = function () {
                var json = null;
                try { json = JSON.parse(xhr.responseText); } catch (err) { json = null; }
                if (!json) {
                    reject(new Error('服务器返回异常（' + xhr.status + '）'));
                    return;
                }
                if (json.code !== 0) {
                    reject(new Error(json.msg || '上传失败'));
                    return;
                }
                resolve(json.data || {});
            };
            xhr.onerror = function () {
                reject(new Error('网络异常，上传中断'));
            };
            xhr.send(formData);
        });
    }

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
                if (media.size > 500 * 1024 * 1024) {
                    return '视频不能超过 500MB（当前 ' + (media.size / 1024 / 1024).toFixed(1) + 'MB），请压缩后再上传';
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
        if (total > 520 * 1024 * 1024) {
            return '视频与附件合计不能超过 520MB（视频 500MB + 附件 20MB）';
        }
        return null;
    }

    if (mediaInput) {
        mediaInput.addEventListener('change', function () {
            var file = mediaInput.files && mediaInput.files[0];
            if (!file) { return; }
            var err = null;
            var ext = fileExt(file.name);
            var isVideo = ['mp4', 'webm'].indexOf(ext) >= 0;
            var isImage = ['jpg', 'jpeg', 'png', 'gif', 'webp'].indexOf(ext) >= 0;
            if (!isVideo && !isImage) {
                err = '“图片 / 视频”仅支持 jpg、png、gif、webp 图片或 mp4、webm 视频';
            } else if (isVideo && file.size > 500 * 1024 * 1024) {
                err = '视频不能超过 500MB（当前 ' + (file.size / 1024 / 1024).toFixed(1) + 'MB），请压缩后再上传';
            } else if (isImage && file.size > 5 * 1024 * 1024) {
                err = '图片不能超过 5MB（当前 ' + (file.size / 1024 / 1024).toFixed(1) + 'MB）';
            }
            if (err) {
                mediaInput.value = '';
                mediaUrlField.value = '';
                mediaTypeField.value = '';
                mediaUploadError = err;
                mediaUploading = false;
                renderMediaPreview('', '', '', 0);
                setUploadStatus(mediaStatus, mediaStatusText, err, true, false);
                return;
            }
            mediaInput.value = '';
            mediaUrlField.value = '';
            mediaTypeField.value = '';
            mediaUploadError = '';
            mediaUploading = true;
            renderMediaPreview('', '', '', 0);
            setUploadStatus(mediaStatus, mediaStatusText,
                (isVideo ? '视频' : '图片') + '上传中 0%…', false, false);
            var data = new FormData();
            data.append('media', file);
            uploadWithProgress('/discover?action=uploadMedia', data, function (pct) {
                setUploadStatus(mediaStatus, mediaStatusText,
                    (isVideo ? '视频' : '图片') + '上传中 ' + pct + '%…', false, false);
            }).then(function (res) {
                setMediaUploaded(res.url, res.type, res.name || file.name, res.size || file.size);
                scheduleSave();
            }).catch(function (error) {
                mediaUploading = false;
                mediaUploadError = error.message || '上传失败';
                setUploadStatus(mediaStatus, mediaStatusText,
                    '上传失败：' + mediaUploadError + '，请重新选择文件', true, true);
            });
        });
    }

    if (mediaClearBtn) {
        mediaClearBtn.addEventListener('click', function () { clearMediaSelection(false); });
    }

    if (attachmentInput) {
        attachmentInput.addEventListener('change', function () {
            var file = attachmentInput.files && attachmentInput.files[0];
            if (!file) { return; }
            var attachExt = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'md', 'csv', 'zip', 'rar', '7z'];
            var err = null;
            if (attachExt.indexOf(fileExt(file.name)) < 0) {
                err = '附件仅支持 pdf / word / excel / ppt / txt / md / 压缩包';
            } else if (file.size > 20 * 1024 * 1024) {
                err = '附件不能超过 20MB（当前 ' + (file.size / 1024 / 1024).toFixed(1) + 'MB）';
            }
            if (err) {
                attachmentInput.value = '';
                attachmentUrlField.value = '';
                attachmentNameField.value = '';
                attachmentUploadError = err;
                attachmentUploading = false;
                setUploadStatus(attachmentStatus, attachmentStatusText, err, true, false);
                return;
            }
            attachmentInput.value = '';
            attachmentUrlField.value = '';
            attachmentNameField.value = '';
            attachmentUploadError = '';
            attachmentUploading = true;
            setUploadStatus(attachmentStatus, attachmentStatusText, '附件上传中 0%…', false, false);
            var data = new FormData();
            data.append('attachment', file);
            uploadWithProgress('/discover?action=uploadAttachment', data, function (pct) {
                setUploadStatus(attachmentStatus, attachmentStatusText, '附件上传中 ' + pct + '%…', false, false);
            }).then(function (res) {
                renderAttachmentUploaded(res.url, res.name || file.name, res.size || file.size);
                scheduleSave();
            }).catch(function (error) {
                attachmentUploading = false;
                attachmentUploadError = error.message || '上传失败';
                setUploadStatus(attachmentStatus, attachmentStatusText,
                    '附件上传失败：' + attachmentUploadError + '，请重新选择文件', true, true);
            });
        });
    }

    if (attachmentClearBtn) {
        attachmentClearBtn.addEventListener('click', function () { clearAttachmentSelection(false); });
    }

    var tagInput = document.getElementById('post-tags');

    /* ---------------- 草稿自动保存 ---------------- */
    var DRAFT_PREFIX = 'yqb.postDraft:';
    var draftUserId = '${sessionScope.loginUser.userId}';
    var draftKey = DRAFT_PREFIX + (draftUserId || 'anon');
    var draftTimer = null;
    var draftMaxLen = 900 * 1024; // localStorage 单条上限约 1MB，留一点余量

    function draftHtmlText(html) {
        return (html || '').replace(/<[^>]*>/g, ' ').replace(/&nbsp;/g, ' ').replace(/\s+/g, ' ').trim();
    }

    function hasDraftContent(d) {
        if (!d) {
            return false;
        }
        if (d.title && d.title.trim()) { return true; }
        if (d.category && d.category.trim()) { return true; }
        if (d.tags && d.tags.trim()) { return true; }
        if (draftHtmlText(d.html)) { return true; }
        if (d.mediaUrl || d.attachmentUrl) { return true; }
        return /<img[\s>]/i.test(d.html || '');
    }

    function collectDraft() {
        return {
            title: title.value,
            category: categoryInput ? categoryInput.value : '',
            tags: tagInput ? tagInput.value : '',
            html: editor.innerHTML,
            mediaUrl: mediaUrlField ? mediaUrlField.value : '',
            mediaType: mediaTypeField ? mediaTypeField.value : '',
            mediaName: mediaUploadedName,
            mediaSize: mediaUploadedSize,
            attachmentUrl: attachmentUrlField ? attachmentUrlField.value : '',
            attachmentName: attachmentNameField ? attachmentNameField.value : '',
            attachmentSize: attachmentUploadedSize,
            savedAt: Date.now()
        };
    }

    function pad2(n) {
        return n < 10 ? '0' + n : '' + n;
    }

    function showDraftTip(text) {
        if (!draftTip) {
            return;
        }
        draftTip.textContent = text;
        draftTip.hidden = false;
    }

    function saveDraft(manual) {
        draftTimer = null;
        var d = collectDraft();
        try {
            if (!hasDraftContent(d)) {
                localStorage.removeItem(draftKey);
                if (draftTip) { draftTip.hidden = true; }
                if (manual) {
                    statusEl.textContent = '还没有可保存的内容，先写一点吧';
                }
                return false;
            }
            var raw = JSON.stringify(d);
            if (raw.length > draftMaxLen) {
                showDraftTip('内容过长，草稿未能保存，请尽快发布');
                if (manual) {
                    statusEl.textContent = '内容过长，草稿未能保存';
                }
                return false;
            }
            localStorage.setItem(draftKey, raw);
            var t = new Date(d.savedAt);
            var hm = pad2(t.getHours()) + ':' + pad2(t.getMinutes());
            showDraftTip((manual ? '草稿已保存 ' : '草稿已自动保存 ') + hm);
            if (manual) {
                statusEl.textContent = '草稿已保存，回来打开本页可继续编辑';
                if (window.YQB && window.YQB.toast) {
                    window.YQB.toast('草稿已保存，下次进入会自动恢复', 'ok');
                }
                if (saveDraftBtn) {
                    saveDraftBtn.textContent = '已保存 ✓';
                    saveDraftBtn.disabled = true;
                    setTimeout(function () {
                        saveDraftBtn.textContent = '保存草稿';
                        saveDraftBtn.disabled = false;
                    }, 1500);
                }
            }
            return true;
        } catch (e) {
            // 隐私模式或空间不足时静默降级，不打断编辑
            showDraftTip('当前浏览器不支持保存草稿');
            if (manual) {
                statusEl.textContent = '当前浏览器不支持保存草稿';
            }
            return false;
        }
    }

    function scheduleSave() {
        if (draftTimer) {
            clearTimeout(draftTimer);
        }
        draftTimer = setTimeout(function () {
            saveDraft(false);
        }, 700);
    }

    function restoreDraft() {
        var raw;
        try {
            raw = localStorage.getItem(draftKey);
        } catch (e) {
            return;
        }
        if (!raw) {
            return;
        }
        var d;
        try {
            d = JSON.parse(raw);
        } catch (e) {
            return;
        }
        if (!hasDraftContent(d)) {
            return;
        }
        // 表单已有内容（例如服务端回填）时不覆盖
        if (title.value.trim() || plainLength() > 0) {
            return;
        }
        title.value = d.title || '';
        if (categoryInput) { categoryInput.value = d.category || ''; }
        if (tagInput) { tagInput.value = d.tags || ''; }
        editor.innerHTML = d.html || '';
        hidden.value = editor.innerHTML.trim();
        refresh();
        if (d.mediaUrl) {
            setMediaUploaded(d.mediaUrl, d.mediaType || 'IMAGE', d.mediaName || '', d.mediaSize || 0);
        }
        if (d.attachmentUrl) {
            renderAttachmentUploaded(d.attachmentUrl, d.attachmentName || '', d.attachmentSize || 0);
        }
        if (d.savedAt) {
            var t = new Date(d.savedAt);
            var when = pad2(t.getMonth() + 1) + '-' + pad2(t.getDate()) + ' '
                + pad2(t.getHours()) + ':' + pad2(t.getMinutes());
            showDraftTip('已恢复草稿 ' + when);
            statusEl.textContent = '已恢复 ' + when + ' 保存的草稿，可继续编辑';
        }
    }

    function clearDraft() {
        if (draftTimer) {
            clearTimeout(draftTimer);
            draftTimer = null;
        }
        try {
            localStorage.removeItem(draftKey);
        } catch (e) {
            // 忽略
        }
        if (draftTip) { draftTip.hidden = true; }
    }

    editor.addEventListener('input', scheduleSave);
    title.addEventListener('input', scheduleSave);
    if (categoryInput) { categoryInput.addEventListener('input', scheduleSave); }
    if (tagInput) { tagInput.addEventListener('input', scheduleSave); }
    if (saveDraftBtn) {
        saveDraftBtn.addEventListener('click', function () {
            if (draftTimer) {
                clearTimeout(draftTimer);
                draftTimer = null;
            }
            saveDraft(true);
        });
    }
    function flushDraft() {
        if (draftTimer) {
            clearTimeout(draftTimer);
            draftTimer = null;
            saveDraft(false);
        }
    }
    window.addEventListener('beforeunload', flushDraft);
    window.addEventListener('pagehide', flushDraft);
    document.addEventListener('visibilitychange', function () {
        if (document.visibilityState === 'hidden') {
            flushDraft();
        }
    });

    if (clearBtn) {
        clearBtn.addEventListener('click', function () {
            if (!window.confirm('确定清空当前内容吗？已保存的草稿也会一起删除，清空后无法恢复。')) {
                return;
            }
            clearDraft();
            form.reset();
            clearMediaSelection(true);
            clearAttachmentSelection(true);
            editor.innerHTML = '';
            hidden.value = '';
            refresh();
            statusEl.textContent = '已清空，可以重新填写';
            title.focus();
        });
    }

    // 能重新进入本页说明上次提交没有成功（成功会跳到发现页），清掉提交标记，保留草稿
    try {
        sessionStorage.removeItem('yqb.postDraft.submitted');
    } catch (e) {
        // 忽略
    }
    restoreDraft();


    form.addEventListener('submit', function (e) {
        hidden.value = editor.innerHTML.trim();
        // 提交前先同步保存一次草稿：即使服务端校验失败跳回本页，也能自动恢复刚写的内容
        if (draftTimer) { clearTimeout(draftTimer); draftTimer = null; }
        saveDraft(false);
        if (title.value.trim().length < 2) {
            e.preventDefault();
            statusEl.textContent = '标题至少 2 个字';
            title.focus();
            return;
        }
        if (plainLength() < 2) {
            e.preventDefault();
            statusEl.textContent = '正文至少 2 个字';
            editor.focus();
            return;
        }
        if (mediaUploading || attachmentUploading) {
            e.preventDefault();
            statusEl.textContent = '文件还在上传中，请等待上传完成后再发布';
            return;
        }
        if (mediaUploadError && !mediaUrlField.value) {
            e.preventDefault();
            statusEl.textContent = '图片/视频上传失败（' + mediaUploadError + '），请重新选择文件后再发布';
            return;
        }
        if (attachmentUploadError && !attachmentUrlField.value) {
            e.preventDefault();
            statusEl.textContent = '附件上传失败（' + attachmentUploadError + '），请重新选择文件后再发布';
            return;
        }
        var fileError = checkFiles();
        if (fileError) {
            e.preventDefault();
            statusEl.textContent = fileError;
            return;
        }
        statusEl.textContent = '正在发布…';
        // 提交通过前端校验后打标记，发布成功跳转到发现页时再清除本地草稿
        try {
            sessionStorage.setItem('yqb.postDraft.submitted', '1');
        } catch (err) {
            // 忽略
        }
    });
})();
</script>

<%@ include file="common/foot.jspf" %>
