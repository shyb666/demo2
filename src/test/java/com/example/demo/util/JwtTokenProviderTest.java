package com.example.demo.util;

import com.example.demo.config.JwtProperties;
import com.example.demo.context.LoginUser;
import com.example.demo.security.JwtTokenProvider;
import io.jsonwebtoken.Claims;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.Test;

class JwtTokenProviderTest {

    @Test
    void shouldCreateAndParseToken() {
        JwtProperties jwtProperties = new JwtProperties();
        jwtProperties.setSecret("change-this-demo-secret-change-this-demo-secret");
        jwtProperties.setExpireSeconds(3600L);
        jwtProperties.setCookieName("DEMO_TOKEN");

        JwtTokenProvider provider = new JwtTokenProvider(jwtProperties);
        provider.init();

        LoginUser loginUser = LoginUser.builder()
                .userId(1L)
                .username("admin")
                .nickname("管理员")
                .build();

        String token = provider.createToken(loginUser, "token-001");
        Claims claims = provider.parseAndValidate(token);

        Assertions.assertEquals("token-001", claims.getId());
        Assertions.assertEquals("admin", claims.getSubject());
        Assertions.assertEquals(1, claims.get("userId", Integer.class));
        Assertions.assertEquals("管理员", claims.get("nickname", String.class));
    }
}
