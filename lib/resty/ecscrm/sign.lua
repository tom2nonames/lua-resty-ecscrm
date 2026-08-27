--- EC Open API v2 签名算法
-- X-Ec-Sign = UPPER(MD5("appId=<appId>&appSecret=<secret>&timeStamp=<ms>"))
-- 参数名区分大小写，顺序不可更改；timeStamp 为毫秒级；签名有效期 120 秒。
-- 参考文档: https://open.workec.com/newdoc/doc/1hzrmo5Kq
local _M = {}

local md5 = ngx.md5

--- 拼接签名源串（key 恒为 appSecret；第三方 Token 签名时 value 传 token）
-- @param app_id string 应用 ID
-- @param secret string appSecret 或第三方 token
-- @param timestamp_ms number|string 毫秒时间戳
-- @return string
local function sign_string(app_id, secret, timestamp_ms)
    return "appId=" .. app_id .. "&appSecret=" .. secret
        .. "&timeStamp=" .. tostring(timestamp_ms)
end

--- 计算签名
-- @param app_id string
-- @param secret string
-- @param timestamp_ms number|string
-- @return string 大写 MD5 十六进制
local function sign(app_id, secret, timestamp_ms)
    return md5(sign_string(app_id, secret, timestamp_ms)):upper()
end

_M.sign = sign
_M.sign_string = sign_string

return _M
