package com.campus.lostfound.vo;

import java.io.Serializable;
import java.util.Date;

/**
 * 用户实体。
 */
public class User implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer id;
    private String username;
    private String password;
    private String realName;
    private String schoolNo;
    private String phone;
    private String email;
    private String avatar;
    /** 0 普通用户，1 管理员 */
    private Integer role;
    /** 1 正常，0 禁用 */
    private Integer status;
    private Date createTime;

    /** 该用户发布的信息条数（列表页统计用，不是数据库字段） */
    private Integer itemCount;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getRealName() {
        return realName;
    }

    public void setRealName(String realName) {
        this.realName = realName;
    }

    public String getSchoolNo() {
        return schoolNo;
    }

    public void setSchoolNo(String schoolNo) {
        this.schoolNo = schoolNo;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getAvatar() {
        return avatar;
    }

    public void setAvatar(String avatar) {
        this.avatar = avatar;
    }

    public Integer getRole() {
        return role;
    }

    public void setRole(Integer role) {
        this.role = role;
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

    public Integer getItemCount() {
        return itemCount;
    }

    public void setItemCount(Integer itemCount) {
        this.itemCount = itemCount;
    }

    /* ---------------- JSP 显示辅助 ---------------- */

    public boolean isAdmin() {
        return role != null && role == 1;
    }

    public String getRoleText() {
        return isAdmin() ? "管理员" : "普通用户";
    }

    public String getStatusText() {
        return status != null && status == 1 ? "正常" : "已禁用";
    }

    /** 没有头像时，用昵称首字符作为文字头像 */
    public String getAvatarChar() {
        String name = (realName != null && !realName.isEmpty()) ? realName : username;
        return name == null || name.isEmpty() ? "?" : name.substring(0, 1);
    }

    public String getDisplayName() {
        return (realName != null && !realName.isEmpty()) ? realName : username;
    }
}
