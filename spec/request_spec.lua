--- 请求层单元测试（注入 mock HTTP 客户端）
local ecscrm = require "resty.ecscrm"
local sign = require "resty.ecscrm.sign"
local crypto = require "resty.ecscrm.crypto"
local cjson = require "cjson.safe"

local FIXED_TS = 1718888888888

-- mock HTTP 客户端：记录请求，按脚本返回响应
local function make_mock(responses)
  local calls = {}
  local idx = 0
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
      idx = idx + 1
      local entry = { uri = uri, opts = opts, index = idx }
      calls[#calls + 1] = entry
      local resp = responses[idx]
      if type(resp) == "function" then
        resp = resp(entry)
      end
      if resp == nil then
        return { status = 200, headers = {}, body = '{"code":200,"msg":"成功","data":{}}' }
      end
      if resp == "network_error" then
        return nil, "connection refused"
      end
      return resp
    end,
  }
  return { new = function() return conn end }, calls
end

local function new_client(overrides, responses)
  local mock, calls = make_mock(responses)
  local cfg = {
    corp_id = 10001,
    app_id = "test_app",
    app_secret = "test_secret",
    rate_limit = false,          -- 隔离限流逻辑（另有专门测试）
    now_fn = function() return FIXED_TS end,
    httpc = mock,
    retry_reads = false,
  }
  if overrides then
    for k, v in pairs(overrides) do cfg[k] = v end
  end
  return ecscrm.new(cfg), calls
end

describe("request layer", function()
  it("sends correct headers (sign mode)", function()
    local client, calls = new_client(nil, { { status = 200, body = '{"code":200,"msg":"ok","data":{"x":1}}' } })
    local data, err = client:request("POST", "/v2/customer/queryList", { pageNo = 1 })
    assert.is_nil(err)
    assert.are.equal(1, data.x)
    local req = calls[1]
    assert.are.equal("https://open.workec.com/v2/customer/queryList", req.uri)
    assert.are.equal("10001", req.opts.headers["X-Ec-Cid"])
    assert.are.equal(tostring(FIXED_TS), req.opts.headers["X-Ec-TimeStamp"])
    assert.are.equal("application/json", req.opts.headers["Content-Type"])
    local expected_sign = sign.sign("test_app", "test_secret", FIXED_TS)
    assert.are.equal(expected_sign, req.opts.headers["X-Ec-Sign"])
    assert.is_nil(req.opts.headers["X-Ec-Third-Token"])
  end)

  it("encodes params as json body", function()
    local client, calls = new_client(nil, {})
    client:request("POST", "/v2/customer/addCustomer", { list = { { name = "张三" } } })
    local decoded = cjson.decode(calls[1].opts.body)
    assert.are.equal("张三", decoded.list[1].name)
  end)

  it("supports GET with query string", function()
    local client, calls = new_client(nil, {})
    client:request("GET", "/v2/config/getSource", { channel = 1, name = "a b" })
    local uri = calls[1].uri
    assert.matches("^https://open%.workec%.com/v2/config/getSource%?", uri)
    assert.matches("channel=1", uri)
    assert.matches("name=a%%20b", uri)
  end)

  it("auth_mode=token uses X-Ec-Third-Token and no sign", function()
    local mock, calls = make_mock({})
    local client = ecscrm.new({
      corp_id = 10001, token = "tok123", auth_mode = "token",
      rate_limit = false, now_fn = function() return FIXED_TS end, httpc = mock,
    })
    client:request("POST", "/v2/im/message/send", {})
    assert.are.equal("tok123", calls[1].opts.headers["X-Ec-Third-Token"])
    assert.is_nil(calls[1].opts.headers["X-Ec-Sign"])
  end)

  it("auth_mode=token_sign signs with token replacing appSecret", function()
    local mock, calls = make_mock({})
    local client = ecscrm.new({
      corp_id = 10001, app_id = "app1", token = "tok1", auth_mode = "token_sign",
      rate_limit = false, now_fn = function() return FIXED_TS end, httpc = mock,
    })
    client:request("POST", "/v2/x", {})
    local expected = sign.sign("app1", "tok1", FIXED_TS)
    assert.are.equal(expected, calls[1].opts.headers["X-Ec-Sign"])
  end)

  it("aes mode encrypts body and sets header", function()
    local mock, calls = make_mock({})
    local client = ecscrm.new({
      corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
      rate_limit = false, now_fn = function() return FIXED_TS end, httpc = mock,
      aes_key = "cbfc354f946317573f50d08a93123dfb",
    })
    client:request("POST", "/v2/customer/addCustomer", { mobile = "18230520000" }, { aes = true })
    local req = calls[1]
    assert.are.equal("AES", req.opts.headers["X-Ec-Encryption-Type"])
    local plain = crypto.decrypt_b64("cbfc354f946317573f50d08a93123dfb", req.opts.body)
    assert.matches("18230520000", plain)
  end)

  it("maps business errors from response", function()
    local client, _ = new_client(nil, { { status = 200, body = '{"code":3001,"msg":"手机号已被其他客户使用"}' } })
    local data, err = client:request("POST", "/v2/customer/addCustomer", {})
    assert.is_nil(data)
    assert.are.equal(3001, err.code)
    assert.are.equal("business", err.err_type)
  end)

  it("retries on http 429 then succeeds (GET)", function()
    local client, calls = new_client({ retry_reads = true, max_retries = 2 }, {
      { status = 429, body = "busy" },
      { status = 429, body = "busy" },
      { status = 200, body = '{"code":200,"msg":"ok","data":{"done":true}}' },
    })
    local data, err = client:request("GET", "/v2/customer/queryList", {})
    assert.is_nil(err)
    assert.is_true(data.done)
    assert.are.equal(3, #calls)
  end)

  it("does not retry writes by default", function()
    local client, calls = new_client(nil, {
      { status = 429, body = "busy" },
      { status = 200, body = '{"code":200,"msg":"ok","data":{}}' },
    })
    local _, err = client:request("POST", "/v2/customer/addCustomer", {})
    assert.are.equal(429, err.http_status)
    assert.are.equal(1, #calls)
  end)

  it("honors explicit opts.retry on writes", function()
    local client, calls = new_client(nil, {
      { status = 429, body = "busy" },
      { status = 200, body = '{"code":200,"msg":"ok","data":{}}' },
    })
    local data, err = client:request("POST", "/v2/customer/addCustomer", {}, { retry = true, max_retries = 1 })
    -- max_retries 取自 config，opts 里的 max_retries 不生效；这里验证重试发生了
    assert.is_nil(err)
    assert.are.equal(2, #calls)
    assert.is_table(data)
  end)

  it("re-signs and retries once on 1008 (sign expired)", function()
    local client, calls = new_client(nil, {
      { status = 200, body = '{"code":1008,"msg":"签名已过期"}' },
      { status = 200, body = '{"code":200,"msg":"ok","data":{"ok":1}}' },
    })
    local data, err = client:request("POST", "/v2/x", {})
    assert.is_nil(err)
    assert.are.equal(1, data.ok)
    assert.are.equal(2, #calls)
  end)

  it("handles network errors", function()
    local client, _ = new_client(nil, { "network_error" })
    local _, err = client:request("POST", "/v2/x", {})
    assert.are.equal("network", err.err_type)
  end)

  it("honors custom base_url and timeout", function()
    local mock, calls = make_mock({})
    local client = ecscrm.new({
      corp_id = 1, app_id = "a", app_secret = "s", base_url = "https://api.example.com:8443",
      timeout = 3000, rate_limit = false, httpc = mock,
    })
    client:request("POST", "/v2/x", {})
    assert.matches("^https://api%.example%.com:8443/v2/x$", calls[1].uri)
  end)

  it("supports extra headers", function()
    local client, calls = new_client(nil, {})
    client:request("POST", "/v2/x", {}, { headers = { ["X-Trace"] = "abc" } })
    assert.are.equal("abc", calls[1].opts.headers["X-Trace"])
  end)

  it("rejects invalid config", function()
    assert.has_error(function() ecscrm.new({}) end)
    assert.has_error(function() ecscrm.new({ corp_id = 1 }) end)
    assert.has_error(function() ecscrm.new({ corp_id = 1, app_id = "a", auth_mode = "token" }) end)
  end)
end)
