package com.example.demo.entity;

import java.time.LocalDateTime;
import lombok.Data;

/**
 * 用户实体。
 */
@Data
public class User {

    private Long id;

    private String username;

    private String nickname;

    private String passwordHash;

    private String phone;

    private String gender;

    private Integer status;

    private String remark;

    private String createdBy;

    private String updatedBy;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
