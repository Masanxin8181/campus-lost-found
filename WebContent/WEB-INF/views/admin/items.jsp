<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="信息管理"/>
<c:set var="activeNav" value="admin"/>
<c:set var="adminNav" value="items"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="shell">
        <%@ include file="/WEB-INF/views/common/admin-sidebar.jsp" %>

        <div class="panel">
            <div class="panel-head">
                <div>
                    <h1>信息管理</h1>
                    <p>全部失物招领信息，可按关键字、类型、分类、状态筛选，并执行审核 / 下架操作。</p>
                </div>
                <div class="flex gap-8">
                    <a class="btn btn-outline btn-sm" href="${ctx}/admin/export/excel">⬇ 导出 Excel</a>
                    <a class="btn btn-outline btn-sm" href="${ctx}/admin/export/xml">⬇ 导出 XML</a>
                </div>
            </div>

            <div class="card card-pad">
                <form action="${ctx}/admin/items" method="get"
                      style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
                    <input class="input" style="width:220px;" type="text" name="keyword"
                           value="${query.keyword}" placeholder="标题 / 内容 / 地点关键字"/>
                    <select class="select" style="width:140px;" name="type">
                        <option value="">全部类型</option>
                        <option value="1" ${query.type eq 1 ? 'selected' : ''}>寻物启事</option>
                        <option value="2" ${query.type eq 2 ? 'selected' : ''}>失物招领</option>
                    </select>
                    <select class="select" style="width:150px;" name="categoryId">
                        <option value="">全部分类</option>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}" ${query.categoryId eq cat.id ? 'selected' : ''}>${cat.name}</option>
                        </c:forEach>
                    </select>
                    <select class="select" style="width:140px;" name="status">
                        <option value="">全部状态</option>
                        <option value="0" ${query.status eq 0 ? 'selected' : ''}>待审核</option>
                        <option value="1" ${query.status eq 1 ? 'selected' : ''}>已发布</option>
                        <option value="2" ${query.status eq 2 ? 'selected' : ''}>已驳回</option>
                        <option value="3" ${query.status eq 3 ? 'selected' : ''}>已找回</option>
                        <option value="4" ${query.status eq 4 ? 'selected' : ''}>已下架</option>
                    </select>
                    <button class="btn btn-primary btn-sm" type="submit">筛选</button>
                    <a class="btn btn-outline btn-sm" href="${ctx}/admin/items">重置</a>
                    <span class="muted small">共 ${page.total} 条</span>
                </form>
            </div>

            <div class="card">
                <c:choose>
                    <c:when test="${empty page.list}">
                        <div class="empty">
                            <span class="emoji">🗂️</span>
                            <b>没有符合条件的信息</b>
                            <span>调整筛选条件后再试</span>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-wrap">
                            <table class="table">
                                <thead>
                                <tr>
                                    <th>信息</th>
                                    <th>类型</th>
                                    <th>分类</th>
                                    <th>状态</th>
                                    <th>发布人</th>
                                    <th>浏览</th>
                                    <th>发布时间</th>
                                    <th style="min-width:200px;">操作</th>
                                </tr>
                                </thead>
                                <tbody>
                                <c:forEach var="item" items="${page.list}">
                                    <tr>
                                        <td class="title-cell">
                                            <a href="${ctx}/item/detail/${item.id}">${item.title}</a>
                                            <div class="meta">${item.placeText}</div>
                                        </td>
                                        <td><span class="tag ${item.typeClass}">${item.typeText}</span></td>
                                        <td class="nowrap muted small">${item.categoryName}</td>
                                        <td><span class="${item.statusClass}">${item.statusText}</span></td>
                                        <td class="nowrap small">${item.publisherName}<br/>
                                            <span class="muted">${item.username}</span></td>
                                        <td class="nowrap muted">👁 ${item.viewCount}</td>
                                        <td class="nowrap muted small">
                                            <fmt:formatDate value="${item.createTime}" pattern="yyyy-MM-dd HH:mm"/>
                                        </td>
                                        <td>
                                            <div class="ops">
                                                <a class="btn btn-outline btn-sm" href="${ctx}/item/detail/${item.id}">查看</a>
                                                <c:if test="${item.status eq 0}">
                                                    <form action="${ctx}/admin/audit" method="post">
                                                        <input type="hidden" name="id" value="${item.id}"/>
                                                        <input type="hidden" name="from" value="items"/>
                                                        <button class="btn btn-primary btn-sm" type="submit"
                                                                name="status" value="1">通过</button>
                                                        <button class="btn btn-danger btn-sm" type="submit"
                                                                name="status" value="2">驳回</button>
                                                    </form>
                                                </c:if>
                                                <c:if test="${item.status ne 4}">
                                                    <form action="${ctx}/item/offline/${item.id}" method="post"
                                                          data-confirm="确认下架这条信息？">
                                                        <input type="hidden" name="from" value="admin"/>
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
                            <div class="pager" style="margin:18px 0 24px;">
                                <c:choose>
                                    <c:when test="${page.hasPrev}">
                                        <c:url var="uPrev" value="/admin/items">
                                            <c:param name="keyword" value="${query.keyword}"/>
                                            <c:param name="type" value="${query.type}"/>
                                            <c:param name="categoryId" value="${query.categoryId}"/>
                                            <c:param name="status" value="${query.status}"/>
                                            <c:param name="page" value="${page.prevPage}"/>
                                        </c:url>
                                        <a href="${uPrev}">上一页</a>
                                    </c:when>
                                    <c:otherwise><span class="disabled">上一页</span></c:otherwise>
                                </c:choose>

                                <c:forEach var="p" items="${page.pageNumbers}">
                                    <c:url var="uPage" value="/admin/items">
                                        <c:param name="keyword" value="${query.keyword}"/>
                                        <c:param name="type" value="${query.type}"/>
                                        <c:param name="categoryId" value="${query.categoryId}"/>
                                        <c:param name="status" value="${query.status}"/>
                                        <c:param name="page" value="${p}"/>
                                    </c:url>
                                    <c:choose>
                                        <c:when test="${p eq page.page}"><span class="active">${p}</span></c:when>
                                        <c:otherwise><a href="${uPage}">${p}</a></c:otherwise>
                                    </c:choose>
                                </c:forEach>

                                <c:choose>
                                    <c:when test="${page.hasNext}">
                                        <c:url var="uNext" value="/admin/items">
                                            <c:param name="keyword" value="${query.keyword}"/>
                                            <c:param name="type" value="${query.type}"/>
                                            <c:param name="categoryId" value="${query.categoryId}"/>
                                            <c:param name="status" value="${query.status}"/>
                                            <c:param name="page" value="${page.nextPage}"/>
                                        </c:url>
                                        <a href="${uNext}">下一页</a>
                                    </c:when>
                                    <c:otherwise><span class="disabled">下一页</span></c:otherwise>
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
