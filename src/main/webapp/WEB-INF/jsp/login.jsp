<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="登录 · 一起吧"/>
<c:set var="pageTheme" value="picnic"/>
<c:set var="pageBg" value="login"/>
<c:set var="activeNav" value=""/>
<%@ include file="common/header.jspf" %>

<canvas class="yq-particles" id="authParticles" aria-hidden="true"></canvas>

<div class="book-stage" id="authStage" data-initial-mode="${mode == 'register' ? 'register' : 'login'}">
    <div class="auth-book" id="authBook">
        <div class="book-page book-left" id="bookLeft">
            <div class="book-paper" id="paperLeft"></div>
        </div>
        <div class="book-page book-right" id="bookRight">
            <div class="book-paper" id="paperRight"></div>
        </div>
    </div>

    <!-- 登录态宣传页 -->
    <div id="blk-intro-login" class="book-block book-intro">
        <span class="badge badge-primary">陪伴式同步共伴平台</span>
        <h1>每一次专注，<br>都是你写下的一页。</h1>
        <p class="lead">房间同步专注、共享目标每日打卡、发现里的真实成长记录，把「想做的事」慢慢写成「正在做的事」。</p>
        <div class="book-features">
            <div class="book-feature"><span class="emoji">🪑</span>一起学、一起听、一起看、一起读、一起说</div>
            <div class="book-feature"><span class="emoji">🎯</span>共享目标每天打卡，连续天数看得见</div>
            <div class="book-feature"><span class="emoji">🌱</span>发现与动态，把成长记录下来彼此见证</div>
        </div>
        <div class="quote">
            「今晚 8 点，房间里还有 4 个人在看书。<br>你不需要很厉害才能开始，你需要开始才会很厉害。」
        </div>
        <button class="book-switch" type="button" data-magnetic data-auth-tab="register">去注册，开一本新手账 →</button>
        <p class="book-motto">「每个今天，都是和同伴一起写的。」</p>
    </div>

    <!-- 注册态宣传页 -->
    <div id="blk-intro-register" class="book-block book-intro">
        <span class="badge badge-primary">从今天开始</span>
        <h1>把想做的事，<br>写进同一本书。</h1>
        <p class="lead">注册后就能创建自己的自习房间、加入共享目标，把每天的专注和收获写进动态。</p>
        <div class="book-features">
            <div class="book-feature"><span class="emoji">🪑</span>创建房间，和同伴同步专注</div>
            <div class="book-feature"><span class="emoji">🎯</span>加入共享目标，每天打卡累积连续天数</div>
            <div class="book-feature"><span class="emoji">🌱</span>发现与动态，让每一点成长被看见</div>
        </div>
        <div class="quote">
            「一个人走得快，<br>一群人走得远。」
        </div>
        <button class="book-switch" type="button" data-magnetic data-auth-tab="login">← 已有账号，直接登录</button>
        <p class="book-motto">「今天的这一页，从注册开始写。」</p>
    </div>

    <!-- 登录表单 -->
    <div id="blk-login" class="book-block book-form auth-pane">
        <div class="auth-head">
            <span class="badge badge-primary">今天也在一起吧</span>
            <h2>欢迎回来 👋</h2>
            <p class="sub">继续今天的学习计划，你的同伴在等你。</p>
        </div>
        <c:if test="${not empty loginError}">
            <div class="form-error mb-16">${loginError}</div>
        </c:if>
        <form class="auth-form" method="post" action="${ctx}/login">
            <input type="hidden" name="redirect" value="${redirect}">
            <div class="field">
                <label for="login-username">账号</label>
                <input class="input" id="login-username" name="username" value="${username}"
                       placeholder="请输入账号" autocomplete="username" required>
            </div>
            <div class="field">
                <label for="login-password">密码</label>
                <input class="input" id="login-password" type="password" name="password"
                       placeholder="请输入密码" autocomplete="current-password" required>
            </div>
            <button class="btn btn-primary btn-block" type="submit" data-magnetic>进入一起吧</button>
        </form>
        <div class="book-form-foot">
            <span class="hint">忘记密码？请联系管理员重置</span>
            <button class="link-btn" type="button" data-auth-tab="register">没有账号，去注册 →</button>
        </div>

        <div class="auth-perks">
            <div class="auth-perks-head"><span>登录后你可以</span><i></i></div>
            <div class="perk-grid">
                <div class="perk">
                    <span class="perk-emoji">🪑</span>
                    <div><b>同步自习</b><small>一起学 / 听 / 看</small></div>
                </div>
                <div class="perk">
                    <span class="perk-emoji">🎯</span>
                    <div><b>目标打卡</b><small>连续天数不断</small></div>
                </div>
                <div class="perk">
                    <span class="perk-emoji">🌱</span>
                    <div><b>记录成长</b><small>写下每个今天</small></div>
                </div>
            </div>
        </div>

        <div class="demo-accounts">
            <div class="demo-head">
                <span>演示账号</span>
                <span class="demo-tip">点击自动填入</span>
            </div>
            <div class="demo-chips">
                <button class="demo-chip" type="button" data-demo-user="xiaochen">xiaochen</button>
                <button class="demo-chip" type="button" data-demo-user="xiaoyu">xiaoyu</button>
                <button class="demo-chip" type="button" data-demo-user="xiaolin">xiaolin</button>
                <button class="demo-chip" type="button" data-demo-user="newbie">newbie</button>
                <button class="demo-chip" type="button" data-demo-user="auditor">auditor（审核员）</button>
            </div>
            <p class="demo-note">密码均为 <b>123456</b>；管理后台：<b>admin</b>（管理员）、<b>auditor</b>（审核员），密码相同。</p>
        </div>
    </div>

    <!-- 注册表单 -->
    <div id="blk-register" class="book-block book-form auth-pane">
        <div class="auth-head">
            <span class="badge badge-primary">开启你的共伴手账</span>
            <h2>加入一起吧 🌱</h2>
            <p class="sub">注册后即可创建房间、加入共伴和发布内容。</p>
        </div>
        <p class="auth-draft-note" id="reg-draft-note" hidden></p>
        <c:if test="${not empty registerError}">
            <div class="form-error mb-16">${registerError}</div>
        </c:if>
        <form class="auth-form" method="post" action="${ctx}/register">
            <div class="form-row">
                <div class="field">
                    <label for="reg-username">账号</label>
                    <input class="input" id="reg-username" name="username" value="${username}"
                           placeholder="3-20 位字母、数字或下划线" autocomplete="username" required>
                    <p class="hint reg-name-tip" id="reg-name-tip" aria-live="polite"></p>
                </div>
                <div class="field">
                    <label for="reg-nickname">昵称</label>
                    <input class="input" id="reg-nickname" name="nickname" value="${nickname}"
                           placeholder="大家怎么称呼你" required>
                </div>
            </div>
            <div class="field">
                <label for="reg-email">邮箱（可选）</label>
                <input class="input" id="reg-email" type="email" name="email" value="${email}"
                       placeholder="用于接收账号相关通知">
            </div>
            <div class="form-row">
                <div class="field">
                    <label for="reg-password">密码</label>
                    <input class="input" id="reg-password" type="password" name="password"
                           placeholder="6-32 位密码" autocomplete="new-password" required>
                </div>
                <div class="field">
                    <label for="reg-password2">确认密码</label>
                    <input class="input" id="reg-password2" type="password" name="confirmPassword"
                           placeholder="再输入一次" autocomplete="new-password" required>
                </div>
            </div>
            <button class="btn btn-primary btn-block" type="submit" data-magnetic>注册并开始</button>
        </form>
        <div class="book-form-foot">
            <span class="hint">注册即表示同意一起吧社区规范</span>
            <span class="foot-links">
                <button class="link-btn" type="button" id="reg-clear">清空重填</button>
                <button class="link-btn" type="button" data-auth-tab="login">已有账号？直接登录 →</button>
            </span>
        </div>

        <div class="auth-perks">
            <div class="auth-perks-head"><span>注册后你可以</span><i></i></div>
            <div class="perk-grid">
                <div class="perk">
                    <span class="perk-emoji">🏠</span>
                    <div><b>创建房间</b><small>和同伴同步专注</small></div>
                </div>
                <div class="perk">
                    <span class="perk-emoji">🎯</span>
                    <div><b>共享目标</b><small>每天打卡攒天数</small></div>
                </div>
                <div class="perk">
                    <span class="perk-emoji">📮</span>
                    <div><b>成长动态</b><small>把今天写下来</small></div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    (function () {
        var book = document.getElementById('authBook');
        var left = document.getElementById('paperLeft');
        var right = document.getElementById('paperRight');
        var leftPage = document.getElementById('bookLeft');
        var rightPage = document.getElementById('bookRight');
        var introLogin = document.getElementById('blk-intro-login');
        var introRegister = document.getElementById('blk-intro-register');
        var login = document.getElementById('blk-login');
        var register = document.getElementById('blk-register');
        if (!book || !left || !right) {
            return;
        }

        // 四个内容块先统一收进一个脱离文档的容器：未选中的块不会残留在书页下方显示。
        // 之前靠 CSS 隐藏，但 .book-intro 的 display:flex 会盖掉 .book-block 的 display:none，
        // 于是首次进入登录页时下面总会多出一整块注册宣传页，切换一次才消失。
        var holder = document.createElement('div');
        var blocks = [introLogin, introRegister, login, register];

        function render(mode) {
            blocks.forEach(function (el) { if (el) { holder.appendChild(el); } });
            left.innerHTML = '';
            right.innerHTML = '';
            var leftBlock = mode === 'register' ? introRegister : login;
            var rightBlock = mode === 'register' ? register : introLogin;
            if (leftBlock) { left.appendChild(leftBlock); }
            if (rightBlock) { right.appendChild(rightBlock); }
            leftPage.classList.toggle('has-intro', mode === 'register');
            rightPage.classList.toggle('has-intro', mode !== 'register');
            book.classList.remove('turning');
            void book.offsetWidth;
            book.classList.add('turning');
        }

        document.querySelectorAll('[data-auth-tab]').forEach(function (btn) {
            btn.addEventListener('click', function () {
                render(btn.getAttribute('data-auth-tab'));
            });
        });

        // 演示账号胶囊：点击后把账号与默认密码填进登录表单，省去手动输入
        document.querySelectorAll('[data-demo-user]').forEach(function (chip) {
            chip.addEventListener('click', function () {
                var usernameInput = document.getElementById('login-username');
                var passwordInput = document.getElementById('login-password');
                if (!usernameInput || !passwordInput) {
                    return;
                }
                usernameInput.value = chip.getAttribute('data-demo-user');
                passwordInput.value = '123456';
                usernameInput.focus();
            });
        });

        // ── 注册草稿：填了一半下次进来不用重填 ──
        // 只保存账号 / 昵称 / 邮箱；密码属于敏感信息，不写进本地存储，恢复时需重新输入。
        var REG_DRAFT_KEY = 'yqb.regDraft';
        var regUsername = document.getElementById('reg-username');
        var regNickname = document.getElementById('reg-nickname');
        var regEmail = document.getElementById('reg-email');
        var regPassword = document.getElementById('reg-password');
        var regPassword2 = document.getElementById('reg-password2');
        var regDraftNote = document.getElementById('reg-draft-note');
        var regClearBtn = document.getElementById('reg-clear');
        var regSaveTimer = null;

        function regFormatTime(ts) {
            var d = new Date(ts || Date.now());
            function p(n) { return n < 10 ? '0' + n : '' + n; }
            return p(d.getMonth() + 1) + '-' + p(d.getDate()) + ' ' + p(d.getHours()) + ':' + p(d.getMinutes());
        }

        function regReadDraft() {
            try {
                var raw = localStorage.getItem(REG_DRAFT_KEY);
                return raw ? JSON.parse(raw) : null;
            } catch (e) {
                return null;
            }
        }

        function regClearDraft() {
            try { localStorage.removeItem(REG_DRAFT_KEY); } catch (e) { }
            if (regDraftNote) {
                regDraftNote.hidden = true;
                regDraftNote.textContent = '';
            }
        }

        function regSaveNow() {
            if (!regUsername) { return; }
            var data = {
                username: regUsername.value.trim(),
                nickname: regNickname ? regNickname.value.trim() : '',
                email: regEmail ? regEmail.value.trim() : '',
                savedAt: Date.now()
            };
            if (!data.username && !data.nickname && !data.email) {
                regClearDraft();
                return;
            }
            try { localStorage.setItem(REG_DRAFT_KEY, JSON.stringify(data)); } catch (e) { }
        }

        function regScheduleSave() {
            if (regSaveTimer) { clearTimeout(regSaveTimer); }
            regSaveTimer = setTimeout(regSaveNow, 700);
        }

        // 恢复时只填空缺字段：服务端因注册失败回填的内容优先，不被旧草稿盖掉
        function regRestoreDraft() {
            var d = regReadDraft();
            if (!d || (!d.username && !d.nickname && !d.email)) { return; }
            var filled = false;
            if (regUsername && !regUsername.value.trim() && d.username) {
                regUsername.value = d.username;
                filled = true;
            }
            if (regNickname && !regNickname.value.trim() && d.nickname) {
                regNickname.value = d.nickname;
                filled = true;
            }
            if (regEmail && !regEmail.value.trim() && d.email) {
                regEmail.value = d.email;
                filled = true;
            }
            if (filled && regDraftNote) {
                regDraftNote.textContent = '已恢复 ' + regFormatTime(d.savedAt) + ' 填写的内容，密码需重新输入';
                regDraftNote.hidden = false;
            }
        }

        [regUsername, regNickname, regEmail].forEach(function (el) {
            if (el) { el.addEventListener('input', regScheduleSave); }
        });
        window.addEventListener('beforeunload', regSaveNow);

        if (regClearBtn) {
            regClearBtn.addEventListener('click', function () {
                if (!window.confirm('确定清空已填写的内容吗？已保存的草稿也会一起删除。')) { return; }
                if (regUsername) { regUsername.value = ''; }
                if (regNickname) { regNickname.value = ''; }
                if (regEmail) { regEmail.value = ''; }
                if (regPassword) { regPassword.value = ''; }
                if (regPassword2) { regPassword2.value = ''; }
                regClearDraft();
                if (regUsername) { regUsername.focus(); }
            });
        }

        // ── 账号实时查重：300ms 防抖 + 异步 Ajax，输入时就能知道是否已被占用 ──
        // 后端接口 GET ${ctx}/check-username?username=xxx 返回 {code, msg, data:{available}}
        var regNameTip = document.getElementById('reg-name-tip');
        var checkCtx = window.__CTX__ || '';
        var checkTimer = null;
        var checkSeq = 0; // 请求序号，防止先发后到的响应覆盖最新结果
        var USERNAME_RE = /^[A-Za-z0-9_]{3,20}$/;

        function setRegNameTip(text, color) {
            if (!regNameTip) { return; }
            regNameTip.textContent = text || '';
            regNameTip.style.color = color || '';
        }

        function runUsernameCheck() {
            if (!regUsername) { return; }
            var value = regUsername.value.trim();
            if (!value) {
                setRegNameTip('');
                return;
            }
            if (!USERNAME_RE.test(value)) {
                setRegNameTip('账号需为 3-20 位字母、数字或下划线', 'var(--warning)');
                return;
            }
            var seq = ++checkSeq;
            setRegNameTip('检查中…', 'var(--muted)');
            fetch(checkCtx + '/check-username?username=' + encodeURIComponent(value), {
                headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }
            }).then(function (resp) {
                return resp.json();
            }).then(function (data) {
                if (seq !== checkSeq) { return; } // 已有更新的请求，丢弃旧结果
                var available = data && data.data && data.data.available;
                if (available) {
                    setRegNameTip('✓ 该账号可以使用', 'var(--primary)');
                } else {
                    setRegNameTip('✗ ' + (data && data.msg ? data.msg : '该账号已被注册'), 'var(--danger)');
                }
            }).catch(function () {
                if (seq !== checkSeq) { return; }
                setRegNameTip('查重服务暂不可用，可稍后重试', 'var(--muted)');
            });
        }

        if (regUsername) {
            regUsername.addEventListener('input', function () {
                setRegNameTip('');
                if (checkTimer) { clearTimeout(checkTimer); }
                checkTimer = setTimeout(runUsernameCheck, 300);
            });
        }

        // 真正提交后才清理草稿（浏览器原生校验不通过时不会触发 submit），
        // 若注册被服务端拒绝，账号 / 昵称 / 邮箱会由后端回填，不会丢内容。
        if (register) {
            var regForm = register.querySelector('form');
            if (regForm) {
                regForm.addEventListener('submit', function () {
                    if (regSaveTimer) { clearTimeout(regSaveTimer); }
                    if (checkTimer) { clearTimeout(checkTimer); }
                    regClearDraft();
                });
            }
        }

        render(document.getElementById('authStage').getAttribute('data-initial-mode'));
        regRestoreDraft();
        // 草稿里恢复出账号时，主动查一次，免去用户再敲一下才看到结果
        if (regUsername && regUsername.value.trim()) {
            runUsernameCheck();
        }
    })();
</script>

<script>
    // 登录页画布粒子：低密度漂浮 + 尾迹，移动端与减少动效时直接不启用
    (function () {
        var canvas = document.getElementById('authParticles');
        if (!canvas || !canvas.getContext) { return; }
        if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) { return; }
        if (window.innerWidth < 768) { return; }

        var g = canvas.getContext('2d');
        var dpr = Math.min(window.devicePixelRatio || 1, 2);
        var W = 0, H = 0, dots = [];

        function readColors() {
            var css = getComputedStyle(document.documentElement);
            var list = [
                css.getPropertyValue('--primary').trim(),
                css.getPropertyValue('--secondary').trim()
            ].filter(Boolean);
            return list.length ? list : ['#7D906B', '#E16B4D'];
        }

        var colors = readColors();

        function resize() {
            W = window.innerWidth;
            H = window.innerHeight;
            canvas.width = Math.round(W * dpr);
            canvas.height = Math.round(H * dpr);
            canvas.style.width = W + 'px';
            canvas.style.height = H + 'px';
            g.setTransform(dpr, 0, 0, dpr, 0, 0);
        }

        function seed() {
            var count = Math.round(Math.min(46, Math.max(18, W / 34)));
            dots = [];
            for (var i = 0; i < count; i++) {
                dots.push({
                    x: Math.random() * W,
                    y: Math.random() * H,
                    vx: (Math.random() - .5) * .3,
                    vy: (Math.random() - .5) * .3,
                    r: 1.6 + Math.random() * 2.6,
                    color: colors[i % colors.length],
                    trail: []
                });
            }
        }

        function frame() {
            g.clearRect(0, 0, W, H);
            for (var i = 0; i < dots.length; i++) {
                var d = dots[i];
                d.x += d.vx;
                d.y += d.vy;
                if (d.x < -24) { d.x = W + 24; }
                if (d.x > W + 24) { d.x = -24; }
                if (d.y < -24) { d.y = H + 24; }
                if (d.y > H + 24) { d.y = -24; }

                d.trail.push({ x: d.x, y: d.y });
                if (d.trail.length > 12) { d.trail.shift(); }

                for (var t = 0; t < d.trail.length; t++) {
                    var p = d.trail[t];
                    var k = (t + 1) / d.trail.length;
                    g.globalAlpha = k * .3;
                    g.fillStyle = d.color;
                    g.beginPath();
                    g.arc(p.x, p.y, d.r * k, 0, Math.PI * 2);
                    g.fill();
                }

                g.globalAlpha = .72;
                g.fillStyle = d.color;
                g.beginPath();
                g.arc(d.x, d.y, d.r, 0, Math.PI * 2);
                g.fill();
            }
            g.globalAlpha = 1;
            requestAnimationFrame(frame);
        }

        resize();
        seed();
        window.addEventListener('resize', function () { resize(); seed(); });
        frame();
    })();
</script>

<%@ include file="common/foot.jspf" %>
