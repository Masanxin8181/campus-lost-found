# 校园失物招领平台

一个面向校园的失物 / 招领信息平台，Java Web 课程设计作品。

**Spring MVC + MyBatis（SSM）+ JSP / JSTL** 部分，全部依赖 jar 取自同级目录
`使用的jar包` 与 `springmvx-jar`，无任何联网依赖，可离线运行。

- 前台：注册登录、发布失物 / 招领、分类检索、详情浏览、在线留言、标记已找回、发布记录管理
- 后台：信息审核、信息管理、用户管理、分类管理、数据导出（Excel / XML）

<img src="H:\java web\campus-lost-found\docs\screenshots\首页.jpeg" alt="登录" style="zoom:80%;" />

## 一、快速开始

### 0. 环境要求

| 组件 | 版本要求 | 本机验证版本 |
|---|---|---|
| JDK | 8 以上（编译用 `--release 11`） | JDK 26.0.1 |
| Tomcat | 9.x（Servlet 4.0） | 9.0.123 |
| MySQL | 5.7 / 8.0 | 8.0.46 |

项目已在本机 `F:\java web\campus-lost-found` 建好并跑通，下面的步骤可复现整套环境。

### 1. 初始化数据库

```powershell
cd ...\campus-lost-found
mysql -u root -p --default-character-set=utf8mb4 < sql\init.sql
```

脚本会完成：建库 `campus_lost_found`、建 4 张表、写入演示数据，
并创建一个**应用专用账号** `lostfound / lostfound123`。

> 为什么要单独建账号：项目使用的 `mysql-connector-java-5.1.49` 驱动
> **不支持 MySQL 8 默认的 `caching_sha2_password` 认证插件**，
> 脚本里为此账号显式指定了 `mysql_native_password`。

### 2. 编译

```powershell
cd ...\campus-lost-found
powershell -ExecutionPolicy Bypass -File scripts\build.ps1
```

编译结果输出到 `WebContent\WEB-INF\classes`，并把 `src` 下的
非 .java 资源（`*.xml / *.properties`）一并按相对路径复制过去。

### 3. 准备并启动 Tomcat

```powershell
powershell -ExecutionPolicy Bypass -File scripts\deploy.ps1   # 首次运行：生成 run\ 运行环境
powershell -ExecutionPolicy Bypass -File scripts\start.ps1    # 启动
powershell -ExecutionPolicy Bypass -File scripts\stop.ps1     # 停止
```

`deploy.ps1` 只做三件事，**不修改已安装的 Tomcat**：

1. 在项目下创建 `run\` 作为 `CATALINA_BASE`（首次从已安装 Tomcat 复制 `conf`）；
2. 把 HTTP 端口改成 **8080**；
3. 生成 `run\conf\Catalina\localhost\lostfound.xml`，把项目的 `WebContent` 目录注册为 `/lostfound` 应用，
   并设置 `reloadable="true"`——**改 JSP / CSS 刷新即生效，改 Java 重新编译后自动重载**。

### 4. 访问

| 地址 | 说明 |
|---|---|
| http://localhost:8080/lostfound/ | 平台首页 |
| http://localhost:8080/lostfound/admin/index | 后台首页（需管理员） |

### 5. 演示账号

| 用户名 | 密码 | 角色 | 说明 |
|---|---|---|---|
| `admin` | `admin123` | 管理员 | 可进入后台审核、管理数据 |
| `zhangsan` | `123456` | 普通用户 | 有 4 条发布记录（含 1 条待审核、1 条已找回） |
| `lisi` | `123456` | 普通用户 | 有 4 条发布记录（含 1 条待审核） |

> 初始化数据里已有 **2 条待审核**信息（“实验楼拾到一枚 U 盘”“操场看台捡到粉色保温杯”），
> 用 `admin` 登录后台即可体验审核流程。

### 6. 在 Eclipse 中导入并运行（IDE 方式，推荐）

工程已经按 Eclipse **动态 Web 项目（Dynamic Web Project）** 的标准布局组织好，`.project`、`.classpath`、`.settings` 全部就位，导入即识别，不需要再手工转换：

1. `File > Import > General > Existing Projects into Workspace`，选择 `F:\java web\campus-lost-found`，**不要**勾选 Copy（原地导入）。
2. `Window > Preferences > Server > Runtime Environments > Add`，选 **Apache Tomcat v9.0**，Tomcat 目录填 `C:\Program Files\Apache Software Foundation\Tomcat 9.0`，JRE 选 `jdk-26`（或任意 JDK 8+）。运行时名字保持默认 `Apache Tomcat v9.0`，否则 `.classpath` 里的服务器容器会标红。
4. 右键项目 `Run As > Run on Server`，在弹窗里选 **Choose an existing server** → `Tomcat v9.0 Server at localhost` → `Finish`。Eclipse 按工程名部署，地址是 `http://localhost:8080/campus-lost-found/`，后台 `/campus-lost-found/admin/index`。

要点：

- 源码根目录是 `src`，编译输出到 `WebContent\WEB-INF\classes`，与 Eclipse 默认构建方式一致；
- `WebContent` 已设为 Web 根目录；`.settings\org.eclipse.wst.common.component` 里写了 `context-root=/lostfound`，但 Eclipse 首次发布仍按工程名生成了 `/campus-lost-found`。想统一成 `/lostfound`，右键项目 `Properties > Web Project Settings` 把 Context root 改成 `lostfound`，重启服务器即可；
- 项目 Facet 为 **Java 11 + Dynamic Web Module 4.0**，与 Tomcat 9 / Servlet 4.0 匹配；
- `scripts\*.ps1` 和 `run\` 只是没装 Eclipse 时的命令行备用方案，Eclipse 运行完全不依赖它们；不想保留可以直接删。

---

## 二、功能清单

### 前台（游客 / 普通用户）

| 功能 | 说明 |
|---|---|
| 注册 / 登录 / 退出 | 图形验证码（4 位，点击刷新）、密码 MD5 摘要存储、登录状态存 Session |
| 发布信息 | 寻物启事 / 失物招领两种类型；分类、标题、描述、地点、发生时间、联系人、电话、图片上传 |
| 信息审核 | 提交后进入**待审核**，管理员通过后才在前台展示；驳回时保留审核意见 |
| 分类检索 | 关键字（标题 / 描述 / 地点模糊匹配）、物品分类、类型、状态、排序（最新 / 最热）、分页 |
| 详情浏览 | 物品图片、完整描述、联系方式、浏览量统计 |
| 在线留言 | 每条信息下的公开留言，显示留言人身份（管理员 / 发布者） |
| 标记已找回 | 发布者或管理员把信息置为“已找回”，前台仍保留但标注状态 |
| 发布记录管理 | 按状态（全部 / 待审核 / 已发布 / 已驳回 / 已找回 / 已下架）筛选，支持编辑、下架 |
| 个人中心 | 资料修改（姓名、学号、手机、邮箱）、密码修改、发布 / 留言统计 |

### 后台（管理员）

| 功能 | 说明 |
|---|---|
| 数据概览 | 待审核 / 总数 / 已发布 / 已找回 KPI，分类分布条形图，最近待审核、最新留言 |
| 信息审核 | 逐条通过 / 驳回并填写审核意见；“一键通过本页全部”批量审核 |
| 信息管理 | 按关键字、类型、分类、状态筛选全部信息，可审核、下架 |
| 用户管理 | 用户列表、搜索、启用 / 禁用账号（不能禁用自己和其他管理员） |
| 分类管理 | 新增 / 编辑 / 启停 / 删除；分类下有信息时禁止删除 |
| 数据导出 | 按当前筛选条件导出 **Excel**（jxl）与 **XML 备份**（dom4j） |

### 权限设计

| 角色 | 可做的事 |
|---|---|
| 游客 | 浏览首页、检索、详情（仅“已发布 / 已找回”）、查看留言 |
| 普通用户 | + 发布、留言、管理自己的信息（编辑 / 找回 / 下架）、个人中心 |
| 管理员 | + 后台全部功能、审核任意信息、下架任意信息、禁用用户 |

越权访问由两个 `HandlerInterceptor` 拦截：

- `LoginInterceptor`：`/user/**`、`/item/publish|edit|found|offline|message`、`/upload`
- `AdminInterceptor`：`/admin/**`（未登录跳登录页，非管理员显示 403 页面）

---

## 三、目录结构

```
campus-lost-found
├── .project / .classpath / .settings   Eclipse 动态 Web 项目描述（导入即识别）
├── sql
│   └── init.sql                     建库建表 + 初始化数据 + 应用数据库账号
├── src                              Java 源文件夹（Eclipse 源目录 src）
│   ├── com/campus/lostfound
│   │   ├── controller               控制层
│   │   │   ├── HomeController       首页、分类检索
│   │   │   ├── AuthController       登录 / 注册 / 退出 / 验证码
│   │   │   ├── ItemController       发布、详情、编辑、找回、下架、留言、上传
│   │   │   ├── UserController       个人中心、资料、密码
│   │   │   ├── AdminController      后台审核、用户、分类、导出
│   │   │   └── GlobalControllerAdvice  全局模型（导航分类、待审核数）
│   │   ├── interceptor              登录拦截器、管理员权限拦截器
│   │   ├── service(.impl)           业务层接口与实现
│   │   ├── dao                      MyBatis Mapper 接口
│   │   ├── vo                       实体与分页对象
│   │   └── util                     MD5 / 验证码 / 日期 / Excel / XML / MyBatis 工具
│   ├── applicationContext.xml       Spring 根容器（扫描 Service）
│   ├── spring-mvc.xml               Spring MVC 配置（扫描 Controller、视图、拦截器）
│   ├── mybatis-config.xml           MyBatis 全局配置（数据源、别名、映射注册）
│   ├── jdbc.properties              数据库连接（改这里不用改代码）
│   ├── log4j.properties             日志与 SQL 日志开关
│   ├── mapping/*.xml                4 个 Mapper 映射文件
│   └── ...
├── WebContent                       Web 根目录（部署上下文 /lostfound）
│   ├── index.jsp                    入口，重定向到 /home
│   ├── static/css/app.css           全站样式（手写，无框架）
│   ├── static/js/app.js             原生 JS 交互（验证码刷新、异步上传、二次确认）
│   ├── static/img/favicon.svg
│   ├── upload/                      上传的图片（按年月分目录）
│   ├── META-INF/MANIFEST.MF
│   └── WEB-INF
│       ├── web.xml                  DispatcherServlet、编码过滤器、上传限制、错误页
│       ├── lib/                     全部运行时依赖 jar（从教案两个 jar 目录复制）
│       ├── classes/                 编译输出（Eclipse / javac 都写这里）
│       └── views/                   21 个 JSP 页面（含 common 片段）
├── lib-compile                      servlet-api.jar、jsp-api.jar（仅命令行编译用）
├── scripts
│   ├── build.ps1                    编译 + 复制配置（-War 可打包 war）
│   ├── deploy.ps1                   生成 run\ 运行环境（端口 8090、注册应用）
│   └── start.ps1 / stop.ps1         启动 / 停止 Tomcat
├── run/                             命令行方式自动生成的 Tomcat 运行目录（可删除重建）
└── README.md / docs/                文档
```

代码规模：Java 33 个文件 / 2742 行，JSP 21 个 / 2025 行，CSS 1636 行，Mapper XML 317 行。

---

## 四、技术栈与依赖

### 框架

| 技术 | 版本 | 作用 |
|---|---|---|
| Spring Framework | 5.2.0.RELEASE | IoC 容器 |
| Spring MVC | 5.2.0.RELEASE | 控制器、视图解析、拦截器、参数绑定、静态资源 |
| MyBatis | 3.5.4 | 持久层、动态 SQL |
| JSP + JSTL | JSP 2.3 / JSTL 1.2.5 | 服务端页面渲染 |
| MySQL Connector/J | 5.1.49 | JDBC 驱动 |
| log4j | 1.2.17 | 日志 |
| Gson | 2.8.6 | AJAX 接口的 JSON 输出 |
| jxl | 2.6.12 | 导出 Excel |
| dom4j | 2.0.3 | 导出 XML 数据备份 |

### jar 来源（全部从教案配套目录取用）

`springmvx-jar\` → `WebContent\WEB-INF\lib\`：
`spring-core`、`spring-beans`、`spring-context`、`spring-expression`、`spring-aop`、
`spring-web`、`spring-webmvc`、`spring-jcl`、`commons-logging-1.3.0`

`使用的jar包\` → `WebContent\WEB-INF\lib\`：
`mybatis-3.5.4`、`mysql-connector-java-5.1.49`、`log4j-1.2.17`、`gson-2.8.6`、
`jxl-2.6.12`、`dom4j-2.0.3`、`taglibs-standard-spec-1.2.5`、`taglibs-standard-impl-1.2.5`

`lib-compile\`（仅编译用，**不打进 WEB-INF/lib**，运行时由 Tomcat 提供）：
`servlet-api.jar`、`jsp-api.jar`（取自 Tomcat 9 的 lib 目录）

### 关于 mybatis-spring

教案的 SSM 示例使用了 `mybatis-spring` 的 `SqlSessionFactoryBean`，但这套 jar 里**没有**
`mybatis-spring`，也没有 `spring-jdbc` / `spring-tx`。因此本项目按 MyBatis 原生用法自行管理会话：

```java
// util/MyBatisUtil.java
public static <T> T query(Function<SqlSession, T> work);
public static <T> T update(Function<SqlSession, T> work);   // 执行后 commit
```

Service 层写法：

```java
return MyBatisUtil.query(s -> s.getMapper(ItemDAO.class).findById(id));
```

好处是依赖更少、事务边界一眼看清；日志里能直接看到 MyBatis 生成的 SQL。

---

## 五、页面与接口清单

| 方法 | 地址 | 说明 | 权限 |
|---|---|---|---|
| GET | `/` `/home` | 首页（最新发布、分类、平台数据） | 公开 |
| GET | `/search` | 分类检索（keyword / categoryId / type / status / sort / page） | 公开 |
| GET | `/item/detail/{id}` | 信息详情 + 留言列表 | 公开（未审核仅本人 / 管理员） |
| GET | `/login` POST `/login` | 登录（校验验证码） | 公开 |
| GET | `/register` POST `/register` | 注册（校验验证码、两次密码） | 公开 |
| GET | `/logout` | 退出登录 | 登录 |
| GET | `/captcha` | 图形验证码（PNG） | 公开 |
| GET | `/item/publish` POST `/item/publish` | 发布信息 | 登录 |
| GET | `/item/edit/{id}` POST `/item/edit` | 编辑信息（改后重新审核） | 本人 / 管理员 |
| POST | `/item/found/{id}` | 标记已找回 | 本人 / 管理员 |
| POST | `/item/offline/{id}` | 下架信息 | 本人 / 管理员 |
| POST | `/item/message` | 发表留言 | 登录 |
| POST | `/upload` | 图片上传，返回 JSON | 登录 |
| GET | `/user/index` | 个人中心 | 登录 |
| GET | `/user/items` | 发布记录管理（?status=） | 登录 |
| GET/POST | `/user/profile` | 资料查看 / 保存 | 登录 |
| POST | `/user/password` | 修改密码 | 登录 |
| GET | `/admin/index` | 后台数据概览 | 管理员 |
| GET | `/admin/audit` POST `/admin/audit` | 待审核列表 / 单条审核 | 管理员 |
| POST | `/admin/audit/batch` | 批量通过 | 管理员 |
| GET | `/admin/items` | 全部信息管理 | 管理员 |
| GET | `/admin/users` POST `/admin/user/status` | 用户列表 / 启用禁用 | 管理员 |
| GET | `/admin/categories` POST `/admin/category/save` POST `/admin/category/delete` | 分类管理 | 管理员 |
| GET | `/admin/export/excel` | 导出 Excel | 管理员 |
| GET | `/admin/export/xml` | 导出 XML 备份 | 管理员 |

---

## 六、数据库设计

数据库 `campus_lost_found`，字符集 `utf8mb4`，共 4 张表。

### users（用户）

| 字段 | 类型 | 说明 |
|---|---|---|
| id | INT UNSIGNED PK | 用户 ID |
| username | VARCHAR(50) UNIQUE | 登录名 |
| password | VARCHAR(64) | MD5（32 位大写） |
| real_name / school_no / phone / email | VARCHAR | 资料 |
| avatar | VARCHAR(255) | 头像（预留） |
| role | TINYINT | 0 普通用户，1 管理员 |
| status | TINYINT | 1 正常，0 禁用 |
| create_time | DATETIME | 注册时间 |

### categories（分类）

`id`、`name`（唯一）、`icon`（emoji 图标）、`sort_no`、`status`。

### items（失物 / 招领信息）

| 字段 | 说明 |
|---|---|
| type | 1 寻物启事，2 失物招领 |
| status | 0 待审核，1 已发布，2 已驳回，3 已找回，4 已下架 |
| title / content / place / happen_time | 信息主体 |
| contact_name / contact_phone | 联系方式 |
| image | 图片相对路径，如 `/upload/202611/xxx.png` |
| audit_remark | 审核意见 |
| view_count | 浏览量 |
| user_id / category_id | 外键（逻辑关联，未建物理外键） |

### messages（留言）

`id`、`item_id`、`user_id`、`content`、`status`（1 正常 / 0 已删除）、`create_time`。

### 索引

`items` 上建立了 `idx_status`、`idx_type`、`idx_category`、`idx_user`；
`messages` 上建立 `idx_item`；`users.username`、`categories.name` 唯一索引。

---

## 七、配置文件说明

| 文件 | 作用 | 常改项 |
|---|---|---|
| `src/main/resources/jdbc.properties` | 数据库连接 | 账号、密码、URL |
| `src/main/resources/mybatis-config.xml` | 数据源、驼峰映射、Mapper 注册 | 连接池参数、别名 |
| `src/main/resources/spring-mvc.xml` | Controller 扫描、视图解析、静态资源、拦截器、上传解析器 | 新增 Controller 无需改这里（同包自动扫描） |
| `src/main/resources/applicationContext.xml` | Service 扫描 | 新增 Service 同理 |
| `src/main/resources/log4j.properties` | 日志级别 | 把 `com.campus.lostfound.dao` 调成 `DEBUG` 可打印 SQL |
| `WebContent/WEB-INF/web.xml` | 编码过滤器、DispatcherServlet、上传大小限制、错误页 | 上传大小上限 |

修改数据库密码只需改 `jdbc.properties`，**不用重新编译 Java**，重新部署即可。

---

## 八、常见问题

**1. 启动报 `Access denied for user` / `caching_sha2_password`**
前者是 `jdbc.properties` 里的账号密码不对；后者是数据库账号没用
`mysql_native_password` 插件（`sql/init.sql` 已处理，重新执行一遍即可）。

**2. 修改 Java 代码后没生效**
重新执行 `scripts\build.ps1`，Tomcat 的 `reloadable="true"` 会自动重载应用；
JSP / CSS / JS 改动无需重启，刷新浏览器即可。

**3. 图片上传后不显示**
确认项目下 `WebContent\upload` 目录存在且可写；上传文件按年月分子目录保存。

**4.中文乱码怎么排查**

- 页面：JSP 都有 `contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"`
  （公共片段 `common/*.jsp` 也单独声明了 `pageEncoding`，否则静态包含会乱码）
- 请求：`web.xml` 的 `CharacterEncodingFilter` 强制请求编码 UTF-8
- JSON：`spring-mvc.xml` 里把 String 消息转换器字符集设为 UTF-8
- 数据库：`jdbc.properties` 的 URL 带 `characterEncoding=utf8`

**5. 想部署到自己的 Tomcat**
执行 `scripts\build.ps1 -War` 生成 `dist\lostfound.war`，复制到 Tomcat 的 `webapps` 目录即可；
数据库配置仍然是 `WEB-INF\classes\jdbc.properties`。

**6. `run\` 目录可以删吗？**
可以。它只是 `start.ps1` 用的 Tomcat 运行目录（配置、日志、临时文件），
删除后重新执行 `deploy.ps1` 会重建。

---

## 九、自测结论

开发环境已完成端到端验证（Tomcat 9 + MySQL 8 + JDK 26）：

| 项目 | 结果 |
|---|---|
| 首页 / 检索（关键字、类型、分类、状态）/ 详情 / 静态资源 | 通过 |
| 注册 → 自动登录 → 资料修改 → 密码修改 → 退出 | 通过 |
| 发布 → 待审核（游客不可见）→ 管理员通过 → 前台可见 | 通过 |
| 驳回并填写审核意见 → “我的发布”显示意见 | 通过 |
| 编辑已发布信息 → 重新进入待审核 | 通过 |
| 留言 → 详情页展示（含身份标识） | 通过 |
| 标记已找回 → 状态变为“已找回”并保留展示 | 通过 |
| 下架 → 前台不再可见 | 通过 |
| 越权：他人信息不能编辑 / 找回 / 下架 | 通过 |
| 权限：普通用户访问 `/admin/**` 显示 403；未登录访问个人中心跳登录 | 通过 |
| 图片上传（类型、大小校验）→ 返回 URL → 图片可访问 | 通过 |
| 导出 Excel（jxl，OLE2 文件头正确）/ 导出 XML（中文正常） | 通过 |
| 分类删除保护、用户禁用 / 启用、404 / 400 / 500 错误页 | 通过 |
| 验证码：错误或为空时拒绝登录 | 通过 |
