# 集成测试：重试行为（429 退避重试、写接口默认不重试）
use Test::Nginx::Socket;

plan tests => repeat_each(1) * (blocks() * 2);

run_tests();

__DATA__

=== TEST 1: read requests retry on 429 with backoff
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    lua_shared_dict test_state 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /flaky {
        content_by_lua_block {
            local d = ngx.shared.test_state
            local new = d:add("hits", 1, 60)
            local n = new and 1 or d:incr("hits", 1)
            if n <= 2 then
                ngx.status = 429
                ngx.say("busy")
                return
            end
            ngx.header.content_type = "application/json"
            ngx.say('{"code":200,"msg":"成功","data":{"hits":' .. n .. '}}')
        }
    }
    location = /t {
        content_by_lua_block {
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 1, app_id = "a", app_secret = "s",
                base_url = "http://127.0.0.1:1984",
                rate_limit = false, timeout = 3000,
                max_retries = 2,  -- GET 默认重试
            })
            local data, err = client:request("GET", "/flaky", {})
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local total = ngx.shared.test_state:get("hits")
            ngx.say((data.hits == 3 and total == 3) and "PASS" or "FAIL:hits=" .. tostring(data.hits) .. ",total=" .. tostring(total))
        }
    }
--- request
    GET /t
--- response_body
PASS
--- error_code: 200

=== TEST 2: write requests do not retry by default
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    lua_shared_dict test_state 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /flaky2 {
        content_by_lua_block {
            local d = ngx.shared.test_state
            local new = d:add("writes", 1, 60)
            if not new then
                d:incr("writes", 1)
            end
            ngx.status = 429
            ngx.say("busy")
        }
    }
    location = /t2 {
        content_by_lua_block {
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 1, app_id = "a", app_secret = "s",
                base_url = "http://127.0.0.1:1984",
                rate_limit = false, timeout = 3000,
            })
            local _, err = client:request("POST", "/flaky2", {})
            local total = ngx.shared.test_state:get("writes")
            local ok = err ~= nil and err.http_status == 429 and total == 1
            ngx.say(ok and "PASS" or "FAIL:total=" .. tostring(total))
        }
    }
--- request
    GET /t2
--- response_body
PASS
--- error_code: 200
