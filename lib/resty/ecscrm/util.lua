--- 通用工具
local cjson = require "cjson.safe"

local _M = {}

--- 当前毫秒时间戳（可用 client.config.now_fn 注入以便测试）
-- @param client table|nil
-- @return number
function _M.now_ms(client)
    if client and client.config and client.config.now_fn then
        return client.config.now_fn()
    end
    if ngx and ngx.now then
        return math.floor(ngx.now() * 1000)
    end
    return os.time() * 1000
end

--- JSON 编码（失败返回 nil + err）
function _M.encode(t)
    return cjson.encode(t)
end

--- JSON 解码（失败返回 nil + err）
function _M.decode(s)
    return cjson.decode(s)
end

--- 简单深拷贝（仅支持 table 与标量，无循环引用）
function _M.deepcopy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do
        out[k] = _M.deepcopy(v)
    end
    return out
end

--- URL 编码
function _M.escape_uri(s)
    if ngx and ngx.escape_uri then
        return ngx.escape_uri(s)
    end
    return (tostring(s):gsub("([^%w%-%._~])", function(c)
        return string.format("%%%02X", string.byte(c))
    end))
end

--- 构造 GET 查询串（跳过 nil 值）
-- @param params table|nil
-- @return string
function _M.build_query(params)
    if not params then return "" end
    local parts = {}
    for k, v in pairs(params) do
        if v ~= nil then
            if type(v) == "table" then
                v = cjson.encode(v)
            end
            parts[#parts + 1] = _M.escape_uri(tostring(k)) .. "=" .. _M.escape_uri(tostring(v))
        end
    end
    table.sort(parts)
    return table.concat(parts, "&")
end

--- 判断表是否为空
function _M.is_empty(t)
    return not t or next(t) == nil
end

return _M
