<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="用户管理"/>
<c:set var="activeNav" value="admin"/>
<c:set var="adminNav" value="users"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="shell">
        <%@ include file="/WEB-INF/views/common/admin-sidebar.jsp" %>

        <div class="panel">
            <div class="panel-head">
                <div>
                    <h1>用户管理</h1>
                    <p>共 ${page.total} 个账号。可禁用违规账号，禁用后该用户将无法登录。</p>
                </div>
            </div>

            <div class="card card-pad">
                <form action="${ctx}/admin/users" method="get"
                      style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
                    <input class="input" style="width:260px;" type="text" name="keyword"
                           value="${keyword}" placeholder="用户名 / 姓名 / 手机号"/>
                    <button class="btn btn-primary btn-sm" type="submit">搜索</button>
                    <a class="btn btn-outline btn-sm" href="${ctx}/admin/users">重置</a>
                </form>
            </div>

            <div class="card">
                <div class="table-wrap">
                    <table class="table">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>用户名</th>
                            <th>真实姓名</th>
                            <th>学号 / 工号</th>
                            <th>手机号</th>
                            <th>角色</th>
                            <th>状态</th>
                            <th>注册时间</th>
                            <th>操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="u" items="${page.list}">
                            <tr>
                                <td class="muted">${u.id}</td>
                                <td>
                                    <div class="flex gap-8 center">
                                        <span class="avatar sm ${u.admin ? 'teal' : ''}">${u.avatarChar}</span>
                                        <b>${u.username}</b>
                                    </div>
                                </td>
                                <td>${empty u.realName ? '-' : u.realName}</td>
                                <td class="muted small">${empty u.schoolNo ? '-' : u.schoolNo}</td>
                                <td class="muted small">${empty u.phone ? '-' : u.phone}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${u.admin}"><span class="badge badge-success">管理员</span></c:when>
                                        <c:otherwise><span class="badge">普通用户</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${u.status eq 1}"><span class="badge badge-success">正常</span></c:when>
                                        <c:otherwise><span class="badge badge-danger">已禁用</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="nowrap muted small">
                                    <fmt:formatDate value="${u.createTime}" pattern="yyyy-MM-dd HH:mm"/>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${u.admin}">
                                            <span class="muted small">管理员账号</span>
                                        </c:when>
                                        <c:when test="${u.status eq 1}">
                                            <form action="${ctx}/admin/user/status" method="post"
                                                  data-confirm="确认禁用用户 ${u.username}？">
                                                <input type="hidden" name="id" value="${u.id}"/>
                                                <input type="hidden" name="status" value="0"/>
                                                <button class="btn btn-danger btn-sm" type="submit">禁用</button>
                                            </form>
                                        </c:when>
                                        <c:otherwise>
                                            <form action="${ctx}/admin/user/status" method="post">
                                                <input type="hidden" name="id" value="${u.id}"/>
                                                <input type="hidden" name="status" value="1"/>
                                                <button class="btn btn-ghost btn-sm" type="submit">启用</button>
                                            </form>
                                        </c:otherwise>
                                    </c:choose>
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
                                <a href="${ctx}/admin/users?keyword=${keyword}&page=${page.prevPage}">上一页</a>
                            </c:when>
                            <c:otherwise><span class="disabled">上一页</span></c:otherwise>
                        </c:choose>
                        <c:forEach var="p" items="${page.pageNumbers}">
                            <c:choose>
                                <c:when test="${p eq page.page}"><span class="active">${p}</span></c:when>
                                <c:otherwise><a href="${ctx}/admin/users?keyword=${keyword}&page=${p}">${p}</a></c:otherwise>
                            </c:choose>
                        </c:forEach>
                        <c:choose>
                            <c:when test="${page.hasNext}">
                                <a href="${ctx}/admin/users?keyword=${keyword}&page=${page.nextPage}">下一页</a>
                            </c:when>
                            <c:otherwise><span class="disabled">下一页</span></c:otherwise>
                        </c:choose>
                    </div>
                </c:if>
            </div>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
