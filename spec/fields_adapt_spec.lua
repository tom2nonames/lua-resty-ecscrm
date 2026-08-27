--- 自定义字段自动适配（读接口接入）测试
local ecscrm = require "resty.ecscrm"
local cjson = require "cjson.safe"

local FIELD_DEFS = {
  { fieldId = 81344061, fieldName = "是否VIP", filedType = 9,
    fieldParam = { { paramId = 1709262, paramName = "是" }, { paramId = 1709263, paramName = "否" } } },
  { fieldId = 81375932, fieldName = "成交金额", filedType = 7 },
  { fieldId = 81375936, fieldName = "所在地区", filedType = 15 },
}
local CASCADE_DEFS = {
  { cascadeId = 1810828, cascadeName = "中国", children = { { cascadeId = 1810829, cascadeName = "广东" } } },
}

--- mock HTTP：按 URL 返回对应响应
local function make_mock(routes)
  local calls = {}
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
      calls[#calls + 1] = uri
      local route = routes[uri:match("/v2/[^?]*$") or uri]
      if not route then
        return { status = 200, headers = {}, body = '{"code":200,"msg":"成功","data":{}}' }
      end
      return { status = 200, headers = {}, body = cjson.encode({ code = 200, msg = "成功", data = route }) }
    end,
  }
  return { new = function() return conn end }, calls
end

local QUERY_RESP = {
  customerInfoList = {
    {
      crmId = 123, name = "张三",
      fieldInfos = {
        { ["81344061"] = "1709262" },
        { ["81375932"] = "1|10000" },
        { ["81375936"] = "1810828,1810829" },
      },
    },
  },
}

describe("auto field adaptation on reads", function()
  it("query_list adapts fieldInfos automatically and caches defs", function()
    local mock, calls = make_mock({
      ["/v2/config/getFieldMapping"] = FIELD_DEFS,
      ["/v2/customer/getCasCadeFieldMapping"] = CASCADE_DEFS,
      ["/v2/customer/queryList"] = QUERY_RESP,
    })
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888888 end, httpc = mock,
    })
    local data, err = client.customer:query_list({ pageNo = 1 })
    assert.is_nil(err)
    local record = data.customerInfoList[1]
    local fi = record.fieldInfos
    -- 富记录数组 + fieldId 索引
    assert.are.equal(3, #fi)
    assert.are.equal("是", fi[81344061].value.option_name)
    assert.are.equal("CNY", fi["81375932"].value.currency)
    assert.are.equal(10000, fi[81375932].value.amount)
    assert.are.same({ "中国", "广东" }, fi[81375936].value.names)
    -- 定义只拉取一次（缓存）
    local def_fetches = 0
    for _, u in ipairs(calls) do
      if u:match("getFieldMapping") then def_fetches = def_fetches + 1 end
    end
    assert.are.equal(1, def_fetches)
  end)

  it("adapt_fields=false keeps raw fieldInfos", function()
    local mock, calls = make_mock({
      ["/v2/customer/queryList"] = QUERY_RESP,
    })
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888888 end, httpc = mock, adapt_fields = false,
    })
    local data, err = client.customer:query_list({ pageNo = 1 })
    assert.is_nil(err)
    local fi = data.customerInfoList[1].fieldInfos
    -- 原始数组形态保留
    assert.are.equal("1709262", fi[1]["81344061"])
    -- 未请求字段定义
    for _, u in ipairs(calls) do
      assert.is_not.match("getFieldMapping", u)
    end
  end)

  it("fail-open when field defs fetch fails", function()
    local mock = {
      new = function()
        return {
          set_timeouts = function() return true end,
          set_keepalive = function() return true end,
          request_uri = function(_, uri)
            if uri:match("getFieldMapping") then
              return { status = 200, headers = {}, body = '{"code":1006,"msg":"签名错误"}' }
            end
            return { status = 200, headers = {}, body = cjson.encode({ code = 200, msg = "ok", data = QUERY_RESP }) }
          end,
        }
      end,
    }
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888888 end, httpc = mock,
    })
    local data, err = client.customer:query_list({ pageNo = 1 })
    assert.is_nil(err)
    -- 定义拉取失败 → 原始数据原样返回
    assert.are.equal("1709262", data.customerInfoList[1].fieldInfos[1]["81344061"])
  end)

  it("order get_sales adapts with order defs", function()
    local mock, calls = make_mock({
      ["/v2/sales/getSalesFieldMapping"] = FIELD_DEFS,
      ["/v2/sales/getSales"] = { list = { { saleId = 1, fields = { ["81344061"] = "1709262" } } } },
    })
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888888 end, httpc = mock,
    })
    local data, err = client.order:get_sales({})
    assert.is_nil(err)
    assert.are.equal("是", data.list[1].fields[81344061].value.option_name)
  end)

  it("contact list adapts with contact defs", function()
    local mock, calls = make_mock({
      ["/v2/config/getBookFieldMapping"] = FIELD_DEFS,
      ["/v2/contactbook/list"] = { list = { { contactId = 1, fields = { ["81375932"] = "6|500" } } } },
    })
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return 1718888888888 end, httpc = mock,
    })
    local data, err = client.contact:list({})
    assert.is_nil(err)
    assert.are.equal("USD", data.list[1].fields[81375932].value.currency)
  end)

  it("defs cache respects TTL", function()
    local def_fetches = 0
    local now = 1718888888888
    local mock = {
      new = function()
        return {
          set_timeouts = function() return true end,
          set_keepalive = function() return true end,
          request_uri = function(_, uri)
            if uri:match("getFieldMapping") then
              def_fetches = def_fetches + 1
              return { status = 200, headers = {}, body = cjson.encode({ code = 200, msg = "ok", data = FIELD_DEFS }) }
            end
            return { status = 200, headers = {}, body = cjson.encode({ code = 200, msg = "ok", data = QUERY_RESP }) }
          end,
        }
      end,
    }
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", rate_limit = false,
      now_fn = function() return now end, httpc = mock, defs_ttl = 60000,
    })
    client.customer:query_list({})
    client.customer:query_list({})
    assert.are.equal(1, def_fetches)
    -- 超过 TTL 后重新拉取
    now = now + 61000
    client.customer:query_list({})
    assert.are.equal(2, def_fetches)
  end)
end)
