<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="个人中心"/>
<c:set var="activeNav" value="my"/>
<c:set var="userNav" value="index"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="shell">
        <%@ include file="/WEB-INF/views/common/user-sidebar.jsp" %>

        <div class="panel">
            <div class="panel-head">
                <div>
                    <h1>个人中心</h1>
                    <p>你好，${user.displayName}！这里可以查看发布记录与账号信息。</p>
                </div>
                <a class="btn btn-primary" href="${ctx}/item/publish">＋ 发布信息</a>
            </div>

            <div class="kpi-grid">
                <div class="kpi hl">
                    <span>累计发布</span>
                    <b>${itemCount}</b>
                    <div class="trend">不含已下架信息</div>
                </div>
                <div class="kpi">
                    <span>待审核</span>
                    <b>${myPending}</b>
                    <div class="trend">审核通过后将公开展示</div>
                </div>
                <div class="kpi">
                    <span>已找回</span>
                    <b>${myFound}</b>
                    <div class="trend">物归原主的信息</div>
                </div>
                <div class="kpi">
                    <span>我的留言</span>
                    <b>${messageCount}</b>
                    <div class="trend">在信息下的沟通记录</div>
                </div>
            </div>

            <div class="card">
                <div class="card-head">
                    <h3>账号信息</h3>
                    <a class="link" href="${ctx}/user/profile">修改资料 →</a>
                </div>
                <div class="card-pad">
                    <div class="field-row">
                        <div>
                            <div class="hint">用户名</div>
                            <div>${user.username}</div>
                        </div>
                        <div>
                            <div class="hint">真实姓名</div>
                            <div>${empty user.realName ? '未填写' : user.realName}</div>
                        </div>
                        <div>
                            <div class="hint">学号 / 工号</div>
                            <div>${empty user.schoolNo ? '未填写' : user.schoolNo}</div>
                        </div>
                        <div>
                            <div class="hint">手机号</div>
                            <div>${empty user.phone ? '未填写' : user.phone}</div>
                        </div>
                        <div>
                            <div class="hint">邮箱</div>
                            <div>${empty user.email ? '未填写' : user.email}</div>
                        </div>
                        <div>
                            <div class="hint">注册时间</div>
                            <div><fmt:formatDate value="${user.createTime}" pattern="yyyy-MM-dd HH:mm"/></div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="card">
                <div class="card-head">
                    <h3>最近发布</h3>
                    <a class="link" href="${ctx}/user/items">全部记录 →</a>
                </div>

                <c:choose>
                    <c:when test="${empty recentItems}">
                        <div class="empty">
                            <span class="emoji">📭</span>
                            <b>还没有发布过信息</b>
                            <span>丢了东西？捡到东西？都可以发一条信息</span>
                            <div class="mt-16">
                                <a class="btn btn-primary" href="${ctx}/item/publish">立即发布</a>
                            </div>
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
                                    <th>操作</th>
                                </tr>
                                </thead>
                                <tbody>
                                <c:forEach var="item" items="${recentItems}">
                                    <tr>
                                        <td class="title-cell">
                                            <a href="${ctx}/item/detail/${item.id}">${item.title}</a>
                                            <div class="meta">${item.categoryName} · ${item.placeText}</div>
                                        </td>
                                        <td><span class="tag ${item.typeClass}">${item.typeText}</span></td>
                                        <td><span class="${item.statusClass}">${item.statusText}</span></td>
                                        <td class="nowrap muted">👁 ${item.viewCount} · 💬 ${item.messageCount}</td>
                                        <td class="nowrap muted small">
                                            <fmt:formatDate value="${item.createTime}" pattern="yyyy-MM-dd HH:mm"/>
                                        </td>
                                        <td>
                                            <a class="btn btn-outline btn-sm" href="${ctx}/item/detail/${item.id}">查看</a>
                                        </td>
                                    </tr>
                                </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
