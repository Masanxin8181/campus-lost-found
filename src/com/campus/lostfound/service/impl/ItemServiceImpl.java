package com.campus.lostfound.service.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;

import com.campus.lostfound.dao.CategoryDAO;
import com.campus.lostfound.dao.ItemDAO;
import com.campus.lostfound.service.ItemService;
import com.campus.lostfound.util.Constants;
import com.campus.lostfound.util.MyBatisUtil;
import com.campus.lostfound.vo.Category;
import com.campus.lostfound.vo.Item;
import com.campus.lostfound.vo.ItemQuery;
import com.campus.lostfound.vo.PageResult;

/**
 * 失物招领信息业务实现。
 */
@Service("itemService")
public class ItemServiceImpl implements ItemService {

    private static final String PHONE_REGEX = "^1[3-9]\\d{9}$";
    private static final String TEL_REGEX = "^0\\d{2,3}-?\\d{7,8}$";

    @Override
    public PageResult<Item> search(ItemQuery query) {
        return MyBatisUtil.query(s -> {
            ItemDAO dao = s.getMapper(ItemDAO.class);
            int total = dao.countSearch(query);
            int totalPages = total == 0 ? 1 : (total + query.getPageSize() - 1) / query.getPageSize();
            if (query.getPage() > totalPages) {
                query.setPage(totalPages);
            }
            List<Item> list = total == 0 ? new ArrayList<>() : dao.search(query);
            return new PageResult<>(query.getPage(), query.getPageSize(), total, list);
        });
    }

    @Override
    public Item findById(Integer id) {
        if (id == null) {
            return null;
        }
        return MyBatisUtil.query(s -> s.getMapper(ItemDAO.class).findById(id));
    }

    @Override
    public Item view(Integer id) {
        if (id == null) {
            return null;
        }
        return MyBatisUtil.update(s -> {
            ItemDAO dao = s.getMapper(ItemDAO.class);
            Item item = dao.findById(id);
            if (item != null) {
                dao.incrementView(id);
                item.setViewCount(item.getViewCount() == null ? 1 : item.getViewCount() + 1);
            }
            return item;
        });
    }

    @Override
    public String publish(Item item) {
        String error = validate(item);
        if (error != null) {
            return error;
        }
        item.setStatus(Constants.ITEM_PENDING);
        MyBatisUtil.execute(s -> s.getMapper(ItemDAO.class).insert(item));
        return null;
    }

    @Override
    public String update(Item item, Integer operatorId, boolean operatorIsAdmin) {
        Item old = findById(item.getId());
        if (old == null) {
            return "该信息不存在或已被删除";
        }
        if (!canManage(old, operatorId, operatorIsAdmin)) {
            return "您没有权限修改这条信息";
        }
        if (old.isFound()) {
            return "已找回的信息不能再修改";
        }
        String error = validate(item);
        if (error != null) {
            return error;
        }
        item.setUserId(old.getUserId());
        if (item.getImage() == null) {
            item.setImage(old.getImage());
        }
        MyBatisUtil.execute(s -> {
            ItemDAO dao = s.getMapper(ItemDAO.class);
            dao.update(item);
            /* 修改后重新进入待审核队列 */
            dao.updateStatus(item.getId(), Constants.ITEM_PENDING, "");
        });
        return null;
    }

    @Override
    public String offline(Integer id, Integer operatorId, boolean operatorIsAdmin) {
        Item item = findById(id);
        if (item == null) {
            return "该信息不存在或已被删除";
        }
        if (!canManage(item, operatorId, operatorIsAdmin)) {
            return "您没有权限操作这条信息";
        }
        if (item.getStatus() != null && item.getStatus() == Constants.ITEM_OFFLINE) {
            return "该信息已经下架";
        }
        MyBatisUtil.execute(s -> s.getMapper(ItemDAO.class)
                .updateStatus(id, Constants.ITEM_OFFLINE, null));
        return null;
    }

    @Override
    public String markFound(Integer id, Integer operatorId, boolean operatorIsAdmin) {
        Item item = findById(id);
        if (item == null) {
            return "该信息不存在或已被删除";
        }
        if (!canManage(item, operatorId, operatorIsAdmin)) {
            return "只有发布者或管理员才能标记为已找回";
        }
        if (item.isFound()) {
            return "该信息已经是已找回状态";
        }
        if (item.getStatus() == null || item.getStatus() != Constants.ITEM_PUBLISHED) {
            return "只有已发布的信息才能标记为已找回";
        }
        MyBatisUtil.execute(s -> s.getMapper(ItemDAO.class)
                .updateStatus(id, Constants.ITEM_FOUND, null));
        return null;
    }

    @Override
    public String audit(Integer id, Integer status, String remark) {
        if (status == null || (status != Constants.ITEM_PUBLISHED && status != Constants.ITEM_REJECTED)) {
            return "审核结论不正确";
        }
        Item item = findById(id);
        if (item == null) {
            return "该信息不存在";
        }
        if (item.getStatus() != null && item.getStatus() == Constants.ITEM_PUBLISHED) {
            return "该信息已经审核通过，无需重复审核";
        }
        String finalRemark = remark == null ? "" : remark.trim();
        if (finalRemark.isEmpty()) {
            finalRemark = status == Constants.ITEM_PUBLISHED ? "信息完整，审核通过" : "内容不符合发布要求";
        }
        String finalValue = finalRemark;
        MyBatisUtil.execute(s -> s.getMapper(ItemDAO.class).updateStatus(id, status, finalValue));
        return null;
    }

    @Override
    public int auditBatch(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) {
            return 0;
        }
        return MyBatisUtil.update(s -> s.getMapper(ItemDAO.class)
                .batchUpdateStatus(ids, Constants.ITEM_PUBLISHED));
    }

    @Override
    public boolean canManage(Item item, Integer operatorId, boolean operatorIsAdmin) {
        if (item == null || operatorId == null) {
            return false;
        }
        return operatorIsAdmin || operatorId.equals(item.getUserId());
    }

    @Override
    public int countAll() {
        return MyBatisUtil.query(s -> s.getMapper(ItemDAO.class).countAll());
    }

    @Override
    public int countByStatus(int status) {
        return MyBatisUtil.query(s -> s.getMapper(ItemDAO.class).countByStatus(status));
    }

    @Override
    public int countByType(int type) {
        return MyBatisUtil.query(s -> s.getMapper(ItemDAO.class).countByType(type));
    }

    @Override
    public int countByUser(Integer userId) {
        return MyBatisUtil.query(s -> s.getMapper(ItemDAO.class).countByUser(userId));
    }

    @Override
    public int countByUserStatus(Integer userId, int status) {
        return MyBatisUtil.query(s -> s.getMapper(ItemDAO.class).countByUserStatus(userId, status));
    }

    @Override
    public List<Item> listPending(int limit) {
        return MyBatisUtil.query(s -> s.getMapper(ItemDAO.class).listPending(limit));
    }

    @Override
    public List<Item> listForExport(ItemQuery query) {
        query.setPage(1);
        query.setPageSize(5000);
        return search(query).getList();
    }

    /* ------------------------------------------------------------------ */

    /**
     * 表单校验，返回 null 表示通过。
     */
    private String validate(Item item) {
        if (item.getTitle() == null || item.getTitle().trim().length() < 4
                || item.getTitle().trim().length() > 100) {
            return "标题需为 4-100 个字";
        }
        if (item.getContent() == null || item.getContent().trim().length() < 10) {
            return "请补充详细描述，不少于 10 个字";
        }
        if (item.getType() == null
                || (item.getType() != Constants.TYPE_LOST && item.getType() != Constants.TYPE_FOUND)) {
            return "请选择信息类型";
        }
        if (item.getCategoryId() == null) {
            return "请选择物品分类";
        }
        Category category = MyBatisUtil.query(s -> s.getMapper(CategoryDAO.class)
                .findById(item.getCategoryId()));
        if (category == null) {
            return "所选分类不存在，请刷新页面后重试";
        }
        if (item.getPlace() == null || item.getPlace().trim().isEmpty()) {
            return "请填写丢失 / 拾获地点";
        }

        String phone = item.getContactPhone() == null ? "" : item.getContactPhone().trim();
        if (phone.isEmpty()) {
            return "请填写联系方式，方便失主与您沟通";
        }
        if (!phone.matches(PHONE_REGEX) && !phone.matches(TEL_REGEX)) {
            return "联系方式请填写 11 位手机号或带区号的固定电话";
        }

        item.setTitle(item.getTitle().trim());
        item.setContent(item.getContent().trim());
        item.setPlace(item.getPlace().trim());
        item.setContactPhone(phone);
        if (item.getContactName() != null) {
            item.setContactName(item.getContactName().trim());
        }
        return null;
    }
}
