<%@ page pageEncoding="UTF-8" %>
<%-- 公共页脚 --%>
<footer class="footer">
    <div class="wrap">
        <div class="footer-inner">
            <div>
                <div class="brand">
                    <span class="brand-mark"><img src="${ctx}/static/img/brand-icon.png" alt="WTU 失物招领"/></span>
                    <span>校园失物招领<span class="brand-sub">WTU LOST &amp; FOUND</span></span>
                </div>
                <p class="desc">一个面向校园的失物与招领信息平台：发布信息、审核把关、在线留言沟通，
                    让每一件丢失的物品都有一条回家的路。</p>
            </div>
            <div class="footer-cols">
                <div>
                    <h5>浏览信息</h5>
                    <a href="${ctx}/search?type=1">寻物启事</a>
                    <a href="${ctx}/search?type=2">失物招领</a>
                    <a href="${ctx}/search?status=3">已找回</a>
                </div>
                <div>
                    <h5>我要发布</h5>
                    <a href="${ctx}/item/publish">发布信息</a>
                    <a href="${ctx}/user/items">我的发布</a>
                    <a href="${ctx}/user/index">个人中心</a>
                </div>
                <div>
                    <h5>关于平台</h5>
                    <a href="${ctx}/home">平台首页</a>
                    <a href="${ctx}/login">账号登录</a>
                    <a href="${ctx}/register">注册账号</a>
                </div>
            </div>
        </div>
        <div class="copyright">
            <span>© 2026 校园失物招领平台 · Java Web 课程设计作品</span>
            <span>Spring 5.2 + Spring MVC + MyBatis 3.5 + JSP / JSTL · MySQL 8.0</span>
        </div>
    </div>
</footer>

<script src="${ctx}/static/js/app.js?v=20261126f"></script>
</body>
</html>
