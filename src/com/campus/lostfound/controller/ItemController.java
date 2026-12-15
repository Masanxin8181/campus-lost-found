package com.campus.lostfound.controller;

import java.io.File;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.campus.lostfound.service.CategoryService;
import com.campus.lostfound.service.ItemService;
import com.campus.lostfound.service.MessageService;
import com.campus.lostfound.util.Constants;
import com.campus.lostfound.util.DateUtil;
import com.campus.lostfound.vo.Item;
import com.campus.lostfound.vo.Message;
import com.campus.lostfound.vo.User;
import com.google.gson.Gson;

/**
 * 失物招领信息的发布、浏览、留言、标记已找回。
 */
@Controller
public class ItemController {

    private static final String[] ALLOWED_EXT = {"jpg", "jpeg", "png", "gif", "webp", "bmp"};

    private static final long MAX_UPLOAD_SIZE = 5 * 1024 * 1024L;

    private final Gson gson = new Gson();

    @Autowired
    private ItemService itemService;

    @Autowired
    private CategoryService categoryService;

    @Autowired
    private MessageService messageService;

    /* ---------------------------- 详情 ---------------------------- */

    @GetMapping("/item/detail/{id}")
    public String detail(@PathVariable("id") Integer id, HttpSession session, Model model) {
        Item item = itemService.view(id);
        if (item == null) {
            return "redirect:/search";
        }

        User current = (User) session.getAttribute(Constants.SESSION_USER);
        boolean admin = current != null && Constants.isAdmin(current.getRole());
        boolean owner = current != null && current.getId().equals(item.getUserId());

        /* 未通过审核、已驳回、已下架的信息只有发布者本人或管理员可见 */
        boolean hidden = item.getStatus() == null
                || (item.getStatus() != Constants.ITEM_PUBLISHED && item.getStatus() != Constants.ITEM_FOUND);
        if (hidden && !owner && !admin) {
            return "redirect:/search";
        }

        List<Message> messages = messageService.listByItem(id);
        model.addAttribute("item", item);
        model.addAttribute("messages", messages);
        model.addAttribute("messageCount", messages.size());
        model.addAttribute("canManage", owner || admin);
        model.addAttribute("isOwner", owner);
        model.addAttribute("categories", categoryService.listEnabled());
        return "detail";
    }

    /* ---------------------------- 发布 ---------------------------- */

    @GetMapping("/item/publish")
    public String publishPage(@RequestParam(value = "type", required = false) Integer type, Model model) {
        Item item = new Item();
        item.setType(type == null ? Constants.TYPE_LOST : type);
        model.addAttribute("item", item);
        model.addAttribute("editMode", false);
        model.addAttribute("categories", categoryService.listEnabled());
        return "publish";
    }

    @PostMapping("/item/publish")
    public String publish(@RequestParam("type") Integer type,
                          @RequestParam("categoryId") Integer categoryId,
                          @RequestParam("title") String title,
                          @RequestParam("content") String content,
                          @RequestParam(value = "place", required = false) String place,
                          @RequestParam(value = "happenTime", required = false) String happenTime,
                          @RequestParam(value = "contactName", required = false) String contactName,
                          @RequestParam(value = "contactPhone", required = false) String contactPhone,
                          @RequestParam(value = "image", required = false) String image,
                          HttpSession session, Model model, RedirectAttributes flash) {

        User current = (User) session.getAttribute(Constants.SESSION_USER);

        Item item = buildItem(null, type, categoryId, title, content, place,
                happenTime, contactName, contactPhone, image);
        item.setUserId(current.getId());

        String error = itemService.publish(item);
        if (error != null) {
            model.addAttribute("item", item);
            model.addAttribute("editMode", false);
            model.addAttribute("error", error);
            model.addAttribute("categories", categoryService.listEnabled());
            return "publish";
        }

        flash.addFlashAttribute("msg", "发布成功！信息已提交审核，审核通过后将展示在首页。");
        return "redirect:/user/items";
    }

    /* ---------------------------- 修改 ---------------------------- */

    @GetMapping("/item/edit/{id}")
    public String editPage(@PathVariable("id") Integer id, HttpSession session, Model model,
                           RedirectAttributes flash) {
        User current = (User) session.getAttribute(Constants.SESSION_USER);
        Item item = itemService.findById(id);
        if (item == null) {
            flash.addFlashAttribute("error", "该信息不存在");
            return "redirect:/user/items";
        }
        boolean admin = Constants.isAdmin(current.getRole());
        if (!itemService.canManage(item, current.getId(), admin)) {
            flash.addFlashAttribute("error", "您没有权限修改这条信息");
            return "redirect:/user/items";
        }
        if (item.isFound()) {
            flash.addFlashAttribute("error", "已找回的信息不能再修改");
            return "redirect:/item/detail/" + id;
        }
        model.addAttribute("item", item);
        model.addAttribute("editMode", true);
        model.addAttribute("categories", categoryService.listEnabled());
        model.addAttribute("happenTimeValue", DateUtil.toInputValue(item.getHappenTime()));
        return "publish";
    }

    @PostMapping("/item/edit")
    public String edit(@RequestParam("id") Integer id,
                       @RequestParam("type") Integer type,
                       @RequestParam("categoryId") Integer categoryId,
                       @RequestParam("title") String title,
                       @RequestParam("content") String content,
                       @RequestParam(value = "place", required = false) String place,
                       @RequestParam(value = "happenTime", required = false) String happenTime,
                       @RequestParam(value = "contactName", required = false) String contactName,
                       @RequestParam(value = "contactPhone", required = false) String contactPhone,
                       @RequestParam(value = "image", required = false) String image,
                       HttpSession session, Model model, RedirectAttributes flash) {

        User current = (User) session.getAttribute(Constants.SESSION_USER);
        boolean admin = Constants.isAdmin(current.getRole());

        Item item = buildItem(id, type, categoryId, title, content, place,
                happenTime, contactName, contactPhone, image);

        String error = itemService.update(item, current.getId(), admin);
        if (error != null) {
            item.setId(id);
            model.addAttribute("item", item);
            model.addAttribute("editMode", true);
            model.addAttribute("error", error);
            model.addAttribute("categories", categoryService.listEnabled());
            return "publish";
        }

        flash.addFlashAttribute("msg", "修改成功！修改后的信息需要重新审核。");
        return admin ? "redirect:/admin/items" : "redirect:/user/items";
    }

    /* ---------------------------- 标记已找回 / 下架 ---------------------------- */

    @PostMapping("/item/found/{id}")
    public String markFound(@PathVariable("id") Integer id,
                            @RequestParam(value = "from", required = false) String from,
                            HttpSession session, RedirectAttributes flash) {
        User current = (User) session.getAttribute(Constants.SESSION_USER);
        String error = itemService.markFound(id, current.getId(), Constants.isAdmin(current.getRole()));
        if (error != null) {
            flash.addFlashAttribute("error", error);
        } else {
            flash.addFlashAttribute("msg", "已标记为「已找回」，感谢您的配合！");
        }
        return backTo(from, id);
    }

    @PostMapping("/item/offline/{id}")
    public String offline(@PathVariable("id") Integer id,
                          @RequestParam(value = "from", required = false) String from,
                          HttpSession session, RedirectAttributes flash) {
        User current = (User) session.getAttribute(Constants.SESSION_USER);
        String error = itemService.offline(id, current.getId(), Constants.isAdmin(current.getRole()));
        if (error != null) {
            flash.addFlashAttribute("error", error);
        } else {
            flash.addFlashAttribute("msg", "该信息已下架");
        }
        return "admin".equals(from) ? "redirect:/admin/items" : "redirect:/user/items";
    }

    /* ---------------------------- 留言 ---------------------------- */

    @PostMapping("/item/message")
    public String addMessage(@RequestParam("itemId") Integer itemId,
                             @RequestParam("content") String content,
                             HttpSession session, RedirectAttributes flash) {
        User current = (User) session.getAttribute(Constants.SESSION_USER);
        String error = messageService.add(itemId, current.getId(), content);
        if (error != null) {
            flash.addFlashAttribute("error", error);
        } else {
            flash.addFlashAttribute("msg", "留言成功");
        }
        return "redirect:/item/detail/" + itemId + "#messages";
    }

    /* ---------------------------- 图片上传 ---------------------------- */

    @PostMapping("/upload")
    @ResponseBody
    public String upload(@RequestParam("file") MultipartFile file, HttpServletRequest request) {
        Map<String, Object> result = new HashMap<>();
        if (file == null || file.isEmpty()) {
            result.put("ok", false);
            result.put("message", "请选择要上传的图片");
            return gson.toJson(result);
        }
        if (file.getSize() > MAX_UPLOAD_SIZE) {
            result.put("ok", false);
            result.put("message", "图片不能超过 5MB");
            return gson.toJson(result);
        }
        String originalName = file.getOriginalFilename() == null ? "" : file.getOriginalFilename();
        String ext = "";
        int dot = originalName.lastIndexOf('.');
        if (dot >= 0) {
            ext = originalName.substring(dot + 1).toLowerCase();
        }
        if (!isAllowed(ext)) {
            result.put("ok", false);
            result.put("message", "仅支持 jpg / png / gif / webp / bmp 格式的图片");
            return gson.toJson(result);
        }

        String dateDir = new SimpleDateFormat("yyyyMM").format(new Date());
        String fileName = UUID.randomUUID().toString().replace("-", "") + "." + ext;

        String realPath = request.getServletContext().getRealPath("/upload");
        if (realPath == null) {
            realPath = System.getProperty("java.io.tmpdir") + File.separator + "lostfound-upload";
        }
        File dir = new File(realPath, dateDir);
        if (!dir.exists() && !dir.mkdirs()) {
            result.put("ok", false);
            result.put("message", "服务器无法创建上传目录");
            return gson.toJson(result);
        }

        try {
            file.transferTo(new File(dir, fileName));
        } catch (IOException e) {
            result.put("ok", false);
            result.put("message", "图片保存失败：" + e.getMessage());
            return gson.toJson(result);
        }

        result.put("ok", true);
        result.put("url", "/upload/" + dateDir + "/" + fileName);
        return gson.toJson(result);
    }

    /* ---------------------------- 私有方法 ---------------------------- */

    private boolean isAllowed(String ext) {
        for (String allowed : ALLOWED_EXT) {
            if (allowed.equals(ext)) {
                return true;
            }
        }
        return false;
    }

    private Item buildItem(Integer id, Integer type, Integer categoryId, String title, String content,
                           String place, String happenTime, String contactName, String contactPhone,
                           String image) {
        Item item = new Item();
        item.setId(id);
        item.setType(type);
        item.setCategoryId(categoryId);
        item.setTitle(title);
        item.setContent(content);
        item.setPlace(place);
        item.setHappenTime(DateUtil.parseDateTime(happenTime));
        item.setContactName(contactName);
        item.setContactPhone(contactPhone);
        item.setImage(image == null || image.trim().isEmpty() ? null : image.trim());
        return item;
    }

    private String backTo(String from, Integer id) {
        if ("admin".equals(from)) {
            return "redirect:/admin/items";
        }
        if ("mine".equals(from)) {
            return "redirect:/user/items";
        }
        return "redirect:/item/detail/" + id;
    }
}
