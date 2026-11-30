--- 推送域 + 回调接收端契约测试
local ecscrm = require "resty.ecscrm"
local sign = require "resty.ecscrm.sign"
local cjson = require "cjson.safe"

local FIXED_TS = 1718888888888

local function make_mock()
  local calls = {}
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
      calls[#calls + 1] = { uri = uri, opts = opts }
      return { status = 200, headers = {}, body = '{"code":200,"msg":"成功","data":{"list":[]}}' }
    end,
  }
  return { new = function() return conn end }, calls
end

local function client()
  local mock, calls = make_mock()
  local c = ecscrm.new({
    corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
    rate_limit = false, now_fn = function() return FIXED_TS end, httpc = mock,
  })
  return c, calls
end

describe("push domain", function()
  it("send_notice posts to im/message/send", function()
    local c, calls = client()
    local data, err = c.push:send_notice({ userId = 1, content = "hello" })
    assert.is_nil(err)
    assert.matches("/v2/im/message/send$", calls[1].uri)
    local body = cjson.decode(calls[1].opts.body)
    assert.are.equal("hello", body.content)
  end)

  it("query_api_push posts to apipush/getApiPush", function()
    local c, calls = client()
    c.push:query_api_push({ beginTime = "2026-08-01 00:00:00", endTime = "2026-08-02 00:00:00" })
    assert.matches("/v2/apipush/getApiPush$", calls[1].uri)
    local body = cjson.decode(calls[1].opts.body)
    assert.are.equal("2026-08-01 00:00:00", body.beginTime)
  end)

  it("push_customer posts to push/customer", function()
    local c, calls = client()
    c.push:push_customer({ list = { { name = "张三" } } })
    assert.matches("/v2/push/customer$", calls[1].uri)
    local body = cjson.decode(calls[1].opts.body)
    assert.are.equal("张三", body.list[1].name)
  end)
end)

describe("callback receiver", function()
  it("verifies valid MD5 signature", function()
    local c = client()
    local ts = tostring(FIXED_TS)
    local sig = sign.sign("test_app", "test_secret", ts)
    local ok, err = c.callback:verify({
      ["X-Ec-Cid"] = "10001",
      ["X-Ec-TimeStamp"] = ts,
      ["X-Ec-Sign"] = sig,
    })
    assert.is_true(ok, tostring(err and err.msg))
  end)

  it("rejects wrong signature", function()
    local c = client()
    local ok, err = c.callback:verify({
      ["X-Ec-TimeStamp"] = tostring(FIXED_TS),
      ["X-Ec-Sign"] = "WRONG",
    })
    assert.is_nil(ok)
    assert.are.equal("auth", err.err_type)
  end)

  it("rejects missing signature", function()
    local c = client()
    local ok, err = c.callback:verify({ ["X-Ec-TimeStamp"] = tostring(FIXED_TS) })
    assert.is_nil(ok)
    assert.are.equal(-25, err.code)
  end)

  it("rejects stale timestamp", function()
    local c = client()
    local stale = tostring(FIXED_TS - 120000)
    local sig = sign.sign("test_app", "test_secret", stale)
    local ok, err = c.callback:verify({ ["X-Ec-TimeStamp"] = stale, ["X-Ec-Sign"] = sig })
    assert.is_nil(ok)
    assert.are.equal(-21, err.code)
  end)

  it("verifies SHA256 signature via built-in convention", function()
    local c = client()
    local sha = require "resty.ecscrm.sign_sha256"
    local ts = tostring(FIXED_TS)
    local ok, err = c.callback:verify({
      ["X-Ec-TimeStamp"] = ts,
      ["Ec-Access-Time"] = ts,
      ["Ec-Access-Sign"] = sha.sign("test_app", "test_secret", ts),
    })
    assert.is_true(ok, tostring(err and err.msg))
  end)

  it("uses custom sha256_verify hook", function()
    local called = false
    local mock, _ = make_mock()
    local c = ecscrm.new({
      corp_id = 10001, app_id = "a", app_secret = "s",
      rate_limit = false, now_fn = function() return FIXED_TS end, httpc = mock,
      sha256_verify = function(actual_sign, ts, cfg)
        called = true
        return actual_sign == "custom-ok"
      end,
    })
    local ok = c.callback:verify({
      ["X-Ec-TimeStamp"] = tostring(FIXED_TS),
      ["Ec-Access-Time"] = tostring(FIXED_TS),
      ["Ec-Access-Sign"] = "custom-ok",
    })
    assert.is_true(ok)
    assert.is_true(called)
  end)

  it("dispatches to registered handler by type", function()
    local c = client()
    local seen
    c.callback:on(1, function(body) seen = body return true end)
    local ok = c.callback:_dispatch({ type = 1, crmId = 123, userId = 1 })
    assert.is_true(ok)
    assert.are.equal(123, seen.crmId)
  end)

  it("dispatches wildcard handler", function()
    local c = client()
    local seen
    c.callback:on("*", function(body) seen = body.type return true end)
    c.callback:_dispatch({ type = 201 })
    assert.are.equal(201, seen)
  end)

  it("dispatches array of types", function()
    local c = client()
    local count = 0
    c.callback:on({ 30, 31 }, function() count = count + 1 return true end)
    c.callback:_dispatch({ type = 30 })
    c.callback:_dispatch({ type = 31 })
    c.callback:_dispatch({ type = 32 })
    assert.are.equal(2, count)
  end)

  it("handler returning false marks failure", function()
    local c = client()
    c.callback:on(1, function() return false, "db down" end)
    local ok, err = c.callback:_dispatch({ type = 1 })
    assert.is_nil(ok)
    assert.matches("db down", err.msg)
  end)
end)
