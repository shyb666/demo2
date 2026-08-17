(function (window, $) {
    const TOKEN_KEY = "demo_jwt_token";

    /**
     * 统一保存 JWT，既保留在 localStorage 里给 AJAX Header 使用，
     * 也让后端写入的 HttpOnly Cookie 继续承担页面路由鉴权。
     */
    function saveToken(token) {
        if (token) {
            window.localStorage.setItem(TOKEN_KEY, token);
        }
    }

    function getToken() {
        return window.localStorage.getItem(TOKEN_KEY) || "";
    }

    function clearToken() {
        window.localStorage.removeItem(TOKEN_KEY);
    }

    /**
     * 统一消息提示。
     * 如果页面引入了 DHTMLX，则优先使用它的 message；否则退回原生 alert。
     */
    function showMessage(message, type) {
        if (window.dhx && typeof window.dhx.message === "function") {
            window.dhx.message({text: message, css: type || "info", expire: 2500});
            return;
        }
        window.alert(message);
    }

    /**
     * 封装 jQuery AJAX：
     * 1. 自动带上 Authorization Bearer Token；
     * 2. 默认 JSON 传输；
     * 3. 统一返回 Promise，页面代码可以更聚焦于业务。
     */
    function request(options) {
        const headers = Object.assign({}, options.headers || {});
        const token = getToken();
        if (token) {
            headers.Authorization = "Bearer " + token;
        }

        return $.ajax(Object.assign({
            method: "GET",
            contentType: "application/json; charset=UTF-8",
            dataType: "json",
            headers: headers
        }, options));
    }

    /**
     * 所有接口如果返回 401，说明 JWT 已过期或者 Redis 登录态失效，
     * 此时直接清理前端缓存并跳回登录页。
     */
    $(document).ajaxError(function (event, xhr) {
        if (xhr && xhr.status === 401) {
            clearToken();
            if (window.location.pathname !== "/login") {
                showMessage("登录已过期，请重新登录", "warning");
                window.setTimeout(function () {
                    window.location.href = "/login";
                }, 300);
            }
        }
    });

    window.DemoApp = {
        request: request,
        saveToken: saveToken,
        getToken: getToken,
        clearToken: clearToken,
        showMessage: showMessage
    };
})(window, jQuery);
