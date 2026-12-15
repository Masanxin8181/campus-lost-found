package com.campus.lostfound.controller;

import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.campus.lostfound.service.ItemService;
import com.campus.lostfound.service.MessageService;
import com.campus.lostfound.service.UserService;
import com.campus.lostfound.util.Constants;
import com.campus.lostfound.vo.ItemQuery;
import com.campus.lostfound.vo.PageResult;
import com.campus.lostfound.vo.User;

/**
 * 个人中心：资料、发布记录管理。
 */
@Controller
@RequestMapping("/user")
public class UserController {

    @Autowired
    private UserService userService;

    @Autowired
    private ItemService itemService;

    @Autowired
    private MessageService messageService;

    /**
     * 个人中心首页。
     */
    @GetMapping("/index")
    public String index(HttpSession session, Model model) {
        User current = currentUser(session);
        User user = userService.findById(current.getId());

        ItemQuery query = new ItemQuery();
        query.setUserId(current.getId());
        query.setPageSize(5);

        model.addAttribute("user", user);
        model.addAttribute("itemCount", itemService.countByUser(current.getId()));
        model.addAttribute("messageCount", messageService.countByUser(current.getId()));
        model.addAttribute("recentItems", itemService.search(query).getList());
        addMyCounts(model, current.getId());
        return "user/index";
    }

    /**
     * 发布记录管理：支持按状态筛选与分页。
     */
    @GetMapping("/items")
    public String items(@RequestParam(value = "status", required = false) Integer status,
                        @RequestParam(value = "page", required = false, defaultValue = "1") int page,
                        HttpSession session, Model model) {
        User current = currentUser(session);

        ItemQuery query = new ItemQuery();
        query.setUserId(current.getId());
        query.setStatus(status);
        query.setPage(page);
        query.setPageSize(8);

        PageResult<com.campus.lostfound.vo.Item> result = itemService.search(query);
        model.addAttribute("page", result);
        model.addAttribute("query", query);
        model.addAttribute("itemCount", itemService.countByUser(current.getId()));
        addMyCounts(model, current.getId());
        return "user/items";
    }

    /**
     * 编辑资料页。
     */
    @GetMapping("/profile")
    public String profilePage(HttpSession session, Model model) {
        User current = currentUser(session);
        model.addAttribute("user", userService.findById(current.getId()));
        return "user/profile";
    }

    /**
     * 保存资料。
     */
    @PostMapping("/profile")
    public String profile(@RequestParam(value = "realName", required = false) String realName,
                          @RequestParam(value = "schoolNo", required = false) String schoolNo,
                          @RequestParam(value = "phone", required = false) String phone,
                          @RequestParam(value = "email", required = false) String email,
                          HttpSession session, RedirectAttributes flash) {
        User current = currentUser(session);

        String trimPhone = phone == null ? "" : phone.trim();
        if (!trimPhone.isEmpty() && !trimPhone.matches("^1[3-9]\\d{9}$")) {
            flash.addFlashAttribute("error", "手机号格式不正确");
            return "redirect:/user/profile";
        }

        User update = new User();
        update.setId(current.getId());
        update.setRealName(realName);
        update.setSchoolNo(schoolNo);
        update.setPhone(trimPhone);
        update.setEmail(email);
        userService.updateProfile(update);

        /* 同步刷新 Session 中的用户信息 */
        User fresh = userService.findById(current.getId());
        fresh.setPassword(null);
        session.setAttribute(Constants.SESSION_USER, fresh);

        flash.addFlashAttribute("msg", "资料已保存");
        return "redirect:/user/profile";
    }

    /**
     * 修改密码。
     */
    @PostMapping("/password")
    public String password(@RequestParam("oldPassword") String oldPassword,
                           @RequestParam("newPassword") String newPassword,
                           @RequestParam("confirmPassword") String confirmPassword,
                           HttpSession session, RedirectAttributes flash) {
        User current = currentUser(session);

        if (!newPassword.equals(confirmPassword)) {
            flash.addFlashAttribute("error", "两次输入的新密码不一致");
            return "redirect:/user/profile";
        }
        String error = userService.changePassword(current.getId(), oldPassword, newPassword);
        if (error != null) {
            flash.addFlashAttribute("error", error);
        } else {
            flash.addFlashAttribute("msg", "密码修改成功");
        }
        return "redirect:/user/profile";
    }

    private User currentUser(HttpSession session) {
        return (User) session.getAttribute(Constants.SESSION_USER);
    }

    /**
     * 各状态的发布数量，用于页面上的标签数字。
     */
    private void addMyCounts(Model model, Integer userId) {
        model.addAttribute("myPending", itemService.countByUserStatus(userId, Constants.ITEM_PENDING));
        model.addAttribute("myPublished", itemService.countByUserStatus(userId, Constants.ITEM_PUBLISHED));
        model.addAttribute("myRejected", itemService.countByUserStatus(userId, Constants.ITEM_REJECTED));
        model.addAttribute("myFound", itemService.countByUserStatus(userId, Constants.ITEM_FOUND));
        model.addAttribute("myOffline", itemService.countByUserStatus(userId, Constants.ITEM_OFFLINE));
    }
}
