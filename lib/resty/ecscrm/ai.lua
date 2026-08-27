--- EC Open API v2 AI 相关域
-- 文档: https://open.workec.com/newdoc/（接口文档 / 17.AI相关接口）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

--- 上传沟通数据 AI 分析
function _M.upload_analysis(self, params, opts)
    return self._client:request("POST", "/v2/customer/file/content/upload", params, opts)
end

--- 查询沟通分析数据
function _M.analysis_page_list(self, params, opts)
    return self._client:request("POST", "/v2/customer/file/content/analysis/page/list", params, opts)
end

return _M
