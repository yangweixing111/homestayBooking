package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.Transient;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 收藏
 */
@Data
public class Collect {

    private Integer id;                 // 主键
    private Integer userId;             // 旅客
    private Integer homestayId;         // 房源

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 收藏时间

    @Transient
    private String homestayName;        // 房源名称（非表字段，联表展示用）

    @Transient
    private String cover;               // 房源封面（非表字段，联表展示用）

    @Transient
    private String city;                // 房源城市（非表字段，联表展示用）

    @Transient
    private BigDecimal minPrice;        // 房源起价（非表字段，联表展示用）
}
