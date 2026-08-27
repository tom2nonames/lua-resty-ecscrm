--- 企业联系人域契约测试
local ecscrm = require "resty.ecscrm"

local function make_mock()
  local calls = {}
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
      calls[#calls + 1] = { uri = uri, opts = opts }
      return { status = 200, headers = {}, body = '{"code":200,"msg":"成功","data":12345}' }
    end,
  }
  return { new = function() return conn end }, calls
end

local function client()
  local mock, calls = make_mock()
  local c = ecscrm.new({
    corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
    rate_limit = false, adapt_fields = false, now_fn = function() return 1718888888888 end, httpc = mock,
  })
  return c, calls
end

describe("contact domain", function()
  it("add creates a contact with params", function()
    local c, calls = client()
    local params = {
      optUserId = 7689179,
      crmId = 3012401031,
      crmContactBookVO = { name = "李四", mobile = "13800138000" },
    }
    local data, err = c.contact:add(params)
    assert.is_nil(err)
    assert.are.equal(12345, data)
    assert.are.equal("https://open.workec.com/v2/contactbook/add", calls[1].uri)
    local body = require("cjson.safe").decode(calls[1].opts.body)
    assert.are.equal("李四", body.crmContactBookVO.name)
  end)

  it("exposes all contact endpoints with correct paths", function()
    local c, calls = client()
    local cases = {
      { "add", "/v2/contactbook/add" },
      { "delete", "/v2/contactbook/delete" },
      { "update", "/v2/contactbook/update" },
      { "list", "/v2/contactbook/list" },
    }
    for _, case in ipairs(cases) do
      local fn = c.contact[case[1]]
      assert.is_function(fn, case[1])
      local _, err = fn(c.contact, {})
      assert.is_nil(err, case[1])
      assert.are.equal("https://open.workec.com" .. case[2], calls[#calls].uri, case[1])
    end
  end)
end)
