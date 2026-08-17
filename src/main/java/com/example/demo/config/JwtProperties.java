package com.example.demo.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * JWT 相关配置。
 */
@Data
@Component
@ConfigurationProperties(prefix = "demo.jwt")
public class JwtProperties {

    /**
     * 用于签名 JWT 的密钥，长度至少需要满足 HMAC-SHA 的安全要求。
     */
    private String secret;

    /**
     * Token 过期时间，单位秒。
     */
    private long expireSeconds;

    /**
     * 浏览器端保存 token 的 Cookie 名称。
     */
    private String cookieName;
}
