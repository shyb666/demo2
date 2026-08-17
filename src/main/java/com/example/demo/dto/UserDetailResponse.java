package com.example.demo.dto;

import java.time.LocalDateTime;
import lombok.Builder;
import lombok.Data;

/**
 * 用户详情，编辑时使用原始手机号，不做脱敏。
 */
@Data
@Builder
public class UserDetailResponse {

    private Long id;

    private String username;

    private String nickname;

    private String phone;

    private String gender;

    private Integer status;

    private String remark;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
