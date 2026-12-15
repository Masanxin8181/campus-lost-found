package com.campus.lostfound.vo;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * 通用分页结果。
 *
 * @param <T> 列表元素类型
 */
public class PageResult<T> implements Serializable {

    private static final long serialVersionUID = 1L;

    private final int page;
    private final int pageSize;
    private final int total;
    private final List<T> list;

    public PageResult(int page, int pageSize, int total, List<T> list) {
        this.page = page;
        this.pageSize = pageSize <= 0 ? 10 : pageSize;
        this.total = total < 0 ? 0 : total;
        this.list = list == null ? Collections.emptyList() : list;
    }

    public static <T> PageResult<T> empty(int page, int pageSize) {
        return new PageResult<>(page, pageSize, 0, new ArrayList<>());
    }

    public int getPage() {
        return page;
    }

    public int getPageSize() {
        return pageSize;
    }

    public int getTotal() {
        return total;
    }

    public List<T> getList() {
        return list;
    }

    public int getTotalPages() {
        if (total == 0) {
            return 1;
        }
        return (total + pageSize - 1) / pageSize;
    }

    public boolean isHasPrev() {
        return page > 1;
    }

    public boolean isHasNext() {
        return page < getTotalPages();
    }

    public int getPrevPage() {
        return Math.max(1, page - 1);
    }

    public int getNextPage() {
        return Math.min(getTotalPages(), page + 1);
    }

    public int getStartRow() {
        return total == 0 ? 0 : (page - 1) * pageSize + 1;
    }

    public int getEndRow() {
        return Math.min(total, page * pageSize);
    }

    public boolean isEmpty() {
        return list.isEmpty();
    }

    /**
     * 生成页码按钮（最多 7 个，首页、末页始终可见由 JSP 另外处理）。
     */
    public List<Integer> getPageNumbers() {
        int totalPages = getTotalPages();
        int start = Math.max(1, page - 2);
        int end = Math.min(totalPages, start + 4);
        start = Math.max(1, end - 4);
        List<Integer> numbers = new ArrayList<>();
        for (int i = start; i <= end; i++) {
            numbers.add(i);
        }
        return numbers;
    }
}
