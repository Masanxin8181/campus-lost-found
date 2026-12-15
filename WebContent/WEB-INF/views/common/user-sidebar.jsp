<%@ page pageEncoding="UTF-8" %>
<%-- 个人中心左侧导航：使用前设置 userNav --%>
<aside class="sidebar">
    <div class="me">
        <span class="avatar lg">${sessionScope.loginUser.avatarChar}</span>
        <div>
            <b>${sessionScope.loginUser.displayName}</b>
            <span>${sessionScope.loginUser.roleText}</span>
        </div>
    </div>
    <nav>
        <a class="${userNav eq 'index' ? 'active' : ''}" href="${ctx}/user/index">🔖 个人中心</a>
        <a class="${userNav eq 'items' ? 'active' : ''}" href="${ctx}/user/items">
            📋 我的发布
            <c:if test="${myPending gt 0}"><span class="n">${myPending}</span></c:if>
        </a>
        <a class="${userNav eq 'profile' ? 'active' : ''}" href="${ctx}/user/profile">⚙️ 账号设置</a>
        <a href="${ctx}/item/publish">✏️ 发布信息</a>
        <a href="${ctx}/home">🏠 返回首页</a>
        <c:if test="${sessionScope.loginUser.role eq 1}">
            <a href="${ctx}/admin/index">🛠️ 后台管理</a>
        </c:if>
    </nav>
</aside>
