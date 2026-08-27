# 新建待办

> 适用接口：`/v2/todo/create`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，必须大于 0；
> - `noticeTime`：**必填**，格式 `yyyy-MM-dd HH:mm:ss`，必须严格晚于当前时间；
> - `exeUserType`：**必填**，只能为 `1`（指定成员）或 `2`（客户跟进人）；
> - `exeType`：**必填**，只能为 `1/3/5/6/7/11`；
> - 未关联客户时 `title` 必填，最长 30 字；
> - 指定成员模式（`exeUserType=1`）下，`exeUserIds` 与 `crmIds` 不能同时各有多于 1 项。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/todo/create` |
| 请求方式 | `POST` |
| 功能说明 | 新建一条待办，返回待办 ID（jobId） |

---

## 2. 请求头

| Header | 说明 |
| :-- | :-- |
| `X-Ec-Cid` | 企业 ID |
| `X-Ec-Sign` | 签名，MD5("appId={appId}&appSecret={appSecret}&timeStamp={timeStamp}") 转大写 |
| `X-Ec-TimeStamp` | 时间戳（毫秒），有效期 120 秒 |
| `Content-Type` | `application/json` |

---

## 3. 请求参数

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :---: | :--- |
| `userId` | Long | ✅ | 操作用户 ID，必须大于 0 |
| `title` | String | 条件必填 | 待办标题，最长 30 字；未关联客户时必填；关联客户时若为空由系统生成默认标题 |
| `content` | String | ❌ | 待办内容，最长 1000 字 |
| `noticeTime` | String | ✅ | 提醒时间，格式 `yyyy-MM-dd HH:mm:ss`，必须晚于当前时间 |
| `crmIds` | List\<Long> | 条件必填 | 客户 ID 列表，最多 200 个；`exeUserType=2` 时必填 |
| `exeUserType` | Byte | ✅ | 执行人类型：`1` 指定成员，`2` 客户跟进人 |
| `exeUserIds` | List\<Long> | 条件必填 | 执行人 ID 列表，最多 100 个；`exeUserType=1` 时必填；`exeUserType=2` 时必须为空 |
| `exeType` | Integer | ✅ | 执行方式：`1` 邮件、`3` 短信、`5` 电话、`6` 微信、`7` 不限/提醒、`11` 拜访 |
| `autoMark` | Byte | ❌ | `1` 到期自动标记完成，`2` 手动标记完成；默认 `2` |

> **校验规则**：`userId`、`noticeTime`、`exeUserType`、`exeType` 为必填字段，不得为空；`exeType` 只能取 `1/3/5/6/7/11`；指定成员模式（`exeUserType=1`）下 `exeUserIds` 与 `crmIds` 不能同时各有多于 1 项。

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码，`200` 表示成功 |
| `msg` | String | 响应信息 |
| `data` | Long | 成功时返回待办 ID（jobId） |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/todo/create
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "title": "回访重点客户",
    "content": "确认本周拜访安排",
    "noticeTime": "2026-08-10 10:00:00",
    "crmIds": [30001, 30002],
    "exeUserType": 1,
    "exeUserIds": [20001],
    "exeType": 11
}
```

---

## 6. 成功返回示例

```json
{
    "code": 200,
    "msg": "成功",
    "data": 1001234567890
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10004 | 参数值无效 | 检查 `exeType`、`exeUserType`、`noticeTime` 等字段是否符合约束 |
| 10005 | 必填参数为空 | 检查 `userId`、`noticeTime`、`exeUserType`、`exeType` 是否已传 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段获取业务方返回的具体原因，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查 `X-Ec-Cid` 是否正确，企业是否已开通 API |
| 1006 | 签名错误 | 检查签名算法和 `appSecret` |
| 1008 | 签名已过期 | 检查 `X-Ec-TimeStamp` 是否在 120 秒内 |

