package com.example.springboot.entity;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 房源分类
 */
@Data
public class Category {

    private Integer id;                 // 主键
    private String name;                // 分类名称
    private String icon;                // 图标标识
    private Integer sort;               // 排序（升序）
    private Integer status;             // 1启用 0停用

    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime createTime;   // 创建时间
}
