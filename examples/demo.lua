#!/usr/bin/env resty
-- lua-resty-ecscrm 快速上手 demo（resty CLI 直接运行，mock 上游验证全链路）
-- 用法: ECSCRM_LUA_PATH=lib/?.lua;lib/?/init.lua resty examples/demo.lua
local ecscrm = require "resty.ecscrm"
local cjson = require "cjson.safe"

-- 注入 mock HTTP 客户端，验证请求头/签名/响应解析（无需真实企业凭证）
local calls = {}
local mock_conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
        calls[#calls + 1] = uri
        return {
            status = 200,
            headers = { ["Content-Type"] = "application/json" },
            body = '{"code":200,"msg":"成功","data":{"total":123,"list":[{"crmId":1,"name":"示例客户"}]}}',
        }
    end,
}
local mock = { new = function() return mock_conn end }

local client = ecscrm.new({
    corp_id = 10001,
    app_id = "test_app",
    app_secret = "test_secret",
    rate_limit = false,
    httpc = mock,
})

local data, err = client.customer:query_list({ pageNo = 1, pageSize = 50 })
assert(err == nil, "query_list failed: " .. tostring(err and err.code))
print("客户总数: ", data.total)
print("首个客户: ", cjson.encode(data.list[1]))
print("请求 URL: ", calls[1])

-- 回调验签 demo
local sign = require "resty.ecscrm.sign"
local ts = tostring(math.floor(ngx.now() * 1000))
local ok, verify_err = client.callback:verify({
    ["X-Ec-Cid"] = "10001",
    ["X-Ec-TimeStamp"] = ts,
    ["X-Ec-Sign"] = sign.sign("test_app", "test_secret", ts),
})
assert(ok, "callback verify failed: " .. tostring(verify_err and verify_err.msg))
print("回调验签: PASS")

print("\n全部示例通过 ✔")
