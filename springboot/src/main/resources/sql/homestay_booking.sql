-- ============================================================
-- 栖居 · 民宿/酒店预订平台  数据库脚本
-- MySQL 8.0  |  utf8mb4  |  InnoDB
-- 12 张表 + 演示数据（admin / host1~host4 / user1~user3，密码均为 123456，BCrypt 加密存储）
-- 日历库存按导入当天动态生成未来 60 天，订单/评价与房源统计字段保持自洽
-- ============================================================
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS homestay_booking DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE homestay_booking;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS booking_guest;
DROP TABLE IF EXISTS review;
DROP TABLE IF EXISTS collect;
DROP TABLE IF EXISTS room_inventory;
DROP TABLE IF EXISTS booking;
DROP TABLE IF EXISTS room_type;
DROP TABLE IF EXISTS homestay;
DROP TABLE IF EXISTS notice;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS `user`;
DROP TABLE IF EXISTS host;
DROP TABLE IF EXISTS admin;
SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- 1. 旅客用户表
-- ------------------------------------------------------------
CREATE TABLE `user` (
  `id`          INT          NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name`        VARCHAR(30)  NOT NULL DEFAULT '' COMMENT '姓名',
  `username`    VARCHAR(30)  NOT NULL COMMENT '登录账号',
  `password`    VARCHAR(100) NOT NULL COMMENT '密码（BCrypt）',
  `avatar`      VARCHAR(255) DEFAULT '' COMMENT '头像',
  `sex`         TINYINT      DEFAULT 0 COMMENT '0女 1男',
  `age`         TINYINT      DEFAULT 20 COMMENT '年龄',
  `phone`       VARCHAR(15)  DEFAULT '' COMMENT '手机号',
  `email`       VARCHAR(50)  DEFAULT '' COMMENT '邮箱',
  `status`      TINYINT      NOT NULL DEFAULT 1 COMMENT '0禁用 1正常',
  `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='旅客用户表';

-- ------------------------------------------------------------
-- 2. 房东（商家）表
-- ------------------------------------------------------------
CREATE TABLE `host` (
  `id`            INT          NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username`      VARCHAR(30)  NOT NULL COMMENT '登录账号',
  `password`      VARCHAR(100) NOT NULL COMMENT '密码（BCrypt）',
  `host_name`     VARCHAR(80)  NOT NULL COMMENT '民宿/商家名称',
  `contact`       VARCHAR(30)  DEFAULT '' COMMENT '联系人',
  `phone`         VARCHAR(15)  DEFAULT '' COMMENT '联系电话',
  `city`          VARCHAR(30)  DEFAULT '' COMMENT '所在城市',
  `address`       VARCHAR(150) DEFAULT '' COMMENT '详细地址',
  `license_no`    VARCHAR(40)  DEFAULT '' COMMENT '营业执照号',
  `description`   VARCHAR(500) DEFAULT '' COMMENT '商家简介',
  `avatar`        VARCHAR(255) DEFAULT '' COMMENT '头像/门头图',
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0待审核 1正常 2禁用 3已驳回',
  `audit_remark`  VARCHAR(255) DEFAULT '' COMMENT '审核意见',
  `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入驻时间',
  `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_host_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='房东（商家）表';

-- ------------------------------------------------------------
-- 3. 平台管理员表
-- ------------------------------------------------------------
CREATE TABLE `admin` (
  `id`          INT          NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username`    VARCHAR(30)  NOT NULL COMMENT '登录账号',
  `password`    VARCHAR(100) NOT NULL COMMENT '密码（BCrypt）',
  `name`        VARCHAR(30)  NOT NULL DEFAULT '管理员' COMMENT '姓名',
  `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_admin_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='平台管理员表';

-- ------------------------------------------------------------
-- 4. 房源分类表
-- ------------------------------------------------------------
CREATE TABLE `category` (
  `id`          INT          NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name`        VARCHAR(30)  NOT NULL COMMENT '分类名称',
  `icon`        VARCHAR(50)  DEFAULT '' COMMENT '图标标识',
  `sort`        INT          NOT NULL DEFAULT 0 COMMENT '排序（升序）',
  `status`      TINYINT      NOT NULL DEFAULT 1 COMMENT '1启用 0停用',
  `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_category_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='房源分类表';

-- ------------------------------------------------------------
-- 5. 房源表
-- ------------------------------------------------------------
CREATE TABLE `homestay` (
  `id`            INT          NOT NULL AUTO_INCREMENT COMMENT '主键',
  `host_id`       INT          NOT NULL COMMENT '所属房东',
  `category_id`   INT          NOT NULL COMMENT '所属分类',
  `name`          VARCHAR(80)  NOT NULL COMMENT '房源名称',
  `subtitle`      VARCHAR(150) DEFAULT '' COMMENT '一句话卖点',
  `cover`         VARCHAR(255) DEFAULT '' COMMENT '封面图',
  `images`        TEXT         COMMENT '详情图，英文逗号分隔',
  `description`   TEXT         COMMENT '房源介绍',
  `city`          VARCHAR(30)  NOT NULL COMMENT '城市',
  `district`      VARCHAR(30)  DEFAULT '' COMMENT '区/县',
  `address`       VARCHAR(150) NOT NULL COMMENT '详细地址',
  `check_in_time` VARCHAR(10)  DEFAULT '14:00' COMMENT '入住时间',
  `check_out_time` VARCHAR(10) DEFAULT '12:00' COMMENT '退房时间',
  `facilities`    VARCHAR(255) DEFAULT '' COMMENT '设施标签，英文逗号分隔',
  `house_rules`   VARCHAR(500) DEFAULT '' COMMENT '入住须知',
  `min_price`     DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT '起价（由房型最低价维护）',
  `score`         DECIMAL(2,1) NOT NULL DEFAULT 5.0 COMMENT '综合评分（冗余，由评价汇总）',
  `review_count`  INT          NOT NULL DEFAULT 0 COMMENT '评价数',
  `booking_count` INT          NOT NULL DEFAULT 0 COMMENT '预订次数',
  `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0待审核 1已上架 2已下架 3已驳回',
  `audit_remark`  VARCHAR(255) DEFAULT '' COMMENT '审核意见',
  `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_homestay_host` (`host_id`),
  KEY `idx_homestay_category` (`category_id`),
  KEY `idx_homestay_city` (`city`),
  KEY `idx_homestay_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='房源表';

-- ------------------------------------------------------------
-- 6. 房型表
-- ------------------------------------------------------------
CREATE TABLE `room_type` (
  `id`          INT          NOT NULL AUTO_INCREMENT COMMENT '主键',
  `homestay_id` INT          NOT NULL COMMENT '所属房源',
  `name`        VARCHAR(50)  NOT NULL COMMENT '房型名称',
  `bed_type`    VARCHAR(30)  DEFAULT '' COMMENT '床型',
  `area`        DECIMAL(5,1) DEFAULT 0 COMMENT '面积（㎡）',
  `max_guests`  INT          NOT NULL DEFAULT 2 COMMENT '可住人数',
  `breakfast`   TINYINT      NOT NULL DEFAULT 0 COMMENT '0不含早 1含早',
  `has_window`  TINYINT      NOT NULL DEFAULT 1 COMMENT '0无窗 1有窗',
  `price`       DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT '基础价/晚',
  `total_rooms` INT          NOT NULL DEFAULT 1 COMMENT '房间总数',
  `status`      TINYINT      NOT NULL DEFAULT 1 COMMENT '1在售 0停售',
  `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_room_type_homestay` (`homestay_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='房型表';

-- ------------------------------------------------------------
-- 7. 房型日历库存表（核心：按天管理库存与价格）
-- ------------------------------------------------------------
CREATE TABLE `room_inventory` (
  `id`           INT          NOT NULL AUTO_INCREMENT COMMENT '主键',
  `room_type_id` INT          NOT NULL COMMENT '房型',
  `date`         DATE         NOT NULL COMMENT '日期',
  `price`        DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT '当日房价',
  `total_rooms`  INT          NOT NULL DEFAULT 0 COMMENT '当日总房间数',
  `booked_rooms` INT          NOT NULL DEFAULT 0 COMMENT '当日已订房间数',
  `status`       TINYINT      NOT NULL DEFAULT 1 COMMENT '1可订 0关闭',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_inventory_room_date` (`room_type_id`, `date`),
  KEY `idx_inventory_date` (`date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='房型日历库存表';

-- ------------------------------------------------------------
-- 8. 收藏表
-- ------------------------------------------------------------
CREATE TABLE `collect` (
  `id`          INT      NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id`     INT      NOT NULL COMMENT '旅客',
  `homestay_id` INT      NOT NULL COMMENT '房源',
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_collect_user_homestay` (`user_id`, `homestay_id`),
  KEY `idx_collect_homestay` (`homestay_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='收藏表';

-- ------------------------------------------------------------
-- 9. 预订单表（含快照字段）
-- ------------------------------------------------------------
CREATE TABLE `booking` (
  `id`             INT          NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_no`       VARCHAR(40)  NOT NULL COMMENT '订单号',
  `user_id`        INT          NOT NULL COMMENT '下单旅客',
  `host_id`        INT          NOT NULL COMMENT '房东',
  `homestay_id`    INT          NOT NULL COMMENT '房源',
  `room_type_id`   INT          NOT NULL COMMENT '房型',
  `homestay_name`  VARCHAR(80)  NOT NULL COMMENT '房源名称快照',
  `room_type_name` VARCHAR(50)  NOT NULL COMMENT '房型名称快照',
  `cover`          VARCHAR(255) DEFAULT '' COMMENT '封面快照',
  `city`           VARCHAR(30)  DEFAULT '' COMMENT '城市快照',
  `check_in_date`  DATE         NOT NULL COMMENT '入住日期',
  `check_out_date` DATE         NOT NULL COMMENT '退房日期',
  `nights`         INT          NOT NULL DEFAULT 1 COMMENT '入住晚数',
  `quantity`       INT          NOT NULL DEFAULT 1 COMMENT '预订间数',
  `guest_count`    INT          NOT NULL DEFAULT 1 COMMENT '入住人数',
  `room_amount`    DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT '房费小计',
  `total_amount`   DECIMAL(10,2) NOT NULL DEFAULT 0 COMMENT '订单总额',
  `contact_name`   VARCHAR(30)  NOT NULL COMMENT '联系人',
  `contact_phone`  VARCHAR(15)  NOT NULL COMMENT '联系电话',
  `remark`         VARCHAR(255) DEFAULT '' COMMENT '备注',
  `status`         TINYINT      NOT NULL DEFAULT 0 COMMENT '0待支付 1待确认 2待入住 3已入住 4已完成 5已取消 6已退款',
  `cancel_reason`  VARCHAR(255) DEFAULT '' COMMENT '取消/拒单原因',
  `pay_time`       DATETIME     DEFAULT NULL COMMENT '支付时间',
  `confirm_time`   DATETIME     DEFAULT NULL COMMENT '房东确认时间',
  `check_in_time`  DATETIME     DEFAULT NULL COMMENT '实际入住时间',
  `finish_time`    DATETIME     DEFAULT NULL COMMENT '完成时间',
  `create_time`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '下单时间',
  `update_time`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_booking_order_no` (`order_no`),
  KEY `idx_booking_user` (`user_id`),
  KEY `idx_booking_host` (`host_id`),
  KEY `idx_booking_homestay` (`homestay_id`),
  KEY `idx_booking_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='预订单表';

-- ------------------------------------------------------------
-- 10. 入住人表
-- ------------------------------------------------------------
CREATE TABLE `booking_guest` (
  `id`         INT         NOT NULL AUTO_INCREMENT COMMENT '主键',
  `booking_id` INT         NOT NULL COMMENT '预订单',
  `name`       VARCHAR(30) NOT NULL COMMENT '入住人姓名',
  `id_card`    VARCHAR(30) DEFAULT '' COMMENT '证件号',
  `phone`      VARCHAR(15) DEFAULT '' COMMENT '手机号',
  PRIMARY KEY (`id`),
  KEY `idx_guest_booking` (`booking_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='入住人表';

-- ------------------------------------------------------------
-- 11. 评价表
-- ------------------------------------------------------------
CREATE TABLE `review` (
  `id`          INT           NOT NULL AUTO_INCREMENT COMMENT '主键',
  `booking_id`  INT           NOT NULL COMMENT '关联订单（一单一评）',
  `user_id`     INT           NOT NULL COMMENT '评价人',
  `homestay_id` INT           NOT NULL COMMENT '房源',
  `host_id`     INT           NOT NULL COMMENT '房东',
  `rating`      TINYINT       NOT NULL DEFAULT 5 COMMENT '评分 1-5',
  `content`     VARCHAR(1000) DEFAULT '' COMMENT '评价内容',
  `images`      VARCHAR(1000) DEFAULT '' COMMENT '评价图片，逗号分隔',
  `reply`       VARCHAR(500)  DEFAULT '' COMMENT '房东回复',
  `reply_time`  DATETIME      DEFAULT NULL COMMENT '回复时间',
  `status`      TINYINT       NOT NULL DEFAULT 1 COMMENT '1显示 0隐藏',
  `create_time` DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '评价时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_review_booking` (`booking_id`),
  KEY `idx_review_homestay` (`homestay_id`),
  KEY `idx_review_host` (`host_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='评价表';

-- ------------------------------------------------------------
-- 12. 平台公告表
-- ------------------------------------------------------------
CREATE TABLE `notice` (
  `id`          INT         NOT NULL AUTO_INCREMENT COMMENT '主键',
  `title`       VARCHAR(80) NOT NULL COMMENT '标题',
  `content`     TEXT        NOT NULL COMMENT '正文',
  `sort`        INT         NOT NULL DEFAULT 0 COMMENT '排序（降序）',
  `status`      TINYINT     NOT NULL DEFAULT 1 COMMENT '1显示 0隐藏',
  `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='平台公告表';

-- ============================================================
-- 演示数据
-- 所有账号（admin / host1~host4 / user1~user3）密码均为 123456
-- BCrypt 哈希：$2a$10$d9eyapd3Y2XSjMnbrio1wexKnlnWW.Qsdv0G39KB3/ornPbdb5qy6
-- ============================================================
SET @pwd = '$2a$10$d9eyapd3Y2XSjMnbrio1wexKnlnWW.Qsdv0G39KB3/ornPbdb5qy6';

-- ------------------------------------------------------------
-- 演示数据
-- 说明：日期均为相对 CURDATE()/NOW() 的动态表达式，任何时间导入
--       都能直接演示下单/库存/评价流程，且各表统计数据自洽
-- ------------------------------------------------------------

-- 管理员
INSERT INTO `admin` (`id`, `username`, `password`, `name`) VALUES
(1, 'admin', @pwd, '平台管理员');

-- 1. 房源分类
INSERT INTO `category` (`id`, `name`, `icon`, `sort`, `status`, `create_time`) VALUES
(1, '精品民宿', 'home', 1, 1, NOW() - INTERVAL 60 DAY),
(2, '度假别墅', 'villa', 2, 1, NOW() - INTERVAL 60 DAY),
(3, '城市公寓', 'apartment', 3, 1, NOW() - INTERVAL 60 DAY),
(4, '古镇客栈', 'inn', 4, 1, NOW() - INTERVAL 60 DAY),
(5, '海景房', 'sea', 5, 1, NOW() - INTERVAL 60 DAY);

-- 2. 房东（host1/host2 正常，host3 待审核，host4 已驳回）
INSERT INTO `host` (`id`, `username`, `password`, `host_name`, `contact`, `phone`, `city`, `address`, `license_no`, `description`, `avatar`, `status`, `audit_remark`, `create_time`) VALUES
(1, 'host1', @pwd, '大理云栖民宿管理有限公司', '周远', '13900001111', '大理', '大理市双廊镇环海东路 88 号', '91532901MA6K0001XA', '专注洱海一线海景民宿运营，旗下房源均为直营。', '/uploads/host/1.jpg', 1, '', NOW() - INTERVAL 55 DAY),
(2, 'host2', @pwd, '栖居城市公寓', '许婧', '13900002222', '成都', '成都市锦江区红星路三段 66 号', '91510100MA6K0002XB', '城市核心区精品公寓，覆盖成都、杭州、上海。', '/uploads/host/2.jpg', 1, '', NOW() - INTERVAL 50 DAY),
(3, 'host3', @pwd, '桂林山水人家', '黄磊', '13900003333', '桂林', '桂林市阳朔县兴坪镇漓江路 9 号', '91450321MA6K0003XC', '漓江边的农家小院，欢迎来体验田园生活。', '/uploads/host/3.jpg', 0, '', NOW() - INTERVAL 3 DAY),
(4, 'host4', @pwd, '苏州枕河小筑', '陆敏', '13900004444', '苏州', '苏州市姑苏区平江路 120 号', '91320508MA6K0004XD', '平江路河畔古宅改造客栈。', '/uploads/host/4.jpg', 3, '营业执照照片与商户名称不一致，请重新上传清晰证件。', NOW() - INTERVAL 6 DAY);

-- 3. 旅客用户
INSERT INTO `user` (`id`, `name`, `username`, `password`, `avatar`, `sex`, `age`, `phone`, `email`, `status`, `create_time`) VALUES
(1, '林晓雨', 'user1', @pwd, '/uploads/user/1.jpg', 0, 24, '13800001111', 'linxiaoyu@example.com', 1, NOW() - INTERVAL 45 DAY),
(2, '陈子昂', 'user2', @pwd, '/uploads/user/2.jpg', 1, 27, '13800002222', 'chenziang@example.com', 1, NOW() - INTERVAL 40 DAY),
(3, '苏念安', 'user3', @pwd, '/uploads/user/3.jpg', 0, 22, '13800003333', 'sunan@example.com', 1, NOW() - INTERVAL 30 DAY);

-- 4. 房源（7 条已上架，1 条已下架，1 条待审核，1 条已驳回）
INSERT INTO `homestay` (`id`, `host_id`, `category_id`, `name`, `subtitle`, `cover`, `images`, `description`, `city`, `district`, `address`, `facilities`, `house_rules`, `min_price`, `score`, `review_count`, `booking_count`, `status`, `audit_remark`, `create_time`) VALUES
(1, 1, 1, '大理洱海云栖海景民宿', '推窗见洱海，躺在床上看日出', '/uploads/homestay/1-cover.jpg', '/uploads/homestay/1-1.jpg,/uploads/homestay/1-2.jpg,/uploads/homestay/1-3.jpg', '位于双廊古镇临海一线，步行 3 分钟到网红打卡点，所有客房正对洱海。', '大理', '大理市', '双廊镇环海东路 88 号', '免费WiFi,免费停车,24小时热水,空调', '入住时间 14:00 后，退房时间 12:00 前；不可携带宠物。', 588.00, 4.5, 2, 3, 1, '', NOW() - INTERVAL 45 DAY),
(2, 1, 2, '三亚海棠湾月光别墅', '独栋泳池别墅，一家人度假首选', '/uploads/homestay/2-cover.jpg', '/uploads/homestay/2-1.jpg,/uploads/homestay/2-2.jpg', '独栋庭院带无边际泳池，步行 5 分钟到海棠湾沙滩。', '三亚', '海棠区', '海棠北路 168 号', '免费WiFi,泳池,免费停车,厨房,24小时热水', '整栋出租，入住需登记所有入住人证件。', 1280.00, 5.0, 1, 2, 1, '', NOW() - INTERVAL 42 DAY),
(3, 1, 4, '丽江古城花间客栈', '纳西院落里的安静古城生活', '/uploads/homestay/3-cover.jpg', '/uploads/homestay/3-1.jpg,/uploads/homestay/3-2.jpg', '坐落在五一街老巷，纳西族传统木结构院落，抬头可见雪山。', '丽江', '古城区', '五一街文治巷 26 号', '免费WiFi,24小时热水,空调,行李寄存', '古城内客栈禁止机动车进入，可提前联系接送行李。', 328.00, 3.0, 1, 2, 1, '', NOW() - INTERVAL 40 DAY),
(4, 2, 3, '成都春熙路云端公寓', '高空城景，楼下就是太古里', '/uploads/homestay/4-cover.jpg', '/uploads/homestay/4-1.jpg,/uploads/homestay/4-2.jpg', '45 层高空公寓，落地窗直面春熙路夜景，地铁 2 号线直达。', '成都', '锦江区', '红星路三段 66 号', '免费WiFi,电梯,空调,洗衣机,厨房', '公寓内禁止吸烟，晚 22:00 后请保持安静。', 268.00, 4.0, 1, 2, 1, '', NOW() - INTERVAL 38 DAY),
(5, 2, 1, '杭州西湖茶语民宿', '龙井茶园旁的慢生活', '/uploads/homestay/5-cover.jpg', '/uploads/homestay/5-1.jpg,/uploads/homestay/5-2.jpg', '民宿位于满觉陇茶园之间，清晨推开窗就是满山茶香。', '杭州', '西湖区', '满觉陇路 12 号', '免费WiFi,早餐,免费停车,空调', '可预约茶艺体验，需提前一天告知。', 498.00, 5.0, 1, 1, 1, '', NOW() - INTERVAL 35 DAY),
(6, 2, 3, '上海外滩轻居公寓', '步行可达外滩与南京路', '/uploads/homestay/6-cover.jpg', '/uploads/homestay/6-1.jpg,/uploads/homestay/6-2.jpg', '公寓坐落于黄浦区核心地段，步行 10 分钟可到外滩观景平台。', '上海', '黄浦区', '福州路 318 号', '免费WiFi,电梯,空调,洗衣机', '入住需刷身份证门禁，访客不可过夜。', 458.00, 5.0, 0, 2, 1, '', NOW() - INTERVAL 32 DAY),
(7, 1, 2, '厦门鼓浪屿海岸别墅', '私人庭院，出门就是沙滩', '/uploads/homestay/7-cover.jpg', '/uploads/homestay/7-1.jpg,/uploads/homestay/7-2.jpg', '别墅紧邻鼓浪屿贝壳沙滩，庭院内设烧烤区与观海露台。', '厦门', '思明区', '鼓浪屿龙头路 8 号', '免费WiFi,烧烤区,露台,空调', '禁止在院内使用明火，宠物需提前报备。', 1980.00, 5.0, 0, 0, 1, '', NOW() - INTERVAL 28 DAY),
(8, 2, 1, '重庆洪崖洞江景民宿', '千厮门大桥夜景尽收眼底', '/uploads/homestay/8-cover.jpg', '/uploads/homestay/8-1.jpg,/uploads/homestay/8-2.jpg', '紧邻洪崖洞景区，阳台正对嘉陵江与千厮门大桥。', '重庆', '渝中区', '沧白路 56 号', '免费WiFi,空调,24小时热水', '房源进行线路检修中，预计两周后重新上架。', 388.00, 5.0, 0, 0, 2, '', NOW() - INTERVAL 26 DAY),
(9, 1, 1, '桂林阳朔山水民宿', '漓江边的田园小院', '/uploads/homestay/9-cover.jpg', '/uploads/homestay/9-1.jpg,/uploads/homestay/9-2.jpg', '小院位于兴坪镇漓江畔，可远眺 20 元人民币背景山。', '桂林', '阳朔县', '兴坪镇漓江路 9 号', '免费WiFi,免费停车,空调', '暂无。', 298.00, 5.0, 0, 0, 0, '', NOW() - INTERVAL 2 DAY),
(10, 2, 4, '苏州平江路古韵客栈', '粉墙黛瓦，枕河而居', '/uploads/homestay/10-cover.jpg', '/uploads/homestay/10-1.jpg,/uploads/homestay/10-2.jpg', '客栈由百年老宅改造，临平江河畔，可听评弹观摇橹船。', '苏州', '姑苏区', '平江路 120 号', '免费WiFi,茶室,空调', '古宅木结构楼梯较陡，老人小孩请小心。', 358.00, 5.0, 0, 0, 3, '营业执照照片与商户名称不一致，请重新上传清晰证件。', NOW() - INTERVAL 6 DAY);

-- 5. 房型
INSERT INTO `room_type` (`id`, `homestay_id`, `name`, `bed_type`, `area`, `max_guests`, `breakfast`, `has_window`, `price`, `total_rooms`, `status`) VALUES
(1, 1, '海景大床房', '1.8m大床', 35.0, 2, 1, 1, 588.00, 3, 1),
(2, 1, '庭院家庭房', '1.5m双床+1.2m单床', 52.0, 4, 1, 1, 888.00, 2, 1),
(3, 2, '海景泳池别墅', '2.0m大床', 220.0, 6, 1, 1, 1680.00, 1, 1),
(4, 2, '泳池大床房', '1.8m大床', 45.0, 2, 1, 1, 1280.00, 2, 1),
(5, 3, '纳西风情双床房', '1.2m双床', 28.0, 2, 0, 1, 328.00, 4, 1),
(6, 3, '观景大床房', '1.8m大床', 32.0, 2, 0, 1, 428.00, 3, 1),
(7, 4, '一居室Loft', '1.5m大床', 40.0, 2, 0, 1, 268.00, 4, 1),
(8, 4, '两居室家庭房', '1.8m大床+1.2m单床', 65.0, 4, 0, 1, 368.00, 3, 1),
(9, 5, '茶园景观大床房', '1.8m大床', 38.0, 2, 1, 1, 498.00, 3, 1),
(10, 6, '城市景观开间', '1.5m大床', 35.0, 2, 0, 1, 458.00, 5, 1),
(11, 7, '海景三居别墅', '2.0m大床×3', 300.0, 8, 1, 1, 1980.00, 1, 1),
(12, 8, '江景大床房', '1.8m大床', 32.0, 2, 0, 1, 388.00, 3, 0),
(13, 9, '山景双床房', '1.2m双床', 26.0, 2, 1, 1, 298.00, 4, 1),
(14, 10, '园林景观房', '1.8m大床', 30.0, 2, 1, 1, 358.00, 2, 1);

-- 6. 日历库存：按导入当天动态生成未来 60 天（含当天），仅生成在售房型
INSERT INTO `room_inventory` (`room_type_id`, `date`, `price`, `total_rooms`, `booked_rooms`, `status`)
WITH RECURSIVE seq (n) AS (
  SELECT 0
  UNION ALL
  SELECT n + 1 FROM seq WHERE n < 59
)
SELECT rt.id, DATE_ADD(CURDATE(), INTERVAL seq.n DAY), rt.price, rt.total_rooms, 0, 1
FROM `room_type` rt CROSS JOIN seq
WHERE rt.status = 1;

-- 周末（周六/周日）房价上浮 20%，演示动态调价
UPDATE `room_inventory`
SET `price` = ROUND(`price` * 1.2, 2)
WHERE DAYOFWEEK(`date`) IN (1, 7) AND `date` > CURDATE();

-- 演示关房：2 天后关闭「海景大床房」当天库存
UPDATE `room_inventory`
SET `status` = 0
WHERE `room_type_id` = 1 AND `date` = DATE_ADD(CURDATE(), INTERVAL 2 DAY);

-- 7. 预订单（覆盖 0~6 全部状态：待支付/待确认/待入住/已入住/已完成/已取消/已退款）
INSERT INTO `booking` (`id`, `order_no`, `user_id`, `host_id`, `homestay_id`, `room_type_id`, `homestay_name`, `room_type_name`, `cover`, `city`, `check_in_date`, `check_out_date`, `nights`, `quantity`, `guest_count`, `room_amount`, `total_amount`, `contact_name`, `contact_phone`, `remark`, `status`, `cancel_reason`, `pay_time`, `confirm_time`, `check_in_time`, `finish_time`, `create_time`) VALUES
(1, 'HB10000000001', 1, 1, 1, 1, '大理洱海云栖海景民宿', '海景大床房', '/uploads/homestay/1-cover.jpg', '大理', CURDATE() - INTERVAL 10 DAY, CURDATE() - INTERVAL 8 DAY, 2, 1, 2, 1176.00, 1176.00, '林晓雨', '13800001111', '', 4, '', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 12 DAY),
(2, 'HB10000000002', 2, 1, 1, 2, '大理洱海云栖海景民宿', '庭院家庭房', '/uploads/homestay/1-cover.jpg', '大理', CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 4 DAY, 2, 1, 4, 1776.00, 1776.00, '陈子昂', '13800002222', '带小孩，需要加床围', 4, '', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 7 DAY),
(3, 'HB10000000003', 3, 1, 1, 1, '大理洱海云栖海景民宿', '海景大床房', '/uploads/homestay/1-cover.jpg', '大理', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 7 DAY, 2, 1, 2, 1176.00, 1176.00, '苏念安', '13800003333', '', 5, '行程变更，取消预订', NULL, NULL, NULL, NULL, NOW() - INTERVAL 1 DAY),
(4, 'HB10000000004', 1, 1, 2, 3, '三亚海棠湾月光别墅', '海景泳池别墅', '/uploads/homestay/2-cover.jpg', '三亚', CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 18 DAY, 2, 1, 6, 3360.00, 3360.00, '林晓雨', '13800001111', '周年纪念，希望简单布置一下', 4, '', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 22 DAY),
(5, 'HB10000000005', 2, 1, 2, 4, '三亚海棠湾月光别墅', '泳池大床房', '/uploads/homestay/2-cover.jpg', '三亚', CURDATE() + INTERVAL 3 DAY, CURDATE() + INTERVAL 5 DAY, 2, 1, 2, 2560.00, 2560.00, '陈子昂', '13800002222', '', 2, '', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 1 DAY, NULL, NULL, NOW() - INTERVAL 2 DAY),
(6, 'HB10000000006', 1, 1, 3, 5, '丽江古城花间客栈', '纳西风情双床房', '/uploads/homestay/3-cover.jpg', '丽江', CURDATE() - INTERVAL 15 DAY, CURDATE() - INTERVAL 13 DAY, 2, 1, 2, 656.00, 656.00, '林晓雨', '13800001111', '', 4, '', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 17 DAY),
(7, 'HB10000000007', 3, 1, 3, 6, '丽江古城花间客栈', '观景大床房', '/uploads/homestay/3-cover.jpg', '丽江', CURDATE() + INTERVAL 7 DAY, CURDATE() + INTERVAL 9 DAY, 2, 1, 2, 856.00, 856.00, '苏念安', '13800003333', '希望安排安静的房间', 1, '', NOW(), NULL, NULL, NULL, NOW()),
(8, 'HB10000000008', 2, 2, 4, 7, '成都春熙路云端公寓', '一居室Loft', '/uploads/homestay/4-cover.jpg', '成都', CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 2 DAY, 2, 1, 2, 536.00, 536.00, '陈子昂', '13800002222', '', 4, '', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 5 DAY),
(9, 'HB10000000009', 3, 2, 4, 8, '成都春熙路云端公寓', '两居室家庭房', '/uploads/homestay/4-cover.jpg', '成都', CURDATE() - INTERVAL 1 DAY, CURDATE() + INTERVAL 1 DAY, 2, 1, 4, 736.00, 736.00, '苏念安', '13800003333', '', 3, '', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 1 DAY, NULL, NOW() - INTERVAL 2 DAY),
(10, 'HB10000000010', 1, 2, 5, 9, '杭州西湖茶语民宿', '茶园景观大床房', '/uploads/homestay/5-cover.jpg', '杭州', CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 6 DAY, 2, 1, 2, 996.00, 996.00, '林晓雨', '13800001111', '', 4, '', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 9 DAY),
(11, 'HB10000000011', 1, 2, 6, 10, '上海外滩轻居公寓', '城市景观开间', '/uploads/homestay/6-cover.jpg', '上海', CURDATE() + INTERVAL 2 DAY, CURDATE() + INTERVAL 4 DAY, 2, 1, 2, 916.00, 916.00, '林晓雨', '13800001111', '临时出差取消', 6, '行程取消，全额退款', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY, NULL, NULL, NOW() - INTERVAL 1 DAY),
(12, 'HB10000000012', 2, 2, 6, 10, '上海外滩轻居公寓', '城市景观开间', '/uploads/homestay/6-cover.jpg', '上海', CURDATE() + INTERVAL 4 DAY, CURDATE() + INTERVAL 6 DAY, 2, 1, 2, 916.00, 916.00, '陈子昂', '13800002222', '', 0, '', NULL, NULL, NULL, NULL, NOW());

-- 按有效订单（待支付~已完成）回填当日已订房数；已取消/已退款释放库存
UPDATE `room_inventory` ri
JOIN `booking` b ON ri.`room_type_id` = b.`room_type_id`
  AND ri.`date` >= b.`check_in_date` AND ri.`date` < b.`check_out_date`
SET ri.`booked_rooms` = LEAST(ri.`booked_rooms` + b.`quantity`, ri.`total_rooms`)
WHERE b.`status` IN (0, 1, 2, 3, 4);

-- 8. 入住人
INSERT INTO `booking_guest` (`id`, `booking_id`, `name`, `id_card`, `phone`) VALUES
(1, 1, '林晓雨', '530102200205121234', '13800001111'),
(2, 2, '陈子昂', '510104199804230019', '13800002222'),
(3, 2, '陈小宝', '510104202101010011', ''),
(4, 4, '林晓雨', '530102200205121234', '13800001111'),
(5, 4, '周明远', '530102200001011234', '13700004444'),
(6, 5, '陈子昂', '510104199804230019', '13800002222'),
(7, 6, '林晓雨', '530102200205121234', '13800001111'),
(8, 7, '苏念安', '440106200307080024', '13800003333'),
(9, 8, '陈子昂', '510104199804230019', '13800002222'),
(10, 9, '苏念安', '440106200307080024', '13800003333'),
(11, 9, '苏建国', '440106197501010017', '13600005555'),
(12, 10, '林晓雨', '530102200205121234', '13800001111'),
(13, 11, '林晓雨', '530102200205121234', '13800001111'),
(14, 12, '陈子昂', '510104199804230019', '13800002222');

-- 9. 评价（仅对应已完成订单，一单一评；评分均值与 homestay.score / review_count 一致）
INSERT INTO `review` (`id`, `booking_id`, `user_id`, `homestay_id`, `host_id`, `rating`, `content`, `images`, `reply`, `reply_time`, `status`, `create_time`) VALUES
(1, 1, 1, 1, 1, 5, '推开窗就是洱海，早上躺在床上看日出太治愈了，房东还送了自己做的鲜花饼。', '/uploads/review/1-1.jpg', '感谢您的入住和认可，期待下次再来看海~', NOW() - INTERVAL 7 DAY, 1, NOW() - INTERVAL 8 DAY),
(2, 2, 2, 1, 1, 4, '房间很干净，家庭房空间够大，就是周末价格略贵。', '', '周末为旺季价格，平时入住会优惠一些，感谢理解！', NOW() - INTERVAL 3 DAY, 1, NOW() - INTERVAL 3 DAY),
(3, 4, 1, 2, 1, 5, '泳池和泳池边的海景早餐都很棒，管家服务贴心，孩子玩得不想走。', '/uploads/review/3-1.jpg,/uploads/review/3-2.jpg', '', NULL, 1, NOW() - INTERVAL 17 DAY),
(4, 6, 1, 3, 1, 3, '位置不错，但隔音一般，夜里有点吵，热水也不够稳定。', '', '非常抱歉给您带来不好的体验，已安排更换热水设备并加装隔音条，欢迎再来检验。', NOW() - INTERVAL 11 DAY, 1, NOW() - INTERVAL 12 DAY),
(5, 8, 2, 4, 2, 4, '楼下就是太古里，出行方便，高楼层视野很好，就是电梯高峰期要等。', '', '感谢反馈，我们已和物业沟通增加了电梯调度班次。', NOW() - INTERVAL 1 DAY, 1, NOW() - INTERVAL 2 DAY),
(6, 10, 1, 5, 2, 5, '窗外就是满山茶园，空气特别好，早餐的龙井茶点是亮点。', '/uploads/review/6-1.jpg', '', NULL, 1, NOW() - INTERVAL 5 DAY);

-- 10. 收藏
INSERT INTO `collect` (`id`, `user_id`, `homestay_id`, `create_time`) VALUES
(1, 1, 1, NOW() - INTERVAL 9 DAY),
(2, 1, 2, NOW() - INTERVAL 18 DAY),
(3, 2, 4, NOW() - INTERVAL 3 DAY),
(4, 3, 1, NOW() - INTERVAL 2 DAY);

-- 11. 平台公告
INSERT INTO `notice` (`id`, `title`, `content`, `sort`, `status`, `create_time`) VALUES
(1, '平台服务升级公告', '为提升预订体验，平台将于本周五凌晨 2:00-4:00 进行系统维护，期间暂停下单服务，请提前安排行程。', 10, 1, NOW() - INTERVAL 5 DAY),
(2, '入住须知提醒', '请各位旅客在入住时携带有效身份证件，配合房源做好入住登记；如需开具发票，请在订单完成后联系房东。', 8, 1, NOW() - INTERVAL 3 DAY),
(3, '房东入驻审核规则更新', '房东入驻需提供清晰完整的营业执照照片，审核结果将在 1-3 个工作日内通知，被驳回后可修改资料重新提交。', 5, 1, NOW() - INTERVAL 1 DAY);
