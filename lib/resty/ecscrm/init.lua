--- lua-resty-ecscrm 主入口
-- EC（亿客 CRM）Open API v2 的 OpenResty 调用库
-- 用法:
--   local ecscrm = require "resty.ecscrm"
--   local client = ecscrm.new({ corp_id = ..., app_id = ..., app_secret = ... })
--   local data, err = client:request("POST", "/v2/customer/queryList", {...})
--   local ok, err = client.customer.add_customer({...})
local request = require "resty.ecscrm.request"

local _M = {
    _VERSION = "0.5.0",
    _NAME = "lua-resty-ecscrm",
    _DESCRIPTION = "EC Open API v2 client for OpenResty",
}

--- 业务域模块（存在则装载；后续里程碑逐个补齐）
-- 注意: 配置域挂载在 client.cfg 下（client.config 保留给客户端设置）
local DOMAIN_MODULES = {
    customer = "resty.ecscrm.customer",
    contact  = "resty.ecscrm.contact",
    track    = "resty.ecscrm.track",
    task     = "resty.ecscrm.task",
    push     = "resty.ecscrm.push",
    callback = "resty.ecscrm.callback",
    cfg      = "resty.ecscrm.config",
    org      = "resty.ecscrm.org",
    stat     = "resty.ecscrm.stat",
    tag      = "resty.ecscrm.tag",
    lead     = "resty.ecscrm.lead",
    ai       = "resty.ecscrm.ai",
    order    = "resty.ecscrm.order",
    wecom    = "resty.ecscrm.wecom",
    todo     = "resty.ecscrm.todo",
    task_rule = "resty.ecscrm.task_rule",
}

--- 校验配置
-- @param config table
local function validate_config(config)
    assert(type(config) == "table", "config must be a table")
    assert(config.corp_id ~= nil, "config.corp_id is required（企业管理后台-应用互联获取）")
    local mode = config.auth_mode or "sign"
    assert(mode == "sign" or mode == "token_sign" or mode == "token",
        "auth_mode must be one of: sign | token_sign | token")
    if mode == "sign" or mode == "token_sign" then
        assert(config.app_id ~= nil, "config.app_id is required")
        if mode == "sign" then
            assert(config.app_secret ~= nil, "config.app_secret is required")
        else
            assert(config.token ~= nil, "config.token is required for auth_mode=token_sign")
        end
    else
        assert(config.token ~= nil, "config.token is required for auth_mode=token")
    end
    if config.aes_key then
        assert(#config.aes_key == 16 or #config.aes_key == 24 or #config.aes_key == 32,
            "config.aes_key must be 16/24/32 bytes")
    end
    if config.field_key_loader ~= nil then
        assert(type(config.field_key_loader) == "function",
            "config.field_key_loader must be a function(client)")
    end
    if config.field_key_refresh ~= nil then
        assert(type(config.field_key_refresh) == "number" and config.field_key_refresh > 0,
            "config.field_key_refresh must be a positive number (seconds)")
    end
end

--- 创建客户端实例
-- @param config table
--   corp_id: 企业 ID（必填）
--   app_id: 应用 ID（sign / token_sign 必填）
--   app_secret: 应用密钥（sign 必填）
--   token: 第三方 token（token_sign / token 必填）
--   auth_mode: "sign"（默认）| "token_sign" | "token"
--   base_url: 默认 https://open.workec.com
--   timeout: 请求超时毫秒，默认 10000
--   max_retries: 最大重试次数，默认 2
--   retry_reads: 读接口默认是否重试，默认 true
--   rate_limit: 客户端限流守卫开关，默认 true
--   aes_key: AES 加密密钥（16/24/32 字节，向官方申请），用于 X-Ec-Encryption-Type
--   adapt_fields: 读接口自定义字段自动适配开关，默认 true（false 关闭）
--   defs_ttl: 字段定义缓存时长毫秒，默认 600000（10 分钟）
--   field_key_loader: function(client) 自定义字段键映射加载函数，
--     返回 {customer={fieldId=业务键}, contact=..., order=..., product=...} 或 flat {fieldId=业务键}
--   field_key_refresh: 字段键映射刷新频率（秒），默认 300
--   httpc: 注入 HTTP 客户端（测试用）
--   now_fn: 注入时间函数（测试用）
--   limit_dict: 注入限流 shared dict（测试用）
-- @return table client
function _M.new(config)
    validate_config(config)
    local self = setmetatable({ config = config }, { __index = _M })
    for key, modname in pairs(DOMAIN_MODULES) do
        local ok, mod = pcall(require, modname)
        if ok and type(mod) == "table" and type(mod.new) == "function" then
            self[key] = mod.new(self)
        end
    end
    return self
end

--- 低层统一请求（域模块内部也使用）
-- @param method string
-- @param path string
-- @param params table|nil
-- @param opts table|nil
-- @return any|nil data
-- @return table|nil err EcError
function _M:request(method, path, params, opts)
    return request.request(self, method, path, params, opts)
end

return _M
