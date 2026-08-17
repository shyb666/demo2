<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户注册</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="/js/common.js"></script>
    <style>
        :root {
            --bg: #fcfaf3;
            --panel: rgba(255, 255, 255, 0.96);
            --line: #d9d3c3;
            --text: #1f2937;
            --muted: #667085;
            --accent: #be123c;
            --accent-deep: #881337;
            --soft: #fff1f2;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            display: grid;
            place-items: center;
            padding: 24px;
            font-family: "Segoe UI Variable", "Microsoft YaHei", sans-serif;
            color: var(--text);
            background:
                radial-gradient(circle at 15% 20%, rgba(190, 18, 60, 0.16), transparent 28%),
                radial-gradient(circle at 85% 80%, rgba(251, 191, 36, 0.16), transparent 24%),
                linear-gradient(135deg, #fffaf5 0%, #fff7ed 100%);
        }

        .panel {
            width: min(640px, 100%);
            padding: 34px;
            border-radius: 28px;
            background: var(--panel);
            border: 1px solid rgba(217, 211, 195, 0.9);
            box-shadow: 0 22px 60px rgba(31, 41, 55, 0.12);
        }

        h1 {
            margin: 0 0 8px;
            font-size: 32px;
        }

        .sub {
            margin: 0 0 26px;
            color: var(--muted);
            line-height: 1.7;
        }

        .grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
        }

        .field {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .field.full {
            grid-column: 1 / -1;
        }

        label {
            font-size: 14px;
            font-weight: 600;
        }

        input {
            width: 100%;
            padding: 13px 14px;
            border: 1px solid var(--line);
            border-radius: 14px;
            font-size: 15px;
            background: #fffdfa;
            outline: none;
        }

        input:focus {
            border-color: var(--accent);
            box-shadow: 0 0 0 4px rgba(190, 18, 60, 0.10);
        }

        .actions {
            display: flex;
            gap: 12px;
            margin-top: 24px;
        }

        .btn {
            border: none;
            border-radius: 14px;
            padding: 13px 18px;
            cursor: pointer;
            font-weight: 700;
            font-size: 15px;
        }

        .btn-primary {
            flex: 1;
            color: #fff;
            background: linear-gradient(135deg, var(--accent) 0%, var(--accent-deep) 100%);
        }

        .btn-ghost {
            background: var(--soft);
            color: var(--accent);
            border: 1px solid #f2b6c4;
        }

        .error {
            min-height: 22px;
            margin-top: 10px;
            color: #b42318;
            font-size: 13px;
        }

        @media (max-width: 680px) {
            .grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
<div class="panel">
    <h1>注册账号</h1>
    <p class="sub">注册成功后返回登录页即可进入系统。后端会使用 BCrypt 对密码进行加密存储，列表页面只展示脱敏手机号。</p>
    <form id="registerForm">
        <div class="grid">
            <div class="field">
                <label for="username">用户名</label>
                <input id="username" type="text" placeholder="例如：admin">
            </div>
            <div class="field">
                <label for="nickname">昵称</label>
                <input id="nickname" type="text" placeholder="请输入昵称">
            </div>
            <div class="field">
                <label for="password">密码</label>
                <input id="password" type="password" placeholder="至少 6 位">
            </div>
            <div class="field">
                <label for="phone">手机号</label>
                <input id="phone" type="text" maxlength="11" placeholder="请输入 11 位手机号">
            </div>
        </div>
        <div class="error" id="errorBox"></div>
        <div class="actions">
            <button class="btn btn-primary" type="submit">提交注册</button>
            <button class="btn btn-ghost" type="button" id="goLogin">返回登录</button>
        </div>
    </form>
</div>

<script>
    $(function () {
        $("#goLogin").on("click", function () {
            window.location.href = "/login";
        });

        $("#registerForm").on("submit", function (event) {
            event.preventDefault();
            $("#errorBox").text("");

            const payload = {
                username: $.trim($("#username").val()),
                nickname: $.trim($("#nickname").val()),
                password: $("#password").val(),
                phone: $.trim($("#phone").val())
            };

            DemoApp.request({
                url: "/api/auth/register",
                method: "POST",
                data: JSON.stringify(payload)
            }).done(function (response) {
                if (response.code !== 200) {
                    $("#errorBox").text(response.message);
                    return;
                }
                DemoApp.showMessage("注册成功，请登录", "success");
                window.setTimeout(function () {
                    window.location.href = "/login";
                }, 500);
            }).fail(function (xhr) {
                const response = xhr.responseJSON || {};
                $("#errorBox").text(response.message || "注册失败，请稍后重试");
            });
        });
    });
</script>
</body>
</html>
