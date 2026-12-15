<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="注册"/>
<c:set var="activeNav" value=""/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="auth-wrap">
    <div class="auth-card">
        <div class="auth-side" aria-hidden="true"></div>

        <div class="auth-form">
            <h2>注册账号</h2>
            <p class="sub">已经有账号？<a href="${ctx}/login">直接登录</a></p>

            <form action="${ctx}/register" method="post">
                <div class="field-row">
                    <div class="field">
                        <label for="username">用户名 <span class="req">*</span></label>
                        <input class="input" type="text" id="username" name="username"
                               value="${username}" placeholder="4-20 位字母数字"/>
                    </div>
                    <div class="field">
                        <label for="realName">真实姓名</label>
                        <input class="input" type="text" id="realName" name="realName"
                               value="${realName}" placeholder="选填，便于失主联系"/>
                    </div>
                </div>

                <div class="field-row">
                    <div class="field">
                        <label for="password">密码 <span class="req">*</span></label>
                        <input class="input" type="password" id="password" name="password"
                               placeholder="至少 6 位" autocomplete="new-password"/>
                    </div>
                    <div class="field">
                        <label for="password2">确认密码 <span class="req">*</span></label>
                        <input class="input" type="password" id="password2" name="password2"
                               placeholder="请再输入一次" autocomplete="new-password"/>
                    </div>
                </div>

                <div class="field-row">
                    <div class="field">
                        <label for="schoolNo">学号 / 工号</label>
                        <input class="input" type="text" id="schoolNo" name="schoolNo"
                               value="${schoolNo}" placeholder="选填"/>
                    </div>
                    <div class="field">
                        <label for="phone">手机号</label>
                        <input class="input" type="text" id="phone" name="phone"
                               value="${phone}" placeholder="选填，11 位手机号"/>
                    </div>
                </div>

                <div class="field">
                    <label for="email">邮箱</label>
                    <input class="input" type="text" id="email" name="email"
                           value="${email}" placeholder="选填，example@campus.edu.cn"/>
                </div>

                <div class="field">
                    <label for="captcha">验证码 <span class="req">*</span></label>
                    <div class="captcha-row">
                        <input class="input" type="text" id="captcha" name="captcha" maxlength="4"
                               placeholder="请输入右侧验证码" autocomplete="off"/>
                        <img class="captcha-img" src="${ctx}/captcha" data-captcha="${ctx}/captcha"
                             alt="验证码" title="点击刷新验证码"/>
                    </div>
                </div>

                <button class="btn btn-primary btn-block" type="submit">注 册</button>
            </form>

            <div class="demo-tip">
                注册成功后会自动登录。请填写真实可用的联系方式，方便失主或拾获者与你取得联系。
            </div>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
