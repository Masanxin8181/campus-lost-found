package com.campus.lostfound.service.impl;

import java.util.List;

import org.springframework.stereotype.Service;

import com.campus.lostfound.dao.CategoryDAO;
import com.campus.lostfound.service.CategoryService;
import com.campus.lostfound.util.MyBatisUtil;
import com.campus.lostfound.vo.Category;

/**
 * 分类业务实现。
 */
@Service("categoryService")
public class CategoryServiceImpl implements CategoryService {

    @Override
    public List<Category> listEnabled() {
        return MyBatisUtil.query(s -> s.getMapper(CategoryDAO.class).listEnabled());
    }

    @Override
    public List<Category> listAll() {
        return MyBatisUtil.query(s -> s.getMapper(CategoryDAO.class).listAll());
    }

    @Override
    public Category findById(Integer id) {
        if (id == null) {
            return null;
        }
        return MyBatisUtil.query(s -> s.getMapper(CategoryDAO.class).findById(id));
    }

    @Override
    public String save(Category category) {
        String name = category.getName() == null ? "" : category.getName().trim();
        if (name.isEmpty() || name.length() > 20) {
            return "分类名称不能为空，且不超过 20 个字";
        }
        category.setName(name);
        if (category.getSortNo() == null) {
            category.setSortNo(0);
        }
        if (category.getStatus() == null) {
            category.setStatus(1);
        }
        if (category.getIcon() == null || category.getIcon().trim().isEmpty()) {
            category.setIcon("🎒");
        }

        return MyBatisUtil.update(s -> {
            CategoryDAO dao = s.getMapper(CategoryDAO.class);
            if (category.getId() == null) {
                dao.insert(category);
            } else {
                dao.update(category);
            }
            return null;
        });
    }

    @Override
    public String delete(Integer id) {
        return MyBatisUtil.update(s -> {
            CategoryDAO dao = s.getMapper(CategoryDAO.class);
            int used = dao.countItems(id);
            if (used > 0) {
                return "该分类下还有 " + used + " 条信息，不能删除（可改为\"停用\"）";
            }
            dao.delete(id);
            return null;
        });
    }

    @Override
    public List<Category> stats() {
        return MyBatisUtil.query(s -> s.getMapper(CategoryDAO.class).countByCategory());
    }
}
