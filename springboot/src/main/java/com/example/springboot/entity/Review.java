package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.Transient;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 评价
 */
@Data
public class Review {

    private Integer id;                 // 主键
    private Integer bookingId;          // 关联订单（一单一评）
    private Integer userId;             // 评价人
    private Integer homestayId;         // 房源
    private Integer hostId;             // 房东
    private Integer rating;             // 评分 1-5
    private String content;             // 评价内容
    private String images;              // 评价图片，逗号分隔
    private String reply;               // 房东回复

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime replyTime;    // 回复时间

    private Integer status;             // 1显示 0隐藏

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 评价时间

    @Transient
    private String userName;            // 评价人姓名（非表字段，联表展示用）

    @Transient
    private String userAvatar;          // 评价人头像（非表字段，联表展示用）

    @Transient
    private String homestayName;        // 房源名称（非表字段，联表展示用）
}
