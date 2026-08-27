--- 工具函数单元测试
local util = require "resty.ecscrm.util"

describe("util", function()
  it("builds query strings with url encoding", function()
    local q = util.build_query({ a = 1, name = "a b", ch = "中文" })
    assert.matches("a=1", q)
    assert.matches("name=a%%20b", q)
    assert.matches("ch=%%E4%%B8%%AD%%E6%%96%%87", q)
  end)

  it("skips nil values in query", function()
    local q = util.build_query({ a = 1, b = nil })
    assert.are.equal("a=1", q)
  end)

  it("returns empty query for nil", function()
    assert.are.equal("", util.build_query(nil))
  end)

  it("encodes tables as json in query values", function()
    local q = util.build_query({ ids = { 1, 2 } })
    assert.matches("ids=", q)
    assert.matches("ids=%%5B1%%2C2%%5D", q)  -- url 编码后的 [1,2]
  end)

  it("deep-copies tables", function()
    local t = { a = { b = { c = 1 } }, d = "x" }
    local c = util.deepcopy(t)
    assert.are.same(t, c)
    c.a.b.c = 99
    assert.are.equal(1, t.a.b.c)
  end)

  it("checks empty tables", function()
    assert.is_true(util.is_empty({}))
    assert.is_true(util.is_empty(nil))
    assert.is_false(util.is_empty({ 1 }))
  end)

  it("now_ms returns milliseconds", function()
    local ms = util.now_ms()
    assert.is_number(ms)
    assert.is_true(ms > 1e12, "should be epoch milliseconds")
  end)

  it("now_ms honors injected now_fn", function()
    local client = { config = { now_fn = function() return 42 end } }
    assert.are.equal(42, util.now_ms(client))
  end)
end)
