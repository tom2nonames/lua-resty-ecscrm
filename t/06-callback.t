# 集成测试：主动推送接收端（验签 + 分发 + 5 秒应答）
use Test::Nginx::Socket;

plan tests => repeat_each(1) * (blocks() * 2);

run_tests();

__DATA__

=== TEST 1: valid push verified, dispatched, http 200
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /push {
        content_by_lua_block {
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
                rate_limit = false,
                now_fn = function() return 1718888888888 end,
            })
            client.callback:on("*", function(body)
                ngx.log(ngx.ERR, "PUSH_HANDLER_RAN type=" .. tostring(body.type))
                return true
            end)
            client.callback:handle()
        }
    }
--- request
POST /push
{"corpId":10001,"userId":1,"crmId":123,"time":"2026-08-27 10:00:00","type":1,"data":{}}
--- more_headers
X-Ec-Cid: 10001
X-Ec-TimeStamp: 1718888888888
X-Ec-Sign: 7B9059C593FEAD89A59B92F6D17A176A
Content-Type: application/json
--- response_body_like
^\{.*"code":200.*\}$
--- error_code: 200
--- error_log: PUSH_HANDLER_RAN type=1

=== TEST 2: invalid signature rejected with 403
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /push2 {
        content_by_lua_block {
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
                rate_limit = false,
                now_fn = function() return 1718888888888 end,
            })
            client.callback:handle()
        }
    }
--- request
POST /push2
{"corpId":10001,"userId":1,"crmId":123,"time":"2026-08-27 10:00:00","type":1,"data":{}}
--- more_headers
X-Ec-Cid: 10001
X-Ec-TimeStamp: 1718888888888
X-Ec-Sign: WRONGSIGN
Content-Type: application/json
--- error_code: 403

=== TEST 3: handler failure returns 500 (EC records push failure)
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /push3 {
        content_by_lua_block {
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
                rate_limit = false,
                now_fn = function() return 1718888888888 end,
            })
            client.callback:on(1, function() return false, "db down" end)
            client.callback:handle()
        }
    }
--- request
POST /push3
{"corpId":10001,"userId":1,"crmId":123,"time":"2026-08-27 10:00:00","type":1,"data":{}}
--- more_headers
X-Ec-Cid: 10001
X-Ec-TimeStamp: 1718888888888
X-Ec-Sign: 7B9059C593FEAD89A59B92F6D17A176A
Content-Type: application/json
--- error_code: 500

=== TEST 4: large body (file-buffered) still parsed
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    client_body_buffer_size 8k;
    location = /push4 {
        content_by_lua_block {
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
                rate_limit = false,
                now_fn = function() return 1718888888888 end,
            })
            client.callback:on(203, function(body)
                if body.data and body.data.talkInfo then
                    ngx.log(ngx.ERR, "PUSH_203_TALK_LEN=" .. tostring(#body.data.talkInfo))
                end
                return true
            end)
            client.callback:handle()
        }
    }
--- request
POST /push4
{"corpId":10001,"userId":1,"crmId":123,"time":"2026-08-27 10:00:00","type":203,"data":{"talkInfo":"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"}}
--- more_headers
X-Ec-Cid: 10001
X-Ec-TimeStamp: 1718888888888
X-Ec-Sign: 7B9059C593FEAD89A59B92F6D17A176A
Content-Type: application/json
--- response_body_like
^\{.*"code":200.*\}$
--- error_code: 200
--- error_log: PUSH_203_TALK_LEN=100
