# lua-resty-ecscrm

基于 [OpenResty](https://openresty.org) 的 **EC（亿客 CRM）开放平台 API v2** 调用库。
以 cosocket 非阻塞方式调用 [EC Open API](https://open.workec.com/newdoc/)，并提供主动推送接收端。

## 特性

- **三种认证模式**：标准签名（`X-Ec-Sign`，MD5）/ 第三方 Token 签名 / 直接 Token（`X-Ec-Third-Token`）
- **签名自动生成**：毫秒时间戳 + 大写 MD5，签名有效期处理（1008 自动重签重发）
- **AES 加密传输**：`X-Ec-Encryption-Type: AES`（AES-128/192/256-ECB + Base64，自动按密钥长度选择）
- **客户端限流守卫**：300 次/分、单接口 5 万/天、总量 20 万/天、3 秒同参去重（shared dict，本地拦截）
- **重试**：429/1001/1012 指数退避；读接口默认重试、写接口默认不重试（可配置）
- **统一错误模型**：`EcError { code, msg, http_status, err_type, retryable, rate_limited }`，错误码表从官方文档提取
- **业务域模块**：客户 / 企业联系人 / 沟通轨迹 / 异步任务 / 推送 / 组织架构 / 配置 / 统计 / 标签 / 线索 / AI
- **主动推送接收端**：MD5/SHA256 双验签、时间戳窗口、按 type 分发、5 秒内应答、大 Body（type=203 talkInfo >10KB）文件回退读取

## 依赖

- OpenResty ≥ 1.19（LuaJIT 2.1）
- `lua-resty-http` 0.17.x
- `lua-resty-string` ≥ 0.13（AES/SHA256）

## 安装

```bash
# luarocks
luarocks install lua-resty-ecscrm

# 或直接 clone 后设置 LUA_PATH 指向 lib/
git clone https://github.com/ecscrm/lua-resty-ecscrm.git
# export LUA_PATH="$PWD/lua-resty-ecscrm/lib/?.lua;$PWD/lua-resty-ecscrm/lib/?/init.lua;;"
```

## 快速上手

```lua
-- nginx.conf 需要: lua_shared_dict ecscrm_limits 10m;
local ecscrm = require "resty.ecscrm"

local client = ecscrm.new({
    corp_id   = 10001,          -- 企业管理后台-应用互联获取
    app_id    = "your_app_id",
    app_secret = "your_app_secret",
    -- 可选
    -- auth_mode = "sign",      -- sign | token_sign | token
    -- token    = "...",        -- token_sign / token 模式必填
    -- aes_key  = "...",        -- 16/24/32 字节，启用 AES 加密传输
    -- base_url = "https://open.workec.com",
    -- timeout  = 10000,
})

-- 客户列表查询
local data, err = client.customer:query_list({
    pageNo = 1, pageSize = 50,
    includes = { "name", "mobile", "crmId" },
    step = { 1, 2 },
})
if err then
    ngx.log(ngx.ERR, "query failed: ", err.code, " ", err.msg)
    return
end
ngx.say(data.pageInfo.total)

-- 新增客户（AES 加密传输）
local data, err = client.customer:add_customer({
    optUserId = 7689179,
    list = { { name = "张三", mobile = "13510472121" } },
}, { aes = true })

-- 企业联系人
client.contact:add({ optUserId = 1, crmId = 123, crmContactBookVO = { name = "李四" } })

-- 异步任务：创建 → 轮询
local task = client.task:create({ type = 1, ... })
local result = client.task:wait_task(task.taskId, { timeout = 300 })
-- result.file 为导出文件路径

-- 配置类查询（client.cfg，避免与客户端设置字段冲突）
client.cfg:get_stages()
```

## 主动推送接收端

```lua
-- nginx.conf:
--   location = /push {
--       content_by_lua_block { ... 见下 ... }
--   }
local ecscrm = require "resty.ecscrm"

local client = ecscrm.new({ corp_id = ..., app_id = ..., app_secret = ... })

-- 注册处理器（可按类型注册，或 "*" 全量）
client.callback:on(ecscrm.enums.PUSH_TYPE.ADD_CUSTOMER, function(body)
    -- body: {corpId, userId, crmId, time, type, data}
    -- 落库处理...
    return true                     -- 返回 false 表示处理失败（EC 将记为推送失败）
end)
client.callback:on({ 201, 202 }, function(body)  -- 通话记录
    return true
end)
client.callback:on(203, function(body)           -- AI 外呼（talkInfo 对话记录）
    local talk = body.data.talkInfo
    return true
end)

-- 处理推送（自动验签 + 分发 + 应答；5 秒内返回 HTTP 200）
client.callback:handle()
```

验签说明：
- 旧版 `X-Ec-Sign`：MD5，算法与调用侧签名一致（自动验证）
- 新版 `Ec-Access-Sign`：SHA256，文档未给出算法细节，内置实现与 MD5 同构
  （`sha256("appId=..&appSecret=..&timeStamp=..").upper()`），
  如官方算法不同，可用 `config.sha256_verify = function(sign, ts, cfg) ... end` 覆盖
- 时间戳窗口默认 ±30 秒，可用 `config.push_skew_ms` 调整

## 业务域速查

| client 属性 | 域 | 代表方法 |
| :--- | :--- | :--- |
| `client.customer` | 客户 | `add_customer` `update_customer` `batch_update_customer` `combine_customer` `abandon_customer` `change_follow_user` `update_step` `query_list` `query` `precise_query` `export_customer` `query_exist` `get_repeat_mobile` `check_repeat_number` `query_label` `get_customer_group` `upload_file` `file_list` `folder_list` |
| `client.contact` | 企业联系人 | `add` `delete` `update` `list` |
| `client.track` | 沟通记录&轨迹 | `get_trajectory` `add_tel_record` `tel_record_history_query` `call` `get_free_status_uid` `add_api_tel_record` `get_tel_voice` |
| `client.task` | 异步任务 | `create` `query` `wait_task` |
| `client.push` | 推送通知 | `send_notice` `query_api_push` `query_api_push_range` |
| `client.callback` | 推送接收 | `on` `verify` `handle` |
| `client.org` | 架构和权限 | `struct_info` `role_*` `user_*` `dept_*` |
| `client.cfg` | 配置相关 | `get_stages` `get_field_mapping` `get_pubic_pond` `get_channel_source` `get_label_info` ... |
| `client.stat` | 统计 | `phone_digital` `tag_digital` `step_count` `select_*` ... |
| `client.tag` | 客户标签 | `update` `delete_crm_labels` `update_label_group_name` |
| `client.lead` | 线索 | `import` `get_custom_field` |
| `client.ai` | AI 相关 | `upload_analysis` `analysis_page_list` |
| `client.order` | 订单&产品 | `add_sales` `update_sales` `update_status` `get_sales` `get_sales_detail` `get_sales_field_mapping` `delete_sales_by_ids` `add_product` `update_product` `get_product_list` `add_payment_record` `edit_payment_record` `add_payment_plan` `update_payment_plan` `get_payment_plan_list` `save_return` `upload`（附件 multipart）... |

接口端点与入参细节见 [docs/api-map.md](docs/api-map.md) 与 [docs/raw/](docs/raw/)（官方文档原文）。

## 自定义字段自动适配

读接口（客户/企业联系人/订单/产品列表与详情）返回的 `fieldInfos`/`fields` 默认**自动适配**为结构化数据，无需手工解析。库会按模块自动拉取并缓存字段定义（`getFieldMapping` 等，TTL 默认 10 分钟，`config.defs_ttl` 可调）：

```lua
local data = client.customer:query_list({ pageNo = 1 })
local fi = data.customerInfoList[1].fieldInfos   -- 富记录数组，可用 fieldId 索引

fi[81344061].value  -- 单选 -> { option_id=1709262, option_name="是" }
fi[81375932].value  -- 货币 -> { currency_code=1, currency="CNY", amount=10000 }
fi[81375945].value  -- 复选 -> { {option_id, option_name}, ... }
fi[81344225].value  -- 手机 -> { country_code="+86", number="13510472126" }
fi[81375936].value  -- 级联 -> { ids={1810828,1810829}, names={"中国","广东"} }
fi[81376999].value  -- 数值 -> 42（number）
-- 其余类型（文本/时间/邮箱/微信/超链接等）原样返回字符串
```

每条记录含 `field_id` / `field_key` / `field_name` / `field_type` / `value`（结构化）/ `raw`（原始值）。多级联动的名称解析自动拉取 `getCasCadeFieldMapping`。关闭方式：`config.adapt_fields = false`；字段定义拉取失败时**原样返回**（fail-open，不影响读取）。级联字段接口也可手动调用：`client.cfg:get_cas_cade_field_mapping()`。

### 自定义字段键映射（field_key_loader）

如果要把输出里的字段键（fieldId）转成你自己的业务键，通过 config 绑定的自定义函数实现，按指定频率拉取并缓存，转换时自动使用：

```lua
local client = ecscrm.new({
    corp_id = ..., app_id = ..., app_secret = ...,
    field_key_loader = function(c)
        -- 拉取客户/联系人/订单/产品的字段键匹配关系并返回（可分模块或 flat）
        return {
            customer = { [81344061] = "vip_flag", [81375932] = "deal_amount" },
            contact  = { [81344061] = "contact_vip" },
            order    = { [81375932] = "order_amount" },
            product  = { [81375932] = "product_amount" },
        }
        -- 或 flat（应用于所有模块）: return { [81344061] = "vip_flag" }
    end,
    field_key_refresh = 300,  -- 秒；默认 300，窗口内只拉取一次并缓存
})
```

转换后每条记录带 `field_key`（业务键，未映射时回退为原始 fieldId），且容器支持用业务键直接索引：

```lua
local fi = data.customerInfoList[1].fieldInfos
fi.vip_flag.value.option_name   -- "是"
fi.deal_amount.value.amount     -- 10000
fi[81344061].field_key          -- "vip_flag"
```

loader 失败时不缓存、按刷新频率重试，不影响读取（fail-open）。

## 多租户

管理多个 EC 企业（租户）的客户端：

```lua
local tenant = require "resty.ecscrm.tenant"
local mgr = tenant.new({
    tenants = require("conf.tenants"),   -- { {name,type,origin,appkey,appsecret,cid,state}, ... }
    defaults = { timeout = 8000 },       -- 合并进每个客户端的默认配置
})
local client = mgr:get("绿环再生资料-上游")   -- 按名称（懒创建并缓存）
local ups   = mgr:get_by_type("up")           -- 按类型取全部（state~=enable 的跳过）
mgr:list()                                    -- 元信息（不含密钥）
```

租户配置映射：`cid → corp_id`、`appkey → app_id`、`appsecret → app_secret`；每个租户的客户端实例独立持有字段定义缓存、限流计数（按 corp_id 隔离）等。

## 真环境冒烟

```bash
# 1. 配置租户: 复制 conf/tenants.example.lua 为 conf/tenants.lua 并填入真实凭证（该文件已 gitignore）
# 2. 运行只读冒烟（getFieldMapping + queryList 第一页，验证签名/连通性/字段自适配）:
resty --http-conf "lua_ssl_trusted_certificate /etc/ssl/cert.pem; lua_ssl_verify_depth 5;" \
    -I lib examples/smoke.lua [租户名称]
```

注意：
- EC 证书链为 TrustAsia 3 层，OpenResty 默认 `lua_ssl_verify_depth=1` 会报
  `20: unable to get local issuer certificate`，需提高到 `>=3`（nginx.conf 同理）。
- 若返回 `1003 请求IP不合法`，需在企业后台【应用互联-API 开发接口】把出口 IP 加入信任 IP。

## 错误处理

所有接口返回 `(data, err)`；成功时 `err == nil`，失败时 `err` 为 `EcError`：

```lua
err = {
    code = 1006,          -- 业务码（负数=本地错误，如 -11 网络失败）
    msg  = "签名错误",     -- 错误消息
    http_status = 200,    -- HTTP 状态码
    err_type = "auth",    -- ok | auth | rate_limit | param | business | network | protocol
    retryable = false,    -- 是否可安全重试
    rate_limited = false, -- 是否限流
}
```

常用业务码：200 成功 / 1001 繁忙 / 1006 签名错误 / 1008 签名过期 / 1010-1013 限流 / 3001 手机号重复。
完整码表见 `lib/resty/ecscrm/errors.lua`。

## 测试

```bash
make test          # 单元 + 集成
make unit          # busted 单元/契约测试（resty 环境下运行）
make integration   # Test::Nginx 集成测试（真实 OpenResty + mock EC 上游）
```

## 文档

- 官方开放平台文档：https://open.workec.com/newdoc/
- 签名算法：[EC API 认证对接指引](https://open.workec.com/newdoc/doc/1hzrmo5Kq)
- 接口限流：[限流说明](https://open.workec.com/newdoc/doc/1hzd6vTRQ)
- 主动推送：[推送文档](https://open.workec.com/newdoc/doc/1jTSbKY3c) / [回调说明](https://open.workec.com/newdoc/doc/30ksnVNELb)
- 查询主动推送：[getApiPush](https://open.workec.com/newdoc/doc/2UCZAFYjQr)

## 许可

Apache-2.0
