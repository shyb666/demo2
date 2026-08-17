<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户管理</title>
    <link rel="stylesheet" href="https://cdn.dhtmlx.com/suite/edge/suite.css">
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://cdn.dhtmlx.com/suite/edge/suite.js"></script>
    <script src="/js/common.js"></script>
    <style>
        :root {
            --bg: #f4efe7;
            --panel: rgba(255, 255, 255, 0.94);
            --line: #dbcfc0;
            --text: #1f2937;
            --muted: #6b7280;
            --brand: #0f4c5c;
            --brand-deep: #073b4c;
            --accent: #c08457;
            --success: #0f766e;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            color: var(--text);
            font-family: "Segoe UI Variable", "Microsoft YaHei", sans-serif;
            background:
                radial-gradient(circle at top right, rgba(15, 76, 92, 0.14), transparent 26%),
                radial-gradient(circle at bottom left, rgba(192, 132, 87, 0.18), transparent 24%),
                linear-gradient(160deg, #fbf8f3 0%, #f0f6f6 100%);
        }

        .page {
            width: min(1380px, calc(100vw - 28px));
            margin: 22px auto;
            padding: 22px;
            border-radius: 28px;
            background: rgba(255, 252, 247, 0.82);
            border: 1px solid rgba(219, 207, 192, 0.78);
            box-shadow: 0 20px 58px rgba(31, 41, 55, 0.12);
            backdrop-filter: blur(10px);
        }

        .header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 16px;
            margin-bottom: 22px;
        }

        .title-box h1 {
            margin: 0 0 8px;
            font-size: 34px;
            letter-spacing: 0.02em;
        }

        .title-box p {
            margin: 0;
            color: var(--muted);
            line-height: 1.8;
        }

        .user-meta {
            min-width: 220px;
            padding: 16px 18px;
            border-radius: 18px;
            background: linear-gradient(135deg, rgba(15, 76, 92, 0.92), rgba(7, 59, 76, 0.95));
            color: #f8fafc;
        }

        .user-meta .label {
            font-size: 12px;
            opacity: 0.8;
            letter-spacing: 0.08em;
        }

        .user-meta .name {
            margin-top: 6px;
            font-size: 24px;
            font-weight: 700;
        }

        .toolbar {
            display: grid;
            grid-template-columns: 1fr auto auto auto;
            gap: 12px;
            margin-bottom: 18px;
        }

        .toolbar input {
            width: 100%;
            padding: 13px 14px;
            border-radius: 16px;
            border: 1px solid var(--line);
            background: #fffdfa;
            font-size: 15px;
            outline: none;
        }

        .toolbar button,
        .modal-actions button,
        .inline-btn {
            border: none;
            border-radius: 14px;
            padding: 12px 16px;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
        }

        .btn-search {
            background: #ece7df;
            color: var(--brand);
        }

        .btn-add {
            background: linear-gradient(135deg, var(--success) 0%, #115e59 100%);
            color: #fff;
        }

        .btn-logout {
            background: linear-gradient(135deg, #b45309 0%, #92400e 100%);
            color: #fff;
        }

        .grid-shell {
            padding: 14px;
            border-radius: 22px;
            background: var(--panel);
            border: 1px solid rgba(219, 207, 192, 0.9);
        }

        #grid_container {
            height: 620px;
        }

        .inline-btn {
            padding: 6px 12px;
            border-radius: 999px;
            background: #eff6ff;
            color: #1d4ed8;
            border: 1px solid #bfdbfe;
        }

        .status-pill {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
        }

        .status-enabled {
            background: #dcfce7;
            color: #166534;
        }

        .status-disabled {
            background: #fee2e2;
            color: #991b1b;
        }

        .modal-mask {
            position: fixed;
            inset: 0;
            display: none;
            align-items: center;
            justify-content: center;
            padding: 18px;
            background: rgba(15, 23, 42, 0.36);
            backdrop-filter: blur(4px);
            z-index: 99;
        }

        .modal-mask.show {
            display: flex;
        }

        .modal-panel {
            width: min(760px, 100%);
            background: #fffdf9;
            border-radius: 28px;
            border: 1px solid #e5d8c7;
            box-shadow: 0 28px 66px rgba(15, 23, 42, 0.18);
            overflow: hidden;
        }

        .modal-header {
            padding: 22px 26px 14px;
            background: linear-gradient(135deg, rgba(15, 76, 92, 0.94), rgba(192, 132, 87, 0.84));
            color: #fff;
        }

        .modal-header h2 {
            margin: 0 0 6px;
            font-size: 28px;
        }

        .modal-header p {
            margin: 0;
            opacity: 0.88;
        }

        .modal-body {
            padding: 24px 26px;
        }

        .form-grid {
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

        .field label {
            font-weight: 600;
            font-size: 14px;
        }

        .field input,
        .field select,
        .field textarea {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid var(--line);
            border-radius: 14px;
            font-size: 14px;
            background: #fffdfa;
            outline: none;
        }

        .field textarea {
            min-height: 100px;
            resize: vertical;
        }

        .hint,
        .error {
            font-size: 13px;
        }

        .hint {
            color: var(--muted);
        }

        .error {
            min-height: 20px;
            color: #b42318;
            margin-top: 10px;
        }

        .modal-actions {
            display: flex;
            justify-content: flex-end;
            gap: 12px;
            margin-top: 20px;
        }

        .btn-cancel {
            background: #f3efe7;
            color: #5b6470;
        }

        .btn-submit {
            background: linear-gradient(135deg, var(--brand) 0%, var(--brand-deep) 100%);
            color: #fff;
        }

        @media (max-width: 980px) {
            .toolbar {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 720px) {
            .page {
                width: calc(100vw - 16px);
                margin: 8px auto;
                padding: 16px;
            }

            .header {
                flex-direction: column;
            }

            .toolbar {
                grid-template-columns: 1fr;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            #grid_container {
                height: 500px;
            }
        }
    </style>
</head>
<body>
<div class="page">
    <div class="header">
        <div class="title-box">
            <h1>用户管理模块</h1>
            <p>列表使用 DHTMLX Grid 展示，表单采用新增 / 修改双模式复用；手机号列表脱敏展示，密码仅在后端进行 BCrypt 加密保存。</p>
        </div>
        <div class="user-meta">
            <div class="label">CURRENT USER</div>
            <div class="name" id="currentUserName">-</div>
            <div id="currentUserDesc">正在加载当前登录人...</div>
        </div>
    </div>

    <div class="toolbar">
        <input id="keyword" type="text" placeholder="支持按用户名、昵称、手机号关键字搜索">
        <button class="btn-search" id="btnSearch" type="button">搜索</button>
        <button class="btn-add" id="btnAdd" type="button">新增用户</button>
        <button class="btn-logout" id="btnLogout" type="button">退出登录</button>
    </div>

    <div class="grid-shell">
        <div id="grid_container"></div>
    </div>
</div>

<div class="modal-mask" id="userModal">
    <div class="modal-panel">
        <div class="modal-header">
            <h2 id="modalTitle">新增用户</h2>
            <p id="modalDesc">同一个表单根据模式切换保存逻辑。</p>
        </div>
        <div class="modal-body">
            <form id="userForm">
                <input id="userId" type="hidden">
                <div class="form-grid">
                    <div class="field">
                        <label for="formUsername">用户名</label>
                        <input id="formUsername" type="text" maxlength="50" placeholder="请输入用户名">
                    </div>
                    <div class="field">
                        <label for="formNickname">昵称</label>
                        <input id="formNickname" type="text" maxlength="50" placeholder="请输入昵称">
                    </div>
                    <div class="field">
                        <label for="formPassword">密码</label>
                        <input id="formPassword" type="password" maxlength="32" placeholder="新增必填，修改留空则不变">
                    </div>
                    <div class="field">
                        <label for="formPhone">手机号</label>
                        <input id="formPhone" type="text" maxlength="11" placeholder="请输入 11 位手机号">
                    </div>
                    <div class="field">
                        <label for="formGender">性别</label>
                        <select id="formGender">
                            <option value="UNKNOWN">未知</option>
                            <option value="MALE">男</option>
                            <option value="FEMALE">女</option>
                        </select>
                    </div>
                    <div class="field">
                        <label for="formStatus">状态</label>
                        <select id="formStatus">
                            <option value="1">启用</option>
                            <option value="0">停用</option>
                        </select>
                    </div>
                    <div class="field full">
                        <label for="formRemark">备注</label>
                        <textarea id="formRemark" maxlength="255" placeholder="请输入备注"></textarea>
                    </div>
                </div>
                <div class="hint" id="passwordHint">新增模式下密码必填；修改模式下留空表示不修改密码。</div>
                <div class="error" id="formError"></div>
                <div class="modal-actions">
                    <button class="btn-cancel" id="btnCancel" type="button">取消</button>
                    <button class="btn-submit" id="btnSubmit" type="submit">保存</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    let grid;
    let currentMode = "add";

    /**
     * 将后端状态值渲染成更直观的色块，列表可读性会更高。
     */
    function renderStatusCell(item) {
        const clazz = item.status === 1 ? "status-pill status-enabled" : "status-pill status-disabled";
        return "<span class=\"" + clazz + "\">" + item.statusText + "</span>";
    }

    function renderActionCell(item) {
        return "<button class=\"inline-btn js-edit\" data-id=\"" + item.id + "\">编辑</button>";
    }

    /**
     * 初始化 DHTMLX Grid。
     * 这里只把它用于复杂列表渲染，表单部分则使用原生 HTML，减少调试成本。
     */
    function initGrid() {
        grid = new dhx.Grid("grid_container", {
            columns: [
                {id: "id", width: 80, header: [{text: "ID"}], align: "center"},
                {id: "username", width: 140, header: [{text: "用户名"}]},
                {id: "nickname", width: 140, header: [{text: "昵称"}]},
                {id: "phoneMasked", width: 150, header: [{text: "手机号(脱敏)"}]},
                {id: "genderText", width: 90, header: [{text: "性别"}], align: "center"},
                {id: "statusHtml", width: 110, header: [{text: "状态"}], align: "center", htmlEnable: true},
                {id: "remark", fillspace: true, minWidth: 220, header: [{text: "备注"}]},
                {id: "createdAt", width: 180, header: [{text: "创建时间"}]},
                {id: "updatedAt", width: 180, header: [{text: "更新时间"}]},
                {id: "actionHtml", width: 120, header: [{text: "操作"}], align: "center", htmlEnable: true}
            ],
            autoWidth: true,
            selection: "row",
            data: []
        });
    }

    function loadCurrentUser() {
        DemoApp.request({
            url: "/api/auth/me"
        }).done(function (response) {
            if (response.code !== 200) {
                return;
            }
            $("#currentUserName").text(response.data.nickname || response.data.username);
            $("#currentUserDesc").text("账号：" + response.data.username + " / ID：" + response.data.userId);
        });
    }

    /**
     * 重新加载用户列表，并在前端补充操作列和样式列。
     */
    function loadUsers() {
        DemoApp.request({
            url: "/api/users",
            data: {
                keyword: $.trim($("#keyword").val())
            }
        }).done(function (response) {
            if (response.code !== 200) {
                DemoApp.showMessage(response.message || "加载失败", "error");
                return;
            }

            const rows = (response.data || []).map(function (item) {
                return Object.assign({}, item, {
                    statusHtml: renderStatusCell(item),
                    actionHtml: renderActionCell(item)
                });
            });

            grid.data.removeAll();
            grid.data.parse(rows);
        }).fail(function (xhr) {
            const response = xhr.responseJSON || {};
            DemoApp.showMessage(response.message || "加载用户列表失败", "error");
        });
    }

    function resetForm() {
        $("#userId").val("");
        $("#formUsername").val("");
        $("#formNickname").val("");
        $("#formPassword").val("");
        $("#formPhone").val("");
        $("#formGender").val("UNKNOWN");
        $("#formStatus").val("1");
        $("#formRemark").val("");
        $("#formError").text("");
    }

    function showModal() {
        $("#userModal").addClass("show");
    }

    function hideModal() {
        $("#userModal").removeClass("show");
    }

    /**
     * 新增模式：清空表单并要求填写密码。
     */
    function openAddModal() {
        currentMode = "add";
        resetForm();
        $("#modalTitle").text("新增用户");
        $("#modalDesc").text("请填写完整的用户信息并设置初始密码。");
        $("#passwordHint").text("新增模式下密码必填；修改模式下留空表示不修改密码。");
        showModal();
    }

    /**
     * 修改模式：回填现有数据，密码不回显，留空即保持不变。
     */
    function openEditModal(id) {
        currentMode = "edit";
        resetForm();
        DemoApp.request({
            url: "/api/users/" + id
        }).done(function (response) {
            if (response.code !== 200) {
                DemoApp.showMessage(response.message || "获取用户详情失败", "error");
                return;
            }
            const item = response.data;
            $("#userId").val(item.id);
            $("#formUsername").val(item.username);
            $("#formNickname").val(item.nickname);
            $("#formPhone").val(item.phone);
            $("#formGender").val(item.gender || "UNKNOWN");
            $("#formStatus").val(String(item.status == null ? 1 : item.status));
            $("#formRemark").val(item.remark || "");
            $("#modalTitle").text("修改用户");
            $("#modalDesc").text("共用表单已切换到修改模式，支持调整基础信息和重置密码。");
            $("#passwordHint").text("如果本次不需要修改密码，请保持密码框为空。");
            showModal();
        }).fail(function (xhr) {
            const response = xhr.responseJSON || {};
            DemoApp.showMessage(response.message || "获取用户详情失败", "error");
        });
    }

    function validateForm() {
        const data = collectFormData();
        if (!data.username) {
            return "用户名不能为空";
        }
        if (!data.nickname) {
            return "昵称不能为空";
        }
        if (currentMode === "add" && !data.password) {
            return "新增用户时密码不能为空";
        }
        if (data.password && data.password.length < 6) {
            return "密码长度至少 6 位";
        }
        if (!/^1\d{10}$/.test(data.phone)) {
            return "请输入正确的 11 位手机号";
        }
        return "";
    }

    function collectFormData() {
        return {
            username: $.trim($("#formUsername").val()),
            nickname: $.trim($("#formNickname").val()),
            password: $("#formPassword").val(),
            phone: $.trim($("#formPhone").val()),
            gender: $("#formGender").val(),
            status: Number($("#formStatus").val()),
            remark: $.trim($("#formRemark").val())
        };
    }

    function submitForm() {
        const error = validateForm();
        if (error) {
            $("#formError").text(error);
            return;
        }

        $("#formError").text("");
        const payload = collectFormData();
        const id = $("#userId").val();
        const method = currentMode === "add" ? "POST" : "PUT";
        const url = currentMode === "add" ? "/api/users" : "/api/users/" + id;

        DemoApp.request({
            url: url,
            method: method,
            data: JSON.stringify(payload)
        }).done(function (response) {
            if (response.code !== 200) {
                $("#formError").text(response.message || "保存失败");
                return;
            }
            DemoApp.showMessage(currentMode === "add" ? "新增成功" : "修改成功", "success");
            hideModal();
            loadUsers();
        }).fail(function (xhr) {
            const response = xhr.responseJSON || {};
            $("#formError").text(response.message || "保存失败，请稍后重试");
        });
    }

    function logout() {
        DemoApp.request({
            url: "/api/auth/logout",
            method: "POST",
            data: "{}"
        }).always(function () {
            DemoApp.clearToken();
            window.location.href = "/login";
        });
    }

    $(function () {
        initGrid();
        loadCurrentUser();
        loadUsers();

        $("#btnSearch").on("click", loadUsers);
        $("#keyword").on("keydown", function (event) {
            if (event.key === "Enter") {
                loadUsers();
            }
        });
        $("#btnAdd").on("click", openAddModal);
        $("#btnCancel").on("click", hideModal);
        $("#btnLogout").on("click", logout);
        $("#userForm").on("submit", function (event) {
            event.preventDefault();
            submitForm();
        });

        /**
         * 操作按钮渲染在 DHTMLX Grid 单元格内部，因此通过事件代理处理点击。
         */
        $(document).on("click", ".js-edit", function () {
            openEditModal($(this).data("id"));
        });

        $("#userModal").on("click", function (event) {
            if (event.target.id === "userModal") {
                hideModal();
            }
        });
    });
</script>
</body>
</html>
