/* 伴伴 AI 助手 · 悬浮聊天窗口交互 */
(function () {
    'use strict';
    var ctx = window.__CTX__ || '';
    var fab = document.getElementById('bbFab');
    var panel = document.getElementById('bbPanel');
    if (!fab || !panel) return;

    var scroll = document.getElementById('bbScroll');
    var historyPanel = document.getElementById('bbHistory');
    var historyList = document.getElementById('bbHistoryList');
    var input = document.getElementById('bbInput');
    var sendBtn = document.getElementById('bbSendBtn');
    var closeBtn = document.getElementById('bbCloseBtn');
    var historyBtn = document.getElementById('bbHistoryBtn');
    var newBtn = document.getElementById('bbNewBtn');
    var quick = document.getElementById('bbQuick');

    var sessionId = parseInt(localStorage.getItem('bb_sid') || '0', 10) || 0;
    var sending = false;
    var initialized = false;

    var WELCOME_HTML = '嗨，我是伴伴，你的专属共伴小助手！\n\n'
        + '想找个一起上岸的学习小队？想开个房间和朋友听歌观影共读？告诉我你的想法，我来帮你匹配最合适的目标和房间。\n\n'
        + '备考、专注、打卡、找搭子——<b>有伴伴在一起不孤单～</b>';

    function make(tag, cls, text) {
        var node = document.createElement(tag);
        if (cls) node.className = cls;
        if (text !== undefined && text !== null) node.textContent = text;
        return node;
    }

    function miniAvatar() {
        var span = make('span', 'bb-mini-avatar');
        var img = make('img', 'bb-avatar-img');
        img.src = ctx + '/static/images/banban.jpg';
        img.alt = '伴伴';
        span.appendChild(img);
        return span;
    }

    function scrollBottom() {
        scroll.scrollTop = scroll.scrollHeight;
    }

    function clearMessages() {
        while (scroll.firstChild) scroll.removeChild(scroll.firstChild);
    }

    function showWelcome() {
        clearMessages();
        var row = make('div', 'bb-row bot');
        row.appendChild(miniAvatar());
        var col = make('div', 'bb-col');
        var bubble = make('div', 'bb-bubble');
        bubble.innerHTML = WELCOME_HTML;
        col.appendChild(bubble);
        row.appendChild(col);
        scroll.appendChild(row);
        scrollBottom();
    }

    function addMessage(role, content, recs, mode) {
        if (mode === 'keyword') {
            scroll.appendChild(make('div', 'bb-degraded', '当前为关键词匹配模式，回答可能不够准确'));
        }
        var mine = role === 'USER';
        var row = make('div', 'bb-row ' + (mine ? 'mine' : 'bot'));
        if (!mine) row.appendChild(miniAvatar());
        var col = make('div', 'bb-col');
        var bubble = make('div', 'bb-bubble', content);
        col.appendChild(bubble);
        if (recs && recs.length) {
            var recBox = make('div', 'bb-recs');
            recs.forEach(function (rec) {
                var card = make('div', 'bb-rec');
                card.appendChild(make('div', 'bb-rec-icon', rec.icon || '📘'));
                var main = make('div', 'bb-rec-main');
                main.appendChild(make('div', 'bb-rec-title', rec.title || ''));
                main.appendChild(make('div', 'bb-rec-desc', rec.desc || ''));
                card.appendChild(main);
                var btn = make('button', 'bb-rec-btn', rec.action || '查看');
                btn.type = 'button';
                btn.addEventListener('click', function () {
                    if (rec.url) window.location.href = ctx + rec.url;
                });
                card.appendChild(btn);
                recBox.appendChild(card);
            });
            col.appendChild(recBox);
        }
        row.appendChild(col);
        scroll.appendChild(row);
        scrollBottom();
    }

    function showTyping() {
        var row = make('div', 'bb-row bot typing');
        row.appendChild(miniAvatar());
        var col = make('div', 'bb-col');
        var bubble = make('div', 'bb-bubble', '伴伴正在想…');
        col.appendChild(bubble);
        row.appendChild(col);
        scroll.appendChild(row);
        scrollBottom();
        return row;
    }

    function api(path, options) {
        var opts = options || {};
        opts.headers = opts.headers || {};
        opts.headers['X-Requested-With'] = 'XMLHttpRequest';
        opts.credentials = 'same-origin';
        return fetch(ctx + '/assistant' + path, opts).then(function (r) {
            return r.json();
        });
    }

    function send(text) {
        text = (text || '').trim();
        if (!text || sending) return;
        sending = true;
        sendBtn.disabled = true;
        addMessage('USER', text, null, null);
        input.value = '';
        var typing = showTyping();
        api('/chat', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json;charset=UTF-8' },
            body: JSON.stringify({ sessionId: sessionId, message: text })
        }).then(function (json) {
            if (typing.parentNode) typing.parentNode.removeChild(typing);
            if (json.code !== 0) {
                addMessage('ASSISTANT', json.msg || '我这边出了点小状况，请再试一次～', null, null);
                return;
            }
            var data = json.data || {};
            if (data.sessionId) {
                sessionId = data.sessionId;
                localStorage.setItem('bb_sid', String(sessionId));
            }
            addMessage('ASSISTANT', data.reply || '……', data.recommendations, data.mode);
        }).catch(function () {
            if (typing.parentNode) typing.parentNode.removeChild(typing);
            addMessage('ASSISTANT', '网络好像开小差了，请再试一次～', null, null);
        }).then(function () {
            sending = false;
            sendBtn.disabled = false;
            scrollBottom();
        });
    }

    function renderSessions(list) {
        historyList.innerHTML = '';
        if (!list || !list.length) {
            historyList.appendChild(make('div', 'bb-history-empty', '还没有聊天记录，和伴伴聊几句吧～'));
            return;
        }
        list.forEach(function (s) {
            var item = make('div', 'bb-session' + (s.session_id === sessionId ? ' active' : ''));
            var main = make('div', 'bb-session-main');
            main.appendChild(make('div', 'bb-session-title', s.title || '新对话'));
            main.appendChild(make('div', 'bb-session-time', s.updated_at || ''));
            item.appendChild(main);
            var del = make('button', 'bb-session-del', '✕');
            del.type = 'button';
            del.title = '删除该对话';
            del.addEventListener('click', function (e) {
                e.stopPropagation();
                api('/delete', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json;charset=UTF-8' },
                    body: JSON.stringify({ sessionId: s.session_id })
                }).then(function (json) {
                    if (json.code === 0) {
                        if (s.session_id === sessionId) {
                            sessionId = 0;
                            localStorage.removeItem('bb_sid');
                            showWelcome();
                        }
                        renderSessions(list.filter(function (x) { return x.session_id !== s.session_id; }));
                    }
                });
            });
            item.appendChild(del);
            item.addEventListener('click', function () { loadSession(s.session_id); });
            historyList.appendChild(item);
        });
    }

    function loadSession(id) {
        api('/messages?id=' + encodeURIComponent(id)).then(function (json) {
            if (json.code !== 0 || !json.data) return;
            sessionId = id;
            localStorage.setItem('bb_sid', String(id));
            clearMessages();
            var messages = json.data.messages || [];
            if (!messages.length) {
                showWelcome();
            } else {
                messages.forEach(function (m) {
                    addMessage(m.role, m.content, m.recommendations, m.mode);
                });
            }
            historyPanel.hidden = true;
        });
    }

    function openPanel() {
        panel.hidden = false;
        fab.hidden = true;
        if (!initialized) {
            initialized = true;
            if (sessionId > 0) {
                api('/messages?id=' + sessionId).then(function (json) {
                    if (json.code === 0 && json.data) {
                        clearMessages();
                        var messages = json.data.messages || [];
                        if (messages.length) {
                            messages.forEach(function (m) {
                                addMessage(m.role, m.content, m.recommendations, m.mode);
                            });
                            return;
                        }
                    }
                    sessionId = 0;
                    localStorage.removeItem('bb_sid');
                    showWelcome();
                }).catch(function () { showWelcome(); });
            } else {
                showWelcome();
            }
        }
        setTimeout(function () { input.focus(); }, 60);
    }

    function closePanel() {
        panel.hidden = true;
        fab.hidden = false;
        historyPanel.hidden = true;
    }

    fab.addEventListener('click', openPanel);
    closeBtn.addEventListener('click', closePanel);
    sendBtn.addEventListener('click', function () { send(input.value); });
    input.addEventListener('keydown', function (e) {
        if (e.key === 'Enter' && !e.shiftKey) {
            e.preventDefault();
            send(input.value);
        }
    });

    historyBtn.addEventListener('click', function () {
        historyPanel.hidden = !historyPanel.hidden;
        if (!historyPanel.hidden) {
            api('/sessions').then(function (json) {
                if (json.code === 0) renderSessions(json.data || []);
            });
        }
    });
    historyPanel.querySelector('.bb-history-close').addEventListener('click', function () {
        historyPanel.hidden = true;
    });

    newBtn.addEventListener('click', function () {
        api('/new', { method: 'POST' }).then(function (json) {
            if (json.code === 0) {
                sessionId = json.data.sessionId;
                localStorage.setItem('bb_sid', String(sessionId));
                historyPanel.hidden = true;
                showWelcome();
                input.focus();
            }
        });
    });

    quick.addEventListener('click', function (e) {
        var btn = e.target.closest('button[data-q]');
        if (btn) send(btn.getAttribute('data-q'));
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && !panel.hidden) closePanel();
    });
})();
