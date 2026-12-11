(function () {
    'use strict';

    var ctx = window.__CTX__ || '';

    function qs(sel, root) {
        return (root || document).querySelector(sel);
    }

    function qsa(sel, root) {
        return Array.prototype.slice.call((root || document).querySelectorAll(sel));
    }

    window.YQB = {
        ctx: ctx,
        post: function (url, data) {
            var body = new URLSearchParams();
            Object.keys(data || {}).forEach(function (key) {
                if (data[key] !== undefined && data[key] !== null) {
                    body.append(key, data[key]);
                }
            });
            return fetch(ctx + url, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8',
                    'X-Requested-With': 'XMLHttpRequest',
                    'Accept': 'application/json'
                },
                body: body.toString()
            }).then(function (resp) {
                return resp.json().catch(function () {
                    return { code: resp.status, msg: '服务器开小差了，请稍后再试' };
                });
            }).catch(function () {
                return { code: 500, msg: '网络异常，请检查连接' };
            });
        },
        toast: function (msg, type) {
            var wrap = qs('.flash-wrap');
            if (!wrap) {
                wrap = document.createElement('div');
                wrap.className = 'flash-wrap';
                document.body.appendChild(wrap);
            }
            var el = document.createElement('div');
            el.className = 'flash ' + (type || 'ok');
            el.textContent = msg;
            wrap.appendChild(el);
            setTimeout(function () {
                el.style.transition = 'opacity .35s';
                el.style.opacity = '0';
                setTimeout(function () { el.remove(); }, 360);
            }, 3200);
        },
        confirmAction: function (message) {
            return window.confirm(message);
        },
        formatClock: function (totalSeconds) {
            var s = Math.max(0, Math.floor(totalSeconds));
            var h = Math.floor(s / 3600);
            var m = Math.floor((s % 3600) / 60);
            var sec = s % 60;
            function pad(n) { return (n < 10 ? '0' : '') + n; }
            return (h > 0 ? pad(h) + ':' : '') + pad(m) + ':' + pad(sec);
        },
        /** 动态点赞 / 收藏按钮统一绑定；guest 为 true 时点击跳登录。 */
        bindPostActions: function (options) {
            options = options || {};
            var guest = !!options.guest;
            var loginUrl = options.loginUrl || (ctx + '/login');

            function needLogin() {
                if (guest) {
                    window.location.href = loginUrl;
                    return true;
                }
                return false;
            }

            function send(action, postId, onOk) {
                YQB.post('/discover', { action: action, postId: postId }).then(function (res) {
                    if (res.code !== 0) {
                        YQB.toast(res.msg || '操作失败', 'err');
                        return;
                    }
                    onOk(res.data || {});
                });
            }

            qsa('[data-post-like]').forEach(function (btn) {
                btn.addEventListener('click', function (evt) {
                    evt.stopPropagation();
                    evt.preventDefault();
                    if (needLogin()) { return; }
                    send('post/like', btn.getAttribute('data-post-like'), function (data) {
                        btn.classList.toggle('active', !!data.liked);
                        var ico = qs('[data-like-ico]', btn);
                        if (ico) { ico.textContent = data.liked ? '❤️' : '🤍'; }
                        var num = qs('[data-like-count]', btn);
                        if (num && typeof data.count === 'number') { num.textContent = data.count; }
                    });
                });
            });

            qsa('[data-post-favorite]').forEach(function (btn) {
                btn.addEventListener('click', function (evt) {
                    evt.stopPropagation();
                    evt.preventDefault();
                    if (needLogin()) { return; }
                    send('post/favorite', btn.getAttribute('data-post-favorite'), function (data) {
                        btn.classList.toggle('active', !!data.favorited);
                        var ico = qs('[data-favorite-ico]', btn);
                        if (ico) { ico.textContent = data.favorited ? '⭐' : '☆'; }
                        var num = qs('[data-favorite-count]', btn);
                        if (num && typeof data.count === 'number') { num.textContent = data.count; }
                        YQB.toast(data.favorited ? '已收藏，可在「我的收藏」查看' : '已取消收藏', 'ok');
                    });
                });
            });
        }
    };

    // 深色模式
    var root = document.documentElement;
    var themeBtn = qs('[data-theme-toggle]');
    if (themeBtn) {
        themeBtn.addEventListener('click', function () {
            var next = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
            root.setAttribute('data-theme', next);
            document.cookie = 'theme=' + next + ';path=/;max-age=31536000';
            themeBtn.textContent = next === 'dark' ? '☀️' : '🌙';
        });
    }

    // 顶部提示自动消失
    setTimeout(function () {
        qsa('.flash').forEach(function (el) {
            el.style.transition = 'opacity .4s';
            el.style.opacity = '0';
            setTimeout(function () { el.remove(); }, 420);
        });
    }, 3800);

    // 通用标签页
    qsa('[data-tabs]').forEach(function (group) {
        var buttons = qsa('.tab-btn', group);
        buttons.forEach(function (btn) {
            btn.addEventListener('click', function () {
                buttons.forEach(function (b) { b.classList.remove('active'); });
                btn.classList.add('active');
                var target = btn.getAttribute('data-tab');
                qsa('[data-panel]').forEach(function (panel) {
                    panel.classList.toggle('active', panel.getAttribute('data-panel') === target);
                });
            });
        });
    });

    // 通用确认后提交表单
    qsa('form[data-confirm]').forEach(function (form) {
        form.addEventListener('submit', function (e) {
            if (!window.confirm(form.getAttribute('data-confirm'))) {
                e.preventDefault();
            }
        });
    });

    // 空选择时禁用提交
    qsa('select[data-autosubmit]').forEach(function (select) {
        select.addEventListener('change', function () {
            if (select.form) { select.form.submit(); }
        });
    });

    // 房间实时在线人数：房间页定时心跳 + 列表卡片定时轮询
    (function () {
        var INTERVAL = 15000;
        var roomPage = qs('[data-room-id]');
        var cards = qsa('[data-online-room]');
        if (!roomPage && cards.length === 0) { return; }

        function updateCards() {
            if (document.hidden || cards.length === 0) { return; }
            var ids = [];
            cards.forEach(function (el) {
                var id = el.getAttribute('data-online-room');
                if (id && ids.indexOf(id) === -1) { ids.push(id); }
            });
            if (ids.length === 0) { return; }
            fetch(ctx + '/room/presence?ids=' + encodeURIComponent(ids.join(',')), {
                cache: 'no-store',
                headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
            }).then(function (r) { return r.json(); }).then(function (res) {
                if (!res || res.code !== 0 || !res.data) { return; }
                cards.forEach(function (el) {
                    var n = res.data[el.getAttribute('data-online-room')];
                    if (typeof n !== 'number') { return; }
                    el.setAttribute('data-online', n);
                    var label = qs('[data-online-text]', el);
                    if (label) { label.textContent = n + ' 人在线'; }
                });
            }).catch(function () { });
        }

        if (roomPage) {
            var roomId = roomPage.getAttribute('data-room-id');
            var ping = function () {
                if (document.hidden || !roomId) { return; }
                window.YQB.post('/room/presence/ping', { roomId: roomId });
            };
            ping();
            setInterval(ping, INTERVAL);
            document.addEventListener('visibilitychange', function () {
                if (!document.hidden) { ping(); updateCards(); }
            });
            window.addEventListener('pagehide', function () {
                window.YQB.post('/room/presence/leave', { roomId: roomId });
            });
        }

        updateCards();
        setInterval(updateCards, INTERVAL);
    })();
})();
