--- EC Open API v2 加密传输
-- X-Ec-Encryption-Type: AES，body 整体 AES-ECB/PKCS7 加密后 Base64
-- Java 的 AES/ECB/PKCS5Padding 对 16 字节块即 PKCS7，与 resty.aes 默认 padding 一致。
-- 注意：resty.aes 默认会对 key 走 EVP_BytesToKey 派生（与 Java 原样使用密钥不符），
-- 这里通过 identity hash method 让密钥原样生效，与官方示例向量一致。
-- 官方文档示例密钥为 32 字符 ASCII（AES-256）；旧版 Java 示例为 16 字符（AES-128）。
-- 参考文档: https://open.workec.com/newdoc/doc/KeDJo1Wh5
local resty_aes = require "resty.aes"

local _M = {}

local aes_cache = {}

--- 构造 AES 实例（按 key 缓存）
-- @param key string 16/24/32 字节密钥（需向官方申请）
-- @return table resty.aes 实例
function _M.new(key)
    assert(type(key) == "string", "aes key must be a string")
    local key_len = #key
    assert(key_len == 16 or key_len == 24 or key_len == 32,
        "aes key must be 16/24/32 bytes (got " .. key_len .. ")")
    local inst = aes_cache[key]
    if not inst then
        inst = resty_aes:new(key, nil, resty_aes.cipher(key_len * 8, "ecb"), {
            iv = "",
            method = function(k) return k end,  -- 密钥原样使用，不做派生
        })
        aes_cache[key] = inst
    end
    return inst
end

--- AES 加密 + Base64
-- @param key string 密钥
-- @param plain string 明文
-- @return string base64 密文
function _M.encrypt_b64(key, plain)
    return ngx.encode_base64(_M.new(key):encrypt(plain))
end

--- Base64 密文解密
-- @param key string 密钥
-- @param cipher_b64 string base64 密文
-- @return string|nil 明文（失败返回 nil）
function _M.decrypt_b64(key, cipher_b64)
    return _M.new(key):decrypt(ngx.decode_base64(cipher_b64))
end

return _M
