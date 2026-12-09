<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="实名认证 · 一起吧"/>
<c:set var="activeNav" value="profile"/>
<%@ include file="common/header.jspf" %>

<div class="page page-narrow">
    <div class="section-head">
        <div>
            <h2>🪪 实名认证</h2>
            <div class="sub">认证通过后才能创建房间、发布动态与参与打卡展示。</div>
        </div>
        <a class="btn btn-ghost btn-sm" href="${ctx}/space">返回我的空间</a>
    </div>

    <c:if test="${not empty latestVerify}">
        <div class="card mb-16">
            <div class="card-title">
                <h3>最近一次认证申请</h3>
                <c:choose>
                    <c:when test="${latestVerify.status == 'APPROVED'}"><span class="badge badge-secondary">已通过</span></c:when>
                    <c:when test="${latestVerify.status == 'REJECTED'}"><span class="badge badge-danger">已驳回</span></c:when>
                    <c:otherwise><span class="badge badge-warning">审核中</span></c:otherwise>
                </c:choose>
            </div>
            <div class="meta-grid">
                <div class="meta-box"><small>真实姓名</small><b>${latestVerify.realName}</b></div>
                <div class="meta-box"><small>学号</small><b class="num">${latestVerify.studentNo}</b></div>
                <div class="meta-box"><small>提交时间</small><b><fmt:formatDate value="${latestVerify.createTime}" pattern="yyyy-MM-dd HH:mm"/></b></div>
            </div>
            <c:if test="${latestVerify.status == 'REJECTED' && not empty latestVerify.rejectReason}">
                <div class="form-error mt-16">驳回理由：${latestVerify.rejectReason}</div>
            </c:if>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${sessionScope.loginUser.verifyStatus == 'APPROVED'}">
            <div class="card">
                <div class="empty">
                    <span class="emoji">✅</span>
                    你的账号已完成实名认证，可以自由创建房间与发布动态。
                </div>
            </div>
        </c:when>
        <c:when test="${not empty latestVerify && latestVerify.status == 'PENDING'}">
            <div class="card">
                <div class="empty">
                    <span class="emoji">⏳</span>
                    认证申请已提交，审核员通常会在 1 个工作日内处理。
                </div>
            </div>
        </c:when>
        <c:otherwise>
            <div class="card">
                <form class="form-grid" method="post" action="${ctx}/verify">
                    <div class="form-row">
                        <div class="field">
                            <label for="realName">真实姓名</label>
                            <input class="input" id="realName" name="realName" maxlength="50"
                                   placeholder="请输入真实姓名" required>
                        </div>
                        <div class="field">
                            <label for="studentNo">学号</label>
                            <input class="input" id="studentNo" name="studentNo" maxlength="20"
                                   placeholder="请输入学号" required>
                        </div>
                    </div>
                    <div class="hint">我们只将信息用于身份核验，不会公开展示你的真实姓名与学号。</div>
                    <div class="form-actions">
                        <button class="btn btn-primary" type="submit">提交认证</button>
                        <a class="btn btn-ghost" href="${ctx}/home">稍后再说</a>
                    </div>
                </form>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%@ include file="common/foot.jspf" %>
