--- EC Open API v2 统计相关域 + 统一查询接口
-- 文档: https://open.workec.com/newdoc/（接口文档 / 8. 统计相关接口、3. 统一查询接口）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

-- ===== 统一查询接口（同一端点 /v2/special/select，按参数区分业务） =====
--- 查询指定的某个销售计划
function _M.select_sale_plan(self, params, opts)
    return self._client:request("POST", "/v2/special/select", params, opts)
end
--- 查询客户进展统计（分析客户转化）
function _M.select_customer_progress(self, params, opts)
    return self._client:request("POST", "/v2/special/select", params, opts)
end
--- 查询创建订单数和成交订单数
function _M.select_order_count(self, params, opts)
    return self._client:request("POST", "/v2/special/select", params, opts)
end
--- 销售计划模板
function _M.get_plan_template(self, params, opts)
    return self._client:request("POST", "/v2/plan/getPlanTemplate", params, opts)
end

-- ===== 统计 =====
function _M.phone_digital(self, params, opts)
    return self._client:request("POST", "/v2/statistics/digitalMap/phone", params, opts)
end
function _M.phone_line(self, params, opts)
    return self._client:request("POST", "/v2/statistics/lineGraph/phone", params, opts)
end
function _M.work_effic_digital(self, params, opts)
    return self._client:request("POST", "/v2/statistics/digitalMap/workeffic", params, opts)
end
function _M.work_effic_histogram(self, params, opts)
    return self._client:request("POST", "/v2/statistics/histogram/workeffic", params, opts)
end
function _M.tag_digital(self, params, opts)
    return self._client:request("POST", "/v2/statistics/digitalMap/tag", params, opts)
end
function _M.tag_histogram(self, params, opts)
    return self._client:request("POST", "/v2/statistics/histogram/tag", params, opts)
end
function _M.crm_quantity_digital(self, params, opts)
    return self._client:request("POST", "/v2/statistics/digitalMap/crmQuantity", params, opts)
end
function _M.crm_count_by_user(self, params, opts)
    return self._client:request("POST", "/v2/statistics/crmStats/groupbyUserIds", params, opts)
end
function _M.step_count(self, params, opts)
    return self._client:request("POST", "/v2/statistics/crmStats/getStepCount", params, opts)
end
function _M.step_count_by_channel(self, params, opts)
    return self._client:request("POST", "/v2/statistics/crmStats/queryStepCountByChannel", params, opts)
end
function _M.top_step_count_by_channel(self, params, opts)
    return self._client:request("POST", "/v2/statistics/crmStats/getTopStepCountByChannel", params, opts)
end

return _M
