package com.example.demo.dto;

import lombok.Builder;
import lombok.Data;

/**
 * 当前登录用户信息。
 */
@Data
@Builder
public class CurrentUserResponse {

    private Long userId;

    private String username;

    private String nickname;
}
