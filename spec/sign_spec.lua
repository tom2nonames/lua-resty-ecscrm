--- 签名算法单元测试
-- 向量由独立 Python 实现生成：md5("appId=..&appSecret=..&timeStamp=..").upper()
local sign = require "resty.ecscrm.sign"

describe("sign", function()
  it("matches reference vectors (python-generated)", function()
    assert.are.equal("7B9059C593FEAD89A59B92F6D17A176A",
      sign.sign("test_app", "test_secret", "1718888888888"))
    assert.are.equal("EC09158E050E2CFA1320D9C01DCE3F3D",
      sign.sign("myappid", "myappSecret", "1587025035573000"))
  end)

  it("accepts numeric timestamps", function()
    assert.are.equal(sign.sign("a", "b", "1234567890123"),
      sign.sign("a", "b", 1234567890123))
  end)

  it("builds the exact concatenation string", function()
    assert.are.equal("appId=test_app&appSecret=test_secret&timeStamp=1718888888888",
      sign.sign_string("test_app", "test_secret", "1718888888888"))
  end)

  it("is case-sensitive on parameter order (docs requirement)", function()
    -- 顺序/大小写改变会得到不同签名
    local s1 = sign.sign("a", "b", "123")
    local s2 = sign.sign("A", "b", "123")
    assert.is_not.equal(s1, s2)
  end)

  it("is deterministic", function()
    assert.are.equal(sign.sign("app", "sec", "42"), sign.sign("app", "sec", "42"))
  end)
end)
