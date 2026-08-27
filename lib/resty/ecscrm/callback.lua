--- EC Open API v2 主动推送接收端
-- EC 数据变更后 POST 到回调地址，携带签名头；接收方需 5 秒内返回 HTTP 200。
-- 参考文档: https://open.workec.com/newdoc/doc/1jTSbKY3c（主动推送）
--           https://open.workec.com/newdoc/doc/30ksnVNELb（主动推送回调）
local cjson = require "cjson.safe"
local sign = require "resty.ecscrm.sign"
local errors = require "resty.ecscrm.errors"
local util = require "resty.ecscrm.util"

local _M = {}

local DEFAULT_SKEW_MS = 30000  -- 时间戳允许偏差（默认 ±30 秒）

function _M.new(client)
    return setmetatable({
        _client = client,
        _handlers = {},
    }, { __index = _M })
end

--- 注册推送处理器
-- @param push_type number|table|string 推送类型（见 enums.PUSH_TYPE），或 "*" 表示全部
-- @param handler function(decoded_body) 返回 false + err 表示处理失败（将导致 EC 记为推送失败）
-- @return self
function _M.on(self, push_type, handler)
    assert(type(handler) == "function", "handler must be a function")
    if type(push_type) == "table" then
        for _, t in ipairs(push_type) do
            self._handlers[t] = handler
        end
    else
        self._handlers[push_type] = handler
    end
    return self
end

--- 校验推送签名与时间戳
-- @param headers table ngx.req.get_headers() 结果（大小写不敏感读取）
-- @return boolean ok
-- @return table|nil err
function _M.verify(self, headers)
    local cfg = self._client.config
    local now = util.now_ms(self._client)

    local ts = tonumber(headers["X-Ec-TimeStamp"] or headers["x-ec-timestamp"])
    if not ts then
        return nil, errors.new_error(-20, "push: missing X-Ec-TimeStamp", nil, "auth")
    end
    local skew = cfg.push_skew_ms or DEFAULT_SKEW_MS
    if math.abs(now - ts) > skew then
        return nil, errors.new_error(-21, "push: timestamp out of window", nil, "auth")
    end

    local md5_sign = headers["X-Ec-Sign"] or headers["x-ec-sign"]
    if md5_sign then
        local expected = sign.sign(cfg.app_id, cfg.app_secret, ts)
        if md5_sign ~= expected then
            return nil, errors.new_error(-22, "push: invalid MD5 signature", nil, "auth")
        end
        return true
    end

    local sha256_sign = headers["Ec-Access-Sign"] or headers["ec-access-sign"]
    if sha256_sign then
        local access_ts = tonumber(headers["Ec-Access-Time"] or headers["ec-access-time"]) or ts
        if math.abs(now - access_ts) > skew then
            return nil, errors.new_error(-21, "push: ec-access-time out of window", nil, "auth")
        end
        if cfg.sha256_verify then
            local ok = cfg.sha256_verify(sha256_sign, access_ts, cfg)
            if not ok then
                return nil, errors.new_error(-23, "push: invalid SHA256 signature", nil, "auth")
            end
            return true
        end
        -- 内置默认实现：与 MD5 相同拼接串，改用 SHA256（文档未给出算法细节，可经 config.sha256_verify 覆盖）
        local expected = require("resty.ecscrm.sign_sha256").sign(cfg.app_id, cfg.app_secret, access_ts)
        if sha256_sign ~= expected then
            return nil, errors.new_error(-23, "push: invalid SHA256 signature", nil, "auth")
        end
        return true
    end

    return nil, errors.new_error(-25, "push: missing signature header", nil, "auth")
end

--- 按 type 分发到已注册处理器（不含响应写入）
-- @param decoded table 解码后的推送 body
-- @return boolean ok
-- @return table|nil err
function _M._dispatch(self, decoded)
    local ptype = tonumber(decoded.type)
    local handler = self._handlers[ptype] or self._handlers["*"]
    if handler then
        local ok, err = handler(decoded)
        if ok == false then
            if type(err) == "string" then
                err = errors.new_error(-27, "push handler failed: " .. err, nil, "business")
            end
            return nil, err
        end
    end
    return true
end

--- 处理一次推送（供 content_by_lua 调用；已写响应）
-- 用法:
--   content_by_lua_block {
--       local ecscrm = require "resty.ecscrm"
--       local client = ecscrm.new({...})
--       client.callback:on(ecscrm.enums.PUSH_TYPE.ADD_CUSTOMER, function(body)
--           -- 落库/处理
--           return true
--       end)
--       client.callback:handle()
--   }
-- @return boolean ok
-- @return table|nil err
function _M.handle(self)
    local ok, err = self:verify(ngx.req.get_headers())
    if not ok then
        ngx.status = 403
        ngx.header.content_type = "application/json"
        ngx.say(cjson.encode({ code = err.code, msg = err.msg }))
        return nil, err
    end

    ngx.req.read_body()
    local body = ngx.req.get_body_data()
    if not body then
        -- 大 body（如 type=203 的 talkInfo 可超 10KB）会缓冲到临时文件
        local f = ngx.req.get_body_file()
        if f then
            local fh, err = io.open(f, "rb")
            if fh then
                body = fh:read("*a")
                fh:close()
            else
                ngx.log(ngx.ERR, "push: cannot read body file: ", tostring(err))
            end
        end
    end
    local decoded = body and cjson.decode(body)
    if type(decoded) ~= "table" or not decoded.type then
        ngx.status = 400
        ngx.header.content_type = "application/json"
        ngx.say(cjson.encode({ code = -26, msg = "push: invalid body" }))
        return nil, errors.new_error(-26, "push: invalid body", nil, "protocol")
    end

    local ok2, err2 = self:_dispatch(decoded)
    if not ok2 then
        -- 处理失败：返回非 200，EC 将记录为推送失败（可用查询主动推送接口排查）
        ngx.status = 500
        ngx.header.content_type = "application/json"
        ngx.say(cjson.encode({ code = -27, msg = "push handler failed: " .. tostring(err2 and err2.msg or "") }))
        return nil, err2
    end

    ngx.status = 200
    ngx.header.content_type = "application/json"
    ngx.say(cjson.encode({ msg = "操作成功", code = 200 }))
    return true
end

return _M
