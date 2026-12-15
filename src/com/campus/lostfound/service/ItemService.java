package com.campus.lostfound.service;

import java.util.List;

import com.campus.lostfound.vo.Item;
import com.campus.lostfound.vo.ItemQuery;
import com.campus.lostfound.vo.PageResult;

/**
 * 失物招领信息业务接口。
 */
public interface ItemService {

    /** 分类检索（分页） */
    PageResult<Item> search(ItemQuery query);

    /** 按 ID 查询，不做浏览量累加 */
    Item findById(Integer id);

    /** 查看详情，浏览量 +1 */
    Item view(Integer id);

    /** 发布信息，成功返回 null，失败返回错误提示 */
    String publish(Item item);

    /** 修改信息（修改后重新进入待审核），成功返回 null */
    String update(Item item, Integer operatorId, boolean operatorIsAdmin);

    /** 将信息下架（逻辑删除） */
    String offline(Integer id, Integer operatorId, boolean operatorIsAdmin);

    /** 标记为已找回 */
    String markFound(Integer id, Integer operatorId, boolean operatorIsAdmin);

    /** 后台审核：status = 1 通过，2 驳回 */
    String audit(Integer id, Integer status, String remark);

    /** 批量审核通过，返回影响条数 */
    int auditBatch(List<Integer> ids);

    /** 用户能否编辑该信息 */
    boolean canManage(Item item, Integer operatorId, boolean operatorIsAdmin);

    int countAll();

    int countByStatus(int status);

    int countByType(int type);

    int countByUser(Integer userId);

    /** 某用户某状态的信息条数 */
    int countByUserStatus(Integer userId, int status);

    /** 后台首页：最早的若干条待审核 */
    List<Item> listPending(int limit);

    /** 导出用：不分页取出全部符合条件的数据 */
    List<Item> listForExport(ItemQuery query);
}
