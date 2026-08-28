#!/usr/bin/env resty
-- 拉取各租户客户/联系人/订单/产品的自定义字段定义，输出 JSON 供生成 field_key 初始映射
-- 用法: resty --http-conf "lua_ssl_trusted_certificate /etc/ssl/cert.pem; lua_ssl_verify_depth 5;" -I lib examples/dump_field_defs.lua
local cjson = require "cjson.safe"
local ok_conf, tenants = pcall(require, "conf.tenants")
if not ok_conf then
    print("未找到 conf/tenants.lua")
    os.exit(1)
end

local ecscrm = require "resty.ecscrm"
local tenant_mgr = require "resty.ecscrm.tenant"

local MODULES = {
    customer = { method = "GET",  path = "/v2/config/getFieldMapping" },
    contact  = { method = "GET",  path = "/v2/config/getBookFieldMapping" },
    order    = { method = "GET",  path = "/v2/sales/getSalesFieldMapping" },
    product  = { method = "GET",  path = "/v2/sales/getProductFieldMapping" },
}

local mgr = tenant_mgr.new({ tenants = tenants, defaults = { timeout = 10000 } })

local out = {}
for _, t in ipairs(tenants) do
    if t.state == "enable" then
        local client, cerr = mgr:get(t.name)
        if not client then
            out[t.name] = { error = tostring(cerr) }
        else
            out[t.name] = { cid = t.cid, type = t.type, modules = {} }
            for mod, ep in pairs(MODULES) do
                local data, err = client:request(ep.method, ep.path, nil)
                if err then
                    out[t.name].modules[mod] = { error = err.code .. " " .. tostring(err.msg) }
                else
                    out[t.name].modules[mod] = data
                end
            end
        end
    end
end

-- 输出到 /tmp 供生成器使用
local f = io.open("/tmp/ec_field_defs.json", "w")
f:write(cjson.encode(out))
f:close()

-- 控制台摘要
for name, tv in pairs(out) do
    local counts = {}
    for mod, mv in pairs(tv.modules or {}) do
        if mv.error then
            counts[#counts + 1] = mod .. "=ERR(" .. mv.error .. ")"
        else
            counts[#counts + 1] = mod .. "=" .. tostring(mv and #mv or 0)
        end
    end
    print(name .. " [" .. tv.cid .. "]: " .. table.concat(counts, ", "))
end
