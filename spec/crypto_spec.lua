--- AES 加密传输单元测试
-- 文档测试向量（https://open.workec.com/newdoc/doc/KeDJo1Wh5）：
--   密钥 cbfc354f946317573f50d08a93123dfb（32 字符 ASCII 字节 => AES-256-ECB）
--   明文 {"mobile":"18230520000"} -> 密文 ZBDv3pgDEOWBmZKjP4yGoDkPkYLd1VnSnJC7Rfd4LLw=
local crypto = require "resty.ecscrm.crypto"

local KEY = "cbfc354f946317573f50d08a93123dfb"

describe("crypto (AES-128-ECB/PKCS5 + Base64)", function()
  it("encrypts the doc vector (手机查重)", function()
    local ct = crypto.encrypt_b64(KEY, '{"mobile":"18230520000"}')
    assert.are.equal("ZBDv3pgDEOWBmZKjP4yGoDkPkYLd1VnSnJC7Rfd4LLw=", ct)
  end)

  it("decrypts the doc vector", function()
    local pt = crypto.decrypt_b64(KEY, "ZBDv3pgDEOWBmZKjP4yGoDkPkYLd1VnSnJC7Rfd4LLw=")
    assert.are.equal('{"mobile":"18230520000"}', pt)
  end)

  it("roundtrips the 新增客户 payload (doc 长密文示例不可复现，仅做 roundtrip)", function()
    local plain = '{"list":[{"createCrmType":0,"followUserId":10001,"mobile":"18230561227","name":"客户名必传"}],"optUserId":10000,"repeat":false}'
    local ct = crypto.encrypt_b64(KEY, plain)
    local pt = crypto.decrypt_b64(KEY, ct)
    assert.are.equal(plain, pt)
    -- 文档中的长密文示例（yJjrdptn...）无法用本密钥解密，判定为过期示例，不作为断言
  end)

  it("roundtrips arbitrary utf-8 payloads", function()
    local payloads = {
      '{"a":1,"b":[1,2,3],"c":"中文内容"}',
      "",
      "x",
      '{"mobile":"18230520000","name":"客户名必传"}',
    }
    for _, p in ipairs(payloads) do
      local ct = crypto.encrypt_b64(KEY, p)
      local pt = crypto.decrypt_b64(KEY, ct)
      assert.are.equal(p, pt)
    end
  end)

  it("rejects wrong key length", function()
    assert.has_error(function()
      crypto.new("short")
    end)
  end)

  it("caches aes instances per key", function()
    assert.is_same(crypto.new(KEY), crypto.new(KEY))
  end)
end)
