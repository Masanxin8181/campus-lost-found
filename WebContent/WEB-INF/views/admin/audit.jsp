<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="信息审核"/>
<c:set var="activeNav" value="admin"/>
<c:set var="adminNav" value="audit"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="shell">
        <%@ include file="/WEB-INF/views/common/admin-sidebar.jsp" %>

        <div class="panel">
            <div class="panel-head">
                <div>
                    <h1>信息审核</h1>
                    <p>共 ${page.total} 条待审核信息。审核通过后信息才会在前台展示，驳回时请填写理由。</p>
                </div>
                <c:if test="${not empty page.list}">
                    <form action="${ctx}/admin/audit/batch" method="post"
                          data-confirm="确认通过本页全部 ${page.list.size()} 条信息？">
                        <c:forEach var="it" items="${page.list}">
                            <input type="hidden" name="ids" value="${it.id}"/>
                        </c:forEach>
                        <button class="btn btn-ghost btn-sm" type="submit">一键通过本页全部</button>
                    </form>
                </c:if>
            </div>

            <div class="card">
                <c:choose>
                    <c:when test="${empty page.list}">
                        <div class="empty">
                            <span class="emoji">🎉</span>
                            <b>当前没有待审核的信息</b>
                            <span>所有提交的信息都已处理完毕</span>
                            <div class="mt-16">
                                <a class="btn btn-outline" href="${ctx}/admin/items">查看全部信息</a>
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="audit-list">
                            <c:forEach var="item" items="${page.list}">
                                <form class="audit-item" action="${ctx}/admin/audit" method="post">
                                    <input type="hidden" name="id" value="${item.id}"/>

                                    <div class="thumb">
                                        <c:choose>
                                            <c:when test="${not empty item.image}">
                                                <img src="${ctx}${item.image}" alt=""/>
                                            </c:when>
                                            <c:otherwise>${empty item.categoryIcon ? '🎒' : item.categoryIcon}</c:otherwise>
                                        </c:choose>
                                    </div>

                                    <div class="info">
                                        <h3>
                                            <span class="tag ${item.typeClass}">${item.typeText}</span>
                                            <a href="${ctx}/item/detail/${item.id}">${item.title}</a>
                                        </h3>
                                        <div class="text">${item.content}</div>
                                        <div class="muted small">
                                            ${item.categoryName} · ${item.placeText} ·
                                            发布人 ${item.publisherName}（${item.username}） ·
                                            联系方式 ${item.contactPhone} ·
                                            <fmt:formatDate value="${item.createTime}" pattern="yyyy-MM-dd HH:mm"/>
                                        </div>
                                        <div class="ops mt-8">
                                            <input class="input" type="text" name="remark"
                                                   placeholder="审核意见，可留空（驳回时建议填写原因）"/>
                                            <button class="btn btn-primary btn-sm" type="submit"
                                                    name="status" value="1">通过审核</button>
                                            <button class="btn btn-danger btn-sm" type="submit"
                                                    name="status" value="2">驳回</button>
                                            <a class="btn btn-outline btn-sm" href="${ctx}/item/detail/${item.id}">查看详情</a>
                                        </div>
                                    </div>
                                </form>
                            </c:forEach>
                        </div>

                        <c:if test="${page.totalPages gt 1}">
                            <div class="pager" style="margin:18px 0 24px;">
                                <c:choose>
                                    <c:when test="${page.hasPrev}">
                                        <a href="${ctx}/admin/audit?page=${page.prevPage}">上一页</a>
                                    </c:when>
                                    <c:otherwise><span class="disabled">上一页</span></c:otherwise>
                                </c:choose>
                                <c:forEach var="p" items="${page.pageNumbers}">
                                    <c:choose>
                                        <c:when test="${p eq page.page}"><span class="active">${p}</span></c:when>
                                        <c:otherwise><a href="${ctx}/admin/audit?page=${p}">${p}</a></c:otherwise>
                                    </c:choose>
                                </c:forEach>
                                <c:choose>
                                    <c:when test="${page.hasNext}">
                                        <a href="${ctx}/admin/audit?page=${page.nextPage}">下一页</a>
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
