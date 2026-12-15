package com.campus.lostfound.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.campus.lostfound.service.CategoryService;
import com.campus.lostfound.service.ItemService;
import com.campus.lostfound.service.MessageService;
import com.campus.lostfound.service.UserService;
import com.campus.lostfound.util.Constants;
import com.campus.lostfound.vo.ItemQuery;

/**
 * 首页与分类检索。
 */
@Controller
public class HomeController {

    @Autowired
    private ItemService itemService;

    @Autowired
    private CategoryService categoryService;

    @Autowired
    private UserService userService;

    @Autowired
    private MessageService messageService;

    /**
     * 首页：最新发布 + 分类入口 + 平台数据。
     */
    @GetMapping({"/", "/home"})
    public String index(Model model) {
        ItemQuery latest = new ItemQuery();
        latest.visibleOnly();
        latest.setPageSize(8);

        model.addAttribute("page", itemService.search(latest));
        model.addAttribute("categories", categoryService.stats());
        model.addAttribute("totalItems", itemService.countByType(Constants.TYPE_LOST)
                + itemService.countByType(Constants.TYPE_FOUND));
        model.addAttribute("lostCount", itemService.countByType(Constants.TYPE_LOST));
        model.addAttribute("foundCount", itemService.countByStatus(Constants.ITEM_FOUND));
        model.addAttribute("userCount", userService.countUsers());
        model.addAttribute("messageCount", messageService.countAll());
        return "home";
    }

    /**
     * 分类检索结果页。
     */
    @GetMapping("/search")
    public String search(@RequestParam(value = "keyword", required = false) String keyword,
                         @RequestParam(value = "categoryId", required = false) Integer categoryId,
                         @RequestParam(value = "type", required = false) Integer type,
                         @RequestParam(value = "status", required = false) Integer status,
                         @RequestParam(value = "sort", required = false, defaultValue = "new") String sort,
                         @RequestParam(value = "page", required = false, defaultValue = "1") int page,
                         Model model) {

        ItemQuery query = new ItemQuery();
        if (status != null && (status == Constants.ITEM_PUBLISHED || status == Constants.ITEM_FOUND)) {
            query.setStatus(status);
        } else {
            query.visibleOnly();
        }
        query.setKeyword(keyword);
        query.setCategoryId(categoryId);
        query.setType(type);
        query.setSort(sort);
        query.setPage(page);
        query.setPageSize(Constants.DEFAULT_PAGE_SIZE);

        model.addAttribute("page", itemService.search(query));
        model.addAttribute("query", query);
        model.addAttribute("categories", categoryService.stats());
        return "search";
    }
}
