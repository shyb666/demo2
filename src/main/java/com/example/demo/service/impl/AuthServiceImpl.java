package com.example.demo.service.impl;

import com.example.demo.config.JwtProperties;
import com.example.demo.context.LoginUser;
import com.example.demo.context.UserContextHolder;
import com.example.demo.dto.CurrentUserResponse;
import com.example.demo.dto.LoginRequest;
import com.example.demo.dto.LoginResponse;
import com.example.demo.dto.RegisterRequest;
import com.example.demo.entity.User;
import com.example.demo.exception.BusinessException;
import com.example.demo.mapper.UserMapper;
import com.example.demo.security.JwtTokenProvider;
import com.example.demo.security.RedisKeys;
import com.example.demo.service.AuthService;
import com.example.demo.util.CookieUtil;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletResponse;
import java.time.LocalDateTime;
import java.util.UUID;
import java.util.concurrent.TimeUnit;
import lombok.RequiredArgsConstructor;
import org.apache.commons.lang3.StringUtils;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

/**
 * 登录 / 注册 / 登出实现。
 */
@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;
    private final StringRedisTemplate stringRedisTemplate;
    private final ObjectMapper objectMapper;
    private final JwtProperties jwtProperties;
    private final JwtTokenProvider jwtTokenProvider;

    @Override
    public void register(RegisterRequest request) {
        String username = request.getUsername().trim();
        User existedUser = userMapper.selectByUsername(username);
        if (existedUser != null) {
            throw new BusinessException("用户名已存在");
        }

        User user = new User();
        user.setUsername(username);
        user.setNickname(request.getNickname().trim());
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setPhone(request.getPhone().trim());
        user.setGender("UNKNOWN");
        user.setStatus(1);
        user.setRemark("系统注册用户");
        user.setCreatedBy("system");
        user.setUpdatedBy("system");
        user.setCreatedAt(LocalDateTime.now());
        user.setUpdatedAt(LocalDateTime.now());
        userMapper.insert(user);
    }

    @Override
    public LoginResponse login(LoginRequest request, HttpServletResponse response) {
        User user = userMapper.selectByUsername(request.getUsername().trim());
        if (user == null) {
            throw new BusinessException(401, "用户名或密码错误");
        }
        if (user.getStatus() != null && user.getStatus() == 0) {
            throw new BusinessException(403, "当前账号已被停用");
        }
        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new BusinessException(401, "用户名或密码错误");
        }

        LoginUser loginUser = LoginUser.builder()
                .userId(user.getId())
                .username(user.getUsername())
                .nickname(user.getNickname())
                .build();
        String tokenId = UUID.randomUUID().toString();
        String token = jwtTokenProvider.createToken(loginUser, tokenId);
        loginUser.setTokenId(tokenId);

        try {
            stringRedisTemplate.opsForValue().set(
                    RedisKeys.loginToken(tokenId),
                    objectMapper.writeValueAsString(loginUser),
                    jwtProperties.getExpireSeconds(),
                    TimeUnit.SECONDS
            );
        } catch (JsonProcessingException exception) {
            throw new BusinessException(500, "登录态缓存失败");
        }

        CookieUtil.writeCookie(response, jwtProperties.getCookieName(), token, (int) jwtProperties.getExpireSeconds());

        return LoginResponse.builder()
                .token(token)
                .expireSeconds(jwtProperties.getExpireSeconds())
                .username(user.getUsername())
                .nickname(user.getNickname())
                .build();
    }

    @Override
    public void logout(HttpServletResponse response) {
        LoginUser loginUser = UserContextHolder.getRequired();
        if (StringUtils.isNotBlank(loginUser.getTokenId())) {
            stringRedisTemplate.delete(RedisKeys.loginToken(loginUser.getTokenId()));
        }
        CookieUtil.clearCookie(response, jwtProperties.getCookieName());
    }

    @Override
    public CurrentUserResponse currentUser() {
        LoginUser loginUser = UserContextHolder.getRequired();
        return CurrentUserResponse.builder()
                .userId(loginUser.getUserId())
                .username(loginUser.getUsername())
                .nickname(loginUser.getNickname())
                .build();
    }
}
