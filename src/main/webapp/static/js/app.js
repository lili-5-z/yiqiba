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
                        springPop(btn);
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
                        springPop(btn);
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
            themeBtn.setAttribute('aria-checked', next === 'dark' ? 'true' : 'false');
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
        select.dataset.bound = '1';
        select.addEventListener('change', function () {
            if (!select.form) { return; }
            // 用 requestSubmit 触发 submit 事件，筛选才能走局部刷新
            if (select.form.requestSubmit) { select.form.requestSubmit(); } else { select.form.submit(); }
        });
    });

    // 全站在线：每个页面按标签页发送心跳，关闭页面时立即上报离开
    (function () {
        var tabId = '';
        try {
            tabId = sessionStorage.getItem('yq_tab_id') || '';
            if (!tabId) {
                tabId = 't' + Date.now().toString(36) + Math.random().toString(36).slice(2, 10);
                sessionStorage.setItem('yq_tab_id', tabId);
            }
        } catch (e) {
            tabId = 't' + Date.now().toString(36) + Math.random().toString(36).slice(2, 10);
        }
        var updateNodes = function (count) {
            if (typeof count !== 'number') { return; }
            qsa('[data-online-count], [data-online-stat]').forEach(function (el) {
                el.textContent = String(count);
            });
        };
        var heartbeat = function () {
            fetch(ctx + '/online/heartbeat?tab=' + encodeURIComponent(tabId), {
                cache: 'no-store',
                keepalive: true,
                headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
            }).then(function (r) { return r.json(); }).then(function (res) {
                if (res && res.code === 0) { updateNodes(res.data); }
            }).catch(function () { });
        };
        var leave = function () {
            var url = ctx + '/online/leave?tab=' + encodeURIComponent(tabId);
            if (navigator.sendBeacon) {
                navigator.sendBeacon(url);
            } else {
                fetch(url, { method: 'POST', keepalive: true, headers: { 'Accept': 'application/json' } }).catch(function () { });
            }
        };
        heartbeat();
        setInterval(heartbeat, 10000);
        document.addEventListener('visibilitychange', function () {
            if (!document.hidden) { heartbeat(); }
        });
        window.addEventListener('pagehide', function () { leave(); });
        window.addEventListener('pageshow', function (e) {
            if (e.persisted) { heartbeat(); }
        });
    })();

    // 全站在线人数：首屏渲染后定时拉取，登录/访客进出无需刷新页面
    (function () {
        var nodes = qsa('[data-online-count], [data-online-stat]');
        if (nodes.length === 0) { return; }
        var refresh = function () {
            if (document.hidden) { return; }
            fetch(ctx + '/online/count', {
                cache: 'no-store',
                headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
            }).then(function (r) { return r.json(); }).then(function (res) {
                if (!res || res.code !== 0 || typeof res.data !== 'number') { return; }
                nodes.forEach(function (el) { el.textContent = String(res.data); });
            }).catch(function () { });
        };
        // 等首页数字滚动动画结束后再接管，避免首屏数字被覆盖
        setTimeout(refresh, 1500);
        setInterval(refresh, 5000);
        document.addEventListener('visibilitychange', function () {
            if (!document.hidden) { refresh(); }
        });
    })();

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

    // ============================================================
    // 动效系统（首页 / 登录注册页）
    // #11 页面转场  #16 磁吸按钮
    // #18 错峰入场  #19 弹性回弹  #20 缓动由 CSS 变量统一提供
    // ============================================================
    var reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

    // #19 弹性回弹：点赞 / 收藏切换时弹一下
    function springPop(el) {
        if (!el || reduceMotion.matches) { return; }
        el.classList.remove('yq-pop');
        void el.offsetWidth;
        el.classList.add('yq-pop');
        setTimeout(function () { el.classList.remove('yq-pop'); }, 480);
    }

    // #11 页面转场：站内跳转先淡出上移，新页淡入
    (function pageTransition() {
        if (reduceMotion.matches) { return; }
        if (!document.documentElement.classList.contains('js-motion')) { return; }

        window.addEventListener('pageshow', function (e) {
            if (e.persisted) { document.body.classList.remove('is-leaving'); }
        });

        document.addEventListener('click', function (e) {
            if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) { return; }
            var link = e.target && e.target.closest ? e.target.closest('a[href]') : null;
            if (!link) { return; }
            // 空间左侧导航与消息会话走局部切换，不做整页转场
            if (link.closest('.space-side-nav, .msg-side')) { return; }
            if (link.target && link.target !== '_self') { return; }
            if (link.hasAttribute('download')) { return; }
            var href = link.getAttribute('href');
            if (!href || href.charAt(0) === '#' || /^(mailto:|tel:|javascript:)/i.test(href)) { return; }
            var url;
            try { url = new URL(link.href, window.location.href); } catch (err) { return; }
            if (url.origin !== window.location.origin) { return; }
            if (url.pathname === window.location.pathname && url.search === window.location.search) { return; }
            e.preventDefault();
            document.body.classList.add('is-leaving');
            setTimeout(function () { window.location.href = url.href; }, 200);
        });
    })();

    // #16 磁吸按钮：靠近时轻微位移，离开回弹
    (function magneticButtons() {
        if (reduceMotion.matches) { return; }
        qsa('[data-magnetic]').forEach(function (el) {
            var strength = 7;
            el.addEventListener('pointermove', function (e) {
                if (e.pointerType === 'touch') { return; }
                var rect = el.getBoundingClientRect();
                var dx = (e.clientX - (rect.left + rect.width / 2)) / (rect.width / 2);
                var dy = (e.clientY - (rect.top + rect.height / 2)) / (rect.height / 2);
                el.classList.add('is-pulling');
                el.style.transform = 'translate3d(' + (dx * strength).toFixed(2) + 'px,' + (dy * strength * 0.7).toFixed(2) + 'px,0)';
            });
            el.addEventListener('pointerleave', function () {
                el.classList.remove('is-pulling');
                el.style.transform = '';
            });
        });
    })();

    // 兜底：IntersectionObserver 在低帧率/后台标签页可能迟迟不回调，
    // 用滚动事件补一次检查，保证进入视口的内容一定会显示出来
    function revealFallback(nodes) {
        var pending = nodes.slice();
        var ticking = false;
        function check() {
            ticking = false;
            var vh = window.innerHeight || 900;
            pending = pending.filter(function (el) {
                if (el.classList.contains('is-in')) { return false; }
                var rect = el.getBoundingClientRect();
                if (rect.top < vh * 0.96 && rect.bottom > 0) {
                    el.classList.add('is-in');
                    return false;
                }
                return true;
            });
            if (!pending.length) {
                window.removeEventListener('scroll', onScroll);
                window.removeEventListener('resize', onScroll);
            }
        }
        function onScroll() {
            if (ticking) { return; }
            ticking = true;
            requestAnimationFrame(check);
        }
        window.addEventListener('scroll', onScroll, { passive: true });
        window.addEventListener('resize', onScroll);
        requestAnimationFrame(check);
        setTimeout(check, 600);
    }

    // #18 错峰入场 + 数字滚动：进入视口后按 --i 依次浮现
    (function scrollReveal() {
        var items = qsa('[data-reveal], [data-count]');
        if (!items.length) { return; }

        function countUp(el) {
            var target = parseFloat(el.getAttribute('data-count'));
            if (isNaN(target)) { return; }
            if (reduceMotion.matches) { el.textContent = String(target); return; }
            var duration = 900;
            var start = performance.now();
            var done = false;
            function finish() {
                if (done) { return; }
                done = true;
                el.textContent = String(target);
            }
            function step() {
                if (done) { return; }
                var p = Math.min(1, (performance.now() - start) / duration);
                var eased = 1 - Math.pow(1 - p, 3);
                el.textContent = String(Math.round(target * eased));
                if (p < 1) { requestAnimationFrame(step); } else { finish(); }
            }
            el.textContent = '0';
            requestAnimationFrame(step);
            // 帧被主线程占满时兜底，保证最终值一定正确
            setTimeout(finish, duration + 400);
        }

        function show(el) {
            el.classList.add('is-in');
            if (el.hasAttribute('data-count')) { countUp(el); }
        }

        if (reduceMotion.matches || !('IntersectionObserver' in window)) {
            items.forEach(show);
            return;
        }

        var io = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (!entry.isIntersecting) { return; }
                show(entry.target);
                io.unobserve(entry.target);
            });
        }, { threshold: 0.16, rootMargin: '0px 0px -6% 0px' });

        items.forEach(function (el) { io.observe(el); });
        revealFallback(items);
    })();

    // #18 逐词揭示：大字号标语在进入视口后按阅读顺序逐个点亮
    (function taglineReveal() {
        var words = qsa('.yq-tagline .w');
        if (!words.length) { return; }
        if (reduceMotion.matches || !('IntersectionObserver' in window)) {
            words.forEach(function (w) { w.classList.add('on'); });
            return;
        }
        var section = words[0].closest('.yq-tagline') || words[0];
        var io = new IntersectionObserver(function (entries) {
            if (!entries[0].isIntersecting) { return; }
            io.disconnect();
            words.forEach(function (w, i) {
                setTimeout(function () { w.classList.add('on'); }, i * 140);
            });
        }, { rootMargin: '-10% 0px -15% 0px', threshold: 0 });
        io.observe(section);
    })();

    // 全站通用错峰入场：目标 / 消息 / 动态详情页的列表与主区块自动挂滚动揭示
    (function autoReveal() {
        if (reduceMotion.matches || !('IntersectionObserver' in window)) { return; }
        var bg = document.documentElement.getAttribute('data-bg') || '';
        var selectorMap = {
            goals: '.goal-card, .page > section, .page .card',
            message: '.conv-item, .notice-item, .page > .card',
            'post-detail': '.detail-article, .detail-side > .card',
            space: '.space-card, .space-main > .card, .page > .card'
        };
        var selector = selectorMap[bg];
        if (!selector) { return; }
        var page = document.querySelector('.page');
        if (!page) { return; }
        var nodes = qsa(selector, page).filter(function (el) {
            return !el.hasAttribute('data-reveal');
        });
        if (!nodes.length) { return; }
        nodes.forEach(function (el, i) {
            el.setAttribute('data-reveal', '');
            if (!el.style.getPropertyValue('--i')) {
                el.style.setProperty('--i', String(i % 4));
            }
        });
        revealFallback(nodes);
    })();

    // 局部切换：我的空间左侧导航、消息页会话，切换时只换右侧内容，不整页刷新
    (function partialNav() {
        var configs = [
            { linkSel: '.space-side-nav a[href]', containerSel: '.space-main', navSel: '.space-side-nav', activeClass: 'on' },
            { linkSel: '.msg-side a[href]', containerSel: '.msg-main', navSel: '.msg-side', activeClass: 'active' }
        ];
        var executedScripts = {};
        qsa('script:not([src])').forEach(function (s) {
            executedScripts[s.textContent.trim().slice(0, 120)] = true;
        });

        function runNewScripts(doc) {
            var ran = 0;
            qsa('script:not([src])', doc).forEach(function (old) {
                var text = old.textContent.trim();
                if (!text) { return; }
                // 左侧导航等公共脚本只执行一次，避免重复绑定全局事件；
                // 页面专属脚本每次切换都要重新执行，否则回到本页时交互脚本缺失
                var shared = text.indexOf('__CTX__') !== -1 || text.indexOf('data-file-trigger') !== -1;
                var key = text.slice(0, 120);
                if (shared) {
                    if (executedScripts[key]) { return; }
                    executedScripts[key] = true;
                }
                var script = document.createElement('script');
                script.textContent = old.textContent;
                document.body.appendChild(script);
                ran++;
            });
            // 新内容里的脚本通常挂在 DOMContentLoaded 上，局部切换后要手动补一次
            if (ran) {
                try { document.dispatchEvent(new Event('DOMContentLoaded', { bubbles: true })); } catch (err) { }
            }
        }

        function syncActive(doc, cfg) {
            var nav = document.querySelector(cfg.navSel);
            var fresh = doc.querySelector(cfg.navSel);
            if (!nav || !fresh) { return; }
            var freshLinks = qsa('a[href]', fresh);
            qsa('a[href]', nav).forEach(function (cur) {
                var href = cur.getAttribute('href');
                var match = freshLinks.filter(function (a) { return a.getAttribute('href') === href; })[0];
                if (match) { cur.classList.toggle(cfg.activeClass, match.classList.contains(cfg.activeClass)); }
            });
        }

        // 空间局部切换时同步当前页的页面背景/框背景与左下角按钮状态
        function syncSpaceBg(doc, cfg) {
            if (cfg.containerSel !== '.space-main') { return; }
            ['spacePageBgStyle', 'spaceBoxBgStyle'].forEach(function (id) {
                var cur = document.getElementById(id);
                var next = doc.getElementById(id);
                if (next) {
                    if (!cur) {
                        cur = document.createElement('style');
                        cur.id = id;
                        document.body.appendChild(cur);
                    }
                    cur.textContent = next.textContent;
                } else if (cur && cur.parentNode) {
                    cur.parentNode.removeChild(cur);
                }
            });
            var actions = document.querySelector('.space-bg-actions');
            var freshActions = doc.querySelector('.space-bg-actions');
            if (actions && freshActions) {
                actions.innerHTML = freshActions.innerHTML;
                var base = freshActions.getAttribute('data-bg-actions');
                if (base) { actions.setAttribute('data-bg-actions', base); }
            }
        }

        function swap(url, cfg, pushHistory) {
            var container = document.querySelector(cfg.containerSel);
            if (!container) { window.location.href = url; return; }
            fetch(url, { credentials: 'same-origin', headers: { 'X-Requested-With': 'partial' } })
                .then(function (res) {
                    if (!res.ok) { throw new Error('status ' + res.status); }
                    return res.text();
                })
                .then(function (html) {
                    var doc = new DOMParser().parseFromString(html, 'text/html');
                    var fresh = doc.querySelector(cfg.containerSel);
                    if (!fresh) { window.location.href = url; return; }
                    container.innerHTML = fresh.innerHTML;
                    container.className = fresh.className;
                    syncActive(doc, cfg);
                    syncSpaceBg(doc, cfg);
                    runNewScripts(doc);
                    if (doc.title) { document.title = doc.title; }
                    if (pushHistory) { history.pushState({ partial: 1 }, '', url); }
                    container.scrollTop = 0;
                    window.scrollTo(0, 0);
                    // 用 Web Animations 做一次淡入，动画结束后元素回到自然状态，不会卡在透明
                    if (container.animate) {
                        container.animate([{ opacity: .35 }, { opacity: 1 }], { duration: 240, easing: 'cubic-bezier(.16,1,.3,1)' });
                    }
                })
                .catch(function () { window.location.href = url; });
        }

        configs.forEach(function (cfg) {
            document.addEventListener('click', function (e) {
                if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) { return; }
                if (!document.querySelector(cfg.containerSel)) { return; }
                var link = e.target.closest ? e.target.closest(cfg.linkSel) : null;
                if (!link || (link.target && link.target !== '_self')) { return; }
                var url = link.href;
                if (!url || url.indexOf(window.location.origin) !== 0) { return; }
                e.preventDefault();
                swap(url, cfg, true);
            });
        });

        window.addEventListener('popstate', function () {
            configs.forEach(function (cfg) {
                if (document.querySelector(cfg.containerSel)) { swap(window.location.href, cfg, false); }
            });
        });
    })();

    // 筛选 / 搜索 / 分页：同路径参数变化时只换 .page 内容，不整页刷新
    (function partialFilter() {
        var SKIP_SCRIPTS = ['__CTX__', 'data-file-trigger'];

        function filterPage() {
            var bg = document.documentElement.getAttribute('data-bg');
            if (bg !== 'rooms' && bg !== 'discover') { return null; }
            return document.querySelector('.page');
        }

        function samePath(target) {
            try {
                var url = new URL(target, window.location.href);
                if (url.origin !== window.location.origin) { return false; }
                if (url.pathname !== window.location.pathname) { return false; }
                if (/[?&]action=/.test(url.search)) { return false; }
                return true;
            } catch (err) { return false; }
        }

        function runPageScripts(doc) {
            qsa('script:not([src])', doc).forEach(function (old) {
                var text = old.textContent.trim();
                if (!text) { return; }
                for (var i = 0; i < SKIP_SCRIPTS.length; i++) {
                    if (text.indexOf(SKIP_SCRIPTS[i]) !== -1) { return; }
                }
                var script = document.createElement('script');
                script.textContent = old.textContent;
                document.body.appendChild(script);
            });
            try { document.dispatchEvent(new Event('DOMContentLoaded', { bubbles: true })); } catch (err) { }
        }

        function swap(url, pushHistory) {
            var page = filterPage();
            if (!page) { window.location.href = url; return; }
            fetch(url, { credentials: 'same-origin', headers: { 'X-Requested-With': 'partial' } })
                .then(function (res) {
                    if (!res.ok) { throw new Error('status ' + res.status); }
                    return res.text();
                })
                .then(function (html) {
                    var doc = new DOMParser().parseFromString(html, 'text/html');
                    var fresh = doc.querySelector('.page');
                    if (!fresh) { window.location.href = url; return; }
                    page.innerHTML = fresh.innerHTML;
                    page.className = fresh.className;
                    if (doc.title) { document.title = doc.title; }
                    if (pushHistory) { history.pushState({ partial: 1 }, '', url); }
                    window.scrollTo(0, 0);
                    runPageScripts(doc);
                    // 新内容直接显示：整页已经有一次淡入，不再等滚动揭示，避免内容空白
                    qsa('[data-reveal]').forEach(function (el) { el.classList.add('is-in'); });
                    if (page.animate) {
                        page.animate([{ opacity: .45 }, { opacity: 1 }], { duration: 220, easing: 'cubic-bezier(.16,1,.3,1)' });
                    }
                    bindAutosubmit();
                })
                .catch(function () { window.location.href = url; });
        }

        // 换内容后，新出现的下拉框要重新挂上自动提交
        function bindAutosubmit() {
            var current = filterPage();
            if (!current) { return; }
            qsa('select[data-autosubmit]', current).forEach(function (select) {
                if (select.dataset.bound) { return; }
                select.dataset.bound = '1';
                select.addEventListener('change', function () {
                    if (!select.form) { return; }
                    if (select.form.requestSubmit) { select.form.requestSubmit(); } else { select.form.submit(); }
                });
            });
        }

        document.addEventListener('click', function (e) {
            if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) { return; }
            if (!filterPage()) { return; }
            var link = e.target.closest ? e.target.closest('a[href]') : null;
            if (!link || (link.target && link.target !== '_self')) { return; }
            if (!samePath(link.href)) { return; }
            e.preventDefault();
            swap(link.href, true);
        }, true);

        document.addEventListener('submit', function (e) {
            if (!filterPage()) { return; }
            var form = e.target;
            if (!form || String(form.method).toLowerCase() !== 'get') { return; }
            // 富文本发布框（评论/私信/房间聊天）由各自脚本用 fetch 提交，
            // 不能被这里的同路径筛选局部刷新接管，否则会退化成 GET 并丢失 id 参数。
            if (form.closest('[data-composer], [data-ajax], [data-no-partial]')) { return; }
            if (!samePath(form.action || window.location.href)) { return; }
            e.preventDefault();
            var params = new URLSearchParams(new FormData(form)).toString();
            var base = (form.action || window.location.href).split('?')[0];
            swap(base + (params ? '?' + params : ''), true);
        }, true);

        window.addEventListener('popstate', function () {
            if (filterPage()) { swap(window.location.href, false); }
        });
    })();

    // 全站局部跳转：跨页导航也只换 .page 内容，导航栏不重建
    (function partialNavigate() {
        var page = document.querySelector('.page');
        if (!page) { return; }
        var SKIP_PATHS = /^\/(yiqiba\/)?(login|register|logout|admin|api|upload)/;
        var SKIP_SCRIPTS = ['__CTX__', 'data-file-trigger'];

        function navAllowed(url) {
            if (url.origin !== window.location.origin) { return false; }
            if (SKIP_PATHS.test(url.pathname)) { return false; }
            if (/\/room\/detail/.test(url.pathname)) { return false; }
            // 带 action 的页面（如发布/编辑动态）有页面专属表单与脚本，整页加载更稳妥
            if (/[?&]action=/.test(url.search)) { return false; }
            return true;
        }

        function runScripts(doc) {
            qsa('script:not([src])', doc).forEach(function (old) {
                var text = old.textContent.trim();
                if (!text) { return; }
                for (var i = 0; i < SKIP_SCRIPTS.length; i++) {
                    if (text.indexOf(SKIP_SCRIPTS[i]) !== -1) { return; }
                }
                var script = document.createElement('script');
                script.textContent = old.textContent;
                document.body.appendChild(script);
            });
        }

        function syncNav(doc) {
            var nav = document.querySelector('.nav-links');
            var fresh = doc.querySelector('.nav-links');
            if (!nav || !fresh) { return; }
            var freshLinks = qsa('a[href]', fresh);
            qsa('a[href]', nav).forEach(function (cur) {
                var match = freshLinks.filter(function (a) {
                    return a.getAttribute('href') === cur.getAttribute('href');
                })[0];
                cur.classList.toggle('active', !!(match && match.classList.contains('active')));
            });
        }

        function go(url, push) {
            fetch(url, { credentials: 'same-origin', headers: { 'X-Requested-With': 'partial' } })
                .then(function (res) {
                    if (!res.ok) { throw new Error('status ' + res.status); }
                    return res.text();
                })
                .then(function (html) {
                    var doc = new DOMParser().parseFromString(html, 'text/html');
                    var bg = doc.documentElement.getAttribute('data-bg') || '';
                    if (bg === 'admin' || bg === 'login') { window.location.href = url; return; }
                    var fresh = doc.querySelector('.page');
                    if (!fresh) { window.location.href = url; return; }
                    page.innerHTML = fresh.innerHTML;
                    page.className = fresh.className;
                    if (doc.documentElement.getAttribute('data-bg') !== null) {
                        document.documentElement.setAttribute('data-bg', bg);
                    }
                    if (doc.title) { document.title = doc.title; }
                    syncNav(doc);
                    if (push) { history.pushState({ nav: 1 }, '', url); }
                    window.scrollTo(0, 0);
                    runScripts(doc);
                    try { document.dispatchEvent(new Event('DOMContentLoaded', { bubbles: true })); } catch (err) { }
                    qsa('[data-reveal]').forEach(function (el) { el.classList.add('is-in'); });
                    qsa('select[data-autosubmit]').forEach(function (select) {
                        if (select.dataset.bound) { return; }
                        select.dataset.bound = '1';
                        select.addEventListener('change', function () {
                            if (!select.form) { return; }
                            if (select.form.requestSubmit) { select.form.requestSubmit(); } else { select.form.submit(); }
                        });
                    });
                    if (page.animate) {
                        page.animate([{ opacity: .55 }, { opacity: 1 }], { duration: 240, easing: 'cubic-bezier(.16,1,.3,1)' });
                    }
                })
                .catch(function () { window.location.href = url; });
        }

        document.addEventListener('click', function (e) {
            if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) { return; }
            var link = e.target.closest ? e.target.closest('a[href]') : null;
            if (!link || (link.target && link.target !== '_self') || link.hasAttribute('download')) { return; }
            if (link.closest('.space-side-nav, .msg-side')) { return; }
            var href = link.getAttribute('href');
            if (!href || href.charAt(0) === '#' || /^(mailto|tel|javascript):/i.test(href)) { return; }
            var url;
            try { url = new URL(link.href); } catch (err) { return; }
            if (!navAllowed(url)) { return; }
            if (url.pathname === window.location.pathname && url.search === window.location.search) { return; }
            e.preventDefault();
            go(url.href, true);
        }, true);

        window.addEventListener('popstate', function () { go(window.location.href, false); });
    })();

    // 后台局部切换：左侧菜单只换右侧内容区
    (function adminPartialNav() {
        var content = document.querySelector('.admin-main');
        if (!content) { return; }
        var SKIP_SCRIPTS = ['__CTX__', 'data-file-trigger'];

        function runScripts(doc) {
            qsa('script:not([src])', doc).forEach(function (old) {
                var text = old.textContent.trim();
                if (!text) { return; }
                for (var i = 0; i < SKIP_SCRIPTS.length; i++) {
                    if (text.indexOf(SKIP_SCRIPTS[i]) !== -1) { return; }
                }
                var script = document.createElement('script');
                script.textContent = old.textContent;
                document.body.appendChild(script);
            });
            try { document.dispatchEvent(new Event('DOMContentLoaded', { bubbles: true })); } catch (err) { }
        }

        function syncActive(doc) {
            var fresh = qsa('.admin-nav-link', doc);
            qsa('.admin-nav-link').forEach(function (cur) {
                var match = fresh.filter(function (a) {
                    return a.getAttribute('href') === cur.getAttribute('href');
                })[0];
                cur.classList.toggle('active', !!(match && match.classList.contains('active')));
            });
        }

        function go(url, push) {
            fetch(url, { credentials: 'same-origin', headers: { 'X-Requested-With': 'partial' } })
                .then(function (res) {
                    if (!res.ok) { throw new Error('status ' + res.status); }
                    return res.text();
                })
                .then(function (html) {
                    var doc = new DOMParser().parseFromString(html, 'text/html');
                    var fresh = doc.querySelector('.admin-main');
                    if (!fresh) { window.location.href = url; return; }
                    content.innerHTML = fresh.innerHTML;
                    if (doc.title) { document.title = doc.title; }
                    syncActive(doc);
                    if (push) { history.pushState({ admin: 1 }, '', url); }
                    window.scrollTo(0, 0);
                    content.scrollTop = 0;
                    runScripts(doc);
                    qsa('[data-reveal]').forEach(function (el) { el.classList.add('is-in'); });
                    if (content.animate) {
                        content.animate([{ opacity: .5 }, { opacity: 1 }], { duration: 220, easing: 'cubic-bezier(.16,1,.3,1)' });
                    }
                })
                .catch(function () { window.location.href = url; });
        }

        document.addEventListener('click', function (e) {
            if (e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) { return; }
            var link = e.target.closest ? e.target.closest('.admin-nav-link[href]') : null;
            if (!link || (link.target && link.target !== '_self')) { return; }
            if (link.href.indexOf(window.location.origin) !== 0) { return; }
            if (link.href === window.location.href) { return; }
            e.preventDefault();
            go(link.href, true);
        }, true);

        window.addEventListener('popstate', function () { go(window.location.href, false); });
    })();
})();
