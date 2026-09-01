#!/usr/bin/env resty
-- 读取每个租户的组织架构、部门、员工、角色全部信息
-- 用法: resty --http-conf "lua_ssl_trusted_certificate /etc/ssl/cert.pem; lua_ssl_verify_depth 5;" -I lib examples/dump_org.lua
-- 输出: examples/samples/<租户slug>-org.json（目录已 gitignore，含员工姓名/手机等隐私）
local cjson = require "cjson.safe"

local ok_conf, tenants = pcall(require, "conf.tenants")
if not ok_conf or type(tenants) ~= "table" then
    print("未找到 conf/tenants.lua")
    os.exit(1)
end

local tenant_mgr = require "resty.ecscrm.tenant"

local DEPT_CHUNK = 50  -- getDeptInfosByIds 单次最多 50

local function chunk(list, n)
    local out = {}
    for i = 1, #list, n do
        local part = {}
        for j = i, math.min(i + n - 1, #list) do
            part[#part + 1] = list[j]
        end
        out[#out + 1] = part
    end
    return out
end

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
            local out = { tenant = t.name, cid = t.cid, fetched_at = os.date("%Y-%m-%d %H:%M:%S") }

            -- 1) 组织架构（部门树 + 用户）
            local struct, serr = client:request("GET", "/v2/org/struct/info", { needUser = true })
            if serr then
                summary[#summary + 1] = { tenant = t.name, status = "error:struct " .. tostring(serr.code) .. " " .. tostring(serr.msg) }
            else
                out.struct = struct
                local depts = struct.depts or {}
                local users = struct.users or {}

                -- 2) 部门详情（按 50 分批）
                local dept_ids = {}
                for _, d in ipairs(depts) do
                    dept_ids[#dept_ids + 1] = d.deptId or d.id
                end
                out.departments = {}
                for _, ids in ipairs(chunk(dept_ids, DEPT_CHUNK)) do
                    local ddata, derr = client.org:dept_get({ deptIds = ids })
                    if derr then
                        out.departments_error = tostring(derr.code) .. " " .. tostring(derr.msg)
                    elseif type(ddata) == "table" then
                        for _, d in ipairs(ddata) do
                            out.departments[#out.departments + 1] = d
                        end
                    end
                end

                -- 3) 员工详情（逐个）
                out.employees = {}
                for _, u in ipairs(users) do
                    local udata, uerr = client:request("POST", "/v2/org/user/findUserInfoById", { userId = u.userId })
                    if uerr then
                        out.employees_error = tostring(uerr.code) .. " " .. tostring(uerr.msg)
                    else
                        out.employees[#out.employees + 1] = udata
                    end
                end

                -- 4) 角色列表（取第一个用户作操作人）
                local first_user = users[1]
                if first_user then
                    local rdata, rerr = client.org:role_list({ userId = first_user.userId })
                    if rerr then
                        out.roles_error = tostring(rerr.code) .. " " .. tostring(rerr.msg)
                    else
                        out.roles = rdata
                    end
                end

                local path = "examples/samples/" .. slugify(t.name) .. "-org.json"
                local f = io.open(path, "w")
                f:write(cjson.encode(out))
                f:close()
                summary[#summary + 1] = {
                    tenant = t.name, status = "ok",
                    depts = #(out.departments or {}),
                    employees = #(out.employees or {}),
                    roles = type(out.roles) == "table" and #out.roles or 0,
                    file = path,
                }
            end
        end
    end
end

for _, s in ipairs(summary) do
    print(cjson.encode(s))
end
