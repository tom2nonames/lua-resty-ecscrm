--- EC Open API v2 待办 & 电话任务域（新版）
-- 文档: https://open.workec.com/newdoc/（接口文档 / 15. 新版待办及任务）
-- 注: 任务类接口另有旧版路径 /v2/task/*（参数要求不同，如 query 需 userType），
--     本模块统一使用新版 /v2/newTask/*
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

-- ===== 待办 =====

--- 新建待办
-- 入参 {userId, title?, content?, noticeTime="yyyy-MM-dd HH:mm:ss",
--       crmIds?, exeUserType(1指定成员|2客户跟进人), exeUserIds?, exeType(1邮件|3短信|5电话|6微信|7不限|11拜访), autoMark?}
-- @return data Long 待办 ID（jobId）
function _M.create(self, params, opts)
    return self._client:request("POST", "/v2/todo/create", params, opts)
end

--- 整体编辑待办
-- 入参 {userId, todoId, title, content?, noticeTime, crmIds?, exeUserType, exeUserIds?, exeType, autoMark?}
function _M.update(self, params, opts)
    return self._client:request("POST", "/v2/todo/update", params, opts)
end

--- 查询待办
-- 入参 {userId, userType?, exeStatus(0待执行|1已执行), taskType?, startTime/endTime?, deadlineStart/End?, createFrom?, pageNo, pageSize}
function _M.query(self, params, opts)
    return self._client:request("POST", "/v2/todo/query", params, opts)
end

--- 待办详情
-- 入参 {userId, taskId(待办 ID/jobId)}
function _M.detail(self, params, opts)
    return self._client:request("POST", "/v2/todo/detail", params, opts)
end

--- 查询待办明细
-- 入参 {userId, taskId, exeStatus(0|1), pageNo, pageSize}
function _M.detail_list(self, params, opts)
    return self._client:request("POST", "/v2/todo/detailList", params, opts)
end

--- 更改待办明细状态
-- 入参 {userId, taskId, listIds[], exeType(0改待执行|1自动完成|2手动完成)}
function _M.update_detail_status(self, params, opts)
    return self._client:request("POST", "/v2/todo/updateDetailStatus", params, opts)
end

--- 异步批量创建待办
-- 入参 {userId, taskInfoList[]}（结构参考文档）
function _M.async_create(self, params, opts)
    return self._client:request("POST", "/v2/todo/asyncCreate", params, opts)
end

--- 异步查询待办
-- 入参同 query（文档说明：立即返回列表结果，非状态轮询）
function _M.async_query(self, params, opts)
    return self._client:request("POST", "/v2/todo/asyncQuery", params, opts)
end

-- ===== 电话任务（newTask） =====

--- 新建分配电话任务
-- 入参 {userId, title, fileId, allocationType(2平均|3自定义),
--       allocations[{userId, numberCount}], endTime="yyyy-MM-dd HH:mm:ss"}
-- @return data Long 任务 ID（jobId）
function _M.task_create(self, params, opts)
    return self._client:request("POST", "/v2/newTask/create", params, opts)
end

--- 编辑分配电话任务
function _M.task_update(self, params, opts)
    return self._client:request("POST", "/v2/newTask/update", params, opts)
end

--- 查询任务列表
-- 入参 {userId, userType?, exeStatus(0|1), taskType?, startTime/endTime?, deadlineStart/End?, createFrom?, pageNo, pageSize}
function _M.task_query(self, params, opts)
    return self._client:request("POST", "/v2/newTask/query", params, opts)
end

--- 任务详情
-- 入参 {userId, taskId}
function _M.task_detail(self, params, opts)
    return self._client:request("POST", "/v2/newTask/detail", params, opts)
end

--- 查询任务明细列表
-- 入参 {userId, taskId, exeStatus?, pageNo, pageSize}
function _M.task_detail_list(self, params, opts)
    return self._client:request("POST", "/v2/newTask/detailList", params, opts)
end

--- 更新通话标记
-- 入参 {userId, taskId, itemId(明细 listId), callLabel(1~10)}
function _M.task_update_detail_status(self, params, opts)
    return self._client:request("POST", "/v2/newTask/updateDetailStatus", params, opts)
end

--- 电话任务数据统计
-- 入参 {userId, taskId, executorId?}（不传 executorId 返回整体统计）
function _M.task_data_statistics(self, params, opts)
    return self._client:request("POST", "/v2/newTask/dataStatistics", params, opts)
end

--- 异步批量创建任务
function _M.task_async_create(self, params, opts)
    return self._client:request("POST", "/v2/newTask/asyncCreate", params, opts)
end

--- 异步查询任务
function _M.task_async_query(self, params, opts)
    return self._client:request("POST", "/v2/newTask/asyncQuery", params, opts)
end

return _M
