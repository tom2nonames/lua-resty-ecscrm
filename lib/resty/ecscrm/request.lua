--- EC Open API v2 统一请求层
-- 职责：签名/认证头、AES 加密、客户端限流守卫、重试、HTTP 发送、响应解析
local cjson = require "cjson.safe"
local sign = require "resty.ecscrm.sign"
local crypto = require "resty.ecscrm.crypto"
local response = require "resty.ecscrm.response"
local errors = require "resty.ecscrm.errors"
local rate_limit = require "resty.ecscrm.rate_limit"
local util = require "resty.ecscrm.util"

local _M = {}

local DEFAULT_BASE_URL = "https://open.workec.com"
local DEFAULT_TIMEOUT = 10000       -- 毫秒
local DEFAULT_MAX_RETRIES = 2       -- 指数退避重试次数（不含首次）
local BACKOFF_BASE = 0.1            -- 秒

--- 构造请求头
local function build_headers(client, timestamp_ms, opts)
    local cfg = client.config
    local headers = {
        ["Content-Type"] = opts.content_type or "application/json",
        ["X-Ec-Cid"] = tostring(cfg.corp_id),
        ["X-Ec-TimeStamp"] = tostring(timestamp_ms),
    }
    local mode = cfg.auth_mode or "sign"
    if mode == "sign" or mode == "token_sign" then
        local secret = cfg.app_secret
        if mode == "token_sign" then
            secret = cfg.token
        end
        headers["X-Ec-Sign"] = sign.sign(cfg.app_id, secret, timestamp_ms)
    else -- "token": 直接 Token 认证
        headers["X-Ec-Third-Token"] = cfg.token
    end
    if opts.aes then
        headers["X-Ec-Encryption-Type"] = "AES"
    end
    if opts.headers then
        for k, v in pairs(opts.headers) do
            headers[k] = v
        end
    end
    return headers
end

--- 构造请求体
-- @return body string|nil
-- @return content_type string
local function build_body(client, params, opts)
    if opts.raw_body then
        return opts.raw_body, opts.content_type or "application/json"
    end
    local body = cjson.encode(params or {})
    if opts.aes then
        body = crypto.encrypt_b64(client.config.aes_key, body)
    end
    return body, "application/json"
end

--- 通过 cosocket HTTP 客户端发送
-- 支持注入 client.httpc（形如 resty.http 的模块或工厂），便于测试
local function do_http(client, method, uri, headers, body, timeout)
    local httpc_mod = client.httpc
        or (client.config and client.config.httpc)
        or require "resty.http"
    local conn
    if type(httpc_mod) == "function" then
        conn = httpc_mod()
    else
        conn = httpc_mod.new()
    end
    if not conn then
        return nil, nil, errors.new_error(-10, "failed to create http client", nil,
            errors.ERR_TYPE.NETWORK)
    end

    if conn.set_timeouts then
        local ok = conn:set_timeouts(timeout, timeout, timeout)
        if not ok then
            conn:set_timeout(timeout)
        end
    elseif conn.set_timeout then
        conn:set_timeout(timeout)
    end

    local opts = {
        method = method,
        headers = headers,
    }
    if body then
        opts.body = body
    end

    local res, err = conn:request_uri(uri, opts)

    if res and conn.set_keepalive then
        conn:set_keepalive()
    end

    if not res then
        return nil, nil, errors.new_error(-11, "http request failed: " .. tostring(err),
            nil, errors.ERR_TYPE.NETWORK)
    end
    return res, res.status, nil
end

--- 是否应重试
local function should_retry(err, attempt, opts)
    if not err then return false end
    if attempt >= opts.max_retries then return false end
    if err.retryable then return true end
    -- 签名过期：重签重发（请求层自动处理，重新生成时间戳与签名）
    if err.code == 1008 then return true end
    return false
end

local function sleep(seconds)
    if ngx and ngx.sleep then
        local ok = pcall(ngx.sleep, seconds)
        if ok then return end
    end
    -- 非 nginx 环境（测试）简单忙等
    local start = os.clock()
    while os.clock() - start < seconds do end
end

--- 统一请求入口
-- @param client table 客户端实例
-- @param method string "POST" | "GET" 等
-- @param path string 接口路径（如 /v2/customer/queryList）
-- @param params table|nil 请求参数（JSON body 或 GET query）
-- @param opts table|nil
--   retry: boolean|nil 是否允许重试（默认：GET/读接口 true，写接口 false）
--   timeout: number|nil 超时毫秒
--   aes: boolean|nil 启用 AES 加密传输（需配置 aes_key）
--   headers: table|nil 附加请求头
--   raw_body: string|nil 直接指定 body（文件上传等）
--   content_type: string|nil 覆盖 Content-Type
--   raw: boolean|nil 返回完整响应表 {status, headers, body}
-- @return any|nil data
-- @return table|nil err EcError
function _M.request(client, method, path, params, opts)
    opts = opts or {}
    local cfg = client.config
    local timeout = opts.timeout or cfg.timeout or DEFAULT_TIMEOUT
    local method = string.upper(method or "POST")

    -- 客户端限流守卫（本地拦截，减少打到线上的限流风险）
    local guard_ok, guard_err = rate_limit.check(client, path, params)
    if not guard_ok then
        return nil, guard_err
    end

    -- 重试策略：写接口默认不重试，读接口默认重试；opts.retry 显式覆盖
    local max_retries
    if opts.retry ~= nil then
        max_retries = opts.retry and (cfg.max_retries or DEFAULT_MAX_RETRIES) or 0
    else
        local is_read = (method == "GET")
        max_retries = (cfg.retry_reads ~= false and is_read) and (cfg.max_retries or DEFAULT_MAX_RETRIES) or 0
    end

    local base = cfg.base_url or DEFAULT_BASE_URL
    local uri = base .. path
    local query
    if method == "GET" then
        query = util.build_query(params)
        if query ~= "" then
            uri = uri .. "?" .. query
        end
    end

    local last_err
    local sign_retried = false
    local attempt = 0
    while true do
        local timestamp_ms = util.now_ms(client)
        local headers = build_headers(client, timestamp_ms, opts)
        local body, content_type = build_body(client, params, opts)
        headers["Content-Type"] = content_type

        local res, http_status, http_err = do_http(client, method, uri, headers, body, timeout)

        local data, err
        if http_err then
            err = http_err
        else
            data, err = response.parse(http_status, res.body)
        end

        if err and opts.raw then
            return res, err
        end

        if err == nil then
            if opts.raw then
                return res, nil
            end
            return data, nil
        end

        last_err = err
        -- 签名过期：无论是否开启通用重试，都免费重签重发一次
        local will_retry
        if err.code == 1008 and not sign_retried then
            sign_retried = true
            will_retry = true
        else
            will_retry = should_retry(err, attempt, { max_retries = max_retries })
        end
        if not will_retry then
            break
        end
        sleep(BACKOFF_BASE * (2 ^ attempt))
        attempt = attempt + 1
    end

    return nil, last_err
end

return _M
