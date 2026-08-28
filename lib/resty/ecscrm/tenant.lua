--- EC Open API v2 多租户管理
-- 管理多个 EC 企业（租户）的客户端实例：按配置注册、按名称/类型取用，
-- 客户端懒创建并缓存（字段定义/限流/键映射等缓存随各客户端实例独立）。
--
-- 租户配置形态（示例）:
--   {
--     name = "绿环再生资料-上游",
--     type = "up",                 -- 业务类型标记（如 up/down），可选
--     origin = "ec",               -- 来源标记，可选
--     appkey = "...",              -- EC AppID
--     appsecret = "...",           -- EC AppSecret
--     cid = "8205020",             -- 企业 ID
--     state = "enable",            -- enable 才会创建客户端
--   }
--
-- 用法:
--   local tenant = require "resty.ecscrm.tenant"
--   local mgr = tenant.new({ tenants = conf, defaults = { timeout = 8000 } })
--   local client = mgr:get("绿环再生资料-上游")
--   local ups = mgr:get_by_type("up")
local ecscrm = require "resty.ecscrm"

local _M = {}

local ENABLED = "enable"

--- 创建租户管理器
-- @param opts table|nil
--   tenants: table|function 租户配置数组，或返回数组的加载函数（延迟加载）
--   defaults: table 合并进每个客户端配置的默认项（如 timeout、adapt_fields、field_key_loader...）
--   base_url / timeout 等也可直接放 defaults
function _M.new(opts)
    opts = opts or {}
    local self = setmetatable({
        _opts = opts,
        _tenants = {},     -- name -> tenant 配置
        _clients = {},     -- name -> client 实例
        _type_index = {},  -- type -> { name, ... }
    }, { __index = _M })

    local tenants = opts.tenants
    if type(tenants) == "function" then
        tenants = tenants()
    end
    if type(tenants) == "table" then
        for _, t in ipairs(tenants) do
            self:register(t)
        end
    end
    return self
end

--- 注册/覆盖一个租户（会清掉该租户已创建的客户端缓存）
-- @param tenant table 租户配置
-- @return boolean 是否可用（state=enable 且必填项齐全）
function _M.register(mgr, tenant)
    if type(tenant) ~= "table" or not tenant.name then
        return false
    end
    mgr._tenants[tenant.name] = tenant
    -- 类型索引
    if tenant.type then
        local names = mgr._type_index[tenant.type] or {}
        local exists = false
        for _, n in ipairs(names) do
            if n == tenant.name then exists = true break end
        end
        if not exists then
            names[#names + 1] = tenant.name
        end
        mgr._type_index[tenant.type] = names
    end
    mgr._clients[tenant.name] = nil
    return _M._usable(nil, tenant)
end

local function is_usable(t)
    if type(t) ~= "table" then return false end
    if t.state and t.state ~= ENABLED then return false end
    if t.cid == nil or t.appkey == nil or t.appsecret == nil then
        return false
    end
    return true
end

function _M._usable(mgr, t)
    return is_usable(t)
end

--- 构造租户的客户端配置（defaults 合并 + 字段名映射）
-- @param tenant table
-- @return table ecscrm.new 的配置
function _M.client_config(mgr, tenant)
    local defaults = mgr._opts.defaults or {}
    local cfg = {}
    for k, v in pairs(defaults) do
        cfg[k] = v
    end
    cfg.corp_id = tenant.cid
    cfg.app_id = tenant.appkey
    cfg.app_secret = tenant.appsecret
    cfg.tenant_name = tenant.name
    cfg.tenant_type = tenant.type
    return cfg
end

--- 按名称获取客户端（懒创建并缓存）
-- @param name string 租户名称
-- @return table|nil client
-- @return string|nil err（not_found / disabled / invalid）
function _M.get(mgr, name)
    local t = mgr._tenants[name]
    if not t then
        return nil, "tenant not found: " .. tostring(name)
    end
    local client = mgr._clients[name]
    if client then
        return client
    end
    if not is_usable(t) then
        return nil, "tenant disabled or invalid: " .. tostring(name)
    end
    client = ecscrm.new(mgr:client_config(t))
    mgr._clients[name] = client
    return client
end

--- 按类型获取客户端列表（如 up / down）
-- @param type string
-- @param only_enabled boolean|nil 默认只返回可用租户的客户端
-- @return table 客户端数组（顺序与注册顺序一致）
function _M.get_by_type(mgr, type_name, only_enabled)
    local out = {}
    for _, name in ipairs(mgr._type_index[type_name] or {}) do
        local client, err = mgr:get(name)
        if client then
            out[#out + 1] = client
        elseif not only_enabled then
            out[#out + 1] = nil, err
        end
    end
    return out
end

--- 列出租户元信息（不含密钥）
-- @return table { {name, type, cid, state}, ... }
function _M.list(mgr)
    local out = {}
    for name, t in pairs(mgr._tenants) do
        out[#out + 1] = {
            name = name,
            type = t.type,
            origin = t.origin,
            cid = t.cid,
            state = t.state,
            usable = is_usable(t),
        }
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

return _M
