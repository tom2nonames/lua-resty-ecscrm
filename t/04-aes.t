# 集成测试：AES 加密传输（上游用文档密钥解密校验）
use Test::Nginx::Socket;

plan tests => repeat_each(1) * (blocks() * 2);

run_tests();

__DATA__

=== TEST 1: aes mode encrypts body end-to-end
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /decrypt {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local crypto = require "resty.ecscrm.crypto"
            local h = ngx.req.get_headers()
            ngx.req.read_body()
            local raw = ngx.req.get_body_data()
            local plain = crypto.decrypt_b64("cbfc354f946317573f50d08a93123dfb", raw)
            ngx.header.content_type = "application/json"
            ngx.say(cjson.encode({ code = 200, msg = "成功", data = {
                enc = h["x-ec-encryption-type"],
                plain = plain,
                ct = h["content-type"],
            }}))
        }
    }
    location = /t {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 10001,
                app_id = "test_app",
                app_secret = "test_secret",
                aes_key = "cbfc354f946317573f50d08a93123dfb",
                base_url = "http://127.0.0.1:1984",
                rate_limit = false, retry_reads = false, timeout = 3000,
            })
            local payload = { mobile = "18230520000", name = "客户名必传" }
            local data, err = client:request("POST", "/decrypt", payload, { aes = true })
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local decoded = cjson.decode(data.plain)
            local ok = data.enc == "AES"
                and data.ct == "application/json"
                and decoded.mobile == "18230520000"
                and decoded.name == "客户名必传"
            ngx.say(ok and "PASS" or "FAIL:" .. cjson.encode(data))
        }
    }
--- request
    GET /t
--- response_body
PASS
--- error_code: 200
