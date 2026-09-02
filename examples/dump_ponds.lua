#!/usr/bin/env resty
-- 读取每个租户的业务组（公海）信息
-- 用法: resty --http-conf "lua_ssl_trusted_certificate /etc/ssl/cert.pem; lua_ssl_verify_depth 5;" -I lib examples/dump_ponds.lua
-- 输出: examples/samples/<租户slug>-ponds.json
local cjson = require "cjson.safe"

local ok_conf, tenants = pcall(require, "conf.tenants")
if not ok_conf or type(tenants) ~= "table" then
    print("未找到 conf/tenants.lua")
    os.exit(1)
end

local tenant_mgr = require "resty.ecscrm.tenant"

local function slugify(name)
    return (name:gsub("绿环再生资料", "lvhuan"):gsub("永源新材料", "yongyuan")
        :gsub("-上游", "_up"):gsub("-下游", "_down"))
end

local mgr = tenant_mgr.new({ tenants = tenants, defaults = { timeout = 10000, rate_limit = true } })

local summary = {}
for _, t in ipairs(tenants) do
    if t.state ~= "enable" then
        summary[#summary + 1] = { tenant = t.name, status = "skip(disabled)" }
    else
        local client, cerr = mgr:get(t.name)
        if not client then
            summary[#summary + 1] = { tenant = t.name, status = "error:" .. tostring(cerr) }
        else
            local data, err = client.cfg:get_pubic_pond()
            if err then
                summary[#summary + 1] = {
                    tenant = t.name, status = "error:" .. tostring(err.code) .. " " .. tostring(err.msg),
                }
            else
                local out = {
                    tenant = t.name,
                    cid = t.cid,
                    fetched_at = os.date("%Y-%m-%d %H:%M:%S"),
                    public_ponds = data,   -- [{publicPondId, publicPondName, ...}]
                }
                local path = "examples/samples/" .. slugify(t.name) .. "-ponds.json"
                local f = io.open(path, "w")
                f:write(cjson.encode(out))
                f:close()
                summary[#summary + 1] = {
                    tenant = t.name, status = "ok",
                    ponds = type(data) == "table" and #data or 0,
                    file = path,
                }
            end
        end
    end
end

for _, s in ipairs(summary) do
    print(cjson.encode(s))
end
