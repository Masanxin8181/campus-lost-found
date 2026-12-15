<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="信息检索"/>
<c:set var="activeNav" value="${query.type eq 2 ? 'found' : (query.status eq 3 ? 'recovered' : (query.type eq 1 ? 'lost' : ''))}"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="page-head">
    <div class="wrap">
        <div class="crumbs">
            <a href="${ctx}/home">首页</a> / 信息检索
            <c:if test="${not empty query.keyword}"> / 关键词“${query.keyword}”</c:if>
        </div>
        <h1>
            <c:choose>
                <c:when test="${query.type eq 1}">寻物启事</c:when>
                <c:when test="${query.type eq 2}">失物招领</c:when>
                <c:when test="${query.status eq 3}">已找回信息</c:when>
                <c:otherwise>全部失物招领信息</c:otherwise>
            </c:choose>
        </h1>
    </div>
</div>

<div class="wrap">
    <form action="${ctx}/search" method="get" class="mt-16" style="display:flex;gap:8px;">
        <input class="input" type="text" name="keyword" value="${query.keyword}"
               placeholder="输入物品名称、地点关键字进行搜索"/>
        <input type="hidden" name="type" value="${query.type}"/>
        <input type="hidden" name="categoryId" value="${query.categoryId}"/>
        <input type="hidden" name="status" value="${query.status}"/>
        <button class="btn btn-primary" type="submit">搜索</button>
    </form>
</div>

<div class="wrap">
    <div class="layout-main">
        <!-- 左侧筛选 -->
        <aside class="filter-box card">
            <div class="filter-group">
                <h4>信息类型</h4>
                <div class="filter-list">
                    <c:url var="uAll" value="/search">
                        <c:param name="keyword" value="${query.keyword}"/>
                        <c:param name="categoryId" value="${query.categoryId}"/>
                        <c:param name="sort" value="${query.sort}"/>
                        <c:param name="status" value="${query.status}"/>
                    </c:url>
                    <a class="${empty query.type ? 'active' : ''}" href="${uAll}">全部类型</a>

                    <c:url var="uLost" value="/search">
                        <c:param name="keyword" value="${query.keyword}"/>
                        <c:param name="categoryId" value="${query.categoryId}"/>
                        <c:param name="sort" value="${query.sort}"/>
                        <c:param name="status" value="${query.status}"/>
                        <c:param name="type" value="1"/>
                    </c:url>
                    <a class="${query.type eq 1 ? 'active' : ''}" href="${uLost}">寻物启事</a>

                    <c:url var="uFound" value="/search">
                        <c:param name="keyword" value="${query.keyword}"/>
                        <c:param name="categoryId" value="${query.categoryId}"/>
                        <c:param name="sort" value="${query.sort}"/>
                        <c:param name="status" value="${query.status}"/>
                        <c:param name="type" value="2"/>
                    </c:url>
                    <a class="${query.type eq 2 ? 'active' : ''}" href="${uFound}">失物招领</a>
                </div>
            </div>

            <div class="filter-group">
                <h4>物品分类</h4>
                <div class="filter-list">
                    <c:url var="uCatAll" value="/search">
                        <c:param name="keyword" value="${query.keyword}"/>
                        <c:param name="type" value="${query.type}"/>
                        <c:param name="sort" value="${query.sort}"/>
                        <c:param name="status" value="${query.status}"/>
                    </c:url>
                    <a class="${empty query.categoryId ? 'active' : ''}" href="${uCatAll}">全部分类</a>
                    <c:forEach var="cat" items="${categories}">
                        <c:url var="uCat" value="/search">
                            <c:param name="keyword" value="${query.keyword}"/>
                            <c:param name="type" value="${query.type}"/>
                            <c:param name="sort" value="${query.sort}"/>
                            <c:param name="status" value="${query.status}"/>
                            <c:param name="categoryId" value="${cat.id}"/>
                        </c:url>
                        <a class="${query.categoryId eq cat.id ? 'active' : ''}" href="${uCat}">
                                ${empty cat.icon ? '🎒' : cat.icon} ${cat.name}
                            <span class="n">${empty cat.itemCount ? 0 : cat.itemCount}</span>
                        </a>
                    </c:forEach>
                </div>
            </div>

            <c:if test="${not empty query.keyword or not empty query.categoryId or not empty query.type or not empty query.status}">
                <div class="filter-group">
                    <a class="btn btn-outline btn-sm btn-block" href="${ctx}/search">清除全部筛选</a>
                </div>
            </c:if>
        </aside>

        <!-- 右侧结果 -->
        <div>
            <div class="result-head">
                <div class="count">
                    共找到 <b>${page.total}</b> 条信息
                    <c:if test="${page.total gt 0}">
                        <span class="muted small">（第 ${page.page} / ${page.totalPages} 页）</span>
                    </c:if>
                </div>
                <div class="sort-tabs">
                    <c:url var="uNew" value="/search">
                        <c:param name="keyword" value="${query.keyword}"/>
                        <c:param name="type" value="${query.type}"/>
                        <c:param name="categoryId" value="${query.categoryId}"/>
                        <c:param name="status" value="${query.status}"/>
                        <c:param name="sort" value="new"/>
                    </c:url>
                    <c:url var="uHot" value="/search">
                        <c:param name="keyword" value="${query.keyword}"/>
                        <c:param name="type" value="${query.type}"/>
                        <c:param name="categoryId" value="${query.categoryId}"/>
                        <c:param name="status" value="${query.status}"/>
                        <c:param name="sort" value="hot"/>
                    </c:url>
                    <a class="${query.sort ne 'hot' ? 'active' : ''}" href="${uNew}">最新发布</a>
                    <a class="${query.sort eq 'hot' ? 'active' : ''}" href="${uHot}">最多浏览</a>
                </div>
            </div>

            <c:choose>
                <c:when test="${empty page.list}">
                    <div class="card empty">
                        <span class="emoji">🔍</span>
                        <b>没有找到符合条件的信息</b>
                        <span>换个关键词试试，或者直接发布一条信息</span>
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

                    <c:if test="${page.totalPages gt 1}">
                        <div class="pager">
                            <c:url var="uPrev" value="/search">
                                <c:param name="keyword" value="${query.keyword}"/>
                                <c:param name="type" value="${query.type}"/>
                                <c:param name="categoryId" value="${query.categoryId}"/>
                                <c:param name="status" value="${query.status}"/>
                                <c:param name="sort" value="${query.sort}"/>
                                <c:param name="page" value="${page.prevPage}"/>
                            </c:url>
                            <c:choose>
                                <c:when test="${page.hasPrev}">
                                    <a href="${uPrev}">上一页</a>
                                </c:when>
                                <c:otherwise>
                                    <span class="disabled">上一页</span>
                                </c:otherwise>
                            </c:choose>

                            <c:forEach var="p" items="${page.pageNumbers}">
                                <c:url var="uPage" value="/search">
                                    <c:param name="keyword" value="${query.keyword}"/>
                                    <c:param name="type" value="${query.type}"/>
                                    <c:param name="categoryId" value="${query.categoryId}"/>
                                    <c:param name="status" value="${query.status}"/>
                                    <c:param name="sort" value="${query.sort}"/>
                                    <c:param name="page" value="${p}"/>
                                </c:url>
                                <c:choose>
                                    <c:when test="${p eq page.page}">
                                        <span class="active">${p}</span>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${uPage}">${p}</a>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>

                            <c:url var="uNext" value="/search">
                                <c:param name="keyword" value="${query.keyword}"/>
                                <c:param name="type" value="${query.type}"/>
                                <c:param name="categoryId" value="${query.categoryId}"/>
                                <c:param name="status" value="${query.status}"/>
                                <c:param name="sort" value="${query.sort}"/>
                                <c:param name="page" value="${page.nextPage}"/>
                            </c:url>
                            <c:choose>
                                <c:when test="${page.hasNext}">
                                    <a href="${uNext}">下一页</a>
                                </c:when>
                                <c:otherwise>
                                    <span class="disabled">下一页</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </c:if>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
