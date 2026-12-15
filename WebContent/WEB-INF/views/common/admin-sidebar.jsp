<%@ page pageEncoding="UTF-8" %>
<%-- 后台左侧导航：使用前设置 adminNav --%>
<aside class="sidebar">
    <div class="me">
        <span class="avatar teal lg">${sessionScope.loginUser.avatarChar}</span>
        <div>
            <b>${sessionScope.loginUser.displayName}</b>
            <span>系统管理员</span>
        </div>
    </div>
    <nav>
        <a class="${adminNav eq 'index' ? 'active' : ''}" href="${ctx}/admin/index">📊 数据概览</a>
        <a class="${adminNav eq 'audit' ? 'active' : ''}" href="${ctx}/admin/audit">
            🛡️ 信息审核
            <c:if test="${pendingCount gt 0}"><span class="n">${pendingCount}</span></c:if>
        </a>
        <a class="${adminNav eq 'items' ? 'active' : ''}" href="${ctx}/admin/items">📋 信息管理</a>
        <a class="${adminNav eq 'users' ? 'active' : ''}" href="${ctx}/admin/users">👥 用户管理</a>
        <a class="${adminNav eq 'categories' ? 'active' : ''}" href="${ctx}/admin/categories">🗂️ 分类管理</a>
        <a href="${ctx}/home">🏠 返回前台</a>
    </nav>
</aside>
