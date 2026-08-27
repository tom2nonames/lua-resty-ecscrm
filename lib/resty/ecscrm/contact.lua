--- EC Open API v2 企业联系人域
-- 文档: https://open.workec.com/newdoc/（接口文档 / 12. 企业联系人）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

--- 新增企业联系人
-- @param params table {optUserId, crmId, crmContactBookVO={name, mobile, email, ...}}
-- @return data Long 企业联系人 id
function _M.add(self, params, opts)
    return self._client:request("POST", "/v2/contactbook/add", params, opts)
end

--- 删除企业联系人
function _M.delete(self, params, opts)
    return self._client:request("POST", "/v2/contactbook/delete", params, opts)
end

--- 更新企业联系人
function _M.update(self, params, opts)
    return self._client:request("POST", "/v2/contactbook/update", params, opts)
end

--- 查询企业联系人
function _M.list(self, params, opts)
    return self._client:request("POST", "/v2/contactbook/list", params, opts)
end

return _M
