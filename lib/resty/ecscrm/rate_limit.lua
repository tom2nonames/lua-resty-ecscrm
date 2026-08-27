--- EC Open API v2 客户端限流守卫
-- 官方限流: 单企业 1 分钟 300 次；单接口每天 50000 次；单企业每天 200000 次；
--          3 秒内相同参数请求会被拒绝(1013)。
-- 参考文档: https://open.workec.com/newdoc/doc/1hzd6vTRQ
-- 使用 nginx lua_shared_dict（默认名 ecscrm_limits），可通过 client.config.limit_dict 注入。
local util = require "resty.ecscrm.util"

local _M = {}

_M.DICT_NAME = "ecscrm_limits"

--- 阈值
_M.LIMITS = {
    corp_1m    = 300,    -- 单企业 1 分钟
    corp_1d    = 200000, -- 单企业 1 天
    path_1d    = 50000,  -- 单接口 1 天
}

local WINDOW_1M = 60
local WINDOW_1D = 86400
local DUP_WINDOW = 3

local function dict_for(client)
    if client.config.limit_dict then
        return client.config.limit_dict
    end
    if ngx and ngx.shared then
        return ngx.shared[_M.DICT_NAME]
    end
    return nil
end

--- 滑动窗口计数（固定桶 + incr/add，返回当前窗口计数）
-- @param d table shared dict（须实现 add/incr/get）
-- @param key string
-- @param ttl number 窗口时长（秒）
-- @return number 当前窗口内的计数
local function window_incr(d, key, ttl, now)
    local bucket = math.floor(now / 1000 / ttl)
    local k = key .. ":" .. bucket
    local added = d:add(k, 1, ttl + 2)
    if added then
        return 1
    end
    local n, err = d:incr(k, 1)
    if not n then
        -- 计数可能刚过期，重新初始化
        d:add(k, 1, ttl + 2)
        return 1
    end
    return n
end

--- 请求前检查：命中任一限流则返回 false + 限流错误
-- @param client table
-- @param path string 接口路径（如 /v2/customer/queryList）
-- @param params table|nil 请求参数（用于 3 秒重复去重）
-- @return boolean ok
-- @return table|nil err EcError（rate_limited=true）
function _M.check(client, path, params)
    if not client.config.rate_limit then
        return true
    end
    local d = dict_for(client)
    if not d then
        return true -- 无 shared dict（如纯 Lua 环境）时守卫禁用
    end

    local now = util.now_ms(client)
    local corp = tostring(client.config.corp_id)
    local limits = _M.LIMITS

    local n1m = window_incr(d, "m:" .. corp, WINDOW_1M, now)
    if n1m > limits.corp_1m then
        return nil, require("resty.ecscrm.errors").new_error(1012,
            "local rate limit: corp 1-minute quota exceeded (" .. n1m .. ")", nil,
            nil, { local_limited = true })
    end

    local n1d = window_incr(d, "d:" .. corp, WINDOW_1D, now)
    if n1d > limits.corp_1d then
        return nil, require("resty.ecscrm.errors").new_error(1010,
            "local rate limit: corp daily quota exceeded (" .. n1d .. ")", nil,
            nil, { local_limited = true })
    end

    local npath = window_incr(d, "p:" .. corp .. ":" .. path, WINDOW_1D, now)
    if npath > limits.path_1d then
        return nil, require("resty.ecscrm.errors").new_error(1011,
            "local rate limit: endpoint daily quota exceeded (" .. npath .. ")", nil,
            nil, { local_limited = true })
    end

    -- 3 秒内相同参数去重（对应官方 1013）
    if params ~= nil then
        local body = util.encode(params) or ""
        local dup_key = "dup:" .. corp .. ":" .. path .. ":" .. body
        if d:get(dup_key) then
            return nil, require("resty.ecscrm.errors").new_error(1013,
                "local rate limit: duplicate request within 3s", nil,
                nil, { local_limited = true })
        end
        d:add(dup_key, 1, DUP_WINDOW)
    end

    return true
end

return _M
