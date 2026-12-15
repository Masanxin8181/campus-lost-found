package com.campus.lostfound.vo;

import java.io.Serializable;
import java.util.Date;

/**
 * 留言实体（信息详情页的沟通内容）。
 */
public class Message implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer id;
    private Integer itemId;
    private Integer userId;
    private String content;
    /** 1 正常，0 已删除 */
    private Integer status;
    private Date createTime;

    /* ---------------- 联表字段 ---------------- */
    private String username;
    private String realName;
    private Integer role;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getItemId() {
        return itemId;
    }

    public void setItemId(Integer itemId) {
        this.itemId = itemId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getRealName() {
        return realName;
    }

    public void setRealName(String realName) {
        this.realName = realName;
    }

    public Integer getRole() {
        return role;
    }

    public void setRole(Integer role) {
        this.role = role;
    }

    /* ---------------- JSP 显示辅助 ---------------- */

    public String getDisplayName() {
        return (realName != null && !realName.isEmpty()) ? realName : username;
    }

    public String getAvatarChar() {
        String name = getDisplayName();
        return name == null || name.isEmpty() ? "?" : name.substring(0, 1);
    }

    public boolean isAdminMessage() {
        return role != null && role == 1;
    }
}
