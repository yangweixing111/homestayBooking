package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 平台公告
 */
@Data
public class Notice {

    private Integer id;                 // 主键
    private String title;               // 标题
    private String content;             // 正文
    private Integer sort;               // 排序（降序）
    private Integer status;             // 1显示 0隐藏

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 发布时间
}
