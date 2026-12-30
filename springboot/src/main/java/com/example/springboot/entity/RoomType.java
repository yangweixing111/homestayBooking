package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.Transient;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 房型
 */
@Data
public class RoomType {

    private Integer id;                 // 主键
    private Integer homestayId;         // 所属房源
    private String name;                // 房型名称
    private String bedType;             // 床型
    private BigDecimal area;            // 面积（㎡）
    private Integer maxGuests;          // 可住人数
    private Integer breakfast;          // 0不含早 1含早
    private Integer hasWindow;          // 0无窗 1有窗
    private BigDecimal price;           // 基础价/晚
    private Integer totalRooms;         // 房间总数
    private Integer status;             // 1在售 0停售

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 创建时间

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime updateTime;   // 更新时间

    @Transient
    private String homestayName;        // 所属房源名称（非表字段，联表展示用）
}
