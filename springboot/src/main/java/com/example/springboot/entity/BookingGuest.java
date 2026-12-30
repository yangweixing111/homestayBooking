package com.example.springboot.entity;

import lombok.Data;

/**
 * 入住人
 */
@Data
public class BookingGuest {

    private Integer id;                 // 主键
    private Integer bookingId;          // 预订单
    private String name;                // 入住人姓名
    private String idCard;              // 证件号
    private String phone;               // 手机号
}
