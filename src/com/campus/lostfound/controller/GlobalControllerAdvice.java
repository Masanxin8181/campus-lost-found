package com.campus.lostfound.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

import com.campus.lostfound.service.CategoryService;
import com.campus.lostfound.service.ItemService;
import com.campus.lostfound.util.Constants;
import com.campus.lostfound.vo.Category;
import com.campus.lostfound.vo.User;

import javax.servlet.http.HttpSession;

/**
 * 全局模型数据：所有页面都能拿到导航用的分类列表，以及管理员待办数量。
 */
@ControllerAdvice
public class GlobalControllerAdvice {

    @Autowired
    private CategoryService categoryService;

    @Autowired
    private ItemService itemService;

    @ModelAttribute("navCategories")
    public List<Category> navCategories() {
        return categoryService.listEnabled();
    }

    @ModelAttribute("pendingCount")
    public int pendingCount(HttpSession session) {
        User user = (User) session.getAttribute(Constants.SESSION_USER);
        if (user == null || !Constants.isAdmin(user.getRole())) {
            return 0;
        }
        return itemService.countByStatus(Constants.ITEM_PENDING);
    }
}
