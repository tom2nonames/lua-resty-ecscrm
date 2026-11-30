--- EC Open API v2 客户标签管理域
-- 文档: https://open.workec.com/newdoc/（接口文档 / 11. 客户标签管理）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

--- 创建标签
function _M.add_label(self, params, opts)
    return self._client:request("POST", "/v2/label/addLabel", params, opts)
end

--- 创建标签分组
function _M.add_label_group(self, params, opts)
    return self._client:request("POST", "/v2/label/addLabelGroup", params, opts)
end

--- 更新客户标签
function _M.update(self, params, opts)
    return self._client:request("POST", "/v2/label/update", params, opts)
end

--- 删除客户标签
function _M.delete_crm_labels(self, params, opts)
    return self._client:request("POST", "/v2/label/deleteCrmLabels", params, opts)
end

--- 修改标签分组名称
function _M.update_label_group_name(self, params, opts)
    return self._client:request("POST", "/v2/label/updateLabelGroupName", params, opts)
end

--- 获取标签信息
function _M.get_label_info(self, params, opts)
    return self._client:request("GET", "/v2/config/getLabelInfo", params, opts)
end

return _M
