--- 回调 SHA256 签名（新版推送）
-- 主动推送回调文档仅说明使用 SHA256（Ec-Access-Sign），未给出算法细节；
-- 这里按与 MD5 相同的拼接约定实现（appId=..&appSecret=..&timeStamp=..，SHA256 hex 大写），
-- 可通过 client.config.sha256_verify 覆盖为官方实际算法。
local resty_sha256 = require "resty.sha256"
local resty_string = require "resty.string"

local _M = {}

local function sha256_hex(s)
    local inst = resty_sha256:new()
    inst:update(s)
    return resty_string.to_hex(inst:final())
end

--- 计算签名
-- @param app_id string
-- @param secret string
-- @param timestamp_ms number|string
-- @return string 大写 SHA256 十六进制
function _M.sign(app_id, secret, timestamp_ms)
    local s = "appId=" .. app_id .. "&appSecret=" .. secret
        .. "&timeStamp=" .. tostring(timestamp_ms)
    return sha256_hex(s):upper()
end

return _M
