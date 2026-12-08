--- EC Open API v2 周期任务规则域
-- 文档: https://open.workec.com/newdoc/（接口文档 / 15. 新版待办及任务）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

--- 创建周期任务规则
-- 入参 {userId, ruleName, title?, description?, taskRuleType(8/10/16/17/18/19), taskNum(1..100000),
--       userList[{id, type(0员工|1部门|2全企), name?, face?}],
--       timeSet{repeat="daily|weekly|monthly", number?, skipWeekend?, skipVacation?, times[], dayTime?}, timeLimit?}
function _M.create(self, params, opts)
    return self._client:request("POST", "/v2/taskRule/create", params, opts)
end

--- 更新周期任务规则
function _M.update(self, params, opts)
    return self._client:request("POST", "/v2/taskRule/update", params, opts)
end

--- 查询周期任务规则列表
-- 入参 {userId, taskRuleType?, belongType?(0我创建|1我参与), pageNo, pageSize(1..200)}
function _M.query(self, params, opts)
    return self._client:request("POST", "/v2/taskRule/query", params, opts)
end

--- 获取周期任务规则详情
-- 入参 {userId, ruleId}
function _M.detail(self, params, opts)
    return self._client:request("POST", "/v2/taskRule/detail", params, opts)
end

--- 启用规则
-- 入参 {userId, ruleId}
function _M.enable(self, params, opts)
    return self._client:request("POST", "/v2/taskRule/enable", params, opts)
end

--- 停用规则
-- 入参 {userId, ruleId}
function _M.stop(self, params, opts)
    return self._client:request("POST", "/v2/taskRule/stop", params, opts)
end

--- 删除规则（不可逆）
-- 入参 {userId, ruleId}
function _M.delete(self, params, opts)
    return self._client:request("POST", "/v2/taskRule/delete", params, opts)
end

--- 修改规则周期配置
-- 入参 {userId, ruleId, timeSet{...}}
function _M.update_time_set(self, params, opts)
    return self._client:request("POST", "/v2/taskRule/updateTimeSet", params, opts)
end

--- 修改规则参与人
-- 入参 {userId, ruleId, userList[{id, type, name?, face?}]}
function _M.update_users(self, params, opts)
    return self._client:request("POST", "/v2/taskRule/updateUsers", params, opts)
end

return _M
