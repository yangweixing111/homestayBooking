package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 房东（商家）
 */
@Data
public class Host {

    private Integer id;                 // 主键
    private String username;            // 登录账号
    private String password;            // 密码（BCrypt）
    private String hostName;            // 民宿/商家名称
    private String contact;             // 联系人
    private String phone;               // 联系电话
    private String city;                // 所在城市
    private String address;             // 详细地址
    private String licenseNo;           // 营业执照号
    private String description;         // 商家简介
    private String avatar;              // 头像/门头图
    private Integer status;             // 0待审核 1正常 2禁用 3已驳回
    private String auditRemark;         // 审核意见

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 入驻时间

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime updateTime;   // 更新时间
}
