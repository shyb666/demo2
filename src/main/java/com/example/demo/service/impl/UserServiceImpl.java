package com.example.demo.service.impl;

import com.example.demo.context.LoginUser;
import com.example.demo.context.UserContextHolder;
import com.example.demo.dto.UserDetailResponse;
import com.example.demo.dto.UserListItemResponse;
import com.example.demo.dto.UserSaveRequest;
import com.example.demo.entity.User;
import com.example.demo.exception.BusinessException;
import com.example.demo.mapper.UserMapper;
import com.example.demo.service.UserService;
import com.example.demo.util.PhoneMaskUtil;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;
import lombok.RequiredArgsConstructor;
import org.apache.commons.lang3.StringUtils;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

/**
 * 用户管理实现。
 */
@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;

    @Override
    public List<UserListItemResponse> listUsers(String keyword) {
        return userMapper.selectByKeyword(StringUtils.trimToNull(keyword))
                .stream()
                .map(this::buildListItem)
                .toList();
    }

    @Override
    public UserDetailResponse getUserDetail(Long id) {
        User user = getExistingUser(id);
        return UserDetailResponse.builder()
                .id(user.getId())
                .username(user.getUsername())
                .nickname(user.getNickname())
                .phone(user.getPhone())
                .gender(defaultGender(user.getGender()))
                .status(defaultStatus(user.getStatus()))
                .remark(user.getRemark())
                .createdAt(user.getCreatedAt())
                .updatedAt(user.getUpdatedAt())
                .build();
    }

    @Override
    public void createUser(UserSaveRequest request) {
        if (StringUtils.isBlank(request.getPassword())) {
            throw new BusinessException("新增用户时密码不能为空");
        }
        if (userMapper.selectByUsername(request.getUsername().trim()) != null) {
            throw new BusinessException("用户名已存在");
        }

        LoginUser operator = UserContextHolder.getRequired();
        User user = new User();
        user.setUsername(request.getUsername().trim());
        user.setNickname(request.getNickname().trim());
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setPhone(request.getPhone().trim());
        user.setGender(defaultGender(request.getGender()));
        user.setStatus(defaultStatus(request.getStatus()));
        user.setRemark(StringUtils.trimToNull(request.getRemark()));
        user.setCreatedBy(operator.getUsername());
        user.setUpdatedBy(operator.getUsername());
        user.setCreatedAt(LocalDateTime.now());
        user.setUpdatedAt(LocalDateTime.now());
        userMapper.insert(user);
    }

    @Override
    public void updateUser(Long id, UserSaveRequest request) {
        User existedUser = getExistingUser(id);

        if (!StringUtils.equals(existedUser.getUsername(), request.getUsername().trim())) {
            User duplicateUser = userMapper.selectByUsername(request.getUsername().trim());
            if (duplicateUser != null && !Objects.equals(duplicateUser.getId(), id)) {
                throw new BusinessException("用户名已存在");
            }
            existedUser.setUsername(request.getUsername().trim());
        }

        existedUser.setNickname(request.getNickname().trim());
        existedUser.setPhone(request.getPhone().trim());
        existedUser.setGender(defaultGender(request.getGender()));
        existedUser.setStatus(defaultStatus(request.getStatus()));
        existedUser.setRemark(StringUtils.trimToNull(request.getRemark()));

        if (StringUtils.isNotBlank(request.getPassword())) {
            existedUser.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        }

        LoginUser operator = UserContextHolder.getRequired();
        existedUser.setUpdatedBy(operator.getUsername());
        existedUser.setUpdatedAt(LocalDateTime.now());
        userMapper.update(existedUser);
    }

    private User getExistingUser(Long id) {
        User user = userMapper.selectById(id);
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        return user;
    }

    private UserListItemResponse buildListItem(User user) {
        String gender = defaultGender(user.getGender());
        Integer status = defaultStatus(user.getStatus());
        return UserListItemResponse.builder()
                .id(user.getId())
                .username(user.getUsername())
                .nickname(user.getNickname())
                .phoneMasked(PhoneMaskUtil.mask(user.getPhone()))
                .gender(gender)
                .genderText(resolveGenderText(gender))
                .status(status)
                .statusText(resolveStatusText(status))
                .remark(user.getRemark())
                .createdAt(user.getCreatedAt())
                .updatedAt(user.getUpdatedAt())
                .build();
    }

    private String defaultGender(String gender) {
        if (StringUtils.isBlank(gender)) {
            return "UNKNOWN";
        }
        return gender.trim().toUpperCase();
    }

    private Integer defaultStatus(Integer status) {
        return status == null ? 1 : status;
    }

    private String resolveGenderText(String gender) {
        return switch (gender) {
            case "MALE" -> "男";
            case "FEMALE" -> "女";
            default -> "未知";
        };
    }

    private String resolveStatusText(Integer status) {
        return status != null && status == 1 ? "启用" : "停用";
    }
}
