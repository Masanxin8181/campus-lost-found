package com.campus.lostfound.service;

import java.util.List;

import com.campus.lostfound.vo.Category;

/**
 * 分类业务接口。
 */
public interface CategoryService {

    /** 前台可选的分类（状态为启用） */
    List<Category> listEnabled();

    List<Category> listAll();

    Category findById(Integer id);

    /** 新增或修改，成功返回 null，失败返回错误提示 */
    String save(Category category);

    /** 删除分类，成功返回 null，失败返回错误提示 */
    String delete(Integer id);

    /** 分类下的信息条数统计（后台首页柱状条） */
    List<Category> stats();
}
