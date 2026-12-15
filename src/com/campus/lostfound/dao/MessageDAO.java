package com.campus.lostfound.dao;

import java.util.List;

import org.apache.ibatis.annotations.Param;

import com.campus.lostfound.vo.Message;

/**
 * 留言数据访问接口，SQL 见 mapping/MessageMapping.xml。
 */
public interface MessageDAO {

    int insert(Message message);

    /** 某条信息下的留言（带留言人信息） */
    List<Message> listByItem(Integer itemId);

    int countByItem(Integer itemId);

    /** 某用户发出的留言条数 */
    int countByUser(Integer userId);

    int delete(Integer id);

    int countAll();

    /** 后台首页：最新留言 */
    List<Message> listRecent(@Param("limit") int limit);
}
