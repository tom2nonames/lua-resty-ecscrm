--- 自定义字段适配器单元测试
local fields = require "resty.ecscrm.fields"

-- 字段定义样例（getFieldMapping 返回形态，注意字段名 filedType 为官方拼写）
local DEFS = {
    { fieldId = 81344061, fieldName = "是否VIP", filedType = 9,
      fieldParam = { { paramId = 1709262, paramName = "是" }, { paramId = 1709263, paramName = "否" } } },
    { fieldId = 81375932, fieldName = "成交金额", filedType = 7 },
    { fieldId = 81375934, fieldName = "行业", filedType = 8,
      fieldParam = { { paramId = 1810825, paramName = "互联网" }, { paramId = 1810826, paramName = "制造" } } },
    { fieldId = 81375945, fieldName = "兴趣", filedType = 10,
      fieldParam = { { paramId = 1810844, paramName = "足球" }, { paramId = 1810855, paramName = "篮球" } } },
    { fieldId = 81375938, fieldName = "预算说明", filedType = 11,
      fieldParam = { { paramId = 1810833, paramName = "5千档" } } },
    { fieldId = 81344225, fieldName = "备用手机", filedType = 12 },
    { fieldId = 81375936, fieldName = "所在地区", filedType = 15 },
    { fieldId = 81375930, fieldName = "签约时间", filedType = 6 },
    { fieldId = 81375928, fieldName = "备注", filedType = 1 },
    { fieldId = 81376999, fieldName = "数值", filedType = 18 },
    { fieldId = 81221469, fieldName = "邮箱", filedType = 13 },
}

local function defs_map()
    return fields.normalize_defs(DEFS)
end

describe("fields.normalize_defs", function()
  it("keys by tostring(fieldId) with type/name/options", function()
    local d = defs_map()
    assert.is_table(d["81344061"])
    assert.are.equal(9, d["81344061"].field_type)
    assert.are.equal("是否VIP", d["81344061"].field_name)
    assert.are.equal("是", d["81344061"].options["1709262"])
    assert.are.equal(7, d["81375932"].field_type)
  end)

  it("accepts fieldType spelling too (线索接口)", function()
    local d = fields.normalize_defs({ { fieldId = 1, fieldName = "x", fieldType = 16 } })
    assert.are.equal(16, d["1"].field_type)
  end)

  it("handles nil/empty defs", function()
    assert.are.same({}, fields.normalize_defs(nil))
    assert.are.same({}, fields.normalize_defs({}))
  end)
end)

describe("fields.adapt_value", function()
  local d = defs_map()

  it("money: 1|10000 -> {currency CNY, amount}", function()
    local v = fields.adapt_value(d["81375932"], "1|10000")
    assert.are.equal("CNY", v.currency)
    assert.are.equal(1, v.currency_code)
    assert.are.equal(10000, v.amount)
  end)

  it("money without currency -> amount only", function()
    local v = fields.adapt_value(d["81375932"], "888.5")
    assert.are.equal(888.5, v.amount)
  end)

  it("radio: option id -> {option_id, option_name}", function()
    local v = fields.adapt_value(d["81344061"], "1709262")
    assert.are.equal(1709262, v.option_id)
    assert.are.equal("是", v.option_name)
  end)

  it("select: unknown option id keeps id, name nil", function()
    local v = fields.adapt_value(d["81375934"], "99999")
    assert.are.equal(99999, v.option_id)
    assert.is_nil(v.option_name)
  end)

  it("checkbox: id1,id2 -> array", function()
    local v = fields.adapt_value(d["81375945"], "1810844,1810855")
    assert.are.equal(2, #v)
    assert.are.equal("足球", v[1].option_name)
    assert.are.equal("篮球", v[2].option_name)
  end)

  it("select+text: id|text -> {option_id, text}", function()
    local v = fields.adapt_value(d["81375938"], "1810833|5000新买的")
    assert.are.equal(1810833, v.option_id)
    assert.are.equal("5千档", v.option_name)
    assert.are.equal("5000新买的", v.text)
  end)

  it("phone: code|number -> {country_code, number}", function()
    local v = fields.adapt_value(d["81344225"], "+86|13510472126")
    assert.are.equal("+86", v.country_code)
    assert.are.equal("13510472126", v.number)
  end)

  it("cascade: ids resolved via cascade_names", function()
    local names = { ["1810828"] = "中国", ["1810829"] = "广东" }
    local v = fields.adapt_value(d["81375936"], "1810828,1810829", names)
    assert.are.same({ 1810828, 1810829 }, v.ids)
    assert.are.same({ "中国", "广东" }, v.names)
  end)

  it("number: tonumber", function()
    assert.are.equal(42, fields.adapt_value(d["81376999"], "42"))
  end)

  it("text/time/email pass through", function()
    assert.are.equal("打球", fields.adapt_value(d["81375928"], "打球"))
    assert.are.equal("2020-02-05 10:00:00", fields.adapt_value(d["81375930"], "2020-02-05 10:00:00"))
    assert.are.equal("a@b.com", fields.adapt_value(d["81221469"], "a@b.com"))
  end)

  it("unknown def / nil def pass through", function()
    assert.are.equal("raw", fields.adapt_value(nil, "raw"))
    assert.are.equal("raw", fields.adapt_value({ field_type = 99 }, "raw"))
  end)

  it("nil raw -> nil", function()
    assert.is_nil(fields.adapt_value(d["81344061"], nil))
  end)
end)

describe("fields.adapt_container", function()
  local d = defs_map()

  it("adapts map form", function()
    local out = fields.adapt_container({
      ["81344061"] = "1709262",
      ["81375932"] = "1|10000",
      ["81375945"] = "1810844,1810855",
    }, d)
    assert.are.equal(3, #out)
    -- 数字键与字符串键都可索引
    assert.are.equal("是", out[81344061].value.option_name)
    assert.are.equal("CNY", out["81375932"].value.currency)
    assert.are.equal(2, #out[81375945].value)
  end)

  it("adapts customer array form [{fieldId: val}, ...]", function()
    local out = fields.adapt_container({
      { ["81344061"] = "1709262" },
      { ["81375928"] = "打球" },
    }, d)
    assert.are.equal(2, #out)
    assert.are.equal("是", out[81344061].value.option_name)
    assert.are.equal("打球", out[81375928].value)
  end)

  it("unknown fieldId passes raw through with empty meta", function()
    local out = fields.adapt_container({ ["999999"] = "x" }, d)
    assert.are.equal("x", out[999999].value)
    assert.are.equal("", out[999999].field_name)
  end)

  it("empty / non-table container untouched", function()
    assert.are.same({}, fields.adapt_container({}, d))
    assert.are.equal("nope", fields.adapt_container("nope", d))
  end)
end)

describe("fields.collect_names", function()
  it("recursively collects id/name pairs", function()
    local defs = {
      { cascadeId = 1810828, cascadeName = "中国", children = {
          { cascadeId = 1810829, cascadeName = "广东" },
      } },
    }
    local names = fields.collect_names(defs)
    assert.are.equal("中国", names["1810828"])
    assert.are.equal("广东", names["1810829"])
  end)
end)
