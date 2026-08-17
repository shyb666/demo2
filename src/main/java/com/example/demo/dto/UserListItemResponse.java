package com.example.demo.dto;

import java.time.LocalDateTime;
import lombok.Builder;
import lombok.Data;

/**
 * 用户列表项。
 */
@Data
@Builder
public class UserListItemResponse {

    private Long id;

    private String username;

    private String nickname;

    private String phoneMasked;

    private String gender;

    private String genderText;

    private Integer status;

    private String statusText;

    private String remark;

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
