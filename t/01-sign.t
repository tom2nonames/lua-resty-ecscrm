# 集成测试：真实 cosocket 请求的签名与请求头
# 验证：X-Ec-Cid / X-Ec-TimeStamp / X-Ec-Sign 与本地重算一致
use Test::Nginx::Socket;

plan tests => repeat_each(1) * (blocks() * 2);

run_tests();

__DATA__

=== TEST 1: sign headers correct on real cosocket request
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /echo {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local h = ngx.req.get_headers()
            ngx.header.content_type = "application/json"
            ngx.say(cjson.encode({ code = 200, msg = "成功", data = {
                cid = h["x-ec-cid"],
                ts  = h["x-ec-timestamp"],
                sign = h["x-ec-sign"],
                ct  = h["content-type"],
                token = h["x-ec-third-token"],
                enc = h["x-ec-encryption-type"],
            }}))
        }
    }
    location = /t {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local ecscrm = require "resty.ecscrm"
            local sign = require "resty.ecscrm.sign"
            local client = ecscrm.new({
                corp_id = 10001,
                app_id = "test_app",
                app_secret = "test_secret",
                base_url = "http://127.0.0.1:1984",
                rate_limit = false,
                timeout = 3000,
            })
            local data, err = client:request("POST", "/echo", { hello = "world" })
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local expected = sign.sign("test_app", "test_secret", data.ts)
            local ok = data.cid == "10001"
                and data.sign == expected
                and data.ct == "application/json"
                and data.token == nil
                and data.enc == nil
            ngx.say(ok and "PASS" or "FAIL:" .. cjson.encode(data))
        }
    }
--- request
    GET /t
--- response_body
PASS
--- error_code: 200

=== TEST 2: token auth mode sends X-Ec-Third-Token and no sign
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /echo2 {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local h = ngx.req.get_headers()
            ngx.header.content_type = "application/json"
            ngx.say(cjson.encode({ code = 200, msg = "成功", data = {
                token = h["x-ec-third-token"],
                sign = h["x-ec-sign"],
                cid = h["x-ec-cid"],
            }}))
        }
    }
    location = /t2 {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 10001,
                token = "tok-abc",
                auth_mode = "token",
                base_url = "http://127.0.0.1:1984",
                rate_limit = false,
                timeout = 3000,
            })
            local data, err = client:request("POST", "/echo2", {})
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local ok = data.token == "tok-abc" and data.sign == nil and data.cid == "10001"
            ngx.say(ok and "PASS" or "FAIL:" .. cjson.encode(data))
        }
    }
--- request
    GET /t2
--- response_body
PASS
--- error_code: 200
