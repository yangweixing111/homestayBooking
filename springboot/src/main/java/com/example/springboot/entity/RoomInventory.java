package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * 房型日历库存（按天管理库存与价格）
 */
@Data
public class RoomInventory {

    private Integer id;                 // 主键
    private Integer roomTypeId;         // 房型

    @JsonFormat(pattern = "yyyy-MM-dd")
    private LocalDate date;             // 日期

    private BigDecimal price;           // 当日房价
    private Integer totalRooms;         // 当日总房间数
    private Integer bookedRooms;        // 当日已订房间数
    private Integer status;             // 1可订 0关闭
}
