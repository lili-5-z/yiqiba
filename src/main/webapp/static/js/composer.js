/* 通用发布框：表情、图片、文件、语音录制。评论 / 私信 / 房间聊天共用。 */
(function () {
    'use strict';

    var EMOJI = {
        '常用': ['😀', '😄', '😁', '😆', '😊', '🙂', '😉', '😍', '🤩', '😘', '😜', '🤔', '😴', '🥱', '😢', '😭', '😤', '🥺', '😱', '🤯', '🥳', '😎', '🤓', '🧐', '😇', '🤒', '🤗', '🤫', '🙄', '😬'],
        '手势': ['👍', '👎', '👌', '✌️', '🤞', '👏', '🙌', '🤝', '🙏', '💪', '👋', '🖐', '✋', '🤙', '👊', '✊', '🫶', '👀', '❤️', '💔', '✨', '🔥', '💯', '🎉', '🎊', '⭐', '🌟', '💤', '🫡', '🤌'],
        '学习': ['📚', '📖', '✏️', '📝', '🖊', '📐', '📏', '🧮', '🔬', '🔭', '🧪', '💻', '🖥', '⌨️', '🖱', '📎', '📌', '🗒', '📅', '⏰', '⏳', '🎯', '🏆', '🥇', '💡', '🔍', '📈', '📊', '🗂', '🖋'],
        '生活': ['🐱', '🐶', '🐸', '🐰', '🌸', '🌈', '🍀', '☀️', '🌙', '⛅', '🍜', '🍚', '🍞', '🍎', '🍫', '🧋', '☕', '🍵', '🎵', '🎧', '🎮', '⚽', '🏀', '🚲', '🏠', '🚗', '✈️', '🎁', '☂️', '🍅']
    };

    function node(tag, cls, text) {
        var el = document.createElement(tag);
        if (cls) { el.className = cls; }
        if (text !== undefined && text !== null) { el.textContent = text; }
        return el;
    }

    function buildEmojiPanel(root, input) {
        var pop = node('div', 'emoji-pop');
        pop.hidden = true;
        var tabs = node('div', 'emoji-tabs');
        var scroll = node('div', 'emoji-scroll');
        Object.keys(EMOJI).forEach(function (category, index) {
            var tab = node('button', 'emoji-tab' + (index === 0 ? ' active' : ''), category);
            tab.type = 'button';
            tab.addEventListener('click', function () {
                Array.prototype.forEach.call(tabs.children, function (b) { b.classList.remove('active'); });
                tab.classList.add('active');
                Array.prototype.forEach.call(scroll.children, function (section) {
                    section.hidden = section.getAttribute('data-category') !== category;
                });
            });
            tabs.appendChild(tab);

            var section = node('section', 'emoji-section');
            section.setAttribute('data-category', category);
            section.hidden = index !== 0;
            section.appendChild(node('div', 'emoji-category', category));
            var grid = node('div', 'emoji-grid');
            EMOJI[category].forEach(function (emoji) {
                var btn = node('button', 'emoji-item', emoji);
                btn.type = 'button';
                btn.title = emoji;
                btn.addEventListener('click', function () {
                    insertAtCursor(input, emoji);
                });
                grid.appendChild(btn);
            });
            section.appendChild(grid);
            scroll.appendChild(section);
        });
        pop.appendChild(tabs);
        pop.appendChild(scroll);
        return pop;
    }

    function insertAtCursor(input, text) {
        var start = typeof input.selectionStart === 'number' ? input.selectionStart : input.value.length;
        var end = typeof input.selectionEnd === 'number' ? input.selectionEnd : input.value.length;
        input.value = input.value.slice(0, start) + text + input.value.slice(end);
        input.focus();
        var pos = start + text.length;
        try { input.setSelectionRange(pos, pos); } catch (ignored) { /* 部分浏览器不支持 */ }
    }

    /* 图片点击查看原图：评论、动态、私信、房间聊天的图片统一走同一层遮罩。 */
    var ZOOM_SELECTOR = '.comment-image, .post-media, .detail-media, .chat-media-image, .room-chat-image';
    var lightboxOpen = false;

    function openLightbox(src, alt) {
        if (!src || lightboxOpen) { return; }
        lightboxOpen = true;
        var mask = node('div', 'image-lightbox');
        var img = node('img');
        img.src = src;
        img.alt = alt || '查看原图';
        var close = node('button', 'image-lightbox-close', '×');
        close.type = 'button';
        close.title = '关闭（Esc）';
        mask.appendChild(img);
        mask.appendChild(close);
        mask.appendChild(node('div', 'image-lightbox-tip', '点击任意处或按 Esc 关闭'));
        document.body.appendChild(mask);
        document.body.style.overflow = 'hidden';

        function shut() {
            lightboxOpen = false;
            document.body.style.overflow = '';
            mask.remove();
            document.removeEventListener('keydown', onKey);
        }
        function onKey(evt) {
            if (evt.key === 'Escape') { shut(); }
        }
        mask.addEventListener('click', shut);
        document.addEventListener('keydown', onKey);
    }

    function bindLightbox() {
        if (document._yqbLightboxBound) { return; }
        document._yqbLightboxBound = true;
        document.addEventListener('click', function (evt) {
            var target = evt.target;
            if (!target || target.tagName !== 'IMG') { return; }
            if (!target.matches || !target.matches(ZOOM_SELECTOR)) { return; }
            evt.preventDefault();
            openLightbox(target.currentSrc || target.src, target.alt);
        });
    }

    function fileSize(bytes) {
        if (bytes >= 1048576) { return (bytes / 1048576).toFixed(1) + ' MB'; }
        return Math.max(1, Math.round(bytes / 1024)) + ' KB';
    }

    function renderPreview(root, state) {
        var box = root.querySelector('[data-composer-preview]');
        if (!box) { return; }
        box.innerHTML = '';
        var count = 0;
        if (state.image) {
            count++;
            var imageWrap = node('div', 'composer-attach composer-attach-image');
            var img = node('img');
            img.src = state.image.url;
            img.alt = state.image.file.name;
            imageWrap.appendChild(img);
            imageWrap.appendChild(removeButton(root, 'image'));
            box.appendChild(imageWrap);
        }
        if (state.file) {
            count++;
            var fileWrap = node('div', 'composer-attach composer-attach-file');
            fileWrap.appendChild(node('span', 'composer-file-ico', '📎'));
            var meta = node('span', 'composer-file-meta');
            meta.appendChild(node('b', null, state.file.name));
            meta.appendChild(node('small', null, fileSize(state.file.size)));
            fileWrap.appendChild(meta);
            fileWrap.appendChild(removeButton(root, 'file'));
            box.appendChild(fileWrap);
        }
        if (state.audio) {
            count++;
            var audioWrap = node('div', 'composer-attach composer-attach-audio');
            audioWrap.appendChild(node('span', 'composer-file-ico', '🎙️'));
            var audio = node('audio');
            audio.controls = true;
            audio.src = state.audio.url;
            audioWrap.appendChild(audio);
            audioWrap.appendChild(removeButton(root, 'audio'));
            box.appendChild(audioWrap);
        }
        box.hidden = count === 0;
    }

    function removeButton(root, kind) {
        var btn = node('button', 'composer-attach-remove', '×');
        btn.type = 'button';
        btn.title = '移除';
        btn.addEventListener('click', function () {
            var state = root._composerState;
            if (kind === 'image') {
                state.image = null;
                var input = root.querySelector('[data-composer-image]');
                if (input) { input.value = ''; }
            } else if (kind === 'file') {
                state.file = null;
                var fileInput = root.querySelector('[data-composer-file]');
                if (fileInput) { fileInput.value = ''; }
            } else {
                state.audio = null;
            }
            renderPreview(root, state);
        });
        return btn;
    }

    function init(root) {
        if (!root || root._composerReady) { return; }
        root._composerReady = true;
        root._composerState = { image: null, file: null, audio: null };
        var input = root.querySelector('[data-composer-input]');
        var imageInput = root.querySelector('[data-composer-image]');
        var fileInput = root.querySelector('[data-composer-file]');
        var emojiBtn = root.querySelector('[data-composer-emoji]');
        var voiceBtn = root.querySelector('[data-composer-voice]');

        if (emojiBtn && input) {
            var panel = buildEmojiPanel(root, input);
            panel.hidden = true;
            root.appendChild(panel);
            emojiBtn.addEventListener('click', function (evt) {
                evt.stopPropagation();
                panel.hidden = !panel.hidden;
                emojiBtn.classList.toggle('active', !panel.hidden);
            });
            document.addEventListener('click', function (evt) {
                if (!panel.hidden && !panel.contains(evt.target) && evt.target !== emojiBtn) {
                    panel.hidden = true;
                    emojiBtn.classList.remove('active');
                }
            });
            document.addEventListener('keydown', function (evt) {
                if (evt.key === 'Escape' && !panel.hidden) {
                    panel.hidden = true;
                    emojiBtn.classList.remove('active');
                }
            });
        }

        if (imageInput) {
            imageInput.addEventListener('change', function () {
                var file = imageInput.files && imageInput.files[0];
                if (!file) { return; }
                if (!/^image\//.test(file.type)) {
                    window.YQB.toast('请选择图片文件', 'err');
                    imageInput.value = '';
                    return;
                }
                if (file.size > 5 * 1024 * 1024) {
                    window.YQB.toast('图片不能超过 5MB', 'err');
                    imageInput.value = '';
                    return;
                }
                root._composerState.image = { file: file, url: URL.createObjectURL(file) };
                renderPreview(root, root._composerState);
            });
        }

        if (fileInput) {
            fileInput.addEventListener('change', function () {
                var file = fileInput.files && fileInput.files[0];
                if (!file) { return; }
                if (file.size > 20 * 1024 * 1024) {
                    window.YQB.toast('文件不能超过 20MB', 'err');
                    fileInput.value = '';
                    return;
                }
                root._composerState.file = file;
                renderPreview(root, root._composerState);
            });
        }

        if (voiceBtn) {
            initVoice(root, voiceBtn);
        }
    }

    function initVoice(root, btn) {
        if (!navigator.mediaDevices || !window.MediaRecorder) {
            btn.disabled = true;
            btn.title = '当前浏览器不支持录音';
            return;
        }
        var recorder = null;
        var chunks = [];
        var streamRef = null;
        btn.addEventListener('click', function () {
            if (recorder && recorder.state === 'recording') {
                recorder.stop();
                return;
            }
            navigator.mediaDevices.getUserMedia({ audio: true }).then(function (stream) {
                streamRef = stream;
                chunks = [];
                recorder = new MediaRecorder(stream);
                recorder.ondataavailable = function (evt) {
                    if (evt.data && evt.data.size > 0) { chunks.push(evt.data); }
                };
                recorder.onstop = function () {
                    if (streamRef) { streamRef.getTracks().forEach(function (t) { t.stop(); }); }
                    btn.classList.remove('recording');
                    btn.textContent = '🎙️ 语音';
                    var blob = new Blob(chunks, { type: 'audio/webm' });
                    if (blob.size < 800) {
                        window.YQB.toast('录音太短了', 'err');
                        return;
                    }
                    root._composerState.audio = { blob: blob, url: URL.createObjectURL(blob) };
                    renderPreview(root, root._composerState);
                };
                recorder.start();
                btn.classList.add('recording');
                btn.textContent = '⏹ 停止';
                window.YQB.toast('正在录音，再次点击结束', 'ok');
            }).catch(function () {
                window.YQB.toast('无法使用麦克风，请检查浏览器权限', 'err');
            });
        });
    }

    function buildFormData(root) {
        var form = root.tagName === 'FORM' ? root : root.closest('form');
        var fd = form ? new FormData(form) : new FormData();
        var state = root._composerState || {};
        if (state.audio && state.audio.blob) {
            fd.append('audio', state.audio.blob, 'voice.webm');
        }
        return fd;
    }

    function hasContent(root) {
        var input = root.querySelector('[data-composer-input]');
        var state = root._composerState || {};
        return !!((input && input.value.trim()) || state.image || state.file || state.audio);
    }

    function reset(root) {
        var input = root.querySelector('[data-composer-input]');
        if (input) { input.value = ''; }
        var image = root.querySelector('[data-composer-image]');
        var file = root.querySelector('[data-composer-file]');
        if (image) { image.value = ''; }
        if (file) { file.value = ''; }
        root._composerState = { image: null, file: null, audio: null };
        renderPreview(root, root._composerState);
    }

    function prompt(options) {
        options = options || {};
        return new Promise(function (resolve) {
            var mask = node('div', 'social-modal-mask');
            var dialog = node('div', 'social-modal');
            var head = node('div', 'social-modal-head');
            head.appendChild(node('h3', null, options.title || '请输入'));
            var close = node('button', 'social-modal-close', '×');
            close.type = 'button';
            head.appendChild(close);
            dialog.appendChild(head);
            if (options.hint) { dialog.appendChild(node('p', 'social-modal-hint', options.hint)); }
            var category = null;
            if (Array.isArray(options.categories) && options.categories.length) {
                category = node('select', 'input social-modal-category');
                category.style.marginBottom = '10px';
                options.categories.forEach(function (item) {
                    var option = node('option', null, item);
                    option.value = item;
                    category.appendChild(option);
                });
                dialog.appendChild(category);
            }
            var textarea = node('textarea', 'input social-modal-input');
            textarea.rows = 4;
            textarea.maxLength = options.maxLength || 200;
            textarea.placeholder = options.placeholder || '';
            dialog.appendChild(textarea);
            var foot = node('div', 'social-modal-foot');
            var cancel = node('button', 'btn btn-ghost btn-sm', '取消');
            cancel.type = 'button';
            var ok = node('button', 'btn btn-primary btn-sm', options.confirmText || '提交');
            ok.type = 'button';
            foot.appendChild(cancel);
            foot.appendChild(ok);
            dialog.appendChild(foot);
            mask.appendChild(dialog);
            document.body.appendChild(mask);
            setTimeout(function () { textarea.focus(); }, 30);
            function finish(value) {
                mask.remove();
                resolve(value);
            }
            close.addEventListener('click', function () { finish(null); });
            cancel.addEventListener('click', function () { finish(null); });
            mask.addEventListener('click', function (evt) {
                if (evt.target === mask) { finish(null); }
            });
            ok.addEventListener('click', function () {
                var value = textarea.value.trim();
                if (!value) {
                    window.YQB.toast('请填写内容', 'err');
                    return;
                }
                finish(category ? { category: category.value, reason: value } : value);
            });
        });
    }

    window.YQBComposer = {
        emoji: EMOJI,
        init: init,
        build: buildFormData,
        hasContent: hasContent,
        reset: reset,
        prompt: prompt,
        zoom: openLightbox
    };

    function boot() {
        Array.prototype.forEach.call(document.querySelectorAll('[data-composer]'), init);
        bindLightbox();
    }
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', boot);
    } else {
        boot();
    }
})();
