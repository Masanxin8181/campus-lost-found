package com.campus.lostfound.dao;

import java.util.List;

import com.campus.lostfound.vo.Category;

/**
 * 分类数据访问接口，SQL 见 mapping/CategoryMapping.xml。
 */
public interface CategoryDAO {

    List<Category> listAll();

    List<Category> listEnabled();

    Category findById(Integer id);

    int insert(Category category);

    int update(Category category);

    int delete(Integer id);

    /** 该分类下（未删除的）信息条数，删除分类前校验用 */
    int countItems(Integer categoryId);

    /** 首页/后台统计：每个分类下的信息条数 */
    List<Category> countByCategory();
}
