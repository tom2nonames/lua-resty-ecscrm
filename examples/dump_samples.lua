#!/usr/bin/env resty
-- 读取每个租户的客户前 10 条 + 第一个客户的企业联系人前 10 条（自动适配后的形态）
-- 用法: resty --http-conf "lua_ssl_trusted_certificate /etc/ssl/cert.pem; lua_ssl_verify_depth 5;" -I lib examples/dump_samples.lua
-- 输出: examples/samples/<租户slug>.json（该目录已 gitignore，防止真实客户隐私入库）
local cjson = require "cjson.safe"

-- 轻量 JSON 美化（本机 cjson 无 encode_pretty）
local function pretty(json_str)
    local depth, in_str, esc = 0, false, false
    local out = {}
    local indent = function() for _ = 1, depth do out[#out + 1] = "  " end end
    for i = 1, #json_str do
        local ch = json_str:sub(i, i)
        if in_str then
            out[#out + 1] = ch
            if esc then esc = false
            elseif ch == "\\" then esc = true
            elseif ch == '"' then in_str = false end
        elseif ch == '"' then
            in_str = true
            out[#out + 1] = ch
        elseif ch == "{" or ch == "[" then
            depth = depth + 1
            out[#out + 1] = ch
            local nxt = json_str:sub(i + 1, i + 1)
            if nxt ~= "}" and nxt ~= "]" then
                out[#out + 1] = "\n"
                indent()
            end
        elseif ch == "}" or ch == "]" then
            depth = math.max(0, depth - 1)
            out[#out + 1] = "\n"
            indent()
            out[#out + 1] = ch
        elseif ch == "," then
            out[#out + 1] = ch
            out[#out + 1] = "\n"
            indent()
        elseif ch == ":" then
            out[#out + 1] = ": "
        else
            out[#out + 1] = ch
        end
    end
    return table.concat(out)
end

local ok_conf, tenants = pcall(require, "conf.tenants")
if not ok_conf or type(tenants) ~= "table" then
    print("未找到 conf/tenants.lua（请参考 conf/tenants.example.lua 配置）")
    os.exit(1)
end

local ecscrm = require "resty.ecscrm"
local tenant_mgr = require "resty.ecscrm.tenant"

local PAGE_SIZE = 10
local CONTACT_MAX = 10

local function slugify(name)
    return (name:gsub("绿环再生资料", "lvhuan"):gsub("永源新材料", "yongyuan")
        :gsub("-上游", "_up"):gsub("-下游", "_down"))
end

local mgr = tenant_mgr.new({
    tenants = tenants,
    defaults = { timeout = 10000, rate_limit = true },
})

local summary = {}
for _, t in ipairs(tenants) do
    if t.state ~= "enable" then
        summary[#summary + 1] = { tenant = t.name, status = "skip(disabled)" }
    else
        local client, cerr = mgr:get(t.name)
        if not client then
            summary[#summary + 1] = { tenant = t.name, status = "error:" .. tostring(cerr) }
        else
            -- 1) 客户前 10 条
            local data, qerr = client.customer:query_list({ pageNo = 1, pageSize = PAGE_SIZE })
            if qerr then
                summary[#summary + 1] = { tenant = t.name, status = "error:queryList " .. tostring(qerr.code) .. " " .. tostring(qerr.msg) }
            else
                local customers = data.customerInfoList or data.list or {}
                local out = {
                    tenant = t.name,
                    cid = t.cid,
                    fetched_at = os.date("%Y-%m-%d %H:%M:%S"),
                    customers = customers,
                    contacts = {},
                }

                -- 2) 第一个客户的企业联系人前 10 条
                local first = customers[1]
                if first and first.crmId then
                    local opt_user = first.followUserId
                    if opt_user and opt_user ~= 0 then
                        local cdata, cerr2 = client.contact:list({
                            optUserId = opt_user,
                            crmId = first.crmId,
                        })
                        if not cerr2 then
                            local contacts = type(cdata) == "table"
                                and (cdata.list or cdata.contactBooks or cdata.data or cdata)
                                or {}
                            if type(contacts) ~= "table" then contacts = {} end
                            local sliced = {}
                            for i, c in ipairs(contacts) do
                                if i > CONTACT_MAX then break end
                                sliced[#sliced + 1] = c
                            end
                            out.contacts = sliced
                            out.contacts_of_crmId = first.crmId
                        else
                            out.contacts_error = tostring(cerr2.code) .. " " .. tostring(cerr2.msg)
                        end
                    else
                        out.contacts_error = "第一个客户无 followUserId，无法确定操作人"
                    end
                end

                -- 写文件
                local slug = slugify(t.name)
                local path = "examples/samples/" .. slug .. ".json"
                local f = io.open(path, "w")
                f:write(pretty(cjson.encode(out)))
                f:close()

                summary[#summary + 1] = {
                    tenant = t.name, status = "ok",
                    customers = #customers,
                    contacts = #out.contacts,
                    file = path,
                }
            end
        end
    end
end

for _, s in ipairs(summary) do
    print(cjson.encode(s))
end
