package com.campus.lostfound.service.impl;

import java.util.List;

import org.springframework.stereotype.Service;

import com.campus.lostfound.dao.UserDAO;
import com.campus.lostfound.service.UserService;
import com.campus.lostfound.util.MD5Util;
import com.campus.lostfound.util.MyBatisUtil;
import com.campus.lostfound.vo.PageResult;
import com.campus.lostfound.vo.User;

/**
 * 用户业务实现。
 */
@Service("userService")
public class UserServiceImpl implements UserService {

    @Override
    public User login(String username, String rawPassword) {
        if (username == null || username.trim().isEmpty() || rawPassword == null) {
            return null;
        }
        User user = MyBatisUtil.query(s -> s.getMapper(UserDAO.class).findByUsername(username.trim()));
        if (user == null || !MD5Util.matches(rawPassword, user.getPassword())) {
            return null;
        }
        return user;
    }

    @Override
    public String register(User user) {
        String username = user.getUsername() == null ? "" : user.getUsername().trim();
        String password = user.getPassword() == null ? "" : user.getPassword();

        if (!username.matches("^[A-Za-z0-9_]{4,20}$")) {
            return "用户名需为 4-20 位的字母、数字或下划线";
        }
        if (password.length() < 6) {
            return "密码长度不能少于 6 位";
        }
        String phone = user.getPhone();
        if (phone != null && !phone.trim().isEmpty() && !phone.trim().matches("^1[3-9]\\d{9}$")) {
            return "手机号格式不正确";
        }

        String md5 = MD5Util.md5(password);
        return MyBatisUtil.update(s -> {
            UserDAO dao = s.getMapper(UserDAO.class);
            if (dao.findByUsername(username) != null) {
                return "该用户名已被注册，请换一个";
            }
            user.setUsername(username);
            user.setPassword(md5);
            user.setRole(0);
            user.setStatus(1);
            dao.insert(user);
            return null;
        });
    }

    @Override
    public User findById(Integer id) {
        if (id == null) {
            return null;
        }
        return MyBatisUtil.query(s -> s.getMapper(UserDAO.class).findById(id));
    }

    @Override
    public void updateProfile(User user) {
        MyBatisUtil.execute(s -> s.getMapper(UserDAO.class).update(user));
    }

    @Override
    public String changePassword(Integer userId, String oldPassword, String newPassword) {
        if (newPassword == null || newPassword.length() < 6) {
            return "新密码长度不能少于 6 位";
        }
        User user = findById(userId);
        if (user == null) {
            return "用户不存在";
        }
        if (!MD5Util.matches(oldPassword, user.getPassword())) {
            return "原密码不正确";
        }
        String md5 = MD5Util.md5(newPassword);
        MyBatisUtil.execute(s -> s.getMapper(UserDAO.class).updatePassword(userId, md5));
        return null;
    }

    @Override
    public PageResult<User> page(String keyword, int page, int pageSize) {
        String kw = keyword == null ? null : keyword.trim();
        int offset = (page - 1) * pageSize;
        return MyBatisUtil.query(s -> {
            UserDAO dao = s.getMapper(UserDAO.class);
            int total = dao.count(kw);
            List<User> list = total == 0 ? java.util.Collections.emptyList()
                    : dao.list(kw, offset, pageSize);
            return new PageResult<>(page, pageSize, total, list);
        });
    }

    @Override
    public void updateStatus(Integer userId, Integer status) {
        MyBatisUtil.execute(s -> s.getMapper(UserDAO.class).updateStatus(userId, status));
    }

    @Override
    public void delete(Integer userId) {
        MyBatisUtil.execute(s -> s.getMapper(UserDAO.class).delete(userId));
    }

    @Override
    public int countUsers() {
        return MyBatisUtil.query(s -> s.getMapper(UserDAO.class).countAll());
    }
}
