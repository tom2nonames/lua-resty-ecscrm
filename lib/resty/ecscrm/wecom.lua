--- EC Open API v2 企业微信版域
-- 文档: https://open.workec.com/newdoc/（接口文档 / 16. EC 企业微信版）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

--- 注册企业使用自建应用
function _M.selfbuilt_register(self, params, opts)
    return self._client:request("POST", "/v2/selfbuilt/register", params, opts)
end

--- 根据加微信任务项 id 获取手机号
function _M.get_phone_by_item_id(self, params, opts)
    return self._client:request("POST", "/v2/addwechat/getPhoneByItemId", params, opts)
end

return _M
