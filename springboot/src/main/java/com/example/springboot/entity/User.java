package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 旅客用户
 */
@Data
public class User {

    private Integer id;                 // 主键
    private String name;                // 姓名
    private String username;            // 登录账号
    private String password;            // 密码（BCrypt）
    private String avatar;              // 头像
    private Integer sex;                // 0女 1男
    private Integer age;                // 年龄
    private String phone;               // 手机号
    private String email;               // 邮箱
    private Integer status;             // 0禁用 1正常

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 注册时间

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime updateTime;   // 更新时间
}
