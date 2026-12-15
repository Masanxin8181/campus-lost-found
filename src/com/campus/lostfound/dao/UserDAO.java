package com.campus.lostfound.dao;

import java.util.List;

import org.apache.ibatis.annotations.Param;

import com.campus.lostfound.vo.User;

/**
 * 用户数据访问接口，SQL 见 mapping/UserMapping.xml。
 */
public interface UserDAO {

    User findById(Integer id);

    User findByUsername(String username);

    int insert(User user);

    /** 更新资料（不包含密码） */
    int update(User user);

    int updatePassword(@Param("id") Integer id, @Param("password") String password);

    int updateStatus(@Param("id") Integer id, @Param("status") Integer status);

    List<User> list(@Param("keyword") String keyword,
                    @Param("offset") int offset,
                    @Param("limit") int limit);

    int count(@Param("keyword") String keyword);

    int countAll();

    int delete(Integer id);
}
