<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="adminPageTitle" value="房间管理"/>
<c:set var="adminPageSub" value="房间巡检、审核与封禁"/>
<c:set var="activeAdmin" value="rooms"/>
<%@ include file="common/admin-header.jspf" %>

<div class="admin-toolbar">
    <div class="sub">当前显示 ${fn:length(rooms)} 个房间</div>
    <form method="get" action="${ctx}/admin/rooms" class="admin-filter-form">
        <input class="input" name="keyword" value="${fn:escapeXml(filterKeyword)}" placeholder="房间名 / 房主" style="width:190px;">
        <select class="input" name="status">
            <option value="">全部状态</option>
            <option value="PENDING" ${filterStatus == 'PENDING' ? 'selected' : ''}>待审核</option>
            <option value="APPROVED" ${filterStatus == 'APPROVED' ? 'selected' : ''}>已通过</option>
            <option value="IN_PROGRESS" ${filterStatus == 'IN_PROGRESS' ? 'selected' : ''}>进行中</option>
            <option value="BANNED" ${filterStatus == 'BANNED' ? 'selected' : ''}>已封禁</option>
            <option value="ARCHIVED" ${filterStatus == 'ARCHIVED' ? 'selected' : ''}>已归档</option>
            <option value="REJECTED" ${filterStatus == 'REJECTED' ? 'selected' : ''}>已驳回</option>
        </select>
        <button class="btn btn-secondary btn-sm">查询</button>
    </form>
</div>

<div class="card">
    <c:choose>
        <c:when test="${empty rooms}"><div class="admin-empty">没有匹配的房间</div></c:when>
        <c:otherwise>
            <div class="table-wrap"><table class="data">
                <thead><tr><th>ID</th><th>房间</th><th>类型</th><th>房主</th><th>成员</th><th>状态</th><th>创建时间</th><th>操作</th></tr></thead>
                <tbody><c:forEach var="r" items="${rooms}">
                    <tr>
                        <td class="num">${r.room_id}</td>
                        <td><a class="link" href="${ctx}/room/detail?id=${r.room_id}"><c:out value="${r.title}"/></a>
                            <c:if test="${not empty r.reject_reason}"><div class="tiny muted">${r.status == 'BANNED' ? '封禁' : '驳回'}：<c:out value="${r.reject_reason}"/></div></c:if>
                        </td>
                        <td>${r.room_type}</td>
                        <td><c:out value="${r.owner_name}"/></td>
                        <td class="num">${r.member_count}/${r.max_members}</td>
                        <td><span class="badge ${r.status == 'BANNED' ? 'badge-danger' : (r.status == 'PENDING' ? 'badge-warning' : 'badge-muted')}">${r.status == 'BANNED' ? '已封禁' : r.status}</span>
                            <c:if test="${r.status == 'BANNED'}"><div class="tiny muted"><c:choose><c:when test="${not empty r.ban_until}">至 <fmt:formatDate value="${r.ban_until}" pattern="MM-dd HH:mm"/></c:when><c:otherwise>永久封禁</c:otherwise></c:choose></div></c:if>
                        </td>
                        <td><fmt:formatDate value="${r.create_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                        <td>
                            <div class="admin-actions admin-room-actions">
                                <c:if test="${r.status == 'PENDING'}">
                                    <form method="post" action="${ctx}/admin/room/audit"><input type="hidden" name="id" value="${r.room_id}"><input type="hidden" name="pass" value="1"><button class="btn btn-secondary btn-sm">通过</button></form>
                                    <form method="post" action="${ctx}/admin/room/audit" class="flex gap-6" data-confirm="确定驳回该房间吗？"><input type="hidden" name="id" value="${r.room_id}"><input type="hidden" name="pass" value="0"><input class="input btn-sm" name="reason" placeholder="驳回理由" required style="width:120px;padding:5px 8px;"><button class="btn btn-danger btn-sm">驳回</button></form>
                                </c:if>
                                <c:if test="${r.status == 'BANNED' || r.status == 'ARCHIVED' || r.status == 'REJECTED'}">
                                    <form method="post" action="${ctx}/admin/room/status"><input type="hidden" name="id" value="${r.room_id}"><input type="hidden" name="status" value="APPROVED"><button class="btn btn-ghost btn-sm">恢复</button></form>
                                </c:if>
                                <c:if test="${r.status != 'BANNED'}">
                                    <button type="button" class="btn btn-danger btn-sm js-ban-open" data-room-id="${r.room_id}" data-room-title="<c:out value='${r.title}'/>">封禁</button>
                                </c:if>
                                <c:if test="${sessionScope.loginUser.role == 'ADMIN'}">
                                    <button type="button" class="btn btn-danger btn-sm js-delete-open" data-room-id="${r.room_id}" data-room-title="<c:out value='${r.title}'/>">删除</button>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach></tbody>
            </table></div>
        </c:otherwise>
    </c:choose>
</div>

<!-- 封禁弹窗 -->
<div class="modal-mask hidden" id="roomBanModal" role="dialog" aria-modal="true" aria-labelledby="roomBanTitle">
    <div class="modal-box room-action-modal">
        <div class="room-action-head">
            <h3 id="roomBanTitle">封禁房间</h3>
            <button type="button" class="room-action-close" data-close-modal aria-label="关闭">×</button>
        </div>
        <p class="room-action-target" id="roomBanTarget"></p>
        <form method="post" action="${ctx}/admin/room/status" id="roomBanForm" class="room-action-form">
            <input type="hidden" name="id" id="roomBanId" value="">
            <input type="hidden" name="status" value="BANNED">
            <div class="field">
                <label for="roomBanReason">封禁原因</label>
                <input class="input" id="roomBanReason" name="reason" maxlength="200" placeholder="封禁原因（可选）">
            </div>
            <div class="field">
                <label for="roomBanUntil">解封日期</label>
                <input class="input" type="datetime-local" id="roomBanUntil" name="banUntil" required>
            </div>
            <label class="room-action-check"><input type="checkbox" name="permanent" value="1" id="roomBanPermanent"> 永久封禁</label>
            <div class="room-action-buttons">
                <button type="button" class="btn btn-ghost" data-close-modal>取消</button>
                <button type="submit" class="btn btn-primary">确认封禁</button>
            </div>
        </form>
    </div>
</div>

<!-- 删除弹窗 -->
<div class="modal-mask hidden" id="roomDeleteModal" role="dialog" aria-modal="true" aria-labelledby="roomDeleteTitle">
    <div class="modal-box room-action-modal">
        <div class="room-action-head">
            <h3 id="roomDeleteTitle">删除房间</h3>
            <button type="button" class="room-action-close" data-close-modal aria-label="关闭">×</button>
        </div>
        <p class="room-action-target" id="roomDeleteTarget"></p>
        <form method="post" action="${ctx}/admin/room/delete" id="roomDeleteForm" class="room-action-form">
            <input type="hidden" name="id" id="roomDeleteId" value="">
            <div class="field">
                <label for="roomDeleteReason">删除原因</label>
                <input class="input" id="roomDeleteReason" name="reason" maxlength="200" placeholder="删除原因（可选）">
            </div>
            <p class="room-action-warn">删除后成员、聊天、书架等关联数据会一并清除，且不可恢复。</p>
            <div class="room-action-buttons">
                <button type="button" class="btn btn-ghost" data-close-modal>取消</button>
                <button type="submit" class="btn btn-danger">确认删除</button>
            </div>
        </form>
    </div>
</div>

<script>
(function () {
    var banModal = document.getElementById('roomBanModal');
    var deleteModal = document.getElementById('roomDeleteModal');
    var banForm = document.getElementById('roomBanForm');
    var banId = document.getElementById('roomBanId');
    var banTarget = document.getElementById('roomBanTarget');
    var banReason = document.getElementById('roomBanReason');
    var banUntil = document.getElementById('roomBanUntil');
    var banPermanent = document.getElementById('roomBanPermanent');
    var deleteForm = document.getElementById('roomDeleteForm');
    var deleteId = document.getElementById('roomDeleteId');
    var deleteTarget = document.getElementById('roomDeleteTarget');
    var deleteReason = document.getElementById('roomDeleteReason');

    function openModal(modal) {
        modal.classList.remove('hidden');
        document.body.style.overflow = 'hidden';
    }

    function closeModal(modal) {
        if (!modal || modal.classList.contains('hidden')) { return; }
        modal.classList.add('hidden');
        if (banModal.classList.contains('hidden') && deleteModal.classList.contains('hidden')) {
            document.body.style.overflow = '';
        }
    }

    function syncPermanent() {
        var permanent = banPermanent.checked;
        banUntil.disabled = permanent;
        banUntil.required = !permanent;
    }

    banPermanent.addEventListener('change', syncPermanent);

    document.querySelectorAll('.js-ban-open').forEach(function (btn) {
        btn.addEventListener('click', function () {
            banForm.reset();
            banId.value = btn.getAttribute('data-room-id') || '';
            banTarget.textContent = '房间：' + (btn.getAttribute('data-room-title') || '');
            banReason.value = '';
            banUntil.value = '';
            banPermanent.checked = false;
            syncPermanent();
            openModal(banModal);
            banReason.focus();
        });
    });

    document.querySelectorAll('.js-delete-open').forEach(function (btn) {
        btn.addEventListener('click', function () {
            deleteForm.reset();
            deleteId.value = btn.getAttribute('data-room-id') || '';
            deleteTarget.textContent = '房间：' + (btn.getAttribute('data-room-title') || '');
            deleteReason.value = '';
            openModal(deleteModal);
            deleteReason.focus();
        });
    });

    document.querySelectorAll('[data-close-modal]').forEach(function (btn) {
        btn.addEventListener('click', function () {
            closeModal(btn.closest('.modal-mask'));
        });
    });

    [banModal, deleteModal].forEach(function (modal) {
        modal.addEventListener('mousedown', function (e) {
            if (e.target === modal) { closeModal(modal); }
        });
    });

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            closeModal(banModal);
            closeModal(deleteModal);
        }
    });
})();
</script>

<%@ include file="common/admin-foot.jspf" %>
