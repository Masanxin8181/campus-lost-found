<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="我的发布"/>
<c:set var="activeNav" value="my"/>
<c:set var="userNav" value="items"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="shell">
        <%@ include file="/WEB-INF/views/common/user-sidebar.jsp" %>

        <div class="panel">
            <div class="panel-head">
                <div>
                    <h1>发布记录管理</h1>
                    <p>共 ${itemCount} 条信息（不含已下架）。可编辑、标记已找回或下架自己的信息。</p>
                </div>
                <a class="btn btn-primary" href="${ctx}/item/publish">＋ 发布新信息</a>
            </div>

            <div class="card">
                <div class="card-head" style="flex-wrap:wrap;">
                    <div class="flex gap-8" style="flex-wrap:wrap;">
                        <a class="chip ${empty query.status ? 'active' : ''}" href="${ctx}/user/items">全部</a>
                        <a class="chip ${query.status eq 0 ? 'active' : ''}" href="${ctx}/user/items?status=0">
                            待审核 <span class="muted">${myPending}</span>
                        </a>
                        <a class="chip ${query.status eq 1 ? 'active' : ''}" href="${ctx}/user/items?status=1">
                            已发布 <span class="muted">${myPublished}</span>
                        </a>
                        <a class="chip ${query.status eq 2 ? 'active' : ''}" href="${ctx}/user/items?status=2">
                            已驳回 <span class="muted">${myRejected}</span>
                        </a>
                        <a class="chip ${query.status eq 3 ? 'active' : ''}" href="${ctx}/user/items?status=3">
                            已找回 <span class="muted">${myFound}</span>
                        </a>
                        <a class="chip ${query.status eq 4 ? 'active' : ''}" href="${ctx}/user/items?status=4">
                            已下架 <span class="muted">${myOffline}</span>
                        </a>
                    </div>
                </div>

                <c:choose>
                    <c:when test="${empty page.list}">
                        <div class="empty">
                            <span class="emoji">📭</span>
                            <b>这个分类下还没有信息</b>
                            <span>换个状态看看，或者发布一条新信息</span>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-wrap">
                            <table class="table">
                                <thead>
                                <tr>
                                    <th>信息</th>
                                    <th>类型</th>
                                    <th>状态</th>
                                    <th>浏览 / 留言</th>
                                    <th>发布时间</th>
                                    <th style="min-width:210px;">操作</th>
                                </tr>
                                </thead>
                                <tbody>
                                <c:forEach var="item" items="${page.list}">
                                    <tr>
                                        <td class="title-cell">
                                            <a href="${ctx}/item/detail/${item.id}">${item.title}</a>
                                            <div class="meta">
                                                    ${item.categoryName} · ${item.placeText}
                                                <c:if test="${not empty item.auditRemark}">
                                                    · 审核意见：${item.auditRemark}
                                                </c:if>
                                            </div>
                                        </td>
                                        <td><span class="tag ${item.typeClass}">${item.typeText}</span></td>
                                        <td><span class="${item.statusClass}">${item.statusText}</span></td>
                                        <td class="nowrap muted">👁 ${item.viewCount} · 💬 ${item.messageCount}</td>
                                        <td class="nowrap muted small">
                                            <fmt:formatDate value="${item.createTime}" pattern="yyyy-MM-dd HH:mm"/>
                                        </td>
                                        <td>
                                            <div class="ops">
                                                <a class="btn btn-outline btn-sm" href="${ctx}/item/detail/${item.id}">查看</a>
                                                <c:if test="${item.status ne 3 and item.status ne 4}">
                                                    <a class="btn btn-outline btn-sm" href="${ctx}/item/edit/${item.id}">编辑</a>
                                                </c:if>
                                                <c:if test="${item.status eq 1}">
                                                    <form action="${ctx}/item/found/${item.id}" method="post"
                                                          data-confirm="确认该物品已经找回？">
                                                        <input type="hidden" name="from" value="mine"/>
                                                        <button class="btn btn-ghost btn-sm" type="submit">已找回</button>
                                                    </form>
                                                </c:if>
                                                <c:if test="${item.status ne 4}">
                                                    <form action="${ctx}/item/offline/${item.id}" method="post"
                                                          data-confirm="确认下架这条信息？">
                                                        <button class="btn btn-danger btn-sm" type="submit">下架</button>
                                                    </form>
                                                </c:if>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                                </tbody>
                            </table>
                        </div>

                        <c:if test="${page.totalPages gt 1}">
                            <div class="pager">
                                <c:choose>
                                    <c:when test="${page.hasPrev}">
                                        <a href="${ctx}/user/items?status=${query.status}&page=${page.prevPage}">上一页</a>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="disabled">上一页</span>
                                    </c:otherwise>
                                </c:choose>

                                <c:forEach var="p" items="${page.pageNumbers}">
                                    <c:choose>
                                        <c:when test="${p eq page.page}">
                                            <span class="active">${p}</span>
                                        </c:when>
                                        <c:otherwise>
                                            <a href="${ctx}/user/items?status=${query.status}&page=${p}">${p}</a>
                                        </c:otherwise>
                                    </c:choose>
                                </c:forEach>

                                <c:choose>
                                    <c:when test="${page.hasNext}">
                                        <a href="${ctx}/user/items?status=${query.status}&page=${page.nextPage}">下一页</a>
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
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
