# EC 主动推送类型与 data 结构（docs/push-types.md）

> 来源：官方文档《主动推送》`1jTSbKY3c`、《主动推送回调》`30ksnVNELb`
> 对应实现：`lib/resty/ecscrm/callback.lua`、`lib/resty/ecscrm/push.lua`、`lib/resty/ecscrm/enums.lua`

---

## 1. 回调机制

| 项 | 说明 |
| :--- | :--- |
| 触发方式 | EC 数据变更后，POST 到企业在 EC 后台配置的 pushUrl（同一地址可接收全部类型） |
| 响应要求 | 接收方须在 **5 秒内返回 HTTP 200**（判断的是 HTTP 状态码，不是 JSON 里的 `code`） |
| 失败处理 | 非 200 记为推送失败，**不重试**；可用 `POST /v2/apipush/getApiPush` 查询失败记录 |
| Body 编码 | JSON（UTF-8）；`type=203` 的 `talkInfo` 单条可超 10KB，需支持大 Body |
| 验签失败 | 返回 403，EC 记为推送失败 |

## 2. 验签与请求头

| 请求头 | 说明 |
| :--- | :--- |
| `X-Ec-Cid` | 企业 ID（corpId） |
| `X-Ec-TimeStamp` | 毫秒时间戳，接收端默认允许 ±30 秒偏差（`config.push_skew_ms` 可调） |
| `X-Ec-Sign` | MD5 签名（与调用侧同算法）：`upper(md5("appId=..&appSecret=..&timeStamp=<ms>"))` |
| `Ec-Access-Sign` | SHA256 签名（新版，推荐），存在时优先校验 |
| `Ec-Access-Time` | 新版签名对应的时间戳 |

> 实现：`callback:verify(headers)`；SHA256 校验见 `lib/resty/ecscrm/sign_sha256.lua`。

## 3. 通用结构

### 3.1 客户维度 / binlog 维度（type 1~33、200~203）

```json
{
  "corpId": 3507399,
  "userId": 3507400,
  "crmId": 14311049332,
  "time": "2026-06-08 10:43:22",
  "type": 201,
  "data": {}
}
```

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `corpId` | Long | 企业 ID |
| `userId` | Long | 操作人用户 ID（坐席/系统） |
| `crmId` | Long | 客户 ID，无关联时为 `0` |
| `time` | String | 事件时间 `yyyy-MM-dd HH:mm:ss` |
| `type` | Int | 推送类型 |
| `data` | Object | 业务扩展数据，各类型不同 |

### 3.2 用户维度（type 500~511）

结构与客户维度不同：**无 `crmId`**，`userId` 是被操作用户，操作人在 `optUserId`。

```json
{
  "corpId": 10000001,
  "userId": 10000099,
  "optUserId": 10000002,
  "deptId": 200,
  "account": "13800138000",
  "time": "2026-06-08 10:00:00",
  "type": 500
}
```

## 4. 推送类型总览

### 4.1 客户维度（1~33）

| type | 事件 | data 扩展 |
| ---: | :--- | :--- |
| 1 | 新增客户 | 无 |
| 2 | 更新客户资料 | 无 |
| 3 | 新增客户资料 | 无 |
| 4 | 更新客户标签 | `sourceList` |
| 5 | 新增销售金额（订单） | `saleId` |
| 6 | 更新销售金额（订单） | `saleId` |
| 7 | 合并客户 | `conbineCrmidList` |
| 8 | 放弃客户 | 无 |
| 9 | 转让客户 | 无 |
| 10 | 领取客户 | 无 |
| 11 | 分配客户 | 无 |
| 12 | 删除客户 | 无 |
| 13 | 新增联系人 | 无 |
| 14 | 新增联系人资料 | 无 |
| 15 | 更新联系人资料 | 无 |
| 16 | 删除联系人 | 无 |
| 17 | 修改客户进展 | 无 |
| 18 | 新增跟进记录 | `content` |
| 19 | 转换客户类型 | 无 |
| 20 | 共享关系变动 | `actUserMap` |
| 30 | 电话联系客户 | `content`、`contactNo` |
| 31 | 短信联系客户 | `content`、`contactNo` |
| 32 | QQ 联系客户 | `content`、`contactNo` |
| 33 | 邮件联系客户 | `content`、`contactNo` |

### 4.2 Binlog 维度（200~203）

| type | 事件 | 说明 |
| ---: | :--- | :--- |
| 200 | 新增客户详情数据 | 客户详情 binlog |
| 201 | 新增通话记录详情 | 通话记录明细 |
| 202 | 新增/更新通话录音路径 | `path` 录音可下载 |
| 203 | AI 外呼通话记录 | 含 `talkInfo` 对话文字 |

### 4.3 用户维度（500~511）

| type | 事件 | 触发时机 |
| ---: | :--- | :--- |
| 500 | 创建用户 | 新增员工账号 |
| 501 | 禁用用户 | 账号被禁用 |
| 502 | 解禁用户 | 从禁用恢复 |
| 503 | 修改用户信息 | 基本信息变更 |
| 504 | 用户离职 | 办理离职 |
| 505 | 启用用户 | 账号重新启用 |
| 509 | 更新账号 | 登录账号（手机号）变更 |
| 511 | 离职后删除 | 离职账号被彻底删除 |

## 5. 客户维度 data 结构

| type | data 字段 | 类型 | 说明 |
| ---: | :--- | :--- | :--- |
| 1/2/3/8/9/10/11/12/13~17/19 | — | — | `data` 为空对象 `{}` |
| 4 | `sourceList` | String[] | 更新后的标签名称列表 |
| 5/6 | `saleId` | Long | 销售订单 ID |
| 7 | `conbineCrmidList` | Long[] | 被合并（废弃）的客户 ID 列表 |
| 18 | `content` | String | 跟进内容 |
| 20 | `actUserMap` | Object | 共享关系变动明细，key=userId，value=操作详情 |
| 30~33 | `content` | String | 联系内容/短信内容 |
| 30~33 | `contactNo` | String | 联系方式（电话号/QQ/邮箱） |

示例（type=30 电话联系）：

```json
{
  "corpId": 10000001, "userId": 10000002, "crmId": 14311049332,
  "time": "2026-06-08 10:43:38", "type": 30,
  "data": { "content": "", "contactNo": "13800138000" }
}
```

## 6. 通话记录回调（201 / 202）

| data 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `wasteId` | Long | 通话记录 ID |
| `phoneNumber` | String | 客户电话号码（明文） |
| `startTime` | String | 通话开始时间 `yyyy-MM-dd HH:mm:ss` |
| `callTime` | Int | 通话时长（秒） |
| `inOutType` | Int | `1`=呼入，`2`=呼出 |
| `callType` | Int | 电话类型（见下） |
| `path` | String | 录音地址；201 时可能为空，202 时有值 |

**callType 枚举**：1 座机 / 2 EC云呼 / 3 总机 / 4 手机 / 5 EC云总机 / 6 外部电话 / 11 小号（完整列表见 `enums.CALL_TYPE`）。

## 7. AI 外呼回调（type=203）

> `talkInfo` 为对话内容，单条可 >10KB，且**不写入 EC 推送日志库**，只在 HTTP 回调中传输。

data 字段：

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `callId` | String | 通话唯一标识（UUID） |
| `wasteId` | Long | 通话记录 ID，无关联为 0 |
| `contactId` | Long | 联系人 ID，无关联为 0 |
| `callNo` | String | 主叫号码（外呼线路号） |
| `phoneNumber` | String | 被叫号码（客户手机号，明文） |
| `lineId` | Int | 线路 ID |
| `sipLine` | String | SIP 线路标识（如 `116_1`） |
| `startTime` / `endTime` | String | 起止时间 |
| `callTime` | Int | 通话时长（秒） |
| `inOutType` | Int | `1`=呼入，`2`=呼出 |
| `callType` | Int | 固定 `97`（AI 外呼） |
| `convert` | Int | 是否转人工：0 否 / 1 是 |
| `intention` | Int | 意向度：1 高 / 2 一般 / 3 低 / 4 无 |
| `mark` | Int | 通话标记：1 已接通 / 2 空号 / 3 关机 / 4 停机 / 5 不在服务区 / 6 被叫忙 / 7 网络忙 / 8 呼入限制 / 9 其他 |
| `round` | Int | 对话轮次 |
| `feedback` | Int | 是否有反馈：0 无 / 1 有 |
| `path` | String | 录音下载地址 |
| `talkInfo` | String | 对话记录 JSON 字符串 |

`talkInfo` 反序列化后为数组，每项：

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `text` | String | 说话内容（ASR 文字） |
| `callTime` | Long | 说话时间戳（毫秒） |
| `userId` | String | 发言人：`trtc-ai-agent`=AI，其他为坐席 userId |
| `userType` | Int | `1`=AI 机器人，`2`=客户 |
| `msgId` | String | 消息 ID（当前为空串） |

## 8. 用户维度回调结构

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `corpId` | Long | 企业 ID |
| `userId` | Long | **被操作用户 ID** |
| `optUserId` | Long | 操作人用户 ID |
| `deptId` | Long | 所属部门 ID |
| `account` | String | 用户账号（手机号） |
| `time` | String | 操作时间 |
| `type` | Int | 推送类型 |

## 9. 库内用法

```lua
local ecscrm = require "resty.ecscrm"

local client = ecscrm.new({ corp_id = ..., app_id = ..., app_secret = ... })

-- 按类型注册处理器（也可用 "*" 注册兜底）
client.callback:on(ecscrm.enums.PUSH_TYPE.CALL_ADD, function(body)
    -- body.data.wasteId / phoneNumber / startTime ...
    return true          -- 返回 false, err 会让 EC 记为推送失败
end)

client.callback:on(ecscrm.enums.PUSH_TYPE.AI_CALL, function(body)
    local talk = require("cjson.safe").decode(body.data.talkInfo)  -- 数组
    return true
end)

-- 在 nginx location 中调用：验签 + 读取 body + 分发 + 回 200
client.callback:handle()
```

| 能力 | 接口 |
| :--- | :--- |
| 注册处理器 | `callback:on(type|"*", handler)` |
| 校验签名/时间戳 | `callback:verify(ngx.req.get_headers())` |
| 完整处理（验签+body+分发+应答） | `callback:handle()` |
| 查询失败推送 | `client.push:query_api_push({beginTime=..., endTime=...})` |

## 10. 注意事项

1. **5 秒硬限制**：handler 里避免同步慢操作（大批量落库请转异步）；超时即失败且不重试。
2. **大 Body**：`ngx.req.get_body_data()` 对大 Body 返回 nil，实现已回退读取 `ngx.req.get_body_file()`。
3. **用户维度无 crmId**：按 type 区分结构，不要假设 `crmId` 一定存在。
4. **203 的 talkInfo 是字符串**：需二次 `cjson.decode`，且长度可能超 Nginx 默认缓冲区（注意 `client_body_buffer_size`）。
5. **推送不保证顺序**：以 `time` 为准，落库建议按业务主键 upsert。
