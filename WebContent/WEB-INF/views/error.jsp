<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="statusCode" value="${pageContext.errorData.statusCode}"/>
<c:set var="pageTitle" value="出错了"/>
<c:set var="activeNav" value=""/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="card mt-32" style="padding:60px 30px;text-align:center;">
        <div style="font-size:56px;line-height:1;">🧭</div>

        <c:choose>
            <c:when test="${not empty errorTitle}">
                <h1 class="mt-16" style="font-size:24px;">${errorTitle}</h1>
                <p class="muted mt-8">${errorMessage}</p>
            </c:when>
            <c:when test="${statusCode eq 404}">
                <h1 class="mt-16" style="font-size:24px;">404 · 页面走丢了</h1>
                <p class="muted mt-8">你访问的页面不存在，可能已被移动或删除。</p>
            </c:when>
            <c:when test="${statusCode eq 403}">
                <h1 class="mt-16" style="font-size:24px;">403 · 没有访问权限</h1>
                <p class="muted mt-8">当前账号无权访问该页面，请使用管理员账号登录。</p>
            </c:when>
            <c:when test="${statusCode eq 400}">
                <h1 class="mt-16" style="font-size:24px;">400 · 请求有误</h1>
                <p class="muted mt-8">访问地址或请求参数不正确，请从首页重新进入。</p>
            </c:when>
            <c:otherwise>
                <h1 class="mt-16" style="font-size:24px;">服务器开小差了</h1>
                <p class="muted mt-8">
                    请求处理失败，请稍后重试。如果问题持续出现，请联系管理员。
                </p>
                <c:if test="${not empty pageContext.exception}">
                    <p class="muted small mt-16" style="word-break:break-all;">
                        错误信息：${pageContext.exception.message}
                    </p>
                </c:if>
            </c:otherwise>
        </c:choose>

        <div class="mt-24 flex gap-12" style="justify-content:center;">
            <a class="btn btn-primary" href="${ctx}/home">返回首页</a>
            <a class="btn btn-outline" href="${ctx}/search">去看失物信息</a>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
