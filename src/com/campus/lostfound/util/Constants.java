package com.campus.lostfound.util;

/**
 * 全局常量与状态文本转换。
 *
 * <p>信息类型：1 寻物启事（用户丢了东西），2 失物招领（用户捡到东西）</p>
 * <p>信息状态：0 待审核，1 已发布，2 已驳回，3 已找回，4 已下架</p>
 */
public final class Constants {

    private Constants() {
    }

    /* ---------------- 角色 ---------------- */
    public static final int ROLE_USER = 0;
    public static final int ROLE_ADMIN = 1;

    /* ---------------- 信息类型 ---------------- */
    public static final int TYPE_LOST = 1;
    public static final int TYPE_FOUND = 2;

    /* ---------------- 信息状态 ---------------- */
    public static final int ITEM_PENDING = 0;
    public static final int ITEM_PUBLISHED = 1;
    public static final int ITEM_REJECTED = 2;
    public static final int ITEM_FOUND = 3;
    public static final int ITEM_OFFLINE = 4;

    /* ---------------- Session 键 ---------------- */
    public static final String SESSION_USER = "loginUser";
    public static final String SESSION_CAPTCHA = "captchaCode";

    /* ---------------- 分页 ---------------- */
    public static final int DEFAULT_PAGE_SIZE = 8;
    public static final int ADMIN_PAGE_SIZE = 10;

    /**
     * 信息状态对应的中文名称。
     */
    public static String statusText(Integer status) {
        if (status == null) {
            return "未知";
        }
        switch (status) {
            case ITEM_PENDING:
                return "待审核";
            case ITEM_PUBLISHED:
                return "已发布";
            case ITEM_REJECTED:
                return "已驳回";
            case ITEM_FOUND:
                return "已找回";
            case ITEM_OFFLINE:
                return "已下架";
            default:
                return "未知";
        }
    }

    /**
     * 信息状态对应的样式类，供 JSP 输出 badge 使用。
     */
    public static String statusClass(Integer status) {
        if (status == null) {
            return "badge";
        }
        switch (status) {
            case ITEM_PENDING:
                return "badge badge-pending";
            case ITEM_PUBLISHED:
                return "badge badge-success";
            case ITEM_REJECTED:
                return "badge badge-danger";
            case ITEM_FOUND:
                return "badge badge-info";
            case ITEM_OFFLINE:
                return "badge badge-muted";
            default:
                return "badge";
        }
    }

    /**
     * 信息类型对应的中文名称。
     */
    public static String typeText(Integer type) {
        if (type == null) {
            return "未知";
        }
        return type == TYPE_FOUND ? "失物招领" : "寻物启事";
    }

    /**
     * 信息类型对应的样式类。
     */
    public static String typeClass(Integer type) {
        return type != null && type == TYPE_FOUND ? "tag tag-found" : "tag tag-lost";
    }

    /**
     * 权限判断：是否管理员。
     */
    public static boolean isAdmin(Integer role) {
        return role != null && role == ROLE_ADMIN;
    }
}
