<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="pageTitle" value="${editMode ? '编辑信息' : '发布信息'}"/>
<c:set var="activeNav" value="my"/>
<c:set var="happenValue"><fmt:formatDate value="${item.happenTime}" pattern="yyyy-MM-dd'T'HH:mm"/></c:set>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="page-head">
    <div class="wrap">
        <div class="crumbs">
            <a href="${ctx}/home">首页</a> /
            <a href="${ctx}/user/items">我的发布</a> /
            ${editMode ? '编辑信息' : '发布信息'}
        </div>
        <h1>${editMode ? '编辑信息' : '发布失物 / 招领信息'}</h1>
    </div>
</div>

<div class="wrap">
    <div class="detail-grid">
        <form class="card form-card" action="${ctx}${editMode ? '/item/edit' : '/item/publish'}" method="post">
            <c:if test="${editMode}">
                <input type="hidden" name="id" value="${item.id}"/>
            </c:if>

            <div class="field">
                <label>信息类型 <span class="req">*</span></label>
                <div class="radio-cards">
                    <label class="radio-card">
                        <input type="radio" name="type" value="1" ${item.type eq 1 ? 'checked' : ''}/>
                        <span class="emoji">🔎</span>
                        <span>
                            <b>寻物启事</b>
                            <span>我丢了东西，请大家提供线索</span>
                        </span>
                    </label>
                    <label class="radio-card">
                        <input type="radio" name="type" value="2" ${item.type eq 2 ? 'checked' : ''}/>
                        <span class="emoji">🎁</span>
                        <span>
                            <b>失物招领</b>
                            <span>我捡到东西，寻找失主认领</span>
                        </span>
                    </label>
                </div>
            </div>

            <div class="field">
                <label for="title">标题 <span class="req">*</span></label>
                <input class="input" type="text" id="title" name="title" maxlength="100"
                       value="${item.title}" placeholder="例如：图书馆三楼捡到一张校园卡（姓王）"/>
                <div class="hint">4-100 个字，写清楚物品名称和关键特征，更容易被看到</div>
            </div>

            <div class="field-row">
                <div class="field">
                    <label for="categoryId">物品分类 <span class="req">*</span></label>
                    <select class="select" id="categoryId" name="categoryId">
                        <option value="">请选择分类</option>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}" ${cat.id eq item.categoryId ? 'selected' : ''}>
                                ${empty cat.icon ? '🎒' : cat.icon} ${cat.name}
                            </option>
                        </c:forEach>
                    </select>
                </div>
                <div class="field">
                    <label for="happenTime">丢失 / 拾获时间</label>
                    <input class="input" type="datetime-local" id="happenTime" name="happenTime"
                           value="${happenValue}"/>
                </div>
            </div>

            <div class="field">
                <label for="place">丢失 / 拾获地点 <span class="req">*</span></label>
                <input class="input" type="text" id="place" name="place" maxlength="120"
                       value="${item.place}" placeholder="例如：图书馆三楼自习区、二食堂门口"/>
            </div>

            <div class="field">
                <label for="content">详细描述 <span class="req">*</span></label>
                <textarea class="textarea" id="content" name="content" maxlength="2000"
                          placeholder="请描述物品的外观特征、颜色、是否有标记，以及认领时需要说明的信息……">${item.content}</textarea>
                <div class="hint">不少于 10 个字。描述越详细，越容易被正确的人认出来</div>
            </div>

            <div class="field-row">
                <div class="field">
                    <label for="contactName">联系人</label>
                    <input class="input" type="text" id="contactName" name="contactName" maxlength="50"
                           value="${empty item.contactName ? sessionScope.loginUser.displayName : item.contactName}"/>
                </div>
                <div class="field">
                    <label for="contactPhone">联系电话 <span class="req">*</span></label>
                    <input class="input" type="text" id="contactPhone" name="contactPhone" maxlength="20"
                           value="${empty item.contactPhone ? sessionScope.loginUser.phone : item.contactPhone}"
                           placeholder="11 位手机号"/>
                </div>
            </div>

            <div class="field">
                <label>物品图片</label>
                <div class="upload-box">
                    <div class="upload-preview" id="imagePreview">
                        <c:choose>
                            <c:when test="${not empty item.image}">
                                <img src="${ctx}${item.image}" alt="物品图片"/>
                                <button type="button" class="clear" id="imageClear">×</button>
                            </c:when>
                            <c:otherwise>
                                <span>🖼️</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div>
                        <label class="btn btn-outline btn-sm" for="imageFile">选择图片</label>
                        <input type="file" id="imageFile" accept="image/*" style="display:none;"/>
                        <div class="hint">支持 jpg / png / gif，不超过 5MB，可不传</div>
                    </div>
                    <input type="hidden" name="image" id="imageUrl" value="${item.image}"/>
                </div>
            </div>

            <div class="flex gap-12" style="margin-top:26px;">
                <button class="btn btn-primary" type="submit">${editMode ? '保存修改' : '提交审核'}</button>
                <a class="btn btn-outline" href="${ctx}/user/items">取消</a>
            </div>
        </form>

        <aside>
            <div class="card aside-card">
                <h3 style="font-size:15px;margin-bottom:12px;">发布须知</h3>
                <p class="muted small" style="line-height:1.9;">
                    1. 提交后信息进入<strong>待审核</strong>状态，管理员审核通过后才会公开展示；<br/>
                    2. 请如实填写物品特征，标注<strong>不便公开的细节</strong>（如卡面姓名、学号后四位），便于认领时核对；<br/>
                    3. 修改已发布的信息后需要<strong>重新审核</strong>；<br/>
                    4. 物品已找回请及时在「我的发布」中标记为已找回；<br/>
                    5. 禁止发布与失物招领无关的广告、虚假信息，违者将被禁用账号。
                </p>
            </div>

            <div class="card aside-card">
                <h3 style="font-size:15px;margin-bottom:12px;">信息怎么写更好找</h3>
                <p class="muted small" style="line-height:1.9;">
                    · 标题写“地点 + 物品”：<em>二食堂门口拾到黑色长柄雨伞</em><br/>
                    · 描述写上颜色、品牌、划痕等<em>独一无二的特征</em><br/>
                    · 拾到贵重物品，建议先交保卫处再发布信息
                </p>
            </div>
        </aside>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
