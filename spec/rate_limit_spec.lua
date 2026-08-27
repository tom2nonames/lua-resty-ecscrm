--- 客户端限流守卫单元测试
local rate_limit = require "resty.ecscrm.rate_limit"
local errors = require "resty.ecscrm.errors"

-- 使用真实 shared dict（resty --shdict 'ecscrm_limits 10m' 注入）
describe("rate_limit (real shared dict)", function()
  local function client(corp_id, opts)
    return {
      config = {
        corp_id = corp_id,
        rate_limit = true,
        now_fn = function() return os.time() * 1000 end,
      },
    }
  end

  it("allows requests under the 1-minute quota", function()
    local c = client("corp_a_1")
    for i = 1, 100 do
      local ok, err = rate_limit.check(c, "/v2/customer/queryList", { pageNo = i })
      assert.is_true(ok, "request " .. i .. " should pass: " .. tostring(err and err.msg))
    end
  end)

  it("blocks when the 1-minute quota (300) is exceeded", function()
    local c = client("corp_a_2")
    for i = 1, 300 do
      local ok = rate_limit.check(c, "/v2/x", { i = i })
      assert.is_true(ok, "call " .. i)
    end
    local ok, err = rate_limit.check(c, "/v2/x", { i = 301 })
    assert.is_nil(ok)
    assert.is_true(err.rate_limited)
    assert.are.equal(1012, err.code)
    assert.are.equal("rate_limit", err.err_type)
  end)

  it("suppresses duplicate params within 3 seconds (1013)", function()
    local c = client("corp_a_3")
    local ok1 = rate_limit.check(c, "/v2/y", { mobile = "18230520000" })
    assert.is_true(ok1)
    local ok2, err2 = rate_limit.check(c, "/v2/y", { mobile = "18230520000" })
    assert.is_nil(ok2)
    assert.are.equal(1013, err2.code)
    -- 不同参数不受影响
    local ok3 = rate_limit.check(c, "/v2/y", { mobile = "18230520001" })
    assert.is_true(ok3)
  end)

  it("respects rate_limit=false (disabled)", function()
    local c = client("corp_a_4")
    c.config.rate_limit = false
    for i = 1, 400 do
      local ok = rate_limit.check(c, "/v2/z", { i = i })
      assert.is_true(ok)
    end
  end)
end)

describe("rate_limit (injected fake dict)", function()
  it("works with an injected limit_dict (no nginx shared dict needed)", function()
    local store = {}
    local fake = {
      add = function(_, k, v, ttl) if store[k] then return nil end store[k] = { v = v, ttl = ttl } return true end,
      incr = function(_, k, v) if not store[k] then return nil end store[k].v = store[k].v + v return store[k].v end,
      get = function(_, k) return store[k] and store[k].v end,
    }
    local c = { config = { corp_id = "fake_corp", rate_limit = true, limit_dict = fake,
      now_fn = function() return os.time() * 1000 end } }
    local ok, err = rate_limit.check(c, "/v2/x", { a = 1 })
    assert.is_true(ok, tostring(err and err.msg))
  end)
end)
