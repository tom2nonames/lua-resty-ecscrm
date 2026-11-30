--- EC Open API v2 响应解析
-- 统一响应包: {"code":200,"msg":"成功","data":{...}}
local cjson = require "cjson.safe"
local errors = require "resty.ecscrm.errors"

local _M = {}

--- 解析 HTTP 响应
-- @param http_status number|nil HTTP 状态码（nil 表示网络层失败）
-- @param body string|nil 响应体
-- @return any|nil data（code==200 时的业务数据）
-- @return table|nil err EcError
function _M.parse(http_status, body)
    if not http_status then
        return nil, errors.new_error(-1, "network error: no http response", nil,
            errors.ERR_TYPE.NETWORK)
    end
    if not body or body == "" then
        return nil, errors.new_error(-2, "empty response body", http_status,
            errors.ERR_TYPE.PROTOCOL)
    end

    local decoded, err = cjson.decode(body)
    if not decoded or type(decoded) ~= "table" then
        local snippet = tostring(body):gsub("%s+", " ")
        if #snippet > 200 then snippet = snippet:sub(1, 200) .. "..." end
        return nil, errors.new_error(-3, "invalid json body: " .. snippet,
            http_status, errors.ERR_TYPE.PROTOCOL)
    end

    local code = decoded.code
    if type(code) ~= "number" then
        -- 少数接口使用 errCode/errMsg 包裹（如 /v2/customer/delcrms）
        code = decoded.errCode
    end
    if type(code) ~= "number" then
        return nil, errors.new_error(-4, "missing numeric code in response body",
            http_status, errors.ERR_TYPE.PROTOCOL)
    end
    if code == 200 then
        return decoded.data, nil
    end
    return nil, errors.new_error(code, decoded.msg or decoded.errMsg, http_status)
end

return _M
