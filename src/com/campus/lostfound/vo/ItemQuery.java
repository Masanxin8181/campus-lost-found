package com.campus.lostfound.vo;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

/**
 * 信息查询条件 + 分页参数的封装。
 *
 * <p>对应「分类检索」功能：关键字、分类、类型、状态、发布人以及排序方式，
 * 由 MyBatis 映射文件中的动态 SQL 拼接。</p>
 */
public class ItemQuery implements Serializable {

    private static final long serialVersionUID = 1L;

    /** 关键字，匹配标题、描述、地点 */
    private String keyword;
    private Integer categoryId;
    private Integer type;
    /** 单一状态筛选（后台管理用） */
    private Integer status;
    /** 多状态筛选（前台只显示"已发布 + 已找回"） */
    private List<Integer> statuses;
    /** 发布人筛选（"我的发布"用） */
    private Integer userId;
    /** 排序：new=最新发布，hot=最多浏览 */
    private String sort = "new";

    private int page = 1;
    private int pageSize = 8;

    public String getKeyword() {
        return keyword;
    }

    public void setKeyword(String keyword) {
        this.keyword = keyword;
    }

    public Integer getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(Integer categoryId) {
        this.categoryId = categoryId;
    }

    public Integer getType() {
        return type;
    }

    public void setType(Integer type) {
        this.type = type;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    public List<Integer> getStatuses() {
        return statuses;
    }

    public void setStatuses(List<Integer> statuses) {
        this.statuses = statuses;
    }

    /**
     * 只查询前台可见状态（已发布、已找回）。
     */
    public ItemQuery visibleOnly() {
        List<Integer> list = new ArrayList<>(2);
        list.add(com.campus.lostfound.util.Constants.ITEM_PUBLISHED);
        list.add(com.campus.lostfound.util.Constants.ITEM_FOUND);
        this.statuses = list;
        return this;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getSort() {
        return sort;
    }

    public void setSort(String sort) {
        this.sort = sort;
    }

    public int getPage() {
        return page;
    }

    public void setPage(int page) {
        this.page = page < 1 ? 1 : page;
    }

    public int getPageSize() {
        return pageSize;
    }

    public void setPageSize(int pageSize) {
        this.pageSize = pageSize < 1 ? 8 : pageSize;
    }

    /** MyBatis 中 LIMIT 的起始行 */
    public int getOffset() {
        return (page - 1) * pageSize;
    }

    /** 是否没有任何筛选条件 */
    public boolean isEmpty() {
        return (keyword == null || keyword.trim().isEmpty())
                && categoryId == null && type == null && status == null && userId == null;
    }
}
