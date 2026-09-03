#!/usr/bin/env resty
-- 读取各业务组公海的详情（当前客户总数 + 明细前 N 条）
-- 注: EC 公开 OpenAPI 无「公海规则(回收期/成员等)」端点；此处为公海可查询的最大详情
-- 用法: resty --http-conf "lua_ssl_trusted_certificate /etc/ssl/cert.pem; lua_ssl_verify_depth 5;" -I lib examples/dump_pond_details.lua [租户slug]
-- 前置: 先运行 examples/dump_ponds.lua 生成 <slug>-ponds.json
-- 输出: examples/samples/<slug>-pond-details.json
local cjson = require "cjson.safe"

local ok_conf, tenants = pcall(require, "conf.tenants")
if not ok_conf or type(tenants) ~= "table" then
    print("未找到 conf/tenants.lua")
    os.exit(1)
end

local tenant_mgr = require "resty.ecscrm.tenant"
local mgr = tenant_mgr.new({ tenants = tenants, defaults = { timeout = 15000, rate_limit = true } })

local SLUG = arg and arg[1]
local DETAIL_LIMIT = tonumber(arg and arg[2]) or 10  -- 每公海明细条数

local function slugify(name)
    return (name:gsub("绿环再生资料", "lvhuan"):gsub("永源新材料", "yongyuan")
        :gsub("-上游", "_up"):gsub("-下游", "_down"))
end

local summary = {}
for _, t in ipairs(tenants) do
    if t.state == "enable" then
        local slug = slugify(t.name)
        if not SLUG or slug == SLUG then
            -- 读 ponds 文件
            local fp = "examples/samples/" .. slug .. "-ponds.json"
            local fh = io.open(fp, "r")
            if not fh then
                summary[#summary + 1] = { tenant = t.name, status = "skip(无 ponds 文件，先运行 dump_ponds.lua)" }
            else
                local content = fh:read("*a")
                fh:close()
                local pond_data = cjson.decode(content) or {}
                local ponds_arr = pond_data.public_ponds or {}
                if type(ponds_arr) ~= "table" then ponds_arr = {} end
                -- 兼容 {} 空表（无公海）
                local pond_list = {}
                if ponds_arr[1] ~= nil or next(ponds_arr) == nil then
                    -- 数组或空
                    for i, p in ipairs(ponds_arr) do pond_list[#pond_list + 1] = p end
                end
                if #pond_list == 0 then
                    summary[#summary + 1] = { tenant = t.name, status = "ok", ponds = 0 }
                else
                    local client, cerr = mgr:get(t.name)
                    if not client then
                        summary[#summary + 1] = { tenant = t.name, status = "error:" .. tostring(cerr) }
                    else
                        local out = {
                            tenant = t.name, cid = t.cid,
                            fetched_at = os.date("%Y-%m-%d %H:%M:%S"),
                            note = "EC 公开 API 无公海规则(回收期/成员等)端点；此为各公海的当前客户概况",
                            ponds = {},
                        }
                        for _, p in ipairs(pond_list) do
                            local pid = p.publicPondId
                            local detail = {
                                publicPondId = pid,
                                publicPondName = p.publicPondName,
                            }
                            local d, e = client.customer:query_list({
                                pageNo = 1, pageSize = DETAIL_LIMIT,
                                publicPondId = { pid },
                                includes = { "crmId", "name", "followUserId", "modifyTime", "createTime" },
                            })
                            if e then
                                detail.error = tostring(e.code) .. " " .. tostring(e.msg)
                            else
                                local page = d.page or d.pageInfo or {}
                                detail.customer_total = page.total
                                detail.customers_sample = d.list or d.customerInfoList or {}
                            end
                            out.ponds[#out.ponds + 1] = detail
                        end
                        local outp = "examples/samples/" .. slug .. "-pond-details.json"
                        local f2 = io.open(outp, "w")
                        f2:write(cjson.encode(out))
                        f2:close()
                        summary[#summary + 1] = {
                            tenant = t.name, status = "ok", ponds = #out.ponds, file = outp,
                        }
                    end
                end
            end
        end
    end
end

for _, s in ipairs(summary) do
    print(cjson.encode(s))
end
