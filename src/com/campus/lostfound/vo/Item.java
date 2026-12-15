package com.campus.lostfound.vo;

import java.io.Serializable;
import java.util.Date;

/**
 * 失物 / 招领信息实体。
 *
 * <p>除数据库字段外，还携带若干联表查询出来的展示字段：
 * 发布人账号、发布人姓名、分类名称、分类图标、留言条数。</p>
 */
public class Item implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer id;
    private Integer userId;
    private Integer categoryId;
    /** 1 寻物启事，2 失物招领 */
    private Integer type;
    private String title;
    private String content;
    private String place;
    private Date happenTime;
    private String contactName;
    private String contactPhone;
    private String image;
    /** 0 待审核，1 已发布，2 已驳回，3 已找回，4 已下架 */
    private Integer status;
    private String auditRemark;
    private Integer viewCount;
    private Date createTime;
    private Date updateTime;

    /* ---------------- 联表字段 ---------------- */
    private String username;
    private String realName;
    private String categoryName;
    private String categoryIcon;
    private Integer messageCount;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public Integer getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(Integer categoryId) {
        this.categoryId = categoryId;
    }

    public Integer getType() {
        return type;
    }

    public void setType(Integer type) {
        this.type = type;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getPlace() {
        return place;
    }

    public void setPlace(String place) {
        this.place = place;
    }

    public Date getHappenTime() {
        return happenTime;
    }

    public void setHappenTime(Date happenTime) {
        this.happenTime = happenTime;
    }

    public String getContactName() {
        return contactName;
    }

    public void setContactName(String contactName) {
        this.contactName = contactName;
    }

    public String getContactPhone() {
        return contactPhone;
    }

    public void setContactPhone(String contactPhone) {
        this.contactPhone = contactPhone;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    public String getAuditRemark() {
        return auditRemark;
    }

    public void setAuditRemark(String auditRemark) {
        this.auditRemark = auditRemark;
    }

    public Integer getViewCount() {
        return viewCount;
    }

    public void setViewCount(Integer viewCount) {
        this.viewCount = viewCount;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Date getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(Date updateTime) {
        this.updateTime = updateTime;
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

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public String getCategoryIcon() {
        return categoryIcon;
    }

    public void setCategoryIcon(String categoryIcon) {
        this.categoryIcon = categoryIcon;
    }

    public Integer getMessageCount() {
        return messageCount;
    }

    public void setMessageCount(Integer messageCount) {
        this.messageCount = messageCount;
    }

    /* ---------------- JSP 显示辅助 ---------------- */

    public String getTypeText() {
        return com.campus.lostfound.util.Constants.typeText(type);
    }

    public String getTypeClass() {
        return com.campus.lostfound.util.Constants.typeClass(type);
    }

    public String getStatusText() {
        return com.campus.lostfound.util.Constants.statusText(status);
    }

    public String getStatusClass() {
        return com.campus.lostfound.util.Constants.statusClass(status);
    }

    public boolean isFound() {
        return status != null && status == com.campus.lostfound.util.Constants.ITEM_FOUND;
    }

    public boolean isPending() {
        return status != null && status == com.campus.lostfound.util.Constants.ITEM_PENDING;
    }

    /** 列表页摘要：去掉换行，超过 56 个字截断 */
    public String getSummary() {
        if (content == null || content.isEmpty()) {
            return "暂无详细描述";
        }
        String text = content.replaceAll("\\s+", " ").trim();
        return text.length() <= 56 ? text : text.substring(0, 56) + "……";
    }

    public String getPlaceText() {
        return place == null || place.isEmpty() ? "地点未填写" : place;
    }

    public String getPublisherName() {
        return (realName != null && !realName.isEmpty()) ? realName : username;
    }

    public String getPublisherAvatarChar() {
        String name = getPublisherName();
        return name == null || name.isEmpty() ? "?" : name.substring(0, 1);
    }
}
