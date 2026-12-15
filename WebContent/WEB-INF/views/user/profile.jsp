<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="账号设置"/>
<c:set var="activeNav" value="my"/>
<c:set var="userNav" value="profile"/>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="wrap">
    <div class="shell">
        <%@ include file="/WEB-INF/views/common/user-sidebar.jsp" %>

        <div class="panel">
            <div class="panel-head">
                <div>
                    <h1>账号设置</h1>
                    <p>完善资料，方便失主或拾获者联系你；定期修改密码更安全。</p>
                </div>
            </div>

            <div class="card">
                <div class="card-head"><h3>基本资料</h3>
                    <span class="muted small">注册于
                        <fmt:formatDate value="${user.createTime}" pattern="yyyy-MM-dd"/></span>
                </div>
                <form class="card-pad" action="${ctx}/user/profile" method="post">
                    <div class="field-row">
                        <div class="field">
                            <label>用户名（不可修改）</label>
                            <input class="input" type="text" value="${user.username}" disabled/>
                        </div>
                        <div class="field">
                            <label for="realName">真实姓名</label>
                            <input class="input" type="text" id="realName" name="realName"
                                   maxlength="50" value="${user.realName}"/>
                        </div>
                    </div>

                    <div class="field-row">
                        <div class="field">
                            <label for="schoolNo">学号 / 工号</label>
                            <input class="input" type="text" id="schoolNo" name="schoolNo"
                                   maxlength="30" value="${user.schoolNo}"/>
                        </div>
                        <div class="field">
                            <label for="phone">手机号</label>
                            <input class="input" type="text" id="phone" name="phone"
                                   maxlength="20" value="${user.phone}" placeholder="11 位手机号"/>
                        </div>
                    </div>

                    <div class="field">
                        <label for="email">邮箱</label>
                        <input class="input" type="text" id="email" name="email"
                               maxlength="100" value="${user.email}" placeholder="example@campus.edu.cn"/>
                    </div>

                    <button class="btn btn-primary" type="submit">保存资料</button>
                </form>
            </div>

            <div class="card">
                <div class="card-head"><h3>修改密码</h3></div>
                <form class="card-pad" action="${ctx}/user/password" method="post">
                    <div class="field-row">
                        <div class="field">
                            <label for="oldPassword">原密码 <span class="req">*</span></label>
                            <input class="input" type="password" id="oldPassword" name="oldPassword"
                                   autocomplete="current-password"/>
                        </div>
                        <div class="field">
                            <label for="newPassword">新密码 <span class="req">*</span></label>
                            <input class="input" type="password" id="newPassword" name="newPassword"
                                   placeholder="至少 6 位" autocomplete="new-password"/>
                        </div>
                    </div>
                    <div class="field">
                        <label for="confirmPassword">确认新密码 <span class="req">*</span></label>
                        <input class="input" type="password" id="confirmPassword" name="confirmPassword"
                               autocomplete="new-password"/>
                    </div>
                    <button class="btn btn-primary" type="submit">修改密码</button>
                </form>
            </div>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
