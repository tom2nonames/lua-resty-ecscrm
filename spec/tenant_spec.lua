--- 多租户管理器测试
local tenant = require "resty.ecscrm.tenant"

local CONF = {
    { name = "租户A-上游", type = "up", origin = "ec", appkey = "ak_a", appsecret = "sk_a", cid = "1001", state = "enable" },
    { name = "租户A-下游", type = "down", origin = "ec", appkey = "ak_b", appsecret = "sk_b", cid = "1002", state = "enable" },
    { name = "租户B-上游", type = "up", origin = "ec", appkey = "ak_c", appsecret = "sk_c", cid = "1003", state = "disable" },
    { name = "租户C", type = "up", origin = "ec", appkey = "ak_d", appsecret = "sk_d", cid = "1004", state = "enable" },
}

describe("tenant manager", function()
  it("registers tenants and lists meta without secrets", function()
    local mgr = tenant.new({ tenants = CONF })
    local list = mgr:list()
    assert.are.equal(4, #list)
    for _, t in ipairs(list) do
      assert.is_nil(t.appkey)   -- 元信息不含密钥
      assert.is_nil(t.appsecret)
      assert.is_not_nil(t.usable)
    end
  end)

  it("get creates and caches a client per tenant", function()
    local mgr = tenant.new({ tenants = CONF })
    local client, err = mgr:get("租户A-上游")
    assert.is_nil(err)
    assert.is_table(client)
    assert.are.equal("1001", client.config.corp_id)
    assert.are.equal("ak_a", client.config.app_id)
    assert.are.equal("sk_a", client.config.app_secret)
    assert.are.equal("租户A-上游", client.config.tenant_name)
    -- 缓存命中（同一实例）
    local again = mgr:get("租户A-上游")
    assert.is_same(client, again)
  end)

  it("merges defaults into client config", function()
    local mgr = tenant.new({
      tenants = CONF,
      defaults = { timeout = 8000, adapt_fields = false, defs_ttl = 123456 },
    })
    local client = mgr:get("租户A-下游")
    assert.are.equal(8000, client.config.timeout)
    assert.is_false(client.config.adapt_fields)
    assert.are.equal(123456, client.config.defs_ttl)
    -- 租户字段不被 defaults 覆盖
    assert.are.equal("1002", client.config.corp_id)
  end)

  it("get_by_type returns enabled clients in registration order", function()
    local mgr = tenant.new({ tenants = CONF })
    local ups = mgr:get_by_type("up")
    assert.are.equal(2, #ups)  -- 租户B 上游是 disable，不返回
    assert.are.equal("1001", ups[1].config.corp_id)
    assert.are.equal("1004", ups[2].config.corp_id)
  end)

  it("disabled tenant returns error", function()
    local mgr = tenant.new({ tenants = CONF })
    local client, err = mgr:get("租户B-上游")
    assert.is_nil(client)
    assert.matches("disabled or invalid", err)
  end)

  it("unknown tenant returns error", function()
    local mgr = tenant.new({ tenants = CONF })
    local client, err = mgr:get("不存在")
    assert.is_nil(client)
    assert.matches("not found", err)
  end)

  it("supports lazy tenant loader function", function()
    local loaded = 0
    local mgr = tenant.new({
      tenants = function()
        loaded = loaded + 1
        return CONF
      end,
    })
    assert.are.equal(1, loaded)
    assert.is_table(mgr:get("租户A-上游"))
    assert.are.equal(1, loaded)  -- 只加载一次
  end)

  it("register can override and invalidate cached client", function()
    local mgr = tenant.new({ tenants = CONF })
    local c1 = mgr:get("租户A-上游")
    mgr:register({ name = "租户A-上游", type = "up", appkey = "ak_new", appsecret = "sk_new", cid = "9999", state = "enable" })
    local c2 = mgr:get("租户A-上游")
    assert.are_not.same(c1, c2)
    assert.are.equal("9999", c2.config.corp_id)
  end)

  it("register ignores invalid tenants", function()
    local mgr = tenant.new({})
    assert.is_false(mgr:register({ name = "坏租户" }))  -- 缺 appkey/appsecret/cid
    assert.is_nil(mgr:get("坏租户"))
  end)
end)
