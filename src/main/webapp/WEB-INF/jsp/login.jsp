<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="登录 · 一起吧"/>
<c:set var="activeNav" value=""/>
<%@ include file="common/header.jspf" %>

<div class="book-stage">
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
        <button class="book-switch" type="button" data-auth-tab="register">去注册，开一本新手账 →</button>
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
        <button class="book-switch" type="button" data-auth-tab="login">← 已有账号，直接登录</button>
        <p class="book-motto">「今天的这一页，从注册开始写。」</p>
    </div>

    <!-- 登录表单 -->
    <div id="blk-login" class="book-block book-form">
        <h2>欢迎回来 👋</h2>
        <p class="sub">继续今天的学习计划，你的同伴在等你。</p>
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
            <button class="btn btn-primary btn-block" type="submit">进入一起吧</button>
        </form>
        <div class="book-form-foot">
            <span class="hint">忘记密码？请联系管理员重置</span>
            <button class="link-btn auth-switch-mobile" type="button" data-auth-tab="register">没有账号，去注册 →</button>
        </div>
        <div class="demo-accounts">
            演示账号：<b>xiaochen</b> / <b>xiaoyu</b> / <b>xiaolin</b> / <b>newbie</b>，密码均为 <b>123456</b><br>
            管理后台：<b>admin</b>（管理员）、<b>auditor</b>（审核员），密码同上
        </div>
    </div>

    <!-- 注册表单 -->
    <div id="blk-register" class="book-block book-form">
        <h2>加入一起吧 🌱</h2>
        <p class="sub">注册后完成实名认证，就可以创建房间和发布内容。</p>
        <c:if test="${not empty registerError}">
            <div class="form-error mb-16">${registerError}</div>
        </c:if>
        <form class="auth-form" method="post" action="${ctx}/register">
            <div class="field">
                <label for="reg-username">账号</label>
                <input class="input" id="reg-username" name="username" value="${username}"
                       placeholder="3-20 位字母、数字或下划线" required>
            </div>
            <div class="field">
                <label for="reg-nickname">昵称</label>
                <input class="input" id="reg-nickname" name="nickname" value="${nickname}"
                       placeholder="大家怎么称呼你" required>
            </div>
            <div class="field">
                <label for="reg-student">学号（可选，认证时填写）</label>
                <input class="input" id="reg-student" name="studentNo" value="${studentNo}"
                       placeholder="用于实名认证">
            </div>
            <div class="field">
                <label for="reg-password">密码</label>
                <input class="input" id="reg-password" type="password" name="password"
                       placeholder="6-32 位密码" autocomplete="new-password" required>
            </div>
            <button class="btn btn-primary btn-block" type="submit">注册并开始</button>
        </form>
        <div class="book-form-foot">
            <span class="hint">注册即表示同意一起吧社区规范</span>
            <button class="link-btn auth-switch-mobile" type="button" data-auth-tab="login">已有账号？直接登录</button>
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

        render('${mode == 'register' ? 'register' : 'login'}');
    })();
</script>

<%@ include file="common/foot.jspf" %>
