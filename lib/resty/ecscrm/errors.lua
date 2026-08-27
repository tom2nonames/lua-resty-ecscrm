--- EC Open API v2 错误模型与错误码表
-- 参考文档: https://open.workec.com/newdoc/doc/1iqT8Bqqm（业务响应码说明）
--          https://open.workec.com/newdoc/doc/1hzd6vTRQ（接口限流）
local _M = {}

--- 错误类型
_M.ERR_TYPE = {
    OK         = "ok",          -- 成功
    AUTH       = "auth",        -- 认证/签名类（1002~1008、1003）
    RATE_LIMIT = "rate_limit",  -- 限流类（1010~1013、HTTP 429）
    PARAM      = "param",       -- 参数类（1009、10002~10008）
    BUSINESS   = "business",    -- 业务类（其余业务码）
    NETWORK    = "network",     -- 网络层（连接失败/超时）
    PROTOCOL   = "protocol",    -- 协议层（非 JSON、空响应）
}

--- 认证类错误码
_M.AUTH_CODES = {
    [1002] = true, -- 未开通 API
    [1003] = true, -- 请求 IP 不合法
    [1004] = true, -- 权限认证失败
    [1005] = true, -- 请核查企业 ID
    [1006] = true, -- 签名错误
    [1007] = true, -- 企业套餐已过期
    [1008] = true, -- 签名已过期
}

--- 限流类错误码（另含 HTTP 429）
_M.RATE_LIMIT_CODES = {
    [1010] = true, -- 一天访问总次数超限
    [1011] = true, -- 该接口一天访问次数超限
    [1012] = true, -- 1 分钟超过 300 次
    [1013] = true, -- 3 秒内重复请求参数相同 / 接口权限未开通（文档两处含义不同，保守按限流处理）
}

--- 参数类错误码
_M.PARAM_CODES = {
    [1009]  = true, -- 编码格式错误
    [10002] = true, -- ${异常消息}
    [10003] = true, -- ${异常消息}请求参数格式错误
    [10004] = true, -- ${异常消息}请求参数值无效
    [10005] = true, -- ${异常消息}必填参数为空
    [10006] = true, -- ${异常消息}超出批量操作上限
    [10007] = true, -- ${异常消息}请求参数重复
    [10008] = true, -- ${异常消息}公海客户无操作权限
}

--- 可安全重试的业务码（系统繁忙 / 分钟限流）
_M.RETRYABLE_CODES = {
    [1001] = true, -- 系统繁忙，请稍候重试
    [1012] = true, -- 1 分钟超过 300 次，限制一分钟
}

--- 可重试的 HTTP 状态码
_M.RETRYABLE_HTTP = {
    [429] = true,
    [500] = true,
    [502] = true,
    [503] = true,
    [504] = true,
}

--- 常规业务码消息（文档提取）
_M.CODE_MSG = {
    [200]  = "请求处理成功",
    [500]  = "系统错误",
    [501]  = "请求处理超时",
    [1000] = "请求协议错误！",
    [1001] = "系统繁忙，请稍候重试",
    [1002] = "未开通API",
    [1003] = "请求IP不合法，请核对企业管理IP白名单是否存在该IP",
    [1004] = "权限认证失败",
    [1005] = "请核查企业ID",
    [1006] = "签名错误",
    [1007] = "企业套餐已过期",
    [1008] = "签名已过期",
    [1009] = "编码格式错误",
    [1010] = "一天访问总次数超限",
    [1011] = "该接口一天访问次数超限",
    [1012] = "1分钟超过300次，限制一分钟",
    [1013] = "3s内重复请求参数相同",
}

--- 构造错误对象
-- @param code number|string 业务码（负值为本地错误）
-- @param msg string 错误消息
-- @param http_status number|nil HTTP 状态码
-- @param err_type string|nil 错误类型（nil 时自动分类）
-- @param extra table|nil 附加信息（如 path/method）
-- @return table EcError
function _M.new_error(code, msg, http_status, err_type, extra)
    local self = {
        code = code,
        msg = msg or _M.CODE_MSG[code] or "unknown error",
        http_status = http_status,
        retryable = false,
        rate_limited = false,
        err_type = err_type or _M.classify(code, http_status),
    }
    if _M.RETRYABLE_CODES[code] or (http_status and _M.RETRYABLE_HTTP[http_status]) then
        self.retryable = true
    end
    if http_status == 429 or _M.RATE_LIMIT_CODES[code] then
        self.rate_limited = true
    end
    if extra then
        for k, v in pairs(extra) do self[k] = v end
    end
    return self
end

--- 分类错误类型
-- @param code number|string 业务码或本地错误码
-- @param http_status number|nil
-- @return string ERR_TYPE 之一
function _M.classify(code, http_status)
    if code == 200 then
        return _M.ERR_TYPE.OK
    end
    if http_status == 429 or _M.RATE_LIMIT_CODES[code] then
        return _M.ERR_TYPE.RATE_LIMIT
    end
    if _M.AUTH_CODES[code] then
        return _M.ERR_TYPE.AUTH
    end
    if _M.PARAM_CODES[code] then
        return _M.ERR_TYPE.PARAM
    end
    return _M.ERR_TYPE.BUSINESS
end

return _M
