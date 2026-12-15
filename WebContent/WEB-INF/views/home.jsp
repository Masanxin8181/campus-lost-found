<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="首页"/>
<c:set var="activeNav" value="home"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<section class="hero">
    <div class="wrap hero-inner">
        <h1>丢了别急，捡到请还</h1>
        <p>校园失物与招领信息一站发布，人工审核把关，在线留言沟通，找回有迹可循</p>

        <form class="hero-search" action="${ctx}/search" method="get">
            <input type="text" name="keyword" placeholder="搜索物品名称、地点，例如：校园卡、图书馆、雨伞"/>
            <select name="type">
                <option value="">全部类型</option>
                <option value="1">寻物启事</option>
                <option value="2">失物招领</option>
            </select>
            <button class="btn btn-primary" type="submit">搜索</button>
        </form>

        <div class="hero-quick">
            <span>热门搜索：</span>
            <a href="${ctx}/search?keyword=校园卡">校园卡</a>
            <a href="${ctx}/search?keyword=雨伞">雨伞</a>
            <a href="${ctx}/search?keyword=耳机">耳机</a>
            <a href="${ctx}/search?keyword=U盘">U盘</a>
            <a href="${ctx}/search?keyword=钥匙">钥匙</a>
        </div>
    </div>
</section>

<div class="wrap">
    <div class="stat-row">
        <div class="stat">
            <span class="ico">📋</span>
            <div><b>${totalItems}</b><span>在架信息总数</span></div>
        </div>
        <div class="stat">
            <span class="ico teal">🎉</span>
            <div><b>${foundCount}</b><span>已成功找回</span></div>
        </div>
        <div class="stat">
            <span class="ico amber">👥</span>
            <div><b>${userCount}</b><span>注册用户</span></div>
        </div>
        <div class="stat">
            <span class="ico rose">💬</span>
            <div><b>${messageCount}</b><span>在线留言</span></div>
        </div>
    </div>

    <section class="section">
        <div class="section-head">
            <div>
                <h2>按分类查找</h2>
                <p class="muted small">共 ${fn:length(categories)} 个物品分类，点击即可筛选</p>
            </div>
            <a class="link" href="${ctx}/search">全部信息 →</a>
        </div>
        <div class="cat-grid">
            <c:forEach var="cat" items="${categories}">
                <a class="cat-card" href="${ctx}/search?categoryId=${cat.id}">
                    <span class="emoji">${empty cat.icon ? '🎒' : cat.icon}</span>
                    <span class="name">${cat.name}</span>
                    <span class="count">${empty cat.itemCount ? 0 : cat.itemCount} 条</span>
                </a>
            </c:forEach>
        </div>
    </section>

    <section class="section">
        <div class="section-head">
            <div>
                <h2>最新发布</h2>
                <p class="muted small">审核通过后展示，按发布时间排序</p>
            </div>
            <a class="link" href="${ctx}/search">查看全部 →</a>
        </div>

        <c:choose>
            <c:when test="${empty page.list}">
                <div class="card empty">
                    <span class="emoji">🗂️</span>
                    <b>还没有审核通过的信息</b>
                    <span>成为第一个发布信息的人吧</span>
                    <div class="mt-16">
                        <a class="btn btn-primary" href="${ctx}/item/publish">发布信息</a>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <div class="item-grid">
                    <c:forEach var="item" items="${page.list}">
                        <%@ include file="/WEB-INF/views/common/item-card.jsp" %>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </section>

    <section class="section">
        <div class="card card-pad" style="display:flex;align-items:center;gap:20px;flex-wrap:wrap;
                    background:linear-gradient(120deg,#f2f7ea,#fbf6e7);">
            <div style="flex:1;min-width:260px;">
                <h3 style="font-size:18px;margin-bottom:6px;">找不到自己的东西？发一条寻物启事</h3>
                <p class="muted small">填写物品特征、丢失地点与联系方式，审核通过后全校同学都能看到；
                    捡到东西也可以发布招领信息，帮它找到主人。</p>
            </div>
            <a class="btn btn-primary" href="${ctx}/item/publish?type=1">去发布</a>
        </div>
    </section>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
