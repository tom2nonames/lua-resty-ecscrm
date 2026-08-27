--- EC Open API v2 汇营销（线索）域
-- 文档: https://open.workec.com/newdoc/（接口文档 / 14. 汇营销）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

--- 录入线索（支持 AES 加密传输，opts={aes=true}）
function _M.import(self, params, opts)
    return self._client:request("POST", "/v2/clue/import", params, opts)
end

--- 获取线索的自定义字段
function _M.get_custom_field(self, params, opts)
    return self._client:request("POST", "/v2/clue/getCustomField", params, opts)
end

--- 获取自定义字段子选项信息
function _M.get_custom_field_child_params(self, params, opts)
    return self._client:request("POST", "/v2/clue/getCustomFieldChildParams", params, opts)
end

return _M
