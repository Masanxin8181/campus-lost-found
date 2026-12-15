package com.campus.lostfound.service;

import java.util.List;

import com.campus.lostfound.vo.Message;

/**
 * 留言业务接口。
 */
public interface MessageService {

    /** 发表留言，成功返回 null，失败返回错误提示 */
    String add(Integer itemId, Integer userId, String content);

    List<Message> listByItem(Integer itemId);

    int countByItem(Integer itemId);

    int countAll();

    int countByUser(Integer userId);

    void delete(Integer id);

    /** 后台首页：最新留言 */
    List<Message> recent(int limit);
}
