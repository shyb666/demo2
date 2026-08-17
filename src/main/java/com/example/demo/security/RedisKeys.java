package com.example.demo.security;

/**
 * Redis Key 统一管理，避免字符串散落在各个类里。
 */
public final class RedisKeys {

    private static final String LOGIN_TOKEN_PREFIX = "demo:user:token:";

    private RedisKeys() {
    }

    public static String loginToken(String tokenId) {
        return LOGIN_TOKEN_PREFIX + tokenId;
    }
}
