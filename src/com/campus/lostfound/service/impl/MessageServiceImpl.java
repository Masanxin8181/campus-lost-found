package com.campus.lostfound.service.impl;

import java.util.List;

import org.springframework.stereotype.Service;

import com.campus.lostfound.dao.MessageDAO;
import com.campus.lostfound.service.MessageService;
import com.campus.lostfound.util.MyBatisUtil;
import com.campus.lostfound.vo.Message;

/**
 * 留言业务实现。
 */
@Service("messageService")
public class MessageServiceImpl implements MessageService {

    @Override
    public String add(Integer itemId, Integer userId, String content) {
        if (itemId == null || userId == null) {
            return "请先登录后再留言";
        }
        String text = content == null ? "" : content.trim();
        if (text.length() < 2) {
            return "留言内容太短了，至少 2 个字";
        }
        if (text.length() > 500) {
            return "留言内容不能超过 500 个字";
        }
        Message message = new Message();
        message.setItemId(itemId);
        message.setUserId(userId);
        message.setContent(text);
        MyBatisUtil.execute(s -> s.getMapper(MessageDAO.class).insert(message));
        return null;
    }

    @Override
    public List<Message> listByItem(Integer itemId) {
        if (itemId == null) {
            return java.util.Collections.emptyList();
        }
        return MyBatisUtil.query(s -> s.getMapper(MessageDAO.class).listByItem(itemId));
    }

    @Override
    public int countByItem(Integer itemId) {
        if (itemId == null) {
            return 0;
        }
        return MyBatisUtil.query(s -> s.getMapper(MessageDAO.class).countByItem(itemId));
    }

    @Override
    public int countAll() {
        return MyBatisUtil.query(s -> s.getMapper(MessageDAO.class).countAll());
    }

    @Override
    public int countByUser(Integer userId) {
        return MyBatisUtil.query(s -> s.getMapper(MessageDAO.class).countByUser(userId));
    }

    @Override
    public void delete(Integer id) {
        MyBatisUtil.execute(s -> s.getMapper(MessageDAO.class).delete(id));
    }

    @Override
    public List<Message> recent(int limit) {
        return MyBatisUtil.query(s -> s.getMapper(MessageDAO.class).listRecent(limit));
    }
}
