--- 客户域契约测试（注入 mock HTTP 客户端）
local ecscrm = require "resty.ecscrm"

local function make_mock()
  local calls = {}
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
      calls[#calls + 1] = { uri = uri, opts = opts }
      return { status = 200, headers = {}, body = '{"code":200,"msg":"成功","data":{"ok":true}}' }
    end,
  }
  return { new = function() return conn end }, calls
end

local function client()
  local mock, calls = make_mock()
  local c = ecscrm.new({
    corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
    rate_limit = false, adapt_fields = false, now_fn = function() return 1718888888888 end,
    httpc = mock,
  })
  return c, calls
end

describe("customer domain", function()
  it("add_customer posts to /v2/customer/addCustomer", function()
    local c, calls = client()
    local params = { optUserId = 7689179, list = { { name = "张三", mobile = "13511112222" } } }
    local data, err = c.customer:add_customer(params)
    assert.is_nil(err)
    assert.is_true(data.ok)
    assert.are.equal("https://open.workec.com/v2/customer/addCustomer", calls[1].uri)
    local body = require("cjson.safe").decode(calls[1].opts.body)
    assert.are.equal("张三", body.list[1].name)
  end)

  it("exposes all customer endpoints with correct paths", function()
    local c, calls = client()
    local cases = {
      { "update_customer", "/v2/customer/updateCustomer" },
      { "batch_update_customer", "/v2/customer/batchUpdateCustomer" },
      { "combine_customer", "/v2/customer/combine" },
      { "abandon_customer", "/v2/customer/change/abandon" },
      { "change_follow_user", "/v2/customer/change/user" },
      { "update_step", "/v2/step/update" },
      { "file_list", "/v2/customer/file/list" },
      { "folder_list", "/v2/customer/folder/list" },
      { "query_list", "/v2/customer/queryList" },
      { "query", "/v2/customer/query" },
      { "precise_query", "/v2/customer/preciseQuery" },
      { "export_customer", "/v2/customer/queryCustomer" },
      { "query_exist", "/v2/customer/queryExist" },
      { "get_repeat_mobile", "/v2/customer/getRepeatMobile" },
      { "check_repeat_number", "/v2/customer/checkRepeatNumber" },
      { "query_label", "/v2/customer/queryLabel" },
      { "share_customer", "/v2/customer/share" },
      { "get_face", "/v2/customer/face" },
      { "deleted_customers", "/v2/customer/delcrms" },
      { "visit_details", "/v2/customer/getCrmVisitDetails" },
    }
    for _, case in ipairs(cases) do
      local fn = c.customer[case[1]]
      assert.is_function(fn, case[1])
      local _, err = fn(c.customer, {})
      assert.is_nil(err, case[1] .. " err: " .. tostring(err and err.code))
      assert.are.equal("https://open.workec.com" .. case[2], calls[#calls].uri, case[1])
    end
  end)

  it("get_customer_group uses GET", function()
    local c, calls = client()
    c.customer:get_customer_group()
    assert.matches("/v2/customer/getCustomerGroup", calls[1].uri)
    assert.are.equal("GET", calls[1].opts.method)
  end)

  it("upload_file builds multipart body", function()
    local c, calls = client()
    local data, err = c.customer:upload_file(
      { optUserId = 1, crmId = "111" },
      { { name = "a.txt", content = "hello", content_type = "text/plain" } })
    assert.is_nil(err)
    assert.is_true(data.ok)
    local req = calls[1]
    assert.matches("^multipart/form%-data; boundary=", req.opts.headers["Content-Type"])
    assert.matches('name="optUserId"', req.opts.body)
    assert.matches('name="file"; filename="a.txt"', req.opts.body)
    assert.matches("hello", req.opts.body)
    assert.matches("%-%-%-%-ecscrm", req.opts.body)
  end)

  it("upload_file supports file paths", function()
    local c, calls = client()
    local tmp = os.tmpname()
    local f = io.open(tmp, "w")
    f:write("file-content-xyz")
    f:close()
    c.customer:upload_file({ optUserId = 1, crmId = "1" },
      { { name = "b.txt", path = tmp } })
    assert.matches("file%-content%-xyz", calls[1].opts.body)
    os.remove(tmp)
  end)

  it("aes flag encrypts body when aes_key configured", function()
    local mock, calls = make_mock()
    local c = ecscrm.new({
      corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
      rate_limit = false, adapt_fields = false, now_fn = function() return 1718888888888 end, httpc = mock,
      aes_key = "cbfc354f946317573f50d08a93123dfb",
    })
    c.customer:get_repeat_mobile({ mobile = "18230520000" }, { aes = true })
    assert.are.equal("AES", calls[1].opts.headers["X-Ec-Encryption-Type"])
    local plain = require("resty.ecscrm.crypto")
      .decrypt_b64("cbfc354f946317573f50d08a93123dfb", calls[1].opts.body)
    assert.matches("18230520000", plain)
  end)
end)