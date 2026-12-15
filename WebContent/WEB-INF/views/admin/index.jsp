<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="后台管理"/>
<c:set var="activeNav" value="admin"/>
<c:set var="adminNav" value="index"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="shell">
        <%@ include file="/WEB-INF/views/common/admin-sidebar.jsp" %>

        <div class="panel">
            <div class="panel-head">
                <div>
                    <h1>数据概览</h1>
                    <p>平台运营情况一览，待审核信息请及时处理。</p>
                </div>
                <div class="flex gap-8">
                    <a class="btn btn-outline btn-sm" href="${ctx}/admin/export/excel">⬇ 导出 Excel</a>
                    <a class="btn btn-outline btn-sm" href="${ctx}/admin/export/xml">⬇ 导出 XML</a>
                </div>
            </div>

            <div class="kpi-grid">
                <div class="kpi hl">
                    <span>待审核</span>
                    <b>${pending}</b>
                    <div class="trend">需要管理员处理</div>
                </div>
                <div class="kpi">
                    <span>信息总数</span>
                    <b>${totalItems}</b>
                    <div class="trend">含各种状态</div>
                </div>
                <div class="kpi">
                    <span>已发布</span>
                    <b>${published}</b>
                    <div class="trend">前台可见</div>
                </div>
                <div class="kpi">
                    <span>已找回</span>
                    <b>${found}</b>
                    <div class="trend">物归原主</div>
                </div>
            </div>

            <div class="detail-grid" style="margin:0;">
                <div>
                    <div class="card">
                        <div class="card-head">
                            <h3>分类信息分布</h3>
                            <span class="muted small">仅统计已发布 / 已找回</span>
                        </div>
                        <div class="card-pad">
                            <div class="bars">
                                <c:forEach var="cat" items="${categoryStats}">
                                    <div class="bar-row">
                                        <span>${empty cat.icon ? '🎒' : cat.icon} ${cat.name}</span>
                                        <span class="bar-track">
                                            <span class="bar-fill"
                                                  style="width:${(cat.itemCount * 100) / maxCategory}%;"></span>
                                        </span>
                                        <span class="num">${cat.itemCount}</span>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>

                    <div class="card mt-24">
                        <div class="card-head">
                            <h3>最近待审核</h3>
                            <a class="link" href="${ctx}/admin/audit">全部待审核 →</a>
                        </div>
                        <c:choose>
                            <c:when test="${empty pendingItems}">
                                <div class="empty" style="padding:36px 20px;">
                                    <span class="emoji">🎉</span>
                                    <b>没有待审核的信息</b>
                                    <span>所有信息都已处理完毕</span>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="audit-list">
                                    <c:forEach var="item" items="${pendingItems}">
                                        <div class="audit-item">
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
                                                <div class="text">${item.summary}</div>
                                                <div class="muted small">
                                                    发布人：${item.publisherName} ·
                                                    地点：${item.placeText} ·
                                                    <fmt:formatDate value="${item.createTime}" pattern="MM-dd HH:mm"/>
                                                </div>
                                                <div class="ops mt-8">
                                                    <form action="${ctx}/admin/audit" method="post" class="inline-form">
                                                        <input type="hidden" name="id" value="${item.id}"/>
                                                        <input class="input" type="text" name="remark" placeholder="审核意见（可留空）"/>
                                                        <button class="btn btn-primary btn-sm" name="status" value="1" type="submit">通过</button>
                                                        <button class="btn btn-danger btn-sm" name="status" value="2" type="submit">驳回</button>
                                                    </form>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <aside>
                    <div class="card aside-card">
                        <h3 style="font-size:15px;margin-bottom:14px;">平台数据</h3>
                        <div class="contact-row"><span class="muted">注册用户</span><b>${userCount} 人</b></div>
                        <div class="contact-row"><span class="muted">在线留言</span><b>${messageCount} 条</b></div>
                        <div class="contact-row"><span class="muted">寻物启事</span><b>${lostCount} 条</b></div>
                        <div class="contact-row"><span class="muted">失物招领</span><b>${foundTypeCount} 条</b></div>
                        <div class="contact-row"><span class="muted">已驳回</span><b>${rejected} 条</b></div>
                    </div>

                    <div class="card aside-card">
                        <h3 style="font-size:15px;margin-bottom:12px;">最新留言</h3>
                        <c:choose>
                            <c:when test="${empty recentMessages}">
                                <p class="muted small">暂无留言</p>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="m" items="${recentMessages}">
                                    <div style="padding:10px 0;border-bottom:1px dashed var(--line);">
                                        <div class="flex between center">
                                            <b class="small">${m.displayName}</b>
                                            <span class="muted small">
                                                <fmt:formatDate value="${m.createTime}" pattern="MM-dd HH:mm"/>
                                            </span>
                                        </div>
                                        <div class="small muted" style="margin-top:2px;">${m.content}</div>
                                        <a class="small" style="color:var(--primary);"
                                           href="${ctx}/item/detail/${m.itemId}#messages">查看信息 →</a>
                                    </div>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </aside>
            </div>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
