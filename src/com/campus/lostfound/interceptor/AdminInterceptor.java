package com.campus.lostfound.interceptor;

import java.net.URLEncoder;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.springframework.web.servlet.HandlerInterceptor;

import com.campus.lostfound.util.Constants;
import com.campus.lostfound.vo.User;

/**
 * 后台权限拦截器：只有管理员 role = 1 才能访问 /admin/**。
 */
public class AdminInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler)
            throws Exception {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute(Constants.SESSION_USER);

        if (user == null) {
            String target = request.getRequestURI().substring(request.getContextPath().length());
            response.sendRedirect(request.getContextPath() + "/login?redirect="
                    + URLEncoder.encode(target, "UTF-8"));
            return false;
        }

        if (!Constants.isAdmin(user.getRole())) {
            request.setAttribute("errorTitle", "403 没有访问权限");
            request.setAttribute("errorMessage", "后台管理页面仅对管理员开放，请使用管理员账号登录。");
            request.getRequestDispatcher("/WEB-INF/views/error.jsp").forward(request, response);
            return false;
        }

        return true;
    }
}
