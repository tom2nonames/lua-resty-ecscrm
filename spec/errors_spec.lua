--- 错误模型单元测试
local errors = require "resty.ecscrm.errors"

describe("errors", function()
  describe("classify", function()
    it("classifies success", function()
      assert.are.equal("ok", errors.classify(200))
    end)

    it("classifies auth codes", function()
      for _, code in ipairs({1002, 1003, 1004, 1005, 1006, 1007, 1008}) do
        assert.are.equal("auth", errors.classify(code), "code " .. code)
      end
    end)

    it("classifies rate limit codes", function()
      for _, code in ipairs({1010, 1011, 1012, 1013}) do
        assert.are.equal("rate_limit", errors.classify(code), "code " .. code)
      end
      assert.are.equal("rate_limit", errors.classify(12345, 429))
    end)

    it("classifies param codes", function()
      for _, code in ipairs({1009, 10002, 10003, 10004, 10005, 10006, 10007, 10008}) do
        assert.are.equal("param", errors.classify(code), "code " .. code)
      end
    end)

    it("classifies unknown business codes", function()
      assert.are.equal("business", errors.classify(3001))
      assert.are.equal("business", errors.classify(2051))
    end)
  end)

  describe("new_error", function()
    it("flags rate-limited errors", function()
      local e = errors.new_error(1012)
      assert.is_true(e.rate_limited)
      assert.is_true(e.retryable)
      assert.are.equal("rate_limit", e.err_type)
    end)

    it("flags http 429 as rate limited and retryable", function()
      local e = errors.new_error(-1, "busy", 429)
      assert.is_true(e.rate_limited)
      assert.is_true(e.retryable)
    end)

    it("flags busy 1001 as retryable", function()
      assert.is_true(errors.new_error(1001).retryable)
    end)

    it("carries default messages from the doc", function()
      assert.are.equal("签名错误", errors.new_error(1006).msg)
      assert.are.equal("请求处理成功", errors.new_error(200).msg)
      assert.are.equal("unknown error", errors.new_error(99999).msg)
    end)

    it("allows custom msg and extra fields", function()
      local e = errors.new_error(10004, "自定义消息", nil, nil, { path = "/v2/x" })
      assert.are.equal("自定义消息", e.msg)
      assert.are.equal("/v2/x", e.path)
    end)
  end)
end)
