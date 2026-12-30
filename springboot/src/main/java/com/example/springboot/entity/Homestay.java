package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.Transient;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 房源
 */
@Data
public class Homestay {

    private Integer id;                 // 主键
    private Integer hostId;             // 所属房东
    private Integer categoryId;         // 所属分类
    private String name;                // 房源名称
    private String subtitle;            // 一句话卖点
    private String cover;               // 封面图
    private String images;              // 详情图，英文逗号分隔
    private String description;         // 房源介绍
    private String city;                // 城市
    private String district;            // 区/县
    private String address;             // 详细地址
    private String checkInTime;         // 入住时间
    private String checkOutTime;        // 退房时间
    private String facilities;          // 设施标签，英文逗号分隔
    private String houseRules;          // 入住须知
    private BigDecimal minPrice;        // 起价（由房型最低价维护）
    private BigDecimal score;           // 综合评分（冗余，由评价汇总）
    private Integer reviewCount;        // 评价数
    private Integer bookingCount;       // 预订次数
    private Integer status;             // 0待审核 1已上架 2已下架 3已驳回
    private String auditRemark;         // 审核意见

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 创建时间

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime updateTime;   // 更新时间

    @Transient
    private String hostName;            // 所属房东名称（非表字段，联表展示用）

    @Transient
    private String categoryName;        // 所属分类名称（非表字段，联表展示用）
}
