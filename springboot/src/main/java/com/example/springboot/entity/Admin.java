package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 平台管理员
 */
@Data
public class Admin {

    private Integer id;                 // 主键
    private String username;            // 登录账号
    private String password;            // 密码（BCrypt）
    private String name;                // 姓名

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 创建时间
}
