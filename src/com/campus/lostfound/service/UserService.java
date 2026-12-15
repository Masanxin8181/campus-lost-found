package com.campus.lostfound.service;

import com.campus.lostfound.vo.PageResult;
import com.campus.lostfound.vo.User;

/**
 * 用户业务接口。
 */
public interface UserService {

    /** 登录校验，失败返回 null */
    User login(String username, String rawPassword);

    /** 注册，成功返回 null，失败返回错误提示 */
    String register(User user);

    User findById(Integer id);

    /** 修改个人资料 */
    void updateProfile(User user);

    /** 修改密码，成功返回 null，失败返回错误提示 */
    String changePassword(Integer userId, String oldPassword, String newPassword);

    /** 后台用户列表 */
    PageResult<User> page(String keyword, int page, int pageSize);

    /** 启用 / 禁用账号 */
    void updateStatus(Integer userId, Integer status);

    void delete(Integer userId);

    /** 普通用户总数 */
    int countUsers();
}
