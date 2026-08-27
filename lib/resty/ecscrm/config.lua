--- EC Open API v2 配置相关域（自定义字段/业务组/来源/进展/标签信息）
-- 文档: https://open.workec.com/newdoc/（接口文档 / 7. 配置相关接口）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

--- 企业联系人自定义字段
function _M.get_book_field_mapping(self, params, opts)
    return self._client:request("GET", "/v2/config/getBookFieldMapping", params, opts)
end

--- 获取业务组信息
function _M.get_pubic_pond(self, params, opts)
    return self._client:request("GET", "/v2/config/getPubicPond", params, opts)
end

--- 获取客户字段分组
function _M.get_field_groups(self, params, opts)
    return self._client:request("GET", "/v2/config/getFieldGroups", params, opts)
end

--- 获取客户自定义字段
function _M.get_field_mapping(self, params, opts)
    return self._client:request("GET", "/v2/config/getFieldMapping", params, opts)
end

--- 获取客户进展信息
function _M.get_stages(self, params, opts)
    return self._client:request("GET", "/v2/config/getStages", params, opts)
end

--- 获取来源信息
function _M.get_channel_source(self, params, opts)
    return self._client:request("GET", "/v2/customer/getChannelSource", params, opts)
end

--- 获取标签信息
function _M.get_label_info(self, params, opts)
    return self._client:request("GET", "/v2/config/getLabelInfo", params, opts)
end

--- 获取级联字段信息（多级联动自定义字段的选项层级）
function _M.get_cas_cade_field_mapping(self, params, opts)
    return self._client:request("POST", "/v2/customer/getCasCadeFieldMapping", params, opts)
end

return _M
