--- 沟通域 + 异步任务域契约测试
local ecscrm = require "resty.ecscrm"
local cjson = require "cjson.safe"

local function make_mock(responder)
  local calls = {}
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
      calls[#calls + 1] = { uri = uri, opts = opts }
      local body = responder and responder(uri, opts) or '{"code":200,"msg":"成功","data":{}}'
      return { status = 200, headers = {}, body = body }
    end,
  }
  return { new = function() return conn end }, calls
end

local function client(responder)
  local mock, calls = make_mock(responder)
  local c = ecscrm.new({
    corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
    rate_limit = false, now_fn = function() return 1718888888888 end, httpc = mock,
  })
  return c, calls
end

describe("track domain", function()
  it("exposes all track endpoints with correct paths", function()
    local c, calls = client()
    local cases = {
      { "get_trajectory", "/v2/customer/getTrajectory" },
      { "add_tel_record", "/v2/record/addTelRecord" },
      { "tel_record_history_query", "/v2/record/telRecordHistoryQuery" },
      { "call", "/v2/record/call" },
      { "get_free_status_uid", "/v2/record/getFreeStatusUid" },
      { "add_api_tel_record", "/v2/record/addApiTelRecord" },
      { "get_tel_voice", "/v2/record/getTelVoice" },
      { "find_user_trajectory", "/v2/trajectory/findUserTrajectory" },
      { "find_history_user_trajectory", "/v2/trajectory/findHistoryUserTrajectory" },
      { "save_user_trajectory", "/v2/trajectory/saveUserTrajectory" },
    }
    for _, case in ipairs(cases) do
      local fn = c.track[case[1]]
      assert.is_function(fn, case[1])
      local _, err = fn(c.track, {})
      assert.is_nil(err, case[1])
      assert.are.equal("https://open.workec.com" .. case[2], calls[#calls].uri, case[1])
    end
  end)

  it("call endpoint posts params", function()
    local c, calls = client()
    local params = { userId = 1, mobile = "18230520000" }
    c.track:call(params)
    local body = cjson.decode(calls[1].opts.body)
    assert.are.equal("18230520000", body.mobile)
    assert.are.equal("POST", calls[1].opts.method)
  end)
end)

describe("task domain", function()
  it("create posts to asynchronization/create", function()
    local c, calls = client()
    local data, err = c.task:create({ type = 1, query = {} })
    assert.is_nil(err)
    assert.matches("/v2/asynchronization/create$", calls[1].uri)
    assert.is_table(data)
  end)

  it("query posts taskId", function()
    local c, calls = client()
    c.task:query({ taskId = 404 })
    local body = cjson.decode(calls[1].opts.body)
    assert.are.equal(404, body.taskId)
  end)

  it("wait_task polls until success and returns file", function()
    local n = 0
    local c = client(function(uri)
      n = n + 1
      if n <= 2 then
        return '{"code":200,"msg":"ok","data":{"taskId":404,"taskStatus":1}}'
      end
      return '{"code":200,"msg":"ok","data":{"taskId":404,"taskStatus":2,"file":"/tmp/export.zip"}}'
    end)
    local data, err = c.task:wait_task(404, { interval = 0.01, timeout = 5 })
    assert.is_nil(err)
    assert.are.equal(2, data.taskStatus)
    assert.are.equal("/tmp/export.zip", data.file)
    assert.is_true(n >= 3, "should poll multiple times, got " .. n)
  end)

  it("wait_task returns error on task failure", function()
    local c = client(function()
      return '{"code":200,"msg":"ok","data":{"taskId":404,"taskStatus":3}}'
    end)
    local data, err = c.task:wait_task(404, { interval = 0.01, timeout = 5 })
    assert.is_nil(data)
    assert.are.equal(3, err.code)
  end)

  it("wait_task times out", function()
    local now = 1718888888888
    local mock, calls = make_mock(function()
      return '{"code":200,"msg":"ok","data":{"taskId":404,"taskStatus":1}}'
    end)
    local c = ecscrm.new({
      corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
      rate_limit = false,
      now_fn = function()
        now = now + 100  -- 每次查询推进 100ms，超过 20ms 超时
        return now
      end,
      httpc = mock,
    })
    local data, err = c.task:wait_task(404, { interval = 0.01, timeout = 0.02 })
    assert.is_nil(data)
    assert.are.equal(-5, err.code)
    assert.is_true(#calls <= 3, "should stop early, got " .. #calls .. " polls")
  end)
end)
