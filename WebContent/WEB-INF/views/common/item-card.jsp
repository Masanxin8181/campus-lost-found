<%@ page pageEncoding="UTF-8" %>
<%-- 信息卡片：在循环中使用，依赖变量 item --%>
<a class="item-card" href="${ctx}/item/detail/${item.id}">
    <div class="thumb">
        <c:choose>
            <c:when test="${not empty item.image}">
                <img src="${ctx}${item.image}" alt="${item.title}"/>
            </c:when>
            <c:otherwise>
                <span>${empty item.categoryIcon ? '🎒' : item.categoryIcon}</span>
            </c:otherwise>
        </c:choose>
    </div>
    <div class="body">
        <div class="top">
            <span class="tag ${item.typeClass}">${item.typeText}</span>
            <c:if test="${item.found}"><span class="badge badge-info">已找回</span></c:if>
            <c:if test="${item.pending}"><span class="badge badge-pending">待审核</span></c:if>
            <span class="cat">${item.categoryName}</span>
        </div>
        <h3>${item.title}</h3>
        <p class="desc">${item.summary}</p>
        <div class="meta">
            <span>📍 ${item.placeText}</span>
            <c:if test="${not empty item.happenTime}">
                <span>🕒 <fmt:formatDate value="${item.happenTime}" pattern="MM-dd HH:mm"/></span>
            </c:if>
        </div>
    </div>
    <div class="foot">
        <span class="who"><span class="avatar sm">${item.publisherAvatarChar}</span>${item.publisherName}</span>
        <span class="right">
            <span>👁 ${item.viewCount}</span>
            <span>💬 ${item.messageCount}</span>
        </span>
    </div>
</a>
