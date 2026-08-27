--- 通用工具
local cjson = require "cjson.safe"

local _M = {}

--- 当前毫秒时间戳（可用 client.config.now_fn 注入以便测试）
-- @param client table|nil
-- @return number
function _M.now_ms(client)
    if client and client.config and client.config.now_fn then
        return client.config.now_fn()
    end
    if ngx and ngx.now then
        return math.floor(ngx.now() * 1000)
    end
    return os.time() * 1000
end

--- JSON 编码（失败返回 nil + err）
function _M.encode(t)
    return cjson.encode(t)
end

--- JSON 解码（失败返回 nil + err）
function _M.decode(s)
    return cjson.decode(s)
end

--- 简单深拷贝（仅支持 table 与标量，无循环引用）
function _M.deepcopy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do
        out[k] = _M.deepcopy(v)
    end
    return out
end

--- URL 编码
function _M.escape_uri(s)
    if ngx and ngx.escape_uri then
        return ngx.escape_uri(s)
    end
    return (tostring(s):gsub("([^%w%-%._~])", function(c)
        return string.format("%%%02X", string.byte(c))
    end))
end

--- 构造 GET 查询串（跳过 nil 值）
-- @param params table|nil
-- @return string
function _M.build_query(params)
    if not params then return "" end
    local parts = {}
    for k, v in pairs(params) do
        if v ~= nil then
            if type(v) == "table" then
                v = cjson.encode(v)
            end
            parts[#parts + 1] = _M.escape_uri(tostring(k)) .. "=" .. _M.escape_uri(tostring(v))
        end
    end
    table.sort(parts)
    return table.concat(parts, "&")
end

--- 判断表是否为空
function _M.is_empty(t)
    return not t or next(t) == nil
end

--- 构造 multipart/form-data 请求体
-- @param fields table 表单字段（string/number 值）
-- @param files table 文件列表，元素为
--   {name=文件名, content=文件内容字符串, content_type=?} 或 {path=本地文件路径}
-- @return string body, string content_type（含 boundary）
function _M.build_multipart(fields, files)
    local pid = ngx.worker and ngx.worker.pid and ngx.worker.pid() or 0
    local boundary = "----ecscrm" .. tostring(math.floor(ngx.now() * 1000)) .. tostring(pid)
    local parts = {}

    local function add_field(name, value)
        parts[#parts + 1] = "--" .. boundary .. "\r\n"
        parts[#parts + 1] = 'Content-Disposition: form-data; name="' .. name .. '"\r\n\r\n'
        parts[#parts + 1] = tostring(value) .. "\r\n"
    end

    local function add_file(file)
        local field_name = file.field_name or "file"
        local name = file.name or "file"
        local content_type = file.content_type or "application/octet-stream"
        local content = file.content
        if not content and file.path then
            local f, err = io.open(file.path, "rb")
            if not f then
                error("cannot read upload file " .. tostring(file.path) .. ": " .. tostring(err))
            end
            content = f:read("*a")
            f:close()
        end
        assert(content ~= nil, "upload file requires content or path")
        parts[#parts + 1] = "--" .. boundary .. "\r\n"
        parts[#parts + 1] = 'Content-Disposition: form-data; name="' .. field_name .. '"; filename="'
            .. name .. '"\r\n'
        parts[#parts + 1] = "Content-Type: " .. content_type .. "\r\n\r\n"
        parts[#parts + 1] = content .. "\r\n"
    end

    if fields then
        for k, v in pairs(fields) do
            if v ~= nil then
                add_field(k, v)
            end
        end
    end
    if files then
        for _, f in ipairs(files) do
            add_file(f)
        end
    end
    parts[#parts + 1] = "--" .. boundary .. "--\r\n"

    return table.concat(parts), "multipart/form-data; boundary=" .. boundary
end

return _M
