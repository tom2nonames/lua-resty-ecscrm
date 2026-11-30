--- EC Open API v2 沟通记录 & 轨迹域
-- 文档: https://open.workec.com/newdoc/（接口文档 / 4. 沟通记录 & 轨迹）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

--- 导出跟进记录
function _M.find_user_trajectory(self, params, opts)
    return self._client:request("POST", "/v2/trajectory/findUserTrajectory", params, opts)
end

--- 导出历史跟进记录
function _M.find_history_user_trajectory(self, params, opts)
    return self._client:request("POST", "/v2/trajectory/findHistoryUserTrajectory", params, opts)
end

--- 批量添加跟进记录（单次 ≤200 条，逐条返回 errCode/errMsg）
function _M.save_user_trajectory(self, params, opts)
    return self._client:request("POST", "/v2/trajectory/saveUserTrajectory", params, opts)
end

--- 分页查询客户轨迹
function _M.get_trajectory(self, params, opts)
    return self._client:request("POST", "/v2/customer/getTrajectory", params, opts)
end

--- 添加电话记录（支持批量）
function _M.add_tel_record(self, params, opts)
    return self._client:request("POST", "/v2/record/addTelRecord", params, opts)
end

--- 导出历史电话记录（支持 2017 年至今，部门/员工/时间维度筛选）
function _M.tel_record_history_query(self, params, opts)
    return self._client:request("POST", "/v2/record/telRecordHistoryQuery", params, opts)
end

--- 电话外呼
-- 返回码参考 errors.CODE_MSG / 电话外呼子码（2051+子码）
function _M.call(self, params, opts)
    return self._client:request("POST", "/v2/record/call", params, opts)
end

--- 电话空闲用户
function _M.get_free_status_uid(self, params, opts)
    return self._client:request("POST", "/v2/record/getFreeStatusUid", params, opts)
end

--- 第三方外呼通话记录上传
function _M.add_api_tel_record(self, params, opts)
    return self._client:request("POST", "/v2/record/addApiTelRecord", params, opts)
end

--- 获取电话录音
function _M.get_tel_voice(self, params, opts)
    return self._client:request("POST", "/v2/record/getTelVoice", params, opts)
end

return _M
