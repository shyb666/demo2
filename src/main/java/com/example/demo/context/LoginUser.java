package com.example.demo.context;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 当前登录用户的轻量级上下文对象。
 * 该对象会在 JWT 校验通过后写入 ThreadLocal，供 service 层读取。
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class LoginUser {

    private Long userId;

    private String username;

    private String nickname;

    private String tokenId;
}
