package com.example.demo.context;

/**
 * 使用 ThreadLocal 保存当前请求用户。
 * 每次请求结束后必须显式清理，避免线程复用造成脏数据串请求。
 */
public final class UserContextHolder {

    private static final ThreadLocal<LoginUser> HOLDER = new ThreadLocal<>();

    private UserContextHolder() {
    }

    public static void set(LoginUser loginUser) {
        HOLDER.set(loginUser);
    }

    public static LoginUser get() {
        return HOLDER.get();
    }

    public static LoginUser getRequired() {
        LoginUser loginUser = HOLDER.get();
        if (loginUser == null) {
            throw new IllegalStateException("当前请求未绑定登录用户");
        }
        return loginUser;
    }

    public static void clear() {
        HOLDER.remove();
    }
}
