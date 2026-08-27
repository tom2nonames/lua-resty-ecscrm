--- EC Open API v2 订单&产品域
-- 文档: https://open.workec.com/newdoc/（接口文档 / 10. 订单&产品）
local _M = {}

local fields = require "resty.ecscrm.fields"

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

----------------------------------------------------------------------
-- 订单
----------------------------------------------------------------------

--- 创建订单
function _M.add_sales(self, params, opts)
    return self._client:request("POST", "/v2/sales/addSales", params, opts)
end

--- 修改订单
function _M.update_sales(self, params, opts)
    return self._client:request("POST", "/v2/sales/updateSales", params, opts)
end

--- 更新订单状态
function _M.update_status(self, params, opts)
    return self._client:request("POST", "/v2/sales/updateStatus", params, opts)
end

--- 修改订单成交时间
function _M.update_deal_time(self, params, opts)
    return self._client:request("POST", "/v2/sales/updateDealTime", params, opts)
end

--- 删除订单（支持批量）
function _M.delete_sales_by_ids(self, params, opts)
    return self._client:request("POST", "/v2/sales/deleteSalesByIds", params, opts)
end

--- 查询订单列表
function _M.get_sales(self, params, opts)
    local data, err = self._client:request("POST", "/v2/sales/getSales", params, opts)
    data = fields.maybe_adapt(self._client, "order", data)
    return data, err
end

--- 查询订单详情
function _M.get_sales_detail(self, params, opts)
    local data, err = self._client:request("POST", "/v2/sales/getSalesDetail", params, opts)
    data = fields.maybe_adapt(self._client, "order", data)
    return data, err
end

--- 获取订单字段信息
function _M.get_sales_field_mapping(self, params, opts)
    return self._client:request("POST", "/v2/sales/getSalesFieldMapping", params, opts)
end

--- 获取订单状态
function _M.get_status(self, params, opts)
    return self._client:request("POST", "/v2/sales/getStatus", params, opts)
end

--- 获取订单合同
function _M.get_sale_contract_list(self, params, opts)
    return self._client:request("POST", "/v2/sales/getSaleContractList", params, opts)
end

--- 查询订单产品详情
function _M.get_products_detail(self, params, opts)
    local data, err = self._client:request("POST", "/v2/sales/getProductsDetail", params, opts)
    data = fields.maybe_adapt(self._client, "order", data)
    return data, err
end

--- 获取订单附件
function _M.get_sales_files(self, params, opts)
    return self._client:request("POST", "/v2/sales/getSalesFiles", params, opts)
end

--- 上传订单附件（multipart/form-data）
-- @param fields table {optUserId, crmId, folderId, salesId}
-- @param files table 文件列表，元素 {name, content 或 path, content_type?}；
--   订单上传的 form 字段名为 files（自动设置）
function _M.upload(self, fields, files, opts)
    opts = opts or {}
    for _, f in ipairs(files or {}) do
        if not f.field_name then f.field_name = "files" end
    end
    local body, content_type = require("resty.ecscrm.util").build_multipart(fields, files)
    opts.raw_body = body
    opts.content_type = content_type
    return self._client:request("POST", "/v2/sales/upload", nil, opts)
end

----------------------------------------------------------------------
-- 产品
----------------------------------------------------------------------

--- 新增产品
function _M.add_product(self, params, opts)
    return self._client:request("POST", "/v2/sales/addProduct", params, opts)
end

--- 修改产品信息
function _M.update_product(self, params, opts)
    return self._client:request("POST", "/v2/sales/updateProduct", params, opts)
end

--- 删除产品信息
function _M.delete_product(self, params, opts)
    return self._client:request("POST", "/v2/sales/deleteProduct", params, opts)
end

--- 分页获取产品源数据
function _M.get_product_list(self, params, opts)
    local data, err = self._client:request("POST", "/v2/sales/getProductList", params, opts)
    data = fields.maybe_adapt(self._client, "product", data)
    return data, err
end

--- 获取产品分组
function _M.get_product_group_list(self, params, opts)
    return self._client:request("GET", "/v2/sales/getProductGroupList", params, opts)
end

--- 获取产品自定义字段
function _M.get_product_field_mapping(self, params, opts)
    return self._client:request("POST", "/v2/sales/getProductFieldMapping", params, opts)
end

----------------------------------------------------------------------
-- 回款记录
----------------------------------------------------------------------

--- 新增回款记录
function _M.add_payment_record(self, params, opts)
    return self._client:request("POST", "/v2/sales/addPaymentRecord", params, opts)
end

--- 修改回款记录
function _M.edit_payment_record(self, params, opts)
    return self._client:request("POST", "/v2/sales/editPaymentRecord", params, opts)
end

--- 删除回款记录
function _M.delete_payment_record(self, params, opts)
    return self._client:request("POST", "/v2/sales/deletePaymentRecord", params, opts)
end

--- 获取订单回款
function _M.get_payment_record(self, params, opts)
    return self._client:request("POST", "/v2/sales/getPaymentRecord", params, opts)
end

----------------------------------------------------------------------
-- 回款计划
----------------------------------------------------------------------

--- 新增订单回款计划
function _M.add_payment_plan(self, params, opts)
    return self._client:request("POST", "/v2/sales/addPaymentPlan", params, opts)
end

--- 编辑订单回款计划
function _M.update_payment_plan(self, params, opts)
    return self._client:request("POST", "/v2/sales/updatePaymentPlan", params, opts)
end

--- 删除订单回款计划
function _M.delete_payment_plan(self, params, opts)
    return self._client:request("POST", "/v2/sales/delPaymentPlan", params, opts)
end

--- 订单回款计划列表
function _M.get_payment_plan_list(self, params, opts)
    return self._client:request("POST", "/v2/sales/getPaymentPlanList", params, opts)
end

--- 回款计划详情
function _M.get_payment_plan_detail(self, params, opts)
    return self._client:request("POST", "/v2/sales/getPaymentPlanDetail", params, opts)
end

----------------------------------------------------------------------
-- 退货单
----------------------------------------------------------------------

--- 新建退货单
function _M.save_return(self, params, opts)
    return self._client:request("POST", "/v2/sales/saveReturn", params, opts)
end

--- 删除退货单
function _M.delete_return_by_id(self, params, opts)
    return self._client:request("POST", "/v2/sales/deleteReturnById", params, opts)
end

return _M
