<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%--
    项目入口：
    1. 映射到根路径的 welcome-file，访问 http://localhost:8090/lostfound/ 时进入；
    2. 直接重定向到 DispatcherServlet 处理的 /home，由 HomeController 渲染首页。
--%>
<% response.sendRedirect(request.getContextPath() + "/home"); %>
