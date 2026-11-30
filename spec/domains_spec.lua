--- 其余域（org/config/stat/tag/lead/ai）契约测试：路径与方法断言
local ecscrm = require "resty.ecscrm"

local function make_mock()
  local calls = {}
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
      calls[#calls + 1] = { uri = uri, opts = opts }
      return { status = 200, headers = {}, body = '{"code":200,"msg":"成功","data":{}}' }
    end,
  }
  return { new = function() return conn end }, calls
end

local function new_client()
  local mock, calls = make_mock()
  local c = ecscrm.new({
    corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
    rate_limit = false, now_fn = function() return 1718888888888 end, httpc = mock,
  })
  return c, calls
end

--- 通用：验证方法+路径
local function assert_endpoint(c, calls, domain, method, path)
  local fn = c[domain][method]
  assert.is_function(fn, domain .. "." .. method)
  local _, err = fn(c[domain], {})
  assert.is_nil(err, domain .. "." .. method .. " err=" .. tostring(err and err.code))
  assert.are.equal("https://open.workec.com" .. path, calls[#calls].uri, domain .. "." .. method)
end

describe("org domain", function()
  it("exposes endpoints", function()
    local c, calls = new_client()
    assert_endpoint(c, calls, "org", "struct_info", "/v2/org/struct/info")
    assert_endpoint(c, calls, "org", "role_add", "/v2/role/add")
    assert_endpoint(c, calls, "org", "role_delete", "/v2/role/delete")
    assert_endpoint(c, calls, "org", "role_change_name", "/v2/role/changeName")
    assert_endpoint(c, calls, "org", "role_change_privileges", "/v2/role/changePrivileges")
    assert_endpoint(c, calls, "org", "role_list", "/v2/role/list")
    assert_endpoint(c, calls, "org", "role_change_user_roles", "/v2/role/changeUserRoles")
    assert_endpoint(c, calls, "org", "role_change_users", "/v2/role/changeUsers")
    assert_endpoint(c, calls, "org", "user_create", "/v2/org/user/create")
    assert_endpoint(c, calls, "org", "user_onoff", "/v2/org/user/onoff")
    assert_endpoint(c, calls, "org", "user_bind_wecom", "/v2/idmapping")
    assert_endpoint(c, calls, "org", "user_delete", "/v2/org/user/delete")
    assert_endpoint(c, calls, "org", "user_recover", "/v2/org/user/recover")
    assert_endpoint(c, calls, "org", "user_update", "/v2/org/user/updateUser")
    assert_endpoint(c, calls, "org", "user_info", "/v2/org/user/findUserInfoById")
    assert_endpoint(c, calls, "org", "dept_create", "/v2/org/dept/create")
    assert_endpoint(c, calls, "org", "dept_delete", "/v2/org/dept/delete")
    assert_endpoint(c, calls, "org", "dept_edit", "/v2/org/dept/edit")
    assert_endpoint(c, calls, "org", "dept_get", "/v2/org/dept/getDeptInfosByIds")
  end)

  it("struct_info uses GET", function()
    local c, calls = new_client()
    c.org:struct_info()
    assert.are.equal("GET", calls[1].opts.method)
  end)
end)

describe("config domain", function()
  it("exposes endpoints (GET)", function()
    local c, calls = new_client()
    assert_endpoint(c, calls, "cfg", "get_book_field_mapping", "/v2/config/getBookFieldMapping")
    assert_endpoint(c, calls, "cfg", "get_pubic_pond", "/v2/config/getPubicPond")
    assert_endpoint(c, calls, "cfg", "get_field_groups", "/v2/config/getFieldGroups")
    assert_endpoint(c, calls, "cfg", "get_field_mapping", "/v2/config/getFieldMapping")
    assert_endpoint(c, calls, "cfg", "get_stages", "/v2/config/getStages")
    assert_endpoint(c, calls, "cfg", "get_channel_source", "/v2/customer/getChannelSource")
    assert_endpoint(c, calls, "cfg", "get_label_info", "/v2/config/getLabelInfo")
    assert_endpoint(c, calls, "cfg", "get_cas_cade_field_mapping", "/v2/customer/getCasCadeFieldMapping")
  end)
end)

describe("stat domain", function()
  it("exposes endpoints", function()
    local c, calls = new_client()
    assert_endpoint(c, calls, "stat", "select_sale_plan", "/v2/special/select")
    assert_endpoint(c, calls, "stat", "select_customer_progress", "/v2/special/select")
    assert_endpoint(c, calls, "stat", "select_order_count", "/v2/special/select")
    assert_endpoint(c, calls, "stat", "get_plan_template", "/v2/plan/getPlanTemplate")
    assert_endpoint(c, calls, "stat", "phone_digital", "/v2/statistics/digitalMap/phone")
    assert_endpoint(c, calls, "stat", "phone_line", "/v2/statistics/lineGraph/phone")
    assert_endpoint(c, calls, "stat", "work_effic_digital", "/v2/statistics/digitalMap/workeffic")
    assert_endpoint(c, calls, "stat", "work_effic_histogram", "/v2/statistics/histogram/workeffic")
    assert_endpoint(c, calls, "stat", "tag_digital", "/v2/statistics/digitalMap/tag")
    assert_endpoint(c, calls, "stat", "tag_histogram", "/v2/statistics/histogram/tag")
    assert_endpoint(c, calls, "stat", "crm_quantity_digital", "/v2/statistics/digitalMap/crmQuantity")
    assert_endpoint(c, calls, "stat", "crm_count_by_user", "/v2/statistics/crmStats/groupbyUserIds")
    assert_endpoint(c, calls, "stat", "step_count", "/v2/statistics/crmStats/getStepCount")
    assert_endpoint(c, calls, "stat", "step_count_by_channel", "/v2/statistics/crmStats/queryStepCountByChannel")
    assert_endpoint(c, calls, "stat", "top_step_count_by_channel", "/v2/statistics/crmStats/getTopStepCountByChannel")
  end)
end)

describe("tag domain", function()
  it("exposes endpoints", function()
    local c, calls = new_client()
    assert_endpoint(c, calls, "tag", "update", "/v2/label/update")
    assert_endpoint(c, calls, "tag", "delete_crm_labels", "/v2/label/deleteCrmLabels")
    assert_endpoint(c, calls, "tag", "update_label_group_name", "/v2/label/updateLabelGroupName")
    assert_endpoint(c, calls, "tag", "get_label_info", "/v2/config/getLabelInfo")
    assert_endpoint(c, calls, "tag", "add_label", "/v2/label/addLabel")
    assert_endpoint(c, calls, "tag", "add_label_group", "/v2/label/addLabelGroup")
  end)
end)

describe("lead domain", function()
  it("exposes endpoints", function()
    local c, calls = new_client()
    assert_endpoint(c, calls, "lead", "import", "/v2/clue/import")
    assert_endpoint(c, calls, "lead", "get_custom_field", "/v2/clue/getCustomField")
    assert_endpoint(c, calls, "lead", "get_custom_field_child_params", "/v2/clue/getCustomFieldChildParams")
  end)
end)

describe("ai domain", function()
  it("exposes endpoints", function()
    local c, calls = new_client()
    assert_endpoint(c, calls, "ai", "upload_analysis", "/v2/customer/file/content/upload")
    assert_endpoint(c, calls, "ai", "analysis_page_list", "/v2/customer/file/content/analysis/page/list")
  end)
end)

describe("wecom domain", function()
  it("exposes endpoints", function()
    local c, calls = new_client()
    assert_endpoint(c, calls, "wecom", "selfbuilt_register", "/v2/selfbuilt/register")
    assert_endpoint(c, calls, "wecom", "get_phone_by_item_id", "/v2/addwechat/getPhoneByItemId")
  end)
end)
