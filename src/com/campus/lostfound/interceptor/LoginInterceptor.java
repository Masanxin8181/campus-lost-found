package com.campus.lostfound.interceptor;

import java.net.URLEncoder;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.springframework.web.servlet.HandlerInterceptor;

import com.campus.lostfound.util.Constants;
import com.campus.lostfound.vo.User;

/**
 * 登录拦截器：未登录访问个人中心、发布、留言等页面时跳转到登录页。
 *
 * <p>对应教案「第四次课 过滤器」中"用户身份认证"的思路，
 * 在 Spring MVC 中由 HandlerInterceptor 实现。</p>
 */
public class LoginInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler)
            throws Exception {
        HttpSession session = request.getSession();
        Object user = session.getAttribute(Constants.SESSION_USER);
        if (user instanceof User) {
            return true;
        }

        String target = resolveTarget(request);
        String encoded = URLEncoder.encode(target, "UTF-8");
        response.sendRedirect(request.getContextPath() + "/login?redirect=" + encoded);
        return false;
    }

    /**
     * 登录成功后要跳回的地址：GET 请求用当前地址，POST 请求用来源页。
     */
    private String resolveTarget(HttpServletRequest request) {
        if ("GET".equalsIgnoreCase(request.getMethod())) {
            String path = request.getRequestURI().substring(request.getContextPath().length());
            if (path == null || path.isEmpty() || "/login".equals(path)) {
                return "/";
            }
            String query = request.getQueryString();
            return query == null ? path : path + "?" + query;
        }
        String referer = request.getHeader("Referer");
        if (referer != null && !referer.isEmpty()) {
            int index = referer.indexOf("://");
            if (index > 0) {
                String rest = referer.substring(index + 3);
                int slash = rest.indexOf('/');
                if (slash >= 0) {
                    return rest.substring(slash);
                }
            }
        }
        return "/";
    }
}
