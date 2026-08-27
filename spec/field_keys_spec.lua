--- 自定义字段键映射（field_key_loader）测试
local ecscrm = require "resty.ecscrm"
local fields = require "resty.ecscrm.fields"
local cjson = require "cjson.safe"

local FIELD_DEFS = {
  { fieldId = 81344061, fieldName = "是否VIP", filedType = 9,
    fieldParam = { { paramId = 1709262, paramName = "是" } } },
  { fieldId = 81375932, fieldName = "成交金额", filedType = 7 },
}
local QUERY_RESP = {
  customerInfoList = {
    { crmId = 123, fieldInfos = { { ["81344061"] = "1709262" }, { ["81375932"] = "1|10000" } } },
  },
}

local function make_mock(routes)
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri)
      local route = routes[uri:match("/v2/[^?]*$") or uri]
      if not route then
        return { status = 200, headers = {}, body = '{"code":200,"msg":"成功","data":{}}' }
      end
      return { status = 200, headers = {}, body = cjson.encode({ code = 200, msg = "成功", data = route }) }
    end,
  }
  return { new = function() return conn end }
end

describe("fields.get_field_keys", function()
  it("per-module loader returns kind-specific map", function()
    local calls = 0
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888000 end,
      httpc = make_mock({}),
      field_key_loader = function()
        calls = calls + 1
        return {
          customer = { ["81344061"] = "vip_flag", ["81375932"] = "deal_amount" },
          contact = { ["81344061"] = "contact_vip" },
        }
      end,
    })
    local c = fields.get_field_keys(client, "customer")
    assert.are.equal("vip_flag", c["81344061"])
    assert.are.equal("deal_amount", c["81375932"])
    local ct = fields.get_field_keys(client, "contact")
    assert.are.equal("contact_vip", ct["81344061"])
    -- 同一频率窗口内只加载一次
    assert.are.equal(1, calls)
  end)

  it("flat loader applies to all kinds", function()
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888000 end,
      httpc = make_mock({}),
      field_key_loader = function() return { ["81344061"] = "vip_flag" } end,
    })
    assert.are.equal("vip_flag", fields.get_field_keys(client, "customer")["81344061"])
    assert.are.equal("vip_flag", fields.get_field_keys(client, "order")["81344061"])
  end)

  it("refreshes after the configured interval", function()
    local now = 1718888888000
    local calls = 0
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return now end,
      httpc = make_mock({}),
      field_key_refresh = 60,
      field_key_loader = function()
        calls = calls + 1
        return { customer = { ["81344061"] = "vip_flag" } }
      end,
    })
    fields.get_field_keys(client, "customer")
    fields.get_field_keys(client, "customer")
    assert.are.equal(1, calls)
    now = now + 61000  -- 61 秒后
    fields.get_field_keys(client, "customer")
    assert.are.equal(2, calls)
  end)

  it("loader failure is not cached but respects refresh (no hammering)", function()
    local now = 1718888888000
    local calls = 0
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return now end,
      httpc = make_mock({}),
      field_key_refresh = 60,
      field_key_loader = function()
        calls = calls + 1
        return nil, "upstream down"
      end,
    })
    assert.is_nil(fields.get_field_keys(client, "customer"))
    -- 同一窗口内不重试
    fields.get_field_keys(client, "customer")
    fields.get_field_keys(client, "customer")
    assert.are.equal(1, calls)
    -- 窗口过后重试
    now = now + 61000
    fields.get_field_keys(client, "customer")
    assert.are.equal(2, calls)
  end)

  it("returns nil when loader not configured", function()
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888000 end, httpc = make_mock({}),
    })
    assert.is_nil(fields.get_field_keys(client, "customer"))
  end)

  it("validates config", function()
    assert.has_error(function()
      ecscrm.new({ corp_id = 1, app_id = "a", app_secret = "s", field_key_loader = "nope" })
    end)
    assert.has_error(function()
      ecscrm.new({ corp_id = 1, app_id = "a", app_secret = "s", field_key_refresh = -1 })
    end)
  end)
end)

describe("field key conversion in reads", function()
  it("adapts container keys via loader and indexes by business key", function()
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888000 end,
      httpc = make_mock({
        ["/v2/config/getFieldMapping"] = FIELD_DEFS,
        ["/v2/customer/queryList"] = QUERY_RESP,
      }),
      field_key_loader = function()
        return { customer = { ["81344061"] = "vip_flag", ["81375932"] = "deal_amount" } }
      end,
    })
    local data, err = client.customer:query_list({ pageNo = 1 })
    assert.is_nil(err)
    local fi = data.customerInfoList[1].fieldInfos
    -- 记录带业务键
    assert.are.equal("vip_flag", fi[81344061].field_key)
    assert.are.equal("deal_amount", fi[81375932].field_key)
    -- 可用业务键索引
    assert.are.equal("是", fi.vip_flag.value.option_name)
    assert.are.equal("CNY", fi.deal_amount.value.currency)
    -- 原始 fieldId 索引仍可用
    assert.are.equal("vip_flag", fi["81344061"].field_key)
    assert.are.equal("deal_amount", fi[81375932].field_key)
  end)

  it("unmapped fields fall back to fieldId as key", function()
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888000 end,
      httpc = make_mock({
        ["/v2/config/getFieldMapping"] = FIELD_DEFS,
        ["/v2/customer/queryList"] = QUERY_RESP,
      }),
      field_key_loader = function() return { customer = { ["81375932"] = "deal_amount" } } end,
    })
    local data = client.customer:query_list({ pageNo = 1 })
    local fi = data.customerInfoList[1].fieldInfos
    assert.are.equal("deal_amount", fi[81375932].field_key)
    -- 81344061 无映射 -> 回退为 fieldId 字符串
    assert.are.equal("81344061", fi[81344061].field_key)
    assert.are.equal("81344061", fi["81344061"].field_key)
  end)
end)
