--- EC Open API v2 自定义字段适配
-- 读接口返回的 fieldInfos/fields 是原始字符串（如 "1|10000"、"1810844,1810855"），
-- 本模块按字段定义（getFieldMapping 等接口返回的 fieldType）自动解析为结构化数据，
-- 业务方无需手工处理。
--
-- 字段类型枚举（官方文档，注意字段定义接口返回的字段名是 filedType，拼写同官方）:
--   1 文本 / 6 时间 / 7 货币 / 8 下拉 / 9 单选 / 10 复选 / 11 下拉+文本 / 12 手机 /
--   13 邮箱 / 14 电话 / 15 多级联动 / 16 微信 / 17 超链接 / 18 数值 / 19 用户 / 20 编号
--
-- 参考文档: https://open.workec.com/newdoc/doc/2TpgKTWyDi（自定义字段说明）
local util = require "resty.ecscrm.util"

local _M = {}

--- 字段类型
_M.FIELD_TYPE = {
    TEXT        = 1,
    TIME        = 6,
    MONEY       = 7,
    SELECT      = 8,
    RADIO       = 9,
    CHECKBOX    = 10,
    SELECT_TEXT = 11,
    PHONE       = 12,
    EMAIL       = 13,
    TEL         = 14,
    CASCADE     = 15,
    WECHAT      = 16,
    URL         = 17,
    NUMBER      = 18,
    USER        = 19,
    SERIAL      = 20,
}

--- 货币类型码 -> ISO 代码（写入/读取格式 "货币类型|金额"）
_M.CURRENCY = {
    [1]  = "CNY", [2]  = "HKD", [3]  = "MOP", [4]  = "TWD", [5]  = "JPY",
    [6]  = "USD", [7]  = "GBP", [8]  = "EUR", [9]  = "THB", [10] = "VND",
    [11] = "KRW", [12] = "SGD", [13] = "CAD", [14] = "FRF", [15] = "AUD",
    [16] = "SUR", [17] = "CHF", [18] = "DEM", [19] = "OTHER",
}

--- 各类自定义字段定义获取端点（kind -> 方法/路径）
local DEF_ENDPOINTS = {
    customer = { method = "GET",  path = "/v2/config/getFieldMapping" },
    contact  = { method = "GET",  path = "/v2/config/getBookFieldMapping" },
    order    = { method = "GET",  path = "/v2/sales/getSalesFieldMapping" },
    product  = { method = "GET",  path = "/v2/sales/getProductFieldMapping" },
    lead     = { method = "POST", path = "/v2/clue/getCustomField" },
    cascade  = { method = "POST", path = "/v2/customer/getCasCadeFieldMapping" },
}

--- 响应中的自定义字段容器 key（各模块通用探测）
local CONTAINER_KEYS = { "fieldInfos", "fields", "customFields" }
local LIST_KEYS = { "list", "customerInfoList", "rows", "records" }

local DEFAULT_TTL = 600 * 1000    -- 字段定义缓存 10 分钟
local DEFAULT_KEY_REFRESH = 300   -- 字段键映射刷新频率（秒）

--- 自定义字段键映射涉及的模块（flat 映射时统一应用）
local ALL_KINDS = { "customer", "contact", "order", "product", "lead" }

--- 规范化字段定义列表 -> { [fieldId]=定义 }
-- 兼容各模块接口的键名/结构差异:
--   客户 getFieldMapping:      {fieldId, fieldName, filedType, fieldParam=[{paramId,paramName}]}
--   联系人 getBookFieldMapping: {id, text, type, params=[{id,name}]}
--   订单/产品 getSales/ProductFieldMapping: 分组结构 {groupId, groupName, fields=[{id,name,type,params=[{id,value}]}]}
--     —— 分组结构会自动展开为平铺列表
-- @param defs table|nil 字段定义接口返回的 data
-- @return table { [tostring(fieldId)] = {field_id, field_name, field_type, options={id->name}, stype?, raw} }
function _M.normalize_defs(defs)
    local out = {}
    if type(defs) ~= "table" then return out end

    -- 订单/产品分组结构: [{groupId, groupName, fields=[...]}] -> 平铺
    if defs[1] ~= nil and type(defs[1]) == "table" and defs[1].fields ~= nil then
        local flat = {}
        for _, group in ipairs(defs) do
            if type(group.fields) == "table" then
                for _, f in ipairs(group.fields) do
                    f._group_id = group.groupId
                    f._group_name = group.groupName
                    flat[#flat + 1] = f
                end
            end
        end
        defs = flat
    end

    for _, d in ipairs(defs) do
        if type(d) == "table" then
            local fid = d.fieldId or d.id
            local fname = d.fieldName or d.text or d.name
            local ftype = d.fieldType or d.filedType or d.type
            if fid ~= nil then
                local def = {
                    field_id   = fid,
                    field_name = fname or "",
                    field_type = tonumber(ftype),
                    stype      = d.stype,   -- 订单: 0=自定义字段, 1+ 基础/主题/客户等
                    group_id   = d._group_id,
                    group_name = d._group_name,
                    raw        = d,
                }
                -- 选项参数: fieldParam[{paramId,paramName}] / params[{id,name}] / params[{id,value}] / params[{key,value}]
                local params = d.fieldParam or d.params
                if type(params) == "table" then
                    local opts = {}
                    for _, p in ipairs(params) do
                        if type(p) == "table" then
                            local pid = p.paramId or p.id or p.key
                            local pname = p.paramName or p.name or p.value
                            if pid ~= nil then
                                opts[tostring(pid)] = pname or tostring(pid)
                            end
                        end
                    end
                    def.options = opts
                end
                out[tostring(fid)] = def
            end
        end
    end
    return out
end

--- 从级联字段定义中递归收集 id -> 名称 映射（形状未知，通用探测 id/name 对）
-- @param cascade_defs any getCasCadeFieldMapping 返回的 data
-- @return table { [tostring(id)] = name }
function _M.collect_names(cascade_defs)
    local names = {}
    local function walk(node)
        if type(node) ~= "table" then return end
        local id = node.paramId or node.id or node.fieldId or node.cascadeId
        local name = node.paramName or node.name or node.fieldName or node.cascadeName
        if id ~= nil and name ~= nil then
            names[tostring(id)] = tostring(name)
        end
        for _, v in pairs(node) do
            walk(v)
        end
    end
    walk(cascade_defs)
    return names
end

--- 适配单个自定义字段值
-- @param def table|nil 字段定义（nil 或未知类型时原样返回）
-- @param raw any 原始值
-- @param cascade_names table|nil 级联 id->名称 映射
-- @return any 结构化值
function _M.adapt_value(def, raw, cascade_names)
    if raw == nil then return nil end
    if type(raw) ~= "string" then
        -- 数字等直接透传
        return raw
    end
    if not def then return raw end

    local t = def.field_type
    if t == _M.FIELD_TYPE.MONEY then
        local code, amount = raw:match("^(%d+)|(.+)$")
        if code then
            return {
                currency_code = tonumber(code),
                currency      = _M.CURRENCY[tonumber(code)] or code,
                amount        = tonumber(amount) or amount,
            }
        end
        return { amount = tonumber(raw) or raw }

    elseif t == _M.FIELD_TYPE.SELECT or t == _M.FIELD_TYPE.RADIO then
        local id = raw:match("^(%d+)$")
        if id then
            return { option_id = tonumber(id), option_name = def.options and def.options[id] }
        end
        return raw

    elseif t == _M.FIELD_TYPE.CHECKBOX then
        local out = {}
        for id in raw:gmatch("(%d+)") do
            out[#out + 1] = {
                option_id   = tonumber(id),
                option_name = def.options and def.options[id],
            }
        end
        return out

    elseif t == _M.FIELD_TYPE.SELECT_TEXT then
        local id, text = raw:match("^(%d+)|(.+)$")
        if id then
            return {
                option_id   = tonumber(id),
                option_name = def.options and def.options[id],
                text        = text,
            }
        end
        return raw

    elseif t == _M.FIELD_TYPE.PHONE then
        local code, num = raw:match("^([^|]+)|(.+)$")
        if code then
            return { country_code = code, number = num }
        end
        return raw

    elseif t == _M.FIELD_TYPE.CASCADE then
        local ids = {}
        for id in raw:gmatch("(%d+)") do
            ids[#ids + 1] = tonumber(id)
        end
        local names
        if cascade_names then
            names = {}
            for _, id in ipairs(ids) do
                names[#names + 1] = cascade_names[tostring(id)]
            end
        end
        return { ids = ids, names = names }

    elseif t == _M.FIELD_TYPE.NUMBER then
        local n = tonumber(raw)
        return n or raw
    end

    -- 文本/时间/邮箱/电话/微信/超链接/用户/编号 等：原样返回
    return raw
end

--- 规范化字段键映射（key/value 均转字符串）
-- @param map table { [fieldId] = 业务键 }
-- @return table { [tostring(fieldId)] = tostring(业务键) }
function _M.normalize_key_map(map)
    local out = {}
    if type(map) ~= "table" then return out end
    for k, v in pairs(map) do
        out[tostring(k)] = tostring(v)
    end
    return out
end

--- 获取（按频率缓存）自定义字段键映射
-- 通过 config.field_key_loader（自定义函数）拉取，在指定频率内只拉取一次并缓存。
-- loader 返回两种形态:
--   1) 分模块: { customer={[fieldId]=键}, contact={...}, order={...}, product={...} }
--   2) flat:   { [fieldId]=键 }（应用于所有模块）
-- loader 失败时不缓存结果，但记录尝试时间，按刷新频率重试（避免打爆自定义源）。
-- @param client table
-- @param kind string customer|contact|order|product|lead
-- @return table|nil 该模块的 { [fieldId]=业务键 } 映射（未配置 loader 时为 nil）
function _M.get_field_keys(client, kind)
    local loader = client.config.field_key_loader
    if type(loader) ~= "function" then return nil end

    local refresh = client.config.field_key_refresh or DEFAULT_KEY_REFRESH
    local cache = client._field_keys_cache
    if not cache then
        cache = {}
        client._field_keys_cache = cache
    end

    local now_s = util.now_ms(client) / 1000
    if cache.last_attempt and (now_s - cache.last_attempt) < refresh then
        return cache.data and cache.data[kind]
    end
    cache.last_attempt = now_s

    local ok, data = pcall(loader, client)
    if not ok or type(data) ~= "table" then
        cache.data = nil
        ngx.log(ngx.WARN, "ecscrm: field_key_loader failed: ", tostring(data))
        return nil
    end

    local normalized = {}
    local per_module = data.customer or data.contact or data.order or data.product
    if per_module then
        for mod, map in pairs(data) do
            if type(map) == "table" then
                normalized[mod] = _M.normalize_key_map(map)
            end
        end
    else
        local flat = _M.normalize_key_map(data)
        for _, mod in ipairs(ALL_KINDS) do
            normalized[mod] = flat
        end
    end
    cache.data = normalized
    return cache.data[kind]
end

--- 适配字段容器（fieldInfos/fields/customFields）
-- 输入两种形态:
--   map:  { [fieldId] = 值 }
--   array: [ {fieldId: 值}, {fieldId: 值}, ... ]（客户 fieldInfos 的形态）
-- 输出: 富记录数组（ipairs 可遍历），同时支持按 fieldId 或业务键（field_key）索引
-- @param field_keys table|nil 键映射 { [fieldId]=业务键 }
function _M.adapt_container(container, defs, cascade_names, field_keys)
    if type(container) ~= "table" then return container end
    if next(container) == nil then return container end

    -- 统一为 raw_map
    local raw_map = {}
    local is_array = false
    for k, v in pairs(container) do
        if type(k) == "number" and type(v) == "table" then
            is_array = true
            break
        end
    end
    if is_array then
        for _, item in ipairs(container) do
            if type(item) == "table" then
                for fid, val in pairs(item) do
                    raw_map[tostring(fid)] = val
                end
            end
        end
    else
        for fid, val in pairs(container) do
            raw_map[tostring(fid)] = val
        end
    end

    local out = {}
    local records = {}
    for fid, raw in pairs(raw_map) do
        local def = defs and defs[fid]
        local mapped = field_keys and field_keys[fid]
        records[#records + 1] = {
            field_id   = tonumber(fid) or fid,
            field_key  = mapped or fid,  -- 业务键（自定义映射；无映射时用原始 fieldId）
            field_name = def and def.field_name or "",
            field_type = def and def.field_type,
            value      = _M.adapt_value(def, raw, cascade_names),
            raw        = raw,
        }
    end
    table.sort(records, function(a, b) return tostring(a.field_id) < tostring(b.field_id) end)
    for _, r in ipairs(records) do
        out[#out + 1] = r
        out[r.field_id] = r
        out[tostring(r.field_id)] = r
        if r.field_key then
            out[r.field_key] = r
        end
    end
    return out
end

--- 获取（并缓存）字段定义
-- @param client table
-- @param kind string customer|contact|order|product|lead|cascade
-- @return boolean ok
-- @return table|nil defs 规范化定义
-- @return table|nil cascade_names（kind=cascade 时返回 id->名称 映射）
function _M.get_defs(client, kind)
    local ep = DEF_ENDPOINTS[kind]
    if not ep then return false end
    local cache = client._field_defs_cache
    if not cache then
        cache = {}
        client._field_defs_cache = cache
    end
    local now = util.now_ms(client)
    local ttl = client.config.defs_ttl or DEFAULT_TTL
    local entry = cache[kind]
    if entry and (now - entry.fetched_at) < ttl then
        return true, entry.defs, entry.cascade
    end

    local data, err = client:request(ep.method, ep.path, nil)
    if err then
        ngx.log(ngx.WARN, "ecscrm: fetch field defs failed (", kind, "): ",
            tostring(err.code), " ", tostring(err.msg))
        return false
    end

    local defs = _M.normalize_defs(data)
    local cascade
    if kind == "cascade" then
        cascade = _M.collect_names(data)
    end
    cache[kind] = { defs = defs, cascade = cascade, fetched_at = now }
    return true, defs, cascade
end

--- 定义中是否存在多级联动字段（需要级联数据解析名称）
-- @param defs table 规范化定义
-- @return boolean
function _M.needs_cascade(defs)
    if type(defs) ~= "table" then return false end
    for _, def in pairs(defs) do
        if def.field_type == _M.FIELD_TYPE.CASCADE then
            return true
        end
    end
    return false
end

--- 自动适配读接口响应中的自定义字段（fail-open：定义拉取失败时原样返回）
-- @param client table
-- @param kind string customer|contact|order|product|lead
-- @param data any 读接口返回的 data（记录、记录数组、或含 list 的包装）
-- @return any 适配后的 data
function _M.maybe_adapt(client, kind, data)
    if type(data) ~= "table" then return data end
    if client.config.adapt_fields == false then return data end

    local ok, defs = _M.get_defs(client, kind)
    if not ok then return data end

    -- 自定义字段键映射（config.field_key_loader 按频率缓存）
    local field_keys = _M.get_field_keys(client, kind)

    local cascade_names
    if _M.needs_cascade(defs) then
        local ok2, _, names = _M.get_defs(client, "cascade")
        if ok2 then cascade_names = names end
    end

    -- 定位记录列表
    local records
    local is_list_wrapper = false
    for _, k in ipairs(LIST_KEYS) do
        if type(data[k]) == "table" then
            records = data[k]
            is_list_wrapper = true
            break
        end
    end
    if not records then
        if data[1] ~= nil then
            records = data  -- 纯数组
        else
            records = { data }  -- 单条记录
        end
    end

    for _, record in ipairs(records) do
        if type(record) == "table" then
            for _, key in ipairs(CONTAINER_KEYS) do
                if type(record[key]) == "table" then
                    record[key] = _M.adapt_container(record[key], defs, cascade_names, field_keys)
                end
            end
        end
    end
    return data
end

return _M
