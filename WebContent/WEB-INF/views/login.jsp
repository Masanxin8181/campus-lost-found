<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="登录"/>
<c:set var="activeNav" value=""/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="auth-wrap">
    <div class="auth-card">
        <div class="auth-side" aria-hidden="true"></div>

        <div class="auth-form">
            <h2>登录</h2>
            <p class="sub">还没有账号？<a href="${ctx}/register">立即注册</a></p>

            <form action="${ctx}/login" method="post">
                <input type="hidden" name="redirect" value="${redirect}"/>

                <div class="field">
                    <label for="username">用户名</label>
                    <input class="input" type="text" id="username" name="username"
                           value="${username}" placeholder="请输入用户名" autocomplete="username"/>
                </div>

                <div class="field">
                    <label for="password">密码</label>
                    <input class="input" type="password" id="password" name="password"
                           placeholder="请输入密码" autocomplete="current-password"/>
                </div>

                <div class="field">
                    <label for="captcha">验证码</label>
                    <div class="captcha-row">
                        <input class="input" type="text" id="captcha" name="captcha" maxlength="4"
                               placeholder="请输入右侧验证码" autocomplete="off"/>
                        <img class="captcha-img" src="${ctx}/captcha" data-captcha="${ctx}/captcha"
                             alt="验证码" title="点击刷新验证码"/>
                    </div>
                </div>

                <button class="btn btn-primary btn-block" type="submit">登 录</button>
            </form>

            <div class="demo-tip">
                <strong>演示账号</strong><br/>
                管理员：admin / admin123<br/>
                普通用户：zhangsan / 123456、lisi / 123456
            </div>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
