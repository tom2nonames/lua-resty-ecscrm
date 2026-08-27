# 集成测试：客户域（queryList 往返、multipart 文件上传）
use Test::Nginx::Socket;

plan tests => repeat_each(1) * (blocks() * 2);

run_tests();

__DATA__

=== TEST 1: customer queryList roundtrip with filters
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /v2/customer/queryList {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            ngx.req.read_body()
            local body = cjson.decode(ngx.req.get_body_data())
            ngx.header.content_type = "application/json"
            ngx.say(cjson.encode({
                code = 200, msg = "成功",
                data = {
                    customerInfoList = { { crmId = 123, name = body.name, step = body.step[1] } },
                    pageInfo = { total = 1, pageNo = body.pageNo, pageSize = body.pageSize },
                },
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
            local data, err = client.customer:query_list({
                name = "小王", step = { 1, 2 }, pageNo = 1, pageSize = 50,
            })
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local first = data.customerInfoList[1]
            local ok = first.crmId == 123 and first.name == "小王"
                and first.step == 1 and data.pageInfo.total == 1
            ngx.say(ok and "PASS" or "FAIL:" .. cjson.encode(data))
        }
    }
--- request
    GET /t
--- response_body
PASS
--- error_code: 200

=== TEST 2: customer file upload sends multipart/form-data
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /v2/customer/file/upload {
        content_by_lua_block {
            local cjson = require "cjson.safe"
            ngx.req.read_body()
            local h = ngx.req.get_headers()
            ngx.header.content_type = "application/json"
            ngx.say(cjson.encode({
                code = 200, msg = "成功",
                data = {
                    contentType = h["content-type"],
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
            local data, err = client.customer:upload_file(
                { optUserId = 1, crmId = "111" },
                { { name = "f1.txt", content = "hello-upload", content_type = "text/plain" } })
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local ok = data.contentType:find("multipart/form%-data") ~= nil
                and data.bodyLen > 100
            ngx.say(ok and "PASS" or "FAIL:" .. cjson.encode(data))
        }
    }
--- request
    GET /t2
--- response_body
PASS
--- error_code: 200
