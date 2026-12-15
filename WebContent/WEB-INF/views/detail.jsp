<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="${item.title}"/>
<c:set var="activeNav" value="${item.type eq 2 ? 'found' : 'lost'}"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="crumbs muted small mt-16">
        <a href="${ctx}/home">首页</a> /
        <a href="${ctx}/search?type=${item.type}">${item.typeText}</a> /
        <a href="${ctx}/search?categoryId=${item.categoryId}">${item.categoryName}</a> / 详情
    </div>

    <div class="detail-grid">
        <!-- 主体 -->
        <div>
            <article class="card detail-main">
                <div class="detail-head">
                    <span class="tag ${item.typeClass}">${item.typeText}</span>
                    <span class="${item.statusClass}">${item.statusText}</span>
                    <c:if test="${item.found}">
                        <span class="badge badge-success">物归原主</span>
                    </c:if>
                </div>

                <h1>${item.title}</h1>

                <div class="detail-meta">
                    <span>🗂️ ${item.categoryName}</span>
                    <span>📍 ${item.placeText}</span>
                    <c:if test="${not empty item.happenTime}">
                        <span>🕒 <fmt:formatDate value="${item.happenTime}" pattern="yyyy-MM-dd HH:mm"/></span>
                    </c:if>
                    <span>👁️ ${item.viewCount} 次浏览</span>
                    <span>💬 ${messageCount} 条留言</span>
                    <span>📅 发布于 <fmt:formatDate value="${item.createTime}" pattern="yyyy-MM-dd HH:mm"/></span>
                </div>

                <c:if test="${not empty item.auditRemark and item.status ne 1}">
                    <div class="flash ${item.status eq 2 ? 'flash-err' : 'flash-ok'}" style="margin-top:18px;">
                        <span>📝</span><span>审核意见：${item.auditRemark}</span>
                    </div>
                </c:if>

                <c:if test="${not empty item.image}">
                    <div class="detail-image">
                        <img src="${ctx}${item.image}" alt="${item.title}"/>
                    </div>
                </c:if>

                <div class="detail-content">${item.content}</div>
            </article>

            <!-- 留言区 -->
            <section class="card mt-24" id="messages">
                <div class="card-head">
                    <h3>在线留言<c:if test="${messageCount gt 0}">（${messageCount}）</c:if></h3>
                    <span class="muted small">请文明沟通，不要在留言中公开他人隐私</span>
                </div>
                <div class="card-pad">
                    <c:choose>
                        <c:when test="${empty messages}">
                            <div class="empty" style="padding:32px 0;">
                                <span class="emoji">💬</span>
                                <b>还没有人留言</b>
                                <span>如果你知道线索，第一条留言就交给你了</span>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="msg-list">
                                <c:forEach var="m" items="${messages}">
                                    <div class="msg-item">
                                        <span class="avatar ${m.adminMessage ? 'teal' : ''}">${m.avatarChar}</span>
                                        <div class="msg-body">
                                            <div class="msg-top">
                                                <b>${m.displayName}</b>
                                                <c:if test="${m.adminMessage}">
                                                    <span class="badge badge-success">管理员</span>
                                                </c:if>
                                                <c:if test="${m.userId eq item.userId}">
                                                    <span class="badge badge-info">发布者</span>
                                                </c:if>
                                                <time><fmt:formatDate value="${m.createTime}" pattern="MM-dd HH:mm"/></time>
                                            </div>
                                            <div class="msg-text">${m.content}</div>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <c:choose>
                        <c:when test="${not empty sessionScope.loginUser}">
                            <form class="msg-form mt-16" action="${ctx}/item/message" method="post">
                                <span class="avatar">${sessionScope.loginUser.avatarChar}</span>
                                <div style="flex:1;">
                                    <textarea class="textarea" id="msgContent" name="content" rows="3"
                                              maxlength="500" style="min-height:88px;"
                                              placeholder="提供线索、约定认领时间，或者表达感谢……"></textarea>
                                    <div class="flex between center mt-8">
                                        <span class="hint" id="msgCounter">0 / 500</span>
                                        <button class="btn btn-primary btn-sm" type="submit">发表留言</button>
                                    </div>
                                </div>
                                <input type="hidden" name="itemId" value="${item.id}"/>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <div class="flash flash-ok mt-16" style="margin-top:18px;">
                                <span>🔐</span>
                                <span>登录后可以留言沟通</span>
                                <a class="btn btn-primary btn-sm" style="margin-left:auto;"
                                   href="${ctx}/login?redirect=/item/detail/${item.id}">去登录</a>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </section>
        </div>

        <!-- 侧栏 -->
        <aside>
            <div class="card aside-card">
                <h3 style="font-size:15px;margin-bottom:14px;">联系方式</h3>
                <div class="publisher">
                    <span class="avatar lg">${item.publisherAvatarChar}</span>
                    <div>
                        <div class="name">${item.contactName != null ? item.contactName : item.publisherName}</div>
                        <div class="muted small">
                            <c:if test="${item.type eq 2}">拾获者</c:if>
                            <c:if test="${item.type eq 1}">失主</c:if>
                            · 发布于 <fmt:formatDate value="${item.createTime}" pattern="yyyy-MM-dd"/>
                        </div>
                    </div>
                </div>

                <c:if test="${not empty item.contactPhone}">
                    <div class="contact-row">
                        <span class="muted">联系电话</span>
                        <b>${item.contactPhone}</b>
                    </div>
                </c:if>
                <c:if test="${not empty item.place}">
                    <div class="contact-row">
                        <span class="muted">地点</span>
                        <b style="font-size:14px;">${item.place}</b>
                    </div>
                </c:if>

                <div class="safe-tip mt-16">
                    ⚠️ 安全提示：请在校园内公共场所交接物品，不要向陌生人转账、发红包或透露银行卡信息。
                </div>
            </div>

            <c:if test="${canManage}">
                <div class="card aside-card">
                    <h3 style="font-size:15px;margin-bottom:14px;">管理操作</h3>
                    <div class="action-stack">
                        <c:if test="${not item.found}">
                            <a class="btn btn-outline btn-block" href="${ctx}/item/edit/${item.id}">编辑信息</a>

                            <form action="${ctx}/item/found/${item.id}" method="post"
                                  data-confirm="确认已经找回该物品？标记后信息会显示「已找回」。">
                                <button class="btn btn-primary btn-block" type="submit">标记为已找回</button>
                            </form>
                        </c:if>

                        <form action="${ctx}/item/offline/${item.id}" method="post"
                              data-confirm="确认下架这条信息？下架后前台不再展示。">
                            <button class="btn btn-danger btn-block" type="submit">下架信息</button>
                        </form>
                    </div>
                </div>
            </c:if>

            <div class="card aside-card">
                <h3 style="font-size:15px;margin-bottom:12px;">温馨提示</h3>
                <p class="muted small" style="line-height:1.8;">
                    1. 发布信息需经管理员审核后才会公开展示；<br/>
                    2. 信息发布后如已找回，请及时标记为「已找回」；<br/>
                    3. 捡到贵重物品（证件、手机等）建议同时交到保卫处或宿管值班室。
                </p>
            </div>
        </aside>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
