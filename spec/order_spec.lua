--- 订单&产品域契约测试
local ecscrm = require "resty.ecscrm"
local cjson = require "cjson.safe"

local function make_mock()
  local calls = {}
  local conn = {
    set_timeouts = function() return true end,
    set_keepalive = function() return true end,
    request_uri = function(_, uri, opts)
      calls[#calls + 1] = { uri = uri, opts = opts }
      return { status = 200, headers = {}, body = '{"code":200,"msg":"成功","data":{"saleId":360353}}' }
    end,
  }
  return { new = function() return conn end }, calls
end

local function client()
  local mock, calls = make_mock()
  local c = ecscrm.new({
    corp_id = 10001, app_id = "test_app", app_secret = "test_secret",
    rate_limit = false, adapt_fields = false, now_fn = function() return 1718888888888 end, httpc = mock,
  })
  return c, calls
end

local function assert_endpoint(c, calls, method, path, extra)
  local fn = c.order[method]
  assert.is_function(fn, method)
  local data, err
  if extra then
    data, err = extra()
  else
    data, err = fn(c.order, {})
  end
  assert.is_nil(err, method .. " err=" .. tostring(err and err.code))
  assert.are.equal("https://open.workec.com" .. path, calls[#calls].uri, method)
  return data
end

describe("order domain", function()
  it("exposes all order endpoints with correct paths", function()
    local c, calls = client()
    assert_endpoint(c, calls, "add_sales", "/v2/sales/addSales")
    assert_endpoint(c, calls, "update_sales", "/v2/sales/updateSales")
    assert_endpoint(c, calls, "update_status", "/v2/sales/updateStatus")
    assert_endpoint(c, calls, "update_deal_time", "/v2/sales/updateDealTime")
    assert_endpoint(c, calls, "delete_sales_by_ids", "/v2/sales/deleteSalesByIds")
    assert_endpoint(c, calls, "get_sales", "/v2/sales/getSales")
    assert_endpoint(c, calls, "get_sales_detail", "/v2/sales/getSalesDetail")
    assert_endpoint(c, calls, "get_sales_field_mapping", "/v2/sales/getSalesFieldMapping")
    assert_endpoint(c, calls, "get_status", "/v2/sales/getStatus")
    assert_endpoint(c, calls, "get_sale_contract_list", "/v2/sales/getSaleContractList")
    assert_endpoint(c, calls, "get_products_detail", "/v2/sales/getProductsDetail")
    assert_endpoint(c, calls, "get_sales_files", "/v2/sales/getSalesFiles")
    assert_endpoint(c, calls, "add_product", "/v2/sales/addProduct")
    assert_endpoint(c, calls, "update_product", "/v2/sales/updateProduct")
    assert_endpoint(c, calls, "delete_product", "/v2/sales/deleteProduct")
    assert_endpoint(c, calls, "get_product_list", "/v2/sales/getProductList")
    assert_endpoint(c, calls, "get_product_group_list", "/v2/sales/getProductGroupList")
    assert_endpoint(c, calls, "get_product_field_mapping", "/v2/sales/getProductFieldMapping")
    assert_endpoint(c, calls, "add_payment_record", "/v2/sales/addPaymentRecord")
    assert_endpoint(c, calls, "edit_payment_record", "/v2/sales/editPaymentRecord")
    assert_endpoint(c, calls, "delete_payment_record", "/v2/sales/deletePaymentRecord")
    assert_endpoint(c, calls, "get_payment_record", "/v2/sales/getPaymentRecord")
    assert_endpoint(c, calls, "add_payment_plan", "/v2/sales/addPaymentPlan")
    assert_endpoint(c, calls, "update_payment_plan", "/v2/sales/updatePaymentPlan")
    assert_endpoint(c, calls, "delete_payment_plan", "/v2/sales/delPaymentPlan")
    assert_endpoint(c, calls, "get_payment_plan_list", "/v2/sales/getPaymentPlanList")
    assert_endpoint(c, calls, "get_payment_plan_detail", "/v2/sales/getPaymentPlanDetail")
    assert_endpoint(c, calls, "save_return", "/v2/sales/saveReturn")
    assert_endpoint(c, calls, "delete_return_by_id", "/v2/sales/deleteReturnById")
  end)

  it("add_sales posts params and returns saleId", function()
    local c, calls = client()
    local data = assert_endpoint(c, calls, "add_sales", "/v2/sales/addSales", function()
      return c.order:add_sales({ optUserId = 1, crmId = 123, amount = 100 })
    end)
    assert.are.equal(360353, data.saleId)
    local body = cjson.decode(calls[1].opts.body)
    assert.are.equal(100, body.amount)
  end)

  it("get_product_group_list uses GET", function()
    local c, calls = client()
    c.order:get_product_group_list()
    assert.are.equal("GET", calls[1].opts.method)
  end)

  it("upload builds multipart with files field name", function()
    local c, calls = client()
    local data = assert_endpoint(c, calls, "upload", "/v2/sales/upload", function()
      return c.order:upload(
        { optUserId = 1, crmId = 123, folderId = 1, salesId = 9 },
        { { name = "order.pdf", content = "pdf-bytes", content_type = "application/pdf" } })
    end)
    assert.is_true(data.saleId ~= nil)
    local req = calls[1]
    assert.matches("^multipart/form%-data; boundary=", req.opts.headers["Content-Type"])
    assert.matches('name="files"; filename="order.pdf"', req.opts.body)
    assert.matches("pdf%-bytes", req.opts.body)
    assert.matches('name="salesId"', req.opts.body)
  end)
end)
