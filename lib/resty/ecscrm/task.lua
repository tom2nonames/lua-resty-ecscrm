--- EC Open API v2 异步任务域
-- 文档: https://open.workec.com/newdoc/（接口文档 / 6. 异步任务接口）
-- taskStatus: 0=等待, 1=执行中, 2=成功, 3=失败, 4=删除
local _M = {}

local TASK_DONE = 2
local TASK_FAILED = 3

local DEFAULT_INTERVAL = 2   -- 秒
local DEFAULT_TIMEOUT = 300  -- 秒

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

--- 创建异步任务
-- @param params table 任务参数（如导出条件）
-- @return data 含 taskId
function _M.create(self, params, opts)
    return self._client:request("POST", "/v2/asynchronization/create", params, opts)
end

--- 查询异步任务
-- @param params table {taskId=...}
function _M.query(self, params, opts)
    return self._client:request("POST", "/v2/asynchronization/query", params, opts)
end

--- 轮询等待任务完成（taskStatus==2）
-- @param task_id number 任务 ID
-- @param opts table|nil {interval=秒, timeout=秒, request_opts=透传给查询请求的 opts}
-- @return data|nil 任务数据（含 taskStatus / file 文件路径）
-- @return table|nil err（超时返回 -5 本地错误；任务失败返回业务错误）
function _M.wait_task(self, task_id, opts)
    opts = opts or {}
    local interval = opts.interval or DEFAULT_INTERVAL
    local timeout = opts.timeout or DEFAULT_TIMEOUT
    local deadline = (self._client.config.now_fn
        and self._client.config.now_fn() or (ngx.now() * 1000)) + timeout * 1000

    while true do
        local data, err = self._client:request("POST", "/v2/asynchronization/query",
            { taskId = task_id }, opts.request_opts)
        if err then
            return nil, err
        end
        local status = tonumber(data and data.taskStatus)
        if status == TASK_DONE then
            return data, nil
        end
        if status == TASK_FAILED then
            return nil, require("resty.ecscrm.errors").new_error(
                data.taskStatus, "async task failed: " .. tostring(data.taskName or task_id),
                nil, "business", { task_id = task_id })
        end
        if status ~= 0 and status ~= 1 then
            return nil, require("resty.ecscrm.errors").new_error(
                status or -99, "async task unexpected status", nil, "business",
                { task_id = task_id })
        end
        if (self._client.config.now_fn and self._client.config.now_fn()
            or (ngx.now() * 1000)) >= deadline then
            return nil, require("resty.ecscrm.errors").new_error(-5,
                "async task wait timeout after " .. timeout .. "s", nil, "network",
                { task_id = task_id })
        end
        if ngx and ngx.sleep then
            ngx.sleep(interval)
        else
            local start = os.clock()
            while os.clock() - start < interval do end
        end
    end
end

return _M
