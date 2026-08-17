<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户登录</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="/js/common.js"></script>
    <style>
        :root {
            --bg: #f7f1e7;
            --panel: rgba(255, 252, 247, 0.95);
            --line: #d8c7a4;
            --text: #1d2a35;
            --muted: #6d7883;
            --accent: #0f766e;
            --accent-deep: #115e59;
            --highlight: #d97706;
            --danger: #b91c1c;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: "Segoe UI Variable", "Microsoft YaHei", sans-serif;
            color: var(--text);
            background:
                radial-gradient(circle at top left, rgba(15, 118, 110, 0.18), transparent 32%),
                radial-gradient(circle at bottom right, rgba(217, 119, 6, 0.18), transparent 28%),
                linear-gradient(135deg, #fbf7ef 0%, #eef6f5 100%);
        }

        .login-shell {
            width: min(920px, calc(100vw - 32px));
            display: grid;
            grid-template-columns: 1.1fr 0.9fr;
            background: var(--panel);
            border: 1px solid rgba(216, 199, 164, 0.65);
            border-radius: 28px;
            overflow: hidden;
            box-shadow: 0 22px 60px rgba(29, 42, 53, 0.16);
        }

        .hero {
            padding: 48px;
            background:
                linear-gradient(160deg, rgba(15, 118, 110, 0.96) 0%, rgba(17, 94, 89, 0.92) 52%, rgba(19, 78, 74, 0.96) 100%);
            color: #f7fbfb;
        }

        .hero .tag {
            display: inline-block;
            margin-bottom: 20px;
            padding: 7px 14px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.14);
            font-size: 13px;
            letter-spacing: 0.08em;
        }

        .hero h1 {
            margin: 0 0 18px;
            font-size: 40px;
            line-height: 1.1;
        }

        .hero p {
            margin: 0;
            max-width: 420px;
            line-height: 1.8;
            color: rgba(247, 251, 251, 0.88);
        }

        .panel {
            padding: 44px 36px;
        }

        .panel h2 {
            margin: 0 0 10px;
            font-size: 28px;
        }

        .panel .sub {
            margin: 0 0 28px;
            color: var(--muted);
        }

        .field {
            margin-bottom: 16px;
        }

        .field label {
            display: block;
            margin-bottom: 8px;
            font-size: 14px;
            font-weight: 600;
        }

        .field input {
            width: 100%;
            padding: 13px 14px;
            border: 1px solid var(--line);
            border-radius: 14px;
            font-size: 15px;
            background: #fffdfa;
            outline: none;
            transition: border-color 0.2s ease, box-shadow 0.2s ease;
        }

        .field input:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 4px rgba(15, 118, 110, 0.12);
        }

        .actions {
            display: flex;
            gap: 12px;
            margin-top: 22px;
        }

        .btn {
            border: none;
            border-radius: 14px;
            padding: 13px 18px;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
        }

        .btn-primary {
            flex: 1;
            background: linear-gradient(135deg, var(--accent) 0%, var(--accent-deep) 100%);
            color: #fff;
        }

        .btn-secondary {
            background: #fff7ed;
            color: var(--highlight);
            border: 1px solid #f2d1a1;
        }

        .tip {
            margin-top: 18px;
            color: var(--muted);
            font-size: 13px;
            line-height: 1.7;
        }

        .error {
            min-height: 22px;
            margin-top: 8px;
            color: var(--danger);
            font-size: 13px;
        }

        @media (max-width: 860px) {
            .login-shell {
                grid-template-columns: 1fr;
            }

            .hero {
                padding: 30px 28px;
            }

            .panel {
                padding: 30px 24px;
            }
        }
    </style>
</head>
<body>
<div class="login-shell">
    <section class="hero">
        <div class="tag">PGSQL + REDIS + JWT</div>
        <h1>用户管理 Demo</h1>
        <p>该示例使用 PostgreSQL 负责用户持久化，Redis 管理登录态过期，JWT 完成签名校验，ThreadLocal 在后端请求链路中传递当前用户。</p>
    </section>
    <section class="panel">
        <h2>登录系统</h2>
        <p class="sub">输入注册过的用户名和密码进入用户管理页面。</p>
        <form id="loginForm">
            <div class="field">
                <label for="username">用户名</label>
                <input id="username" name="username" type="text" placeholder="请输入用户名" autocomplete="username">
            </div>
            <div class="field">
                <label for="password">密码</label>
                <input id="password" name="password" type="password" placeholder="请输入密码" autocomplete="current-password">
            </div>
            <div class="error" id="errorBox"></div>
            <div class="actions">
                <button class="btn btn-primary" type="submit">立即登录</button>
                <button class="btn btn-secondary" type="button" id="goRegister">去注册</button>
            </div>
        </form>
        <div class="tip">说明：登录成功后，后端会同时写入 JWT Cookie 和 Redis 登录态，前端则将 Token 保存到 localStorage 用于 AJAX 请求头。</div>
    </section>
</div>

<script>
    $(function () {
        DemoApp.clearToken();

        $("#goRegister").on("click", function () {
            window.location.href = "/register";
        });

        $("#loginForm").on("submit", function (event) {
            event.preventDefault();
            $("#errorBox").text("");

            const payload = {
                username: $.trim($("#username").val()),
                password: $("#password").val()
            };

            DemoApp.request({
                url: "/api/auth/login",
                method: "POST",
                data: JSON.stringify(payload)
            }).done(function (response) {
                if (response.code !== 200) {
                    $("#errorBox").text(response.message);
                    return;
                }
                DemoApp.saveToken(response.data.token);
                window.location.href = "/users";
            }).fail(function (xhr) {
                const response = xhr.responseJSON || {};
                $("#errorBox").text(response.message || "登录失败，请稍后重试");
            });
        });
    });
</script>
</body>
</html>
