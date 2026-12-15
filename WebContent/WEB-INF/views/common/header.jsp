<%@ page pageEncoding="UTF-8" %>
<%-- 公共头部：顶栏 + 提示消息。使用前需在本页设置 ctx / pageTitle / activeNav --%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1"/>
    <meta name="app-ctx" content="${ctx}"/>
    <title>${pageTitle} · 校园失物招领平台</title>
    <link rel="stylesheet" href="${ctx}/static/css/app.css?v=20261126f"/>
    <link rel="icon" type="image/x-icon" href="${ctx}/static/img/favicon.ico"/>
    <link rel="icon" type="image/png" sizes="64x64" href="${ctx}/static/img/favicon.png"/>
    <link rel="apple-touch-icon" href="${ctx}/static/img/apple-touch-icon.png"/>
</head>
<body>

<header class="topbar">
    <div class="wrap topbar-inner">
        <a class="brand" href="${ctx}/home">
            <span class="brand-mark"><img src="${ctx}/static/img/brand-icon.png" alt="WTU 失物招领"/></span>
            <span>校园失物招领
                <span class="brand-sub">WTU LOST &amp; FOUND</span>
            </span>
        </a>

        <nav class="nav">
            <a class="${activeNav eq 'home' ? 'active' : ''}" href="${ctx}/home">首页</a>
            <a class="${activeNav eq 'lost' ? 'active' : ''}" href="${ctx}/search?type=1">寻物启事</a>
            <a class="${activeNav eq 'found' ? 'active' : ''}" href="${ctx}/search?type=2">失物招领</a>
            <a class="${activeNav eq 'recovered' ? 'active' : ''}" href="${ctx}/search?status=3">已找回</a>
            <c:if test="${not empty sessionScope.loginUser}">
                <a class="${activeNav eq 'my' ? 'active' : ''}" href="${ctx}/user/items">我的发布</a>
            </c:if>
            <c:if test="${sessionScope.loginUser.role eq 1}">
                <a class="${activeNav eq 'admin' ? 'active' : ''}" href="${ctx}/admin/index">后台管理
                    <c:if test="${pendingCount gt 0}"><span class="nav-badge">${pendingCount}</span></c:if>
                </a>
            </c:if>
        </nav>

        <div class="top-actions">
            <c:choose>
                <c:when test="${empty sessionScope.loginUser}">
                    <a class="btn btn-outline btn-sm" href="${ctx}/login">登录</a>
                    <a class="btn btn-primary btn-sm" href="${ctx}/register">注册</a>
                </c:when>
                <c:otherwise>
                    <a class="btn btn-primary btn-sm" href="${ctx}/item/publish">＋ 发布信息</a>
                    <div class="menu">
                        <div class="user-chip">
                            <span class="avatar">${sessionScope.loginUser.avatarChar}</span>
                            <span>${sessionScope.loginUser.displayName}</span>
                        </div>
                        <div class="menu-panel">
                            <a href="${ctx}/user/index">个人中心</a>
                            <a href="${ctx}/user/items">我的发布</a>
                            <a href="${ctx}/item/publish">发布信息</a>
                            <a href="${ctx}/user/profile">账号设置</a>
                            <c:if test="${sessionScope.loginUser.role eq 1}">
                                <div class="divider"></div>
                                <a href="${ctx}/admin/index">后台管理</a>
                            </c:if>
                            <div class="divider"></div>
                            <a href="${ctx}/logout">退出登录</a>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</header>

<c:if test="${not empty msg or not empty error}">
    <div class="wrap">
        <c:if test="${not empty msg}">
            <div class="flash flash-ok">
                <span>✅</span><span>${msg}</span>
                <button type="button" class="close" aria-label="关闭">×</button>
            </div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="flash flash-err">
                <span>⚠️</span><span>${error}</span>
                <button type="button" class="close" aria-label="关闭">×</button>
            </div>
        </c:if>
    </div>
</c:if>
