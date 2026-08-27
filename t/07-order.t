# 集成测试：订单&产品域（创建订单往返、附件 multipart 上传）
use Test::Nginx::Socket;

plan tests => repeat_each(1) * (blocks() * 2);

run_tests();

__DATA__

=== TEST 1: create order roundtrip with params
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /v2/sales/addSales {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            ngx.req.read_body()
            local body = cjson.decode(ngx.req.get_body_data())
            ngx.header.content_type = "application/json"
            ngx.say(cjson.encode({
                code = 200, msg = "成功",
                data = { saleId = 360353, crmId = body.crmId, amount = body.amount },
            }))
        }
    }
    location = /t {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
                base_url = "http://127.0.0.1:1984",
                rate_limit = false, retry_reads = false, timeout = 3000,
            })
            local data, err = client.order:add_sales({ optUserId = 1, crmId = 30259812300, amount = 888 })
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local ok = data.saleId == 360353 and data.crmId == 30259812300 and data.amount == 888
            ngx.say(ok and "PASS" or "FAIL:" .. cjson.encode(data))
        }
    }
--- request
    GET /t
--- response_body
PASS
--- error_code: 200

=== TEST 2: order attachment upload sends multipart with files field
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /v2/sales/upload {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            ngx.req.read_body()
            local h = ngx.req.get_headers()
            ngx.header.content_type = "application/json"
            ngx.say(cjson.encode({
                code = 200, msg = "成功",
                data = {
                    contentType = h["content-type"],
                    bodyHasFilesField = (ngx.req.get_body_data() or ""):find('name="files"') ~= nil,
                    bodyLen = #(ngx.req.get_body_data() or ""),
                },
            }))
        }
    }
    location = /t2 {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            local ecscrm = require "resty.ecscrm"
            local client = ecscrm.new({
                corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
                base_url = "http://127.0.0.1:1984",
                rate_limit = false, retry_reads = false, timeout = 3000,
            })
            local data, err = client.order:upload(
                { optUserId = 1, crmId = 123, folderId = 1, salesId = 9 },
                { { name = "contract.pdf", content = "pdf-content-abc", content_type = "application/pdf" } })
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local ok = data.contentType:find("multipart/form%-data") ~= nil
                and data.bodyHasFilesField
                and data.bodyLen > 150
            ngx.say(ok and "PASS" or "FAIL:" .. cjson.encode(data))
        }
    }
--- request
    GET /t2
--- response_body
PASS
--- error_code: 200
