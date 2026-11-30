--- 响应解析单元测试
local response = require "resty.ecscrm.response"

describe("response.parse", function()
  it("extracts data on success (code 200)", function()
    local body = '{"code":200,"msg":"成功","data":{"customerInfoList":[],"pageInfo":{"total":10}}}'
    local data, err = response.parse(200, body)
    assert.is_nil(err)
    assert.are.equal(10, data.pageInfo.total)
    assert.is_table(data.customerInfoList)
  end)

  it("returns business error for non-200 code", function()
    local body = '{"code":1006,"msg":"签名错误"}'
    local data, err = response.parse(200, body)
    assert.is_nil(data)
    assert.are.equal(1006, err.code)
    assert.are.equal("auth", err.err_type)
    assert.are.equal("签名错误", err.msg)
  end)

  it("returns rate limit error", function()
    local body = '{"code":1012,"msg":"1分钟超过300次"}'
    local _, err = response.parse(200, body)
    assert.is_true(err.rate_limited)
    assert.is_true(err.retryable)
  end)

  it("handles network failure", function()
    local data, err = response.parse(nil, nil)
    assert.is_nil(data)
    assert.are.equal("network", err.err_type)
  end)

  it("handles empty body", function()
    local _, err = response.parse(200, "")
    assert.are.equal("protocol", err.err_type)
  end)

  it("handles non-json body", function()
    local _, err = response.parse(200, "<html>error</html>")
    assert.are.equal("protocol", err.err_type)
  end)

  it("keeps http status on errors", function()
    local _, err = response.parse(429, '{"code":1012}')
    assert.are.equal(429, err.http_status)
  end)

  it("handles doc example: 查询主动推送响应", function()
    local body = '{"code":200,"msg":"操作成功","data":{"list":[{"type":1,"crmId":123}],"pageSize":1}}'
    local data, err = response.parse(200, body)
    assert.is_nil(err)
    assert.are.equal(123, data.list[1].crmId)
  end)

  it("supports errCode/errMsg envelope (delcrms)", function()
    local body = '{"errCode":200,"errMsg":"成功","data":[{"crmId":1234513,"delTime":"1700000000000","id":"a1"}]}'
    local data, err = response.parse(200, body)
    assert.is_nil(err)
    assert.are.equal(1234513, data[1].crmId)

    local _, err2 = response.parse(200, '{"errCode":1004,"errMsg":"认证失败"}')
    assert.are.equal(1004, err2.code)
    assert.are.equal("认证失败", err2.msg)
  end)
end)
