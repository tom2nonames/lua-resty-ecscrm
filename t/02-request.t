# 集成测试：响应解析、GET 查询串、业务错误映射
use Test::Nginx::Socket;

plan tests => repeat_each(1) * (blocks() * 2);

run_tests();

__DATA__

=== TEST 1: parses real EC-style response envelope
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /api/ok {
        content_by_lua_block {
            ngx.header.content_type = "application/json"
            ngx.say('{"code":200,"msg":"成功","data":{"list":[{"crmId":123,"name":"张三"}],"page":{"total":1}}}')
        }
    }
    location = /api/bizerr {
        content_by_lua_block {
            ngx.header.content_type = "application/json"
            ngx.say('{"code":3001,"msg":"手机号已被其他客户使用"}')
        }
    }
    location = /t {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 1, app_id = "a", app_secret = "s",
                base_url = "http://127.0.0.1:1984",
                rate_limit = false, retry_reads = false, timeout = 3000,
            })
            local data, err = client:request("POST", "/api/ok", {})
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local first = data.list[1]
            if first.crmId ~= 123 or first.name ~= "张三" then
                ngx.say("FAIL:data=" .. cjson.encode(data))
                return
            end
            local _, err2 = client:request("POST", "/api/bizerr", {})
            if not err2 or err2.code ~= 3001 or err2.err_type ~= "business" then
                ngx.say("FAIL:err2=" .. cjson.encode(err2))
                return
            end
            ngx.say("PASS")
        }
    }
--- request
    GET /t
--- response_body
PASS
--- error_code: 200

=== TEST 2: GET builds query string on real request
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /api/get {
        content_by_lua_block {
            local args = ngx.req.get_uri_args()
            ngx.header.content_type = "application/json"
            ngx.say(require("cjson.safe").encode({ code = 200, msg = "成功", data = { channel = args.channel, pageNo = args.pageNo } }))
        }
    }
    location = /t2 {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 1, app_id = "a", app_secret = "s",
                base_url = "http://127.0.0.1:1984",
                rate_limit = false, retry_reads = false, timeout = 3000,
            })
            local data, err = client:request("GET", "/api/get", { channel = "10", pageNo = "2" })
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            ngx.say((data.channel == "10" and data.pageNo == "2") and "PASS" or "FAIL:" .. cjson.encode(data))
        }
    }
--- request
    GET /t2
--- response_body
PASS
--- error_code: 200
