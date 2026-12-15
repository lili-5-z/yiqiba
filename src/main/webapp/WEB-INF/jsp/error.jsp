<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="出错了 · 一起吧"/>
<c:set var="pageTheme" value="teatime"/>
<c:set var="pageBg" value="home"/>
<c:set var="activeNav" value=""/>
<%@ include file="common/header.jspf" %>

<div class="page">
    <div class="error-page">
        <div>
            <div class="error-code">${empty requestScope['javax.servlet.error.status_code'] ? '···' : requestScope['javax.servlet.error.status_code']}</div>
            <h2 class="mt-16">这里暂时没有内容</h2>
            <p class="muted mt-6">
                ${empty errorMessage ? '页面可能已移动、被删除，或者你还没有访问权限。' : errorMessage}
            </p>
            <div class="flex-center gap-10 mt-24" style="justify-content:center;">
                <a class="btn btn-primary" href="${ctx}/home">回到首页</a>
                <a class="btn btn-ghost" href="${ctx}/room/list">去自习室</a>
            </div>
        </div>
    </div>
</div>

<%@ include file="common/foot.jspf" %>
