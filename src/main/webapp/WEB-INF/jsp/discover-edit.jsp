<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="编辑动态 · 一起吧"/>
<c:set var="activeNav" value="discover"/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="card doc-card">
        <div class="doc-head">
            <div class="doc-head-main">
                <h2>编辑动态</h2>
                <p class="sub">修改后按敏感词重新判定，命中敏感词的动态会回到待审核状态</p>
            </div>
            <a class="btn btn-ghost btn-sm" href="${ctx}/discover?action=detail&id=${post.post_id}">返回详情</a>
        </div>

        <form class="doc-form" id="post-form" method="post" action="${ctx}/discover?action=update"
              enctype="multipart/form-data">
            <input type="hidden" name="postId" value="${post.post_id}">

            <div class="doc-field">
                <div class="doc-field-head">
                    <label for="post-title">标题 <span class="doc-label-hint">（2-100 字）</span></label>
                    <span class="doc-counter"><span id="title-count">0</span> / 100</span>
                </div>
                <input class="input doc-title" id="post-title" name="title" maxlength="100"
                       placeholder="给这篇文章起个名字" required value="${fn:escapeXml(post.title)}">
            </div>

            <div class="doc-row">
                <div class="doc-field">
                    <label for="post-category">分类 <span class="doc-label-hint">（可下拉选择，也可直接输入新分类）</span></label>
                    <input class="input" id="post-category" name="category" list="post-category-options"
                           maxlength="40" placeholder="选择或输入分类名" value="${fn:escapeXml(post.category)}">
                    <datalist id="post-category-options">
                        <c:forEach var="cat" items="${categories}">
                            <option value="${fn:escapeXml(cat)}"></option>
                        </c:forEach>
                    </datalist>
                </div>

                <div class="doc-field">
                    <label for="post-tags">标签 <span class="doc-label-hint">（逗号分隔，最多 5 个；填房间名如 #考研英语自习室 可自动关联同名房间）</span></label>
                    <input class="input" id="post-tags" name="tags" maxlength="120"
                           placeholder="Servlet, JSP, MongoDB" value="${fn:escapeXml(post.tags)}">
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
                         data-placeholder="正文">${post.contentHtml}</div>
                    <textarea id="post-content" name="content" class="editor-hidden" tabindex="-1"
                              aria-hidden="true"></textarea>
                </div>
            </div>

            <div class="doc-row">
                <div class="doc-field">
                    <label for="post-media">图片 / 视频 <span class="doc-label-hint">（可选，上传后替换原文件）</span></label>
                    <c:if test="${not empty post.media_url}">
                        <div class="doc-existing">
                            <c:choose>
                                <c:when test="${post.media_type == 'VIDEO'}">
                                    <video class="doc-existing-thumb" controls preload="metadata" src="${ctx}${post.media_url}"></video>
                                </c:when>
                                <c:otherwise>
                                    <img class="doc-existing-thumb" src="${ctx}${post.media_url}" alt="当前配图">
                                </c:otherwise>
                            </c:choose>
                            <label class="doc-existing-op">
                                <input type="checkbox" name="removeMedia" value="1" id="remove-media-check"> 移除现有${post.media_type == 'VIDEO' ? '视频' : '图片'}
                            </label>
                        </div>
                    </c:if>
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
                    <label for="post-attachment">附件文件 <span class="doc-label-hint">（可选，上传后替换原附件）</span></label>
                    <c:if test="${not empty post.attachment_url}">
                        <div class="doc-existing">
                            <span class="doc-existing-name">📎 <c:out value="${post.attachment_name}"/></span>
                            <label class="doc-existing-op">
                                <input type="checkbox" name="removeAttachment" value="1" id="remove-attachment-check"> 移除现有附件
                            </label>
                        </div>
                    </c:if>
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
                <div class="doc-status" id="post-status">修改后按敏感词分级重新判定审核状态</div>
                <div class="doc-actions-btns">
                    <a class="btn btn-ghost" href="${ctx}/discover?action=detail&id=${post.post_id}">取消</a>
                    <button class="btn btn-primary" type="submit">保存修改</button>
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
    var statusEl = document.getElementById('post-status');
    var imageInput = document.getElementById('editor-image-input');
    var mediaInput = document.getElementById('post-media');
    var attachmentInput = document.getElementById('post-attachment');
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
    var removeMediaCheck = document.getElementById('remove-media-check');
    var removeAttachmentCheck = document.getElementById('remove-attachment-check');
    var mediaUploading = false;
    var attachmentUploading = false;
    var mediaUploadError = '';
    var attachmentUploadError = '';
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
            statusEl.textContent = '图片已插入';
        }).catch(function (err) {
            statusEl.textContent = err.message || '图片上传失败';
        });
    });

    function fileExt(name) {
        var idx = name.lastIndexOf('.');
        return idx < 0 ? '' : name.substring(idx + 1).toLowerCase();
    }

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

    function renderMediaPreview(url, type, name) {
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

    function clearMediaSelection() {
        if (mediaInput) { mediaInput.value = ''; }
        if (mediaUrlField) { mediaUrlField.value = ''; }
        if (mediaTypeField) { mediaTypeField.value = ''; }
        mediaUploadError = '';
        mediaUploading = false;
        renderMediaPreview('', '', '');
        setUploadStatus(mediaStatus, mediaStatusText, '', false, false);
    }

    function setMediaUploaded(url, type, name, size) {
        if (mediaUrlField) { mediaUrlField.value = url; }
        if (mediaTypeField) { mediaTypeField.value = type; }
        mediaUploadError = '';
        mediaUploading = false;
        if (mediaInput) { mediaInput.value = ''; }
        if (removeMediaCheck) { removeMediaCheck.checked = false; }
        var label = type === 'VIDEO' ? '视频' : '图片';
        setUploadStatus(mediaStatus, mediaStatusText,
            '新' + label + '已上传：' + (name || '') + (size ? '（' + formatBytes(size) + '）' : '') + '，保存后替换', false, true);
        renderMediaPreview(url, type, name);
    }

    function clearAttachmentSelection() {
        if (attachmentInput) { attachmentInput.value = ''; }
        if (attachmentUrlField) { attachmentUrlField.value = ''; }
        if (attachmentNameField) { attachmentNameField.value = ''; }
        attachmentUploadError = '';
        attachmentUploading = false;
        setUploadStatus(attachmentStatus, attachmentStatusText, '', false, false);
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
                renderMediaPreview('', '', '');
                setUploadStatus(mediaStatus, mediaStatusText, err, true, false);
                return;
            }
            mediaInput.value = '';
            mediaUrlField.value = '';
            mediaTypeField.value = '';
            mediaUploadError = '';
            mediaUploading = true;
            renderMediaPreview('', '', '');
            setUploadStatus(mediaStatus, mediaStatusText,
                (isVideo ? '视频' : '图片') + '上传中 0%…', false, false);
            var data = new FormData();
            data.append('media', file);
            uploadWithProgress('/discover?action=uploadMedia', data, function (pct) {
                setUploadStatus(mediaStatus, mediaStatusText,
                    (isVideo ? '视频' : '图片') + '上传中 ' + pct + '%…', false, false);
            }).then(function (res) {
                setMediaUploaded(res.url, res.type, res.name || file.name, res.size || file.size);
            }).catch(function (error) {
                mediaUploading = false;
                mediaUploadError = error.message || '上传失败';
                setUploadStatus(mediaStatus, mediaStatusText,
                    '上传失败：' + mediaUploadError + '，请重新选择文件', true, true);
            });
        });
    }

    if (mediaClearBtn) {
        mediaClearBtn.addEventListener('click', clearMediaSelection);
    }

    if (removeMediaCheck) {
        removeMediaCheck.addEventListener('change', function () {
            if (removeMediaCheck.checked) { clearMediaSelection(); }
        });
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
                var name = res.name || file.name;
                attachmentUrlField.value = res.url;
                attachmentNameField.value = name;
                attachmentUploadError = '';
                attachmentUploading = false;
                if (attachmentInput) { attachmentInput.value = ''; }
                if (removeAttachmentCheck) { removeAttachmentCheck.checked = false; }
                setUploadStatus(attachmentStatus, attachmentStatusText,
                    '新附件已上传：' + name + (res.size ? '（' + formatBytes(res.size) + '）' : '') + '，保存后替换', false, true);
            }).catch(function (error) {
                attachmentUploading = false;
                attachmentUploadError = error.message || '上传失败';
                setUploadStatus(attachmentStatus, attachmentStatusText,
                    '附件上传失败：' + attachmentUploadError + '，请重新选择文件', true, true);
            });
        });
    }

    if (attachmentClearBtn) {
        attachmentClearBtn.addEventListener('click', clearAttachmentSelection);
    }

    if (removeAttachmentCheck) {
        removeAttachmentCheck.addEventListener('change', function () {
            if (removeAttachmentCheck.checked) { clearAttachmentSelection(); }
        });
    }

    form.addEventListener('submit', function (e) {
        hidden.value = editor.innerHTML.trim();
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
            statusEl.textContent = '文件还在上传中，请等待上传完成后再保存';
            return;
        }
        if (mediaUploadError && !mediaUrlField.value) {
            e.preventDefault();
            statusEl.textContent = '图片/视频上传失败（' + mediaUploadError + '），请重新选择文件后再保存';
            return;
        }
        if (attachmentUploadError && !attachmentUrlField.value) {
            e.preventDefault();
            statusEl.textContent = '附件上传失败（' + attachmentUploadError + '），请重新选择文件后再保存';
            return;
        }
        var fileError = checkFiles();
        if (fileError) {
            e.preventDefault();
            statusEl.textContent = fileError;
            return;
        }
        statusEl.textContent = '正在保存…';
    });
})();
</script>

<%@ include file="common/foot.jspf" %>
