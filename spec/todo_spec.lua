--- 待办 / 电话任务 / 周期任务规则 契约测试（注入 mock HTTP 客户端）
local ecscrm = require "resty.ecscrm"
local cjson = require "cjson.safe"

local function make_mock()
  local calls = {}
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
      calls[#calls + 1] = { uri = uri, opts = opts }
      return { status = 200, headers = {}, body = '{"code":200,"msg":"成功","data":{"ok":true}}' }
    end,
  }
  return { new = function() return conn end }, calls
end

local function client()
  local mock, calls = make_mock()
  local c = ecscrm.new({
    corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
    rate_limit = false, now_fn = function() return 1718888888888 end, httpc = mock,
  })
  return c, calls
end

describe("todo domain", function()
  it("exposes todo endpoints with correct paths", function()
    local c, calls = client()
    local cases = {
      { "create", "/v2/todo/create" },
      { "update", "/v2/todo/update" },
      { "query", "/v2/todo/query" },
      { "detail", "/v2/todo/detail" },
      { "detail_list", "/v2/todo/detailList" },
      { "update_detail_status", "/v2/todo/updateDetailStatus" },
      { "async_create", "/v2/todo/asyncCreate" },
      { "async_query", "/v2/todo/asyncQuery" },
    }
    for _, case in ipairs(cases) do
      local fn = c.todo[case[1]]
      assert.is_function(fn, case[1])
      local _, err = fn(c.todo, {})
      assert.is_nil(err, case[1])
      assert.are.equal("https://open.workec.com" .. case[2], calls[#calls].uri, case[1])
    end
  end)

  it("exposes newTask endpoints with correct paths", function()
    local c, calls = client()
    local cases = {
      { "task_create", "/v2/newTask/create" },
      { "task_update", "/v2/newTask/update" },
      { "task_query", "/v2/newTask/query" },
      { "task_detail", "/v2/newTask/detail" },
      { "task_detail_list", "/v2/newTask/detailList" },
      { "task_update_detail_status", "/v2/newTask/updateDetailStatus" },
      { "task_data_statistics", "/v2/newTask/dataStatistics" },
      { "task_async_create", "/v2/newTask/asyncCreate" },
      { "task_async_query", "/v2/newTask/asyncQuery" },
    }
    for _, case in ipairs(cases) do
      local fn = c.todo[case[1]]
      assert.is_function(fn, case[1])
      local _, err = fn(c.todo, {})
      assert.is_nil(err, case[1])
      assert.are.equal("https://open.workec.com" .. case[2], calls[#calls].uri, case[1])
    end
  end)

  it("passes nested allocations through unchanged", function()
    local c, calls = client()
    local params = {
      userId = 1, title = "外呼任务", fileId = "f_1", allocationType = 3,
      endTime = "2026-12-31 23:59:59",
      allocations = { { userId = 11, numberCount = 5 }, { userId = 12, numberCount = 5 } },
    }
    c.todo:task_create(params)
    local body = cjson.decode(calls[1].opts.body)
    assert.are.equal(3, body.allocationType)
    assert.are.equal(5, body.allocations[2].numberCount)
  end)

  it("passes taskRule timeSet through unchanged", function()
    local c, calls = client()
    local params = {
      userId = 1, ruleName = "每日回访", taskRuleType = 8, taskNum = 10,
      userList = { { id = 2, type = 0 } },
      timeSet = { ["repeat"] = "weekly", number = { 1, 3 }, times = { "09:00", "14:00" } },
    }
    c.task_rule:create(params)
    local body = cjson.decode(calls[1].opts.body)
    assert.are.equal("weekly", body.timeSet["repeat"])
    assert.are.equal("14:00", body.timeSet.times[2])
  end)
end)

describe("taskRule domain", function()
  it("exposes taskRule endpoints with correct paths", function()
    local c, calls = client()
    local cases = {
      { "create", "/v2/taskRule/create" },
      { "update", "/v2/taskRule/update" },
      { "query", "/v2/taskRule/query" },
      { "detail", "/v2/taskRule/detail" },
      { "enable", "/v2/taskRule/enable" },
      { "stop", "/v2/taskRule/stop" },
      { "delete", "/v2/taskRule/delete" },
      { "update_time_set", "/v2/taskRule/updateTimeSet" },
      { "update_users", "/v2/taskRule/updateUsers" },
    }
    for _, case in ipairs(cases) do
      local fn = c.task_rule[case[1]]
      assert.is_function(fn, case[1])
      local _, err = fn(c.task_rule, {})
      assert.is_nil(err, case[1])
      assert.are.equal("https://open.workec.com" .. case[2], calls[#calls].uri, case[1])
    end
  end)
end)
