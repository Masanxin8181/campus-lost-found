<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="分类管理"/>
<c:set var="activeNav" value="admin"/>
<c:set var="adminNav" value="categories"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="shell">
        <%@ include file="/WEB-INF/views/common/admin-sidebar.jsp" %>

        <div class="panel">
            <div class="panel-head">
                <div>
                    <h1>分类管理</h1>
                    <p>共 ${categories.size()} 个分类。分类下有信息时不允许删除，可改为「停用」。</p>
                </div>
            </div>

            <div class="card card-pad">
                <form action="${ctx}/admin/category/save" method="post"
                      style="display:flex;gap:10px;flex-wrap:wrap;align-items:flex-end;">
                    <c:if test="${not empty editing}">
                        <input type="hidden" name="id" value="${editing.id}"/>
                    </c:if>
                    <div>
                        <label class="hint" for="name">分类名称</label>
                        <input class="input" style="width:180px;" type="text" id="name" name="name"
                               maxlength="20" value="${editing.name}" placeholder="例如：证件卡片"/>
                    </div>
                    <div>
                        <label class="hint" for="icon">图标</label>
                        <input class="input" style="width:80px;" type="text" id="icon" name="icon"
                               maxlength="4" value="${editing.icon}" placeholder="🪪"/>
                    </div>
                    <div>
                        <label class="hint" for="sortNo">排序号</label>
                        <input class="input" style="width:90px;" type="number" id="sortNo" name="sortNo"
                               value="${empty editing ? 0 : editing.sortNo}"/>
                    </div>
                    <div>
                        <label class="hint" for="status">状态</label>
                        <select class="select" style="width:110px;" id="status" name="status">
                            <option value="1" ${editing.status ne 0 ? 'selected' : ''}>启用</option>
                            <option value="0" ${editing.status eq 0 ? 'selected' : ''}>停用</option>
                        </select>
                    </div>
                    <button class="btn btn-primary btn-sm" type="submit">
                        ${empty editing ? '新增分类' : '保存修改'}
                    </button>
                    <c:if test="${not empty editing}">
                        <a class="btn btn-outline btn-sm" href="${ctx}/admin/categories">取消编辑</a>
                    </c:if>
                </form>
            </div>

            <div class="card">
                <div class="table-wrap">
                    <table class="table">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>图标</th>
                            <th>分类名称</th>
                            <th>排序</th>
                            <th>状态</th>
                            <th>已发布信息</th>
                            <th>操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="cat" items="${categories}">
                            <tr>
                                <td class="muted">${cat.id}</td>
                                <td style="font-size:18px;">${empty cat.icon ? '🎒' : cat.icon}</td>
                                <td><b>${cat.name}</b></td>
                                <td class="muted">${cat.sortNo}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${cat.status eq 1}"><span class="badge badge-success">启用</span></c:when>
                                        <c:otherwise><span class="badge badge-muted">停用</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="muted">${empty cat.itemCount ? 0 : cat.itemCount} 条</td>
                                <td>
                                    <div class="ops">
                                        <a class="btn btn-outline btn-sm"
                                           href="${ctx}/admin/categories?edit=${cat.id}">编辑</a>
                                        <form action="${ctx}/admin/category/delete" method="post"
                                              data-confirm="确认删除分类「${cat.name}」？">
                                            <input type="hidden" name="id" value="${cat.id}"/>
                                            <button class="btn btn-danger btn-sm" type="submit">删除</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
