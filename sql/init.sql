-- =====================================================================
--  校园失物招领平台 —— 数据库初始化脚本
--  数据库：MySQL 8.0   字符集：utf8mb4
--  用法（命令行）：mysql -u root -p --default-character-set=utf8mb4 < init.sql
-- =====================================================================

DROP DATABASE IF EXISTS campus_lost_found;
CREATE DATABASE campus_lost_found
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_general_ci;
USE campus_lost_found;

-- ---------------------------------------------------------------------
-- 应用专用数据库账号（密码请改成自己的，并与 src/jdbc.properties 保持一致）
-- 注意：项目使用的 mysql-connector-java-5.1.49 驱动不支持 MySQL 8 默认的
--       caching_sha2_password 认证插件，因此这里显式使用 mysql_native_password。
-- ---------------------------------------------------------------------
CREATE USER IF NOT EXISTS 'lostfound'@'localhost'
    IDENTIFIED WITH mysql_native_password BY '你的数据库密码';
ALTER USER 'lostfound'@'localhost'
    IDENTIFIED WITH mysql_native_password BY '你的数据库密码';
GRANT ALL PRIVILEGES ON campus_lost_found.* TO 'lostfound'@'localhost';
FLUSH PRIVILEGES;

-- ---------------------------------------------------------------------
-- 1. 用户表
-- ---------------------------------------------------------------------
CREATE TABLE users (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    username    VARCHAR(50)  NOT NULL                COMMENT '登录名',
    password    VARCHAR(64)  NOT NULL                COMMENT '密码（MD5 32位大写）',
    real_name   VARCHAR(50)  DEFAULT NULL            COMMENT '真实姓名',
    school_no   VARCHAR(30)  DEFAULT NULL            COMMENT '学号/工号',
    phone       VARCHAR(20)  DEFAULT NULL            COMMENT '联系电话',
    email       VARCHAR(100) DEFAULT NULL            COMMENT '邮箱',
    avatar      VARCHAR(255) DEFAULT NULL            COMMENT '头像路径',
    role        TINYINT      NOT NULL DEFAULT 0      COMMENT '角色：0普通用户 1管理员',
    status      TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：1正常 0禁用',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_username (username)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = '用户表';

-- ---------------------------------------------------------------------
-- 2. 物品分类表
-- ---------------------------------------------------------------------
CREATE TABLE categories (
    id      INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '分类ID',
    name    VARCHAR(50)  NOT NULL                COMMENT '分类名称',
    icon    VARCHAR(20)  DEFAULT NULL            COMMENT '图标字符',
    sort_no INT          NOT NULL DEFAULT 0      COMMENT '排序号',
    status  TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：1启用 0停用',
    PRIMARY KEY (id),
    UNIQUE KEY uk_name (name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = '物品分类表';

-- ---------------------------------------------------------------------
-- 3. 失物/招领信息表
--    type   1 = 寻物启事（丢了东西）  2 = 失物招领（捡到东西）
--    status 0 = 待审核  1 = 已发布  2 = 已驳回  3 = 已找回  4 = 已下架
-- ---------------------------------------------------------------------
CREATE TABLE items (
    id            INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '信息ID',
    user_id       INT UNSIGNED NOT NULL                COMMENT '发布人ID',
    category_id   INT UNSIGNED NOT NULL                COMMENT '分类ID',
    type          TINYINT      NOT NULL DEFAULT 1      COMMENT '1寻物启事 2失物招领',
    title         VARCHAR(100) NOT NULL                COMMENT '标题',
    content       TEXT                                 COMMENT '详细描述',
    place         VARCHAR(120) DEFAULT NULL            COMMENT '丢失/拾获地点',
    happen_time   DATETIME     DEFAULT NULL            COMMENT '丢失/拾获时间',
    contact_name  VARCHAR(50)  DEFAULT NULL            COMMENT '联系人',
    contact_phone VARCHAR(30)  DEFAULT NULL            COMMENT '联系方式',
    image         VARCHAR(255) DEFAULT NULL            COMMENT '物品图片',
    status        TINYINT      NOT NULL DEFAULT 0      COMMENT '状态',
    audit_remark  VARCHAR(255) DEFAULT NULL            COMMENT '审核意见',
    view_count    INT          NOT NULL DEFAULT 0      COMMENT '浏览人次',
    create_time   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
    update_time   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_status (status),
    KEY idx_type (type),
    KEY idx_category (category_id),
    KEY idx_user (user_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = '失物招领信息表';

-- ---------------------------------------------------------------------
-- 4. 留言表
-- ---------------------------------------------------------------------
CREATE TABLE messages (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '留言ID',
    item_id     INT UNSIGNED NOT NULL                COMMENT '信息ID',
    user_id     INT UNSIGNED NOT NULL                COMMENT '留言人ID',
    content     VARCHAR(500) NOT NULL                COMMENT '留言内容',
    status      TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：1正常 0已删除',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '留言时间',
    PRIMARY KEY (id),
    KEY idx_item (item_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = '留言表';

-- =====================================================================
--  初始化数据
-- =====================================================================

-- 账号：admin / admin123      演示用户：zhangsan / 123456、lisi / 123456
INSERT INTO users (username, password, real_name, school_no, phone, email, role, status) VALUES
('admin',    '0192023A7BBD73250516F069DF18B500', '系统管理员', 'T0001', '13800000000', 'admin@campus.edu.cn', 1, 1),
('zhangsan', 'E10ADC3949BA59ABBE56E057F20F883E', '张三',       '20230101', '13811110001', 'zhangsan@campus.edu.cn', 0, 1),
('lisi',     'E10ADC3949BA59ABBE56E057F20F883E', '李四',       '20230102', '13811110002', 'lisi@campus.edu.cn', 0, 1);

INSERT INTO categories (name, icon, sort_no, status) VALUES
('证件卡片', '🪪', 1, 1),
('电子产品', '📱', 2, 1),
('钥匙雨伞', '🔑', 3, 1),
('书籍文具', '📚', 4, 1),
('衣物配饰', '🧥', 5, 1),
('运动器材', '⚽', 6, 1),
('其他物品', '🎒', 7, 1);

INSERT INTO items (user_id, category_id, type, title, content, place, happen_time, contact_name, contact_phone, status, audit_remark, view_count, create_time) VALUES
(2, 1, 2, '图书馆三楼捡到一张校园卡',
 '今天下午在图书馆三楼自习区靠窗的桌子上捡到一张校园卡，姓王，学号尾号 0231。请失主看到后联系我，或者直接到图书馆三楼服务台认领，需说明卡面上的姓名和学号。',
 '图书馆三楼自习区', '2026-11-20 16:30:00', '张三', '13811110001', 1, '信息完整，审核通过', 42, '2026-11-20 17:10:00'),

(3, 5, 1, '体育馆丢失一件灰色连帽卫衣',
 '周三傍晚在体育馆羽毛球场活动时，把一件浅灰色连帽卫衣放在了 2 号场地旁边的长椅上，走的时候忘记拿了。卫衣左胸有一个小小的校徽刺绣，口袋里有一支黑色签字笔。有看到的同学麻烦联系我，非常感谢！',
 '体育馆 2 号羽毛球场', '2026-11-19 18:00:00', '李四', '13811110002', 1, '信息完整，审核通过', 27, '2026-11-19 20:15:00'),

(2, 3, 2, '二食堂门口拾到黑色长柄雨伞',
 '中午在二食堂正门口的花坛边拾到一把黑色长柄雨伞，伞柄上挂着一个卡通小挂件。已暂存在二食堂一楼服务台，请失主尽快认领。',
 '二食堂正门', '2026-11-21 12:10:00', '张三', '13811110001', 1, '信息完整，审核通过', 18, '2026-11-21 12:40:00'),

(3, 2, 1, '丢失白色 AirPods（左耳 + 充电盒）',
 '周一上午上完《数据结构》从三教回宿舍的路上，耳机从口袋里掉了。只剩右耳，丢失的是左耳耳机和充电盒，盒子背面贴了一张小猫贴纸。有拾到的同学请联系，愿意给一点小心意表示感谢。',
 '三教到 5 号宿舍楼之间', '2026-11-17 10:00:00', '李四', '13811110002', 1, '信息完整，审核通过', 65, '2026-11-17 11:30:00'),

(2, 7, 2, '操场捡到一串钥匙',
 '傍晚在操场跑道边捡到一串钥匙，一共三把，钥匙扣是一个蓝色的亚克力小方块。已交给操场管理室，请失主带上能证明的物品去认领。',
 '操场跑道东侧', '2026-11-16 17:40:00', '张三', '13811110001', 3, '已找回，感谢配合', 88, '2026-11-16 18:05:00'),

(3, 4, 1, '丢失《Java 应用开发》教材一本',
 '上周五第四节下课后把教材落在了二教 208 教室，回头去找已经不见了。书的扉页写着我的名字和班级，里面夹着几张手写笔记。这本笔记对我很重要，麻烦捡到的同学联系我。',
 '二教 208 教室', '2026-11-14 12:00:00', '李四', '13811110002', 1, '信息完整，审核通过', 33, '2026-11-14 13:20:00'),

(2, 2, 2, '实验楼拾到一枚 U 盘',
 '今天上午在三教实验楼 305 机房收拾机器时，在 18 号机位的主机前面拾到一枚银色 U 盘，容量应该是 32G。里面有学习资料的失主请联系我，请说明里面的文件夹名称，方便确认。',
 '三教实验楼 305 机房', '2026-11-22 09:20:00', '张三', '13811110001', 0, NULL, 0, '2026-11-22 10:00:00'),

(3, 7, 2, '操场看台捡到粉色保温杯',
 '今天早上跑完操，在看台第三排座位下面捡到一个粉色保温杯，杯身上印着一只小兔子。目前放在我宿舍楼下值班室，请失主联系我认领。',
 '操场看台', '2026-11-23 07:20:00', '李四', '13811110002', 0, NULL, 0, '2026-11-23 08:00:00');

INSERT INTO messages (item_id, user_id, content, create_time) VALUES
(1, 3, '你好，这张校园卡好像是我室友的，她学号尾号就是 0231，我让她联系你。', '2026-11-20 18:02:00'),
(1, 2, '好的，让她直接来图书馆三楼服务台认领就行，我下午一般都在。',      '2026-11-20 18:20:00'),
(4, 2, '我昨天在三教一楼公告栏旁边好像看到有人贴了招领，你可以去看看。',  '2026-11-17 15:10:00'),
(5, 3, '钥匙已经取回来了，谢谢！',                                        '2026-11-16 20:00:00');
