package com.campus.lostfound.dao;

import java.util.List;

import org.apache.ibatis.annotations.Param;

import com.campus.lostfound.vo.Item;
import com.campus.lostfound.vo.ItemQuery;

/**
 * 失物招领信息数据访问接口，SQL 见 mapping/ItemMapping.xml。
 */
public interface ItemDAO {

    int insert(Item item);

    /** 修改信息内容（不改状态） */
    int update(Item item);

    /** 修改状态，可附带审核意见 */
    int updateStatus(@Param("id") Integer id,
                     @Param("status") Integer status,
                     @Param("auditRemark") String auditRemark);

    /** 浏览量 +1 */
    int incrementView(@Param("id") Integer id);

    /** 按 ID 查询（带发布人、分类信息） */
    Item findById(Integer id);

    /** 条件检索（分类 + 关键字 + 类型 + 状态 + 排序 + 分页） */
    List<Item> search(ItemQuery query);

    int countSearch(ItemQuery query);

    int delete(Integer id);

    int countAll();

    int countByStatus(Integer status);

    int countByType(Integer type);

    int countByUser(Integer userId);

    /** 某用户某状态的信息条数（"我的发布"状态标签上的数字） */
    int countByUserStatus(@Param("userId") Integer userId, @Param("status") Integer status);

    /** 后台首页：最近待审核的若干条 */
    List<Item> listPending(@Param("limit") int limit);

    /** 批量审核通过 */
    int batchUpdateStatus(@Param("ids") List<Integer> ids, @Param("status") Integer status);
}
