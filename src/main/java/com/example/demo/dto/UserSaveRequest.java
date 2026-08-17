package com.example.demo.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 新增 / 修改用户共用表单。
 * 新增时 password 必填；修改时 password 为空代表不修改原密码。
 */
@Data
public class UserSaveRequest {

    @NotBlank(message = "用户名不能为空")
    @Size(max = 50, message = "用户名长度不能超过50")
    private String username;

    @NotBlank(message = "昵称不能为空")
    @Size(max = 50, message = "昵称长度不能超过50")
    private String nickname;

    private String password;

    @NotBlank(message = "手机号不能为空")
    @Pattern(regexp = "^1\\d{10}$", message = "手机号格式不正确")
    private String phone;

    @Size(max = 16, message = "性别值长度不能超过16")
    private String gender;

    private Integer status;

    @Size(max = 255, message = "备注长度不能超过255")
    private String remark;
}
