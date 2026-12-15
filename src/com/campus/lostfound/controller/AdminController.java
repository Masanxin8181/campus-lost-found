package com.campus.lostfound.controller;

import java.io.OutputStream;
import java.net.URLEncoder;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.campus.lostfound.service.CategoryService;
import com.campus.lostfound.service.ItemService;
import com.campus.lostfound.service.MessageService;
import com.campus.lostfound.service.UserService;
import com.campus.lostfound.util.Constants;
import com.campus.lostfound.util.ExcelUtil;
import com.campus.lostfound.util.XmlBackupUtil;
import com.campus.lostfound.vo.Category;
import com.campus.lostfound.vo.Item;
import com.campus.lostfound.vo.ItemQuery;
import com.campus.lostfound.vo.User;

/**
 * 后台管理：信息审核、用户管理、分类管理、数据导出。
 */
@Controller
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private ItemService itemService;

    @Autowired
    private CategoryService categoryService;

    @Autowired
    private UserService userService;

    @Autowired
    private MessageService messageService;

    /* ---------------------------- 后台首页 ---------------------------- */

    @GetMapping({"/", "/index"})
    public String index(Model model) {
        int pending = itemService.countByStatus(Constants.ITEM_PENDING);
        List<Category> stats = categoryService.stats();

        int maxCategory = 1;
        for (Category category : stats) {
            int count = category.getItemCount() == null ? 0 : category.getItemCount();
            maxCategory = Math.max(maxCategory, count);
        }

        model.addAttribute("totalItems", itemService.countAll());
        model.addAttribute("pending", pending);
        model.addAttribute("published", itemService.countByStatus(Constants.ITEM_PUBLISHED));
        model.addAttribute("rejected", itemService.countByStatus(Constants.ITEM_REJECTED));
        model.addAttribute("found", itemService.countByStatus(Constants.ITEM_FOUND));
        model.addAttribute("lostCount", itemService.countByType(Constants.TYPE_LOST));
        model.addAttribute("foundTypeCount", itemService.countByType(Constants.TYPE_FOUND));
        model.addAttribute("userCount", userService.countUsers());
        model.addAttribute("messageCount", messageService.countAll());
        model.addAttribute("categoryStats", stats);
        model.addAttribute("maxCategory", maxCategory);
        model.addAttribute("pendingItems", itemService.listPending(5));
        model.addAttribute("recentMessages", messageService.recent(6));
        return "admin/index";
    }

    /* ---------------------------- 信息审核 ---------------------------- */

    @GetMapping("/audit")
    public String auditList(@RequestParam(value = "page", required = false, defaultValue = "1") int page,
                            Model model) {
        ItemQuery query = new ItemQuery();
        query.setStatus(Constants.ITEM_PENDING);
        query.setPage(page);
        query.setPageSize(Constants.ADMIN_PAGE_SIZE);

        model.addAttribute("page", itemService.search(query));
        model.addAttribute("query", query);
        return "admin/audit";
    }

    @PostMapping("/audit")
    public String audit(@RequestParam("id") Integer id,
                        @RequestParam("status") Integer status,
                        @RequestParam(value = "remark", required = false) String remark,
                        @RequestParam(value = "from", required = false) String from,
                        RedirectAttributes flash) {
        String error = itemService.audit(id, status, remark);
        if (error != null) {
            flash.addFlashAttribute("error", error);
        } else {
            flash.addFlashAttribute("msg", status == Constants.ITEM_PUBLISHED
                    ? "已通过审核，信息已在前台展示" : "已驳回该信息");
        }
        return "items".equals(from) ? "redirect:/admin/items" : "redirect:/admin/audit";
    }

    @PostMapping("/audit/batch")
    public String auditBatch(@RequestParam(value = "ids", required = false) List<Integer> ids,
                             RedirectAttributes flash) {
        if (ids == null || ids.isEmpty()) {
            flash.addFlashAttribute("error", "请先勾选要通过审核的信息");
            return "redirect:/admin/audit";
        }
        int rows = itemService.auditBatch(ids);
        flash.addFlashAttribute("msg", "已批量通过 " + rows + " 条信息");
        return "redirect:/admin/audit";
    }

    /* ---------------------------- 信息管理 ---------------------------- */

    @GetMapping("/items")
    public String items(@RequestParam(value = "keyword", required = false) String keyword,
                        @RequestParam(value = "categoryId", required = false) Integer categoryId,
                        @RequestParam(value = "type", required = false) Integer type,
                        @RequestParam(value = "status", required = false) Integer status,
                        @RequestParam(value = "page", required = false, defaultValue = "1") int page,
                        Model model) {
        ItemQuery query = new ItemQuery();
        query.setKeyword(keyword);
        query.setCategoryId(categoryId);
        query.setType(type);
        query.setStatus(status);
        query.setPage(page);
        query.setPageSize(Constants.ADMIN_PAGE_SIZE);

        model.addAttribute("page", itemService.search(query));
        model.addAttribute("query", query);
        model.addAttribute("categories", categoryService.listAll());
        return "admin/items";
    }

    /* ---------------------------- 用户管理 ---------------------------- */

    @GetMapping("/users")
    public String users(@RequestParam(value = "keyword", required = false) String keyword,
                        @RequestParam(value = "page", required = false, defaultValue = "1") int page,
                        Model model) {
        model.addAttribute("page", userService.page(keyword, page, Constants.ADMIN_PAGE_SIZE));
        model.addAttribute("keyword", keyword);
        return "admin/users";
    }

    @PostMapping("/user/status")
    public String userStatus(@RequestParam("id") Integer id,
                             @RequestParam("status") Integer status,
                             HttpSession session,
                             RedirectAttributes flash) {
        User current = (User) session.getAttribute(Constants.SESSION_USER);
        if (current.getId().equals(id)) {
            flash.addFlashAttribute("error", "不能禁用当前登录的管理员账号");
            return "redirect:/admin/users";
        }
        User target = userService.findById(id);
        if (target != null && target.isAdmin()) {
            flash.addFlashAttribute("error", "不能禁用管理员账号");
            return "redirect:/admin/users";
        }
        userService.updateStatus(id, status);
        flash.addFlashAttribute("msg", status == 1 ? "账号已启用" : "账号已禁用");
        return "redirect:/admin/users";
    }

    /* ---------------------------- 分类管理 ---------------------------- */

    @GetMapping("/categories")
    public String categories(@RequestParam(value = "edit", required = false) Integer edit, Model model) {
        model.addAttribute("categories", categoryService.stats());
        if (edit != null) {
            model.addAttribute("editing", categoryService.findById(edit));
        }
        return "admin/categories";
    }

    @PostMapping("/category/save")
    public String saveCategory(@RequestParam("name") String name,
                               @RequestParam(value = "icon", required = false) String icon,
                               @RequestParam(value = "sortNo", required = false, defaultValue = "0") Integer sortNo,
                               @RequestParam(value = "status", required = false, defaultValue = "1") Integer status,
                               @RequestParam(value = "id", required = false) Integer id,
                               RedirectAttributes flash) {
        Category category = new Category();
        category.setId(id);
        category.setName(name);
        category.setIcon(icon);
        category.setSortNo(sortNo);
        category.setStatus(status);

        String error = categoryService.save(category);
        if (error != null) {
            flash.addFlashAttribute("error", error);
        } else {
            flash.addFlashAttribute("msg", id == null ? "分类已新增" : "分类已更新");
        }
        return "redirect:/admin/categories";
    }

    @PostMapping("/category/delete")
    public String deleteCategory(@RequestParam("id") Integer id, RedirectAttributes flash) {
        String error = categoryService.delete(id);
        if (error != null) {
            flash.addFlashAttribute("error", error);
        } else {
            flash.addFlashAttribute("msg", "分类已删除");
        }
        return "redirect:/admin/categories";
    }

    /* ---------------------------- 数据导出 ---------------------------- */

    @GetMapping("/export/excel")
    public String exportExcel(@RequestParam(value = "keyword", required = false) String keyword,
                              @RequestParam(value = "type", required = false) Integer type,
                              @RequestParam(value = "status", required = false) Integer status,
                              HttpServletResponse response) {
        ItemQuery query = new ItemQuery();
        query.setKeyword(keyword);
        query.setType(type);
        query.setStatus(status);
        List<Item> items = itemService.listForExport(query);

        String stamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
        prepareDownload(response, "application/vnd.ms-excel", "失物招领信息_" + stamp + ".xls");
        try (OutputStream out = response.getOutputStream()) {
            ExcelUtil.exportItems(out, items);
            out.flush();
        } catch (Exception e) {
            throw new IllegalStateException("导出 Excel 失败：" + e.getMessage(), e);
        }
        return null;
    }

    @GetMapping("/export/xml")
    public String exportXml(@RequestParam(value = "keyword", required = false) String keyword,
                            @RequestParam(value = "type", required = false) Integer type,
                            @RequestParam(value = "status", required = false) Integer status,
                            HttpServletResponse response) {
        ItemQuery query = new ItemQuery();
        query.setKeyword(keyword);
        query.setType(type);
        query.setStatus(status);
        List<Item> items = itemService.listForExport(query);

        String stamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
        prepareDownload(response, "application/xml", "失物招领数据备份_" + stamp + ".xml");
        try (OutputStream out = response.getOutputStream()) {
            XmlBackupUtil.exportItems(out, items);
            out.flush();
        } catch (Exception e) {
            throw new IllegalStateException("导出 XML 失败：" + e.getMessage(), e);
        }
        return null;
    }

    private void prepareDownload(HttpServletResponse response, String contentType, String fileName) {
        try {
            String encoded = URLEncoder.encode(fileName, "UTF-8").replace("+", "%20");
            response.reset();
            response.setContentType(contentType + ";charset=UTF-8");
            response.setHeader("Content-Disposition",
                    "attachment;filename=" + encoded + ";filename*=UTF-8''" + encoded);
            response.setHeader("Cache-Control", "no-store");
        } catch (Exception e) {
            throw new IllegalStateException("准备下载响应失败", e);
        }
    }
}
