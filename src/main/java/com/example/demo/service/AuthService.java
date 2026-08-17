package com.example.demo.service;

import com.example.demo.dto.CurrentUserResponse;
import com.example.demo.dto.LoginRequest;
import com.example.demo.dto.LoginResponse;
import com.example.demo.dto.RegisterRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * 认证服务。
 */
public interface AuthService {

    void register(RegisterRequest request);

    LoginResponse login(LoginRequest request, HttpServletResponse response);

    void logout(HttpServletResponse response);

    CurrentUserResponse currentUser();
}
