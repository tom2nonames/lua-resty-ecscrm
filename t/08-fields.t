# 集成测试：读接口自定义字段自动适配（getFieldMapping + queryList 端到端）
use Test::Nginx::Socket;

plan tests => repeat_each(1) * (blocks() * 2);

run_tests();

__DATA__

=== TEST 1: query_list auto-adapts fieldInfos with real cosocket roundtrip
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /v2/config/getFieldMapping {
        content_by_lua_block {
            ngx.header.content_type = "application/json"
            ngx.say('{"code":200,"msg":"成功","data":[{"fieldId":81344061,"fieldName":"是否VIP","filedType":9,"fieldParam":[{"paramId":1709262,"paramName":"是"},{"paramId":1709263,"paramName":"否"}]},{"fieldId":81375932,"fieldName":"成交金额","filedType":7}]}')
        }
    }
    location = /v2/customer/queryList {
        content_by_lua_block {
            ngx.header.content_type = "application/json"
            ngx.say('{"code":200,"msg":"成功","data":{"customerInfoList":[{"crmId":123,"name":"张三","fieldInfos":[{"81344061":"1709262"},{"81375932":"1|10000"}]}]}}')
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
            local data, err = client.customer:query_list({ pageNo = 1 })
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            local fi = data.customerInfoList[1].fieldInfos
            local ok = #fi == 2
                and fi[81344061].value.option_name == "是"
                and fi[81344061].field_name == "是否VIP"
                and fi["81375932"].value.currency == "CNY"
                and fi["81375932"].value.amount == 10000
            ngx.say(ok and "PASS" or "FAIL:" .. cjson.encode(fi))
        }
    }
--- request
    GET /t
--- response_body
PASS
--- error_code: 200

=== TEST 2: adapt_fields=false keeps raw fieldInfos (no defs fetch)
--- http_config
    lua_shared_dict ecscrm_limits 10m;
    init_by_lua_block {
        package.path = (os.getenv("ECSCRM_LUA_PATH") or "") .. package.path
    }
--- config
    location = /v2/customer/queryList {
        content_by_lua_block {
            ngx.header.content_type = "application/json"
            ngx.say('{"code":200,"msg":"成功","data":{"customerInfoList":[{"crmId":1,"fieldInfos":[{"81344061":"1709262"}]}]}}')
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
                adapt_fields = false,
            })
            local data, err = client.customer:query_list({ pageNo = 1 })
            if err then
                ngx.say("ERR:" .. tostring(err.code))
                return
            end
            -- 原始数组形态保留（未按定义转换）
            local fi = data.customerInfoList[1].fieldInfos
            local ok = type(fi) == "table" and fi[1]["81344061"] == "1709262"
                and fi[81344061] == nil  -- 未被适配为富记录
            ngx.say(ok and "PASS" or "FAIL:" .. cjson.encode(fi))
        }
    }
--- request
    GET /t2
--- response_body
PASS
--- error_code: 200
