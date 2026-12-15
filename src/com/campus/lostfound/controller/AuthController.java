package com.campus.lostfound.controller;

import java.awt.image.BufferedImage;
import java.io.IOException;

import javax.imageio.ImageIO;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.campus.lostfound.service.UserService;
import com.campus.lostfound.util.CaptchaUtil;
import com.campus.lostfound.util.Constants;
import com.campus.lostfound.vo.User;

/**
 * 注册、登录、退出与图形验证码。
 */
@Controller
public class AuthController {

    @Autowired
    private UserService userService;

    /* ---------------------------- 登录 ---------------------------- */

    @GetMapping("/login")
    public String loginPage(@RequestParam(value = "redirect", required = false) String redirect,
                            HttpSession session, Model model) {
        if (session.getAttribute(Constants.SESSION_USER) != null) {
            return "redirect:/";
        }
        model.addAttribute("redirect", redirect);
        return "login";
    }

    @PostMapping("/login")
    public String login(@RequestParam("username") String username,
                        @RequestParam("password") String password,
                        @RequestParam(value = "captcha", required = false) String captcha,
                        @RequestParam(value = "redirect", required = false) String redirect,
                        HttpSession session, Model model, RedirectAttributes flash) {

        if (!checkCaptcha(session, captcha)) {
            model.addAttribute("error", "验证码不正确，请重新输入");
            model.addAttribute("username", username);
            model.addAttribute("redirect", redirect);
            return "login";
        }

        User user = userService.login(username, password);
        if (user == null) {
            model.addAttribute("error", "用户名或密码不正确");
            model.addAttribute("username", username);
            model.addAttribute("redirect", redirect);
            return "login";
        }
        if (user.getStatus() != null && user.getStatus() == 0) {
            model.addAttribute("error", "该账号已被管理员禁用，请联系管理员");
            model.addAttribute("username", username);
            model.addAttribute("redirect", redirect);
            return "login";
        }

        user.setPassword(null);
        session.setAttribute(Constants.SESSION_USER, user);
        flash.addFlashAttribute("msg", "欢迎回来，" + user.getDisplayName() + "！");
        return "redirect:" + safeRedirect(redirect, user);
    }

    /* ---------------------------- 注册 ---------------------------- */

    @GetMapping("/register")
    public String registerPage(HttpSession session) {
        if (session.getAttribute(Constants.SESSION_USER) != null) {
            return "redirect:/";
        }
        return "register";
    }

    @PostMapping("/register")
    public String register(@RequestParam("username") String username,
                           @RequestParam("password") String password,
                           @RequestParam("password2") String password2,
                           @RequestParam(value = "realName", required = false) String realName,
                           @RequestParam(value = "schoolNo", required = false) String schoolNo,
                           @RequestParam(value = "phone", required = false) String phone,
                           @RequestParam(value = "email", required = false) String email,
                           @RequestParam(value = "captcha", required = false) String captcha,
                           HttpSession session, Model model, RedirectAttributes flash) {

        model.addAttribute("username", username);
        model.addAttribute("realName", realName);
        model.addAttribute("schoolNo", schoolNo);
        model.addAttribute("phone", phone);
        model.addAttribute("email", email);

        if (!checkCaptcha(session, captcha)) {
            model.addAttribute("error", "验证码不正确，请重新输入");
            return "register";
        }
        if (!password.equals(password2)) {
            model.addAttribute("error", "两次输入的密码不一致");
            return "register";
        }

        User user = new User();
        user.setUsername(username);
        user.setPassword(password);
        user.setRealName(realName);
        user.setSchoolNo(schoolNo);
        user.setPhone(phone);
        user.setEmail(email);

        String error = userService.register(user);
        if (error != null) {
            model.addAttribute("error", error);
            return "register";
        }

        /* 注册成功后自动登录 */
        User saved = userService.login(username, password);
        if (saved != null) {
            saved.setPassword(null);
            session.setAttribute(Constants.SESSION_USER, saved);
        }
        flash.addFlashAttribute("msg", "注册成功，欢迎加入校园失物招领平台！");
        return "redirect:/";
    }

    /* ---------------------------- 退出 ---------------------------- */

    @GetMapping("/logout")
    public String logout(HttpSession session, RedirectAttributes flash) {
        session.invalidate();
        flash.addFlashAttribute("msg", "您已安全退出");
        return "redirect:/";
    }

    /* ---------------------------- 验证码 ---------------------------- */

    @GetMapping("/captcha")
    public void captcha(HttpSession session, HttpServletResponse response) throws IOException {
        String code = CaptchaUtil.randomCode();
        session.setAttribute(Constants.SESSION_CAPTCHA, code);
        BufferedImage image = CaptchaUtil.draw(code);

        response.setContentType("image/png");
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
        ImageIO.write(image, "png", response.getOutputStream());
        response.getOutputStream().flush();
    }

    /* ---------------------------- 私有方法 ---------------------------- */

    /**
     * 校验验证码（一次性使用，校验后立即从 Session 中移除）。
     */
    private boolean checkCaptcha(HttpSession session, String input) {
        Object expected = session.getAttribute(Constants.SESSION_CAPTCHA);
        session.removeAttribute(Constants.SESSION_CAPTCHA);
        return expected != null && CaptchaUtil.verify(input, expected.toString());
    }

    /**
     * 只允许跳转到本系统内部的地址，避免开放重定向漏洞。
     */
    private String safeRedirect(String redirect, User user) {
        if (redirect != null && redirect.startsWith("/") && !redirect.startsWith("//")) {
            return redirect;
        }
        return Constants.isAdmin(user.getRole()) ? "/admin/index" : "/";
    }
}
