package com.example.demo.service;

import com.example.demo.dto.UserDetailResponse;
import com.example.demo.dto.UserListItemResponse;
import com.example.demo.dto.UserSaveRequest;
import java.util.List;

/**
 * 用户管理服务。
 */
public interface UserService {

    List<UserListItemResponse> listUsers(String keyword);

    UserDetailResponse getUserDetail(Long id);

    void createUser(UserSaveRequest request);

    void updateUser(Long id, UserSaveRequest request);
}
