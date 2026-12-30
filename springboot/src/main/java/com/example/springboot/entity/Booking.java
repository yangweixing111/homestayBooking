package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.Transient;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/**
 * 预订单（含快照字段）
 */
@Data
public class Booking {

    private Integer id;                 // 主键
    private String orderNo;             // 订单号
    private Integer userId;             // 下单旅客
    private Integer hostId;             // 房东
    private Integer homestayId;         // 房源
    private Integer roomTypeId;         // 房型
    private String homestayName;        // 房源名称快照
    private String roomTypeName;        // 房型名称快照
    private String cover;               // 封面快照
    private String city;                // 城市快照

    @JsonFormat(pattern = "yyyy-MM-dd")
    private LocalDate checkInDate;      // 入住日期

    @JsonFormat(pattern = "yyyy-MM-dd")
    private LocalDate checkOutDate;     // 退房日期

    private Integer nights;             // 入住晚数
    private Integer quantity;           // 预订间数
    private Integer guestCount;         // 入住人数
    private BigDecimal roomAmount;      // 房费小计
    private BigDecimal totalAmount;     // 订单总额
    private String contactName;         // 联系人
    private String contactPhone;        // 联系电话
    private String remark;              // 备注
    private Integer status;             // 0待支付 1待确认 2待入住 3已入住 4已完成 5已取消 6已退款
    private String cancelReason;        // 取消/拒单原因

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime payTime;      // 支付时间

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime confirmTime;  // 房东确认时间

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime checkInTime;  // 实际入住时间

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime finishTime;   // 完成时间

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 下单时间

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime updateTime;   // 更新时间

    @Transient
    private List<BookingGuest> guests;  // 入住人列表（非表字段，订单详情用）
}
