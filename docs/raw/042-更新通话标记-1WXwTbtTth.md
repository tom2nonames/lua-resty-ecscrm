# 更新通话标记

> 适用接口：`/v2/newTask/updateDetailStatus`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `taskId`：**必填**，任务 ID（jobId），大于 0；
> - `itemId`：**必填**，明细 ID（即 `listId`），大于 0；
> - `callLabel`：**必填**，取值范围 `1~10`（不能为 0）。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/newTask/updateDetailStatus` |
| 请求方式 | `POST` |
| 功能说明 | 为指定任务明细保存通话标记 |

---

## 2. 请求头

| Header | 说明 |
| :-- | :-- |
| `X-Ec-Cid` | 企业 ID |
| `X-Ec-Sign` | 签名 |
| `X-Ec-TimeStamp` | 时间戳（毫秒） |
| `Content-Type` | `application/json` |

---

## 3. 请求参数

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :---: | :--- |
| `userId` | Long | ✅ | 操作用户 ID，必须大于 0 |
| `taskId` | Long | ✅ | 任务 ID（jobId），必须大于 0 |
| `itemId` | Long | ✅ | 明细 ID（listId），必须大于 0 |
| `callLabel` | Integer | ✅ | 通话标记，取值范围 `1~10`，不能为 0 |

> **校验规则**：所有字段均必填；`callLabel` 必须在 `1~10` 范围内（明确不允许传 `0`）。

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Boolean | 操作结果，成功为 `true` |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/task/updateDetailStatus
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "taskId": 5001234567890,
    "itemId": 6001234567890,
    "callLabel": 3
}
```

---

## 6. 成功返回示例

```json
{
    "code": 200,
    "msg": "成功",
    "data": true
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10005 | 必填参数为空 | 检查 `userId`、`taskId`、`itemId`、`callLabel` 是否已传 |
| 10004 | 参数值无效 | 检查 `callLabel` 是否在 `1~10` 范围内 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

