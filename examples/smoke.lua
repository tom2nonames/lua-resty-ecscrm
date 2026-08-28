#!/usr/bin/env resty
-- EC 真环境只读冒烟：验证签名/连通性 + 自定义字段自动适配（真实数据）
-- 用法: resty --http-conf "lua_ssl_trusted_certificate /etc/ssl/cert.pem; lua_ssl_verify_depth 5;" -I lib examples/smoke.lua [租户名称]
-- 租户配置从 conf/tenants.lua 读取（不入库）
-- 注: EC 证书链为 TrustAsia 3 层，OpenResty 默认 lua_ssl_verify_depth=1 会报
--    "unable to get local issuer certificate"，需要提高到 >=3
local cjson = require "cjson.safe"

local ok_conf, tenants = pcall(require, "conf.tenants")
if not ok_conf or type(tenants) ~= "table" then
    print("未找到 conf/tenants.lua（请参考 conf/tenants.example.lua 配置）")
    os.exit(1)
end

local only_name = arg and arg[1] or nil

-- 过滤可用租户
local targets = {}
for _, t in ipairs(tenants) do
    if (t.state == "enable") and (not only_name or t.name == only_name) then
        targets[#targets + 1] = t
    end
end
if #targets == 0 then
    print("没有可用的租户" .. (only_name and ("（名称: " .. only_name .. "）") or ""))
    os.exit(1)
end

local ecscrm = require "resty.ecscrm"
local tenant_mgr = require "resty.ecscrm.tenant"

-- 字段键映射草稿（conf/field_keys.lua，可由 tools/gen_field_keys.py 重新生成）
local ok_keys, field_keys = pcall(require, "conf.field_keys")

local mgr = tenant_mgr.new({
    tenants = targets,
    defaults = {
        timeout = 10000,
        rate_limit = true,       -- 客户端限流守卫开启
        field_key_loader = ok_keys and function()
            return field_keys
        end or nil,
    },
})

local total_ok, total_fail = 0, 0
local failures = {}

for _, t in ipairs(targets) do
    local label = t.name .. " [cid=" .. tostring(t.cid) .. "]"
    local client, err = mgr:get(t.name)
    if not client then
        print("✗ " .. label .. " 客户端创建失败: " .. tostring(err))
        total_fail = total_fail + 1
        failures[#failures + 1] = t.name
    else
        -- 1) 只读冒烟 1：字段定义（自定义字段自适配的数据源）
        local defs, derr = client.cfg:get_field_mapping()
        if derr then
            print("✗ " .. label .. " getFieldMapping 失败: code=" .. tostring(derr.code) .. " " .. tostring(derr.msg))
            total_fail = total_fail + 1
            failures[#failures + 1] = t.name
        else
            local n = type(defs) == "table" and #defs or 0
            -- 2) 只读冒烟 2：客户列表第一页 1 条（验证自动适配）
            local data, qerr = client.customer:query_list({ pageNo = 1, pageSize = 1 })
            if qerr then
                print("△ " .. label .. " 字段定义 OK（" .. n .. " 个字段），queryList 失败: code="
                    .. tostring(qerr.code) .. " " .. tostring(qerr.msg))
                total_fail = total_fail + 1
                failures[#failures + 1] = t.name
            else
                local list = data.customerInfoList or data.list or {}
                local first = list[1]
                local out = { ok = "✓ " .. label .. " 字段定义 " .. n .. " 个" }
                if first then
                    out.crmId = first.crmId
                    out.name = first.name
                    local fi = first.fieldInfos
                    if type(fi) == "table" and fi[1] and type(fi[1]) == "table" and fi[1].field_id then
                        -- 适配后的形态：展示前 3 个字段的 业务键/名称/值
                        local sample = {}
                        for i = 1, math.min(3, #fi) do
                            sample[#sample + 1] = tostring(fi[i].field_key) .. "(" .. tostring(fi[i].field_name) .. ")=" .. tostring(fi[i].raw)
                        end
                        out.fieldInfos = "已适配(" .. #fi .. "): " .. table.concat(sample, ", ")
                    else
                        out.fieldInfos = "原始形态"
                    end
                end
                print(cjson.encode(out))
                total_ok = total_ok + 1
            end
        end
    end
end

print(("\n冒烟结果: %d 成功 / %d 失败"):format(total_ok, total_fail))
if #failures > 0 then
    print("失败租户: " .. table.concat(failures, ", "))
end
os.exit(total_fail > 0 and 1 or 0)
