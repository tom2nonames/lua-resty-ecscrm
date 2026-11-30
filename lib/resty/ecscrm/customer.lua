--- EC Open API v2 客户域
-- 覆盖：客户修改&创建、客户查询（含查重/导出/文件）
-- 文档: https://open.workec.com/newdoc/（接口文档 / 1. 客户修改&创建、2. 客户查询）
local _M = {}

local fields = require "resty.ecscrm.fields"

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

----------------------------------------------------------------------
-- 1. 客户修改 & 创建
----------------------------------------------------------------------

--- 新增客户（支持批量，最多 50 条）
-- @param params table {optUserId, list=CustomerDetail[], notify?, repeat?, supply_detail?, candidateFollowUserIds?}
-- @param opts table|nil 可传 {aes=true} 启用加密传输
function _M.add_customer(self, params, opts)
    return self._client:request("POST", "/v2/customer/addCustomer", params, opts)
end

--- 修改客户信息
function _M.update_customer(self, params, opts)
    return self._client:request("POST", "/v2/customer/updateCustomer", params, opts)
end

--- 批量修改客户信息
function _M.batch_update_customer(self, params, opts)
    return self._client:request("POST", "/v2/customer/batchUpdateCustomer", params, opts)
end

--- 合并客户
function _M.combine_customer(self, params, opts)
    return self._client:request("POST", "/v2/customer/combine", params, opts)
end

--- 放弃客户（到公海）
function _M.abandon_customer(self, params, opts)
    return self._client:request("POST", "/v2/customer/change/abandon", params, opts)
end

--- 变更跟进人
function _M.change_follow_user(self, params, opts)
    return self._client:request("POST", "/v2/customer/change/user", params, opts)
end

--- 修改客户阶段
function _M.update_step(self, params, opts)
    return self._client:request("POST", "/v2/step/update", params, opts)
end

--- 客户资料-文件上传（multipart/form-data，支持多文件）
-- @param fields table 表单字段，如 {optUserId=..., crmId=..., folderId?}
-- @param files table 文件列表，元素 {name=文件名, content=文件内容, content_type=?}
--   或 {path=本地路径}（将用 io.open 读取；注意阻塞 I/O，建议自行预读内容）
-- @param opts table|nil
function _M.upload_file(self, fields, files, opts)
    opts = opts or {}
    local body, content_type = require("resty.ecscrm.util").build_multipart(fields, files)
    opts.raw_body = body
    opts.content_type = content_type
    return self._client:request("POST", "/v2/customer/file/upload", nil, opts)
end

--- 客户-文件列表查询
function _M.file_list(self, params, opts)
    return self._client:request("POST", "/v2/customer/file/list", params, opts)
end

--- 客户-文件目录查询
function _M.folder_list(self, params, opts)
    return self._client:request("POST", "/v2/customer/folder/list", params, opts)
end

----------------------------------------------------------------------
-- 2. 客户查询
----------------------------------------------------------------------

--- 客户列表查询（功能最全，推荐）
-- 入参见文档: pageNo/pageSize/includes/step/labelIds/followUserId/optType/orderBy 等
function _M.query_list(self, params, opts)
    local data, err = self._client:request("POST", "/v2/customer/queryList", params, opts)
    data = fields.maybe_adapt(self._client, "customer", data)
    return data, err
end

--- 分页查询客户信息（旧查询接口）
function _M.query(self, params, opts)
    local data, err = self._client:request("POST", "/v2/customer/query", params, opts)
    data = fields.maybe_adapt(self._client, "customer", data)
    return data, err
end

--- 批量查询客户信息（crmIds 获取客户详情）
function _M.precise_query(self, params, opts)
    local data, err = self._client:request("POST", "/v2/customer/preciseQuery", params, opts)
    data = fields.maybe_adapt(self._client, "customer", data)
    return data, err
end

--- 导出客户（全量导出，需带 crmId 排序与 sort 参数，分页拉取）
function _M.export_customer(self, params, opts)
    local data, err = self._client:request("POST", "/v2/customer/queryCustomer", params, opts)
    data = fields.maybe_adapt(self._client, "customer", data)
    return data, err
end

--- 手机查询客户（查重，速度快；支持 AES 加密）
function _M.query_exist(self, params, opts)
    local data, err = self._client:request("POST", "/v2/customer/queryExist", params, opts)
    data = fields.maybe_adapt(self._client, "customer", data)
    return data, err
end

--- AES 加密号码查重（手机）
-- @param opts 需传 {aes=true}，config 需配 aes_key
function _M.get_repeat_mobile(self, params, opts)
    return self._client:request("POST", "/v2/customer/getRepeatMobile", params, opts)
end

--- 重复号码校验
function _M.check_repeat_number(self, params, opts)
    return self._client:request("POST", "/v2/customer/checkRepeatNumber", params, opts)
end

--- 查询客户标签
function _M.query_label(self, params, opts)
    return self._client:request("POST", "/v2/customer/queryLabel", params, opts)
end

--- 查询客户分组
-- @param params table|nil
function _M.get_customer_group(self, params, opts)
    return self._client:request("GET", "/v2/customer/getCustomerGroup", params, opts)
end

--- 共享客户
-- @param params table {optUserid, crmIds[], userIds[], type=1|2}
--   type=1 保持原有共享关系新增；2 用新共享同事覆盖
function _M.share_customer(self, params, opts)
    return self._client:request("POST", "/v2/customer/share", params, opts)
end

--- 获取客户头像
-- @param params table {pageNo, pageSize, crmIdList[]}；传 crmIdList 时忽略分页（最多 200）
-- @return data table[] {crmId, face, name}
function _M.get_face(self, params, opts)
    return self._client:request("POST", "/v2/customer/face", params, opts)
end

--- 获取删除客户（按 lastId 翻页，startTime/endTime 最大间隔 7 天）
-- 注意：该接口用 errCode/errMsg 包裹，response.lua 已兼容
-- @param params table {startTime, endTime, lastId}
-- @return data table[] {crmId, delTime, id}
function _M.deleted_customers(self, params, opts)
    return self._client:request("POST", "/v2/customer/delcrms", params, opts)
end

--- 获取员工签到记录（拜访详情）
-- @param params table {userIds[], deptIds[], startTime, endTime, pageNo, pageSize}
function _M.visit_details(self, params, opts)
    return self._client:request("POST", "/v2/customer/getCrmVisitDetails", params, opts)
end

return _M
