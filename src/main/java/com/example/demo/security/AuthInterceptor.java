package com.example.demo.security;

import com.example.demo.common.ApiResponse;
import com.example.demo.config.JwtProperties;
import com.example.demo.context.LoginUser;
import com.example.demo.context.UserContextHolder;
import com.example.demo.util.CookieUtil;
import com.fasterxml.jackson.databind.ObjectMapper;
import io.jsonwebtoken.Claims;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.apache.commons.lang3.StringUtils;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * 统一鉴权拦截器：
 * 1. 从 Header / Cookie 中提取 JWT；
 * 2. 校验 JWT 签名和 exp；
 * 3. 再去 Redis 判断 token 是否仍然有效；
 * 4. 将当前用户写入 ThreadLocal 供业务层直接读取。
 */
@Component
@RequiredArgsConstructor
public class AuthInterceptor implements HandlerInterceptor {

    private static final List<String> EXACT_WHITE_LIST = List.of(
            "/",
            "/login",
            "/register",
            "/error",
            "/favicon.ico",
            "/api/auth/login",
            "/api/auth/register"
    );

    private static final List<String> PREFIX_WHITE_LIST = List.of(
            "/js/"
    );

    private final JwtTokenProvider jwtTokenProvider;
    private final StringRedisTemplate stringRedisTemplate;
    private final ObjectMapper objectMapper;
    private final JwtProperties jwtProperties;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        String path = request.getRequestURI();
        if (isWhiteListed(path)) {
            return true;
        }

        String token = extractToken(request);
        if (StringUtils.isBlank(token)) {
            handleUnauthorized(request, response, "未登录或登录已过期");
            return false;
        }

        Claims claims;
        try {
            claims = jwtTokenProvider.parseAndValidate(token);
        } catch (IllegalArgumentException exception) {
            handleUnauthorized(request, response, "Token 无效或已过期");
            return false;
        }

        String tokenId = claims.getId();
        String sessionJson = stringRedisTemplate.opsForValue().get(RedisKeys.loginToken(tokenId));
        if (StringUtils.isBlank(sessionJson)) {
            handleUnauthorized(request, response, "登录状态已失效，请重新登录");
            return false;
        }

        LoginUser loginUser = objectMapper.readValue(sessionJson, LoginUser.class);
        loginUser.setTokenId(tokenId);
        UserContextHolder.set(loginUser);
        return true;
    }

    @Override
    public void afterCompletion(HttpServletRequest request, HttpServletResponse response, Object handler, Exception ex) {
        UserContextHolder.clear();
    }

    private boolean isWhiteListed(String path) {
        return EXACT_WHITE_LIST.contains(path) || PREFIX_WHITE_LIST.stream().anyMatch(path::startsWith);
    }

    private String extractToken(HttpServletRequest request) {
        String authorization = request.getHeader("Authorization");
        if (StringUtils.startsWithIgnoreCase(authorization, "Bearer ")) {
            return StringUtils.substringAfter(authorization, "Bearer ").trim();
        }
        return CookieUtil.getCookieValue(request, jwtProperties.getCookieName());
    }

    private void handleUnauthorized(HttpServletRequest request, HttpServletResponse response, String message) throws IOException {
        UserContextHolder.clear();
        if (request.getRequestURI().startsWith("/api/")) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.setCharacterEncoding(StandardCharsets.UTF_8.name());
            response.setContentType(MediaType.APPLICATION_JSON_VALUE);
            response.getWriter().write(objectMapper.writeValueAsString(ApiResponse.fail(HttpServletResponse.SC_UNAUTHORIZED, message)));
            return;
        }
        response.sendRedirect("/login");
    }
}
