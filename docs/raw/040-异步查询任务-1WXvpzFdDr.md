# 异步查询任务

> 适用接口：`/v2/newTask/asyncQuery`

---

## 关键提醒

> **调用前必读**
> - 请求参数与约束与 [查询任务列表](查询任务列表.md) 完全一致；
> - 本接口用于轮询异步创建后的任务结果；
> - 推荐在调用异步创建接口后，间隔一定时间再调用本接口查询。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/newTask/asyncQuery` |
| 请求方式 | `POST` |
| 功能说明 | 分页查询异步创建的任务列表（与同步查询参数一致） |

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

请求参数与 [查询任务列表](查询任务列表.md) 完全一致，请参考该文档。

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :---: | :--- |
| `userId` | Long | ✅ | 操作用户 ID，必须大于 0 |
| `exeStatus` | Byte | ✅ | 执行状态：`0` 待执行，`1` 已执行 |
| `pageNo` | Integer | ✅ | 页码，大于等于 `1` |
| `pageSize` | Integer | ✅ | 每页条数，范围 `1..200` |
| `userType` | Byte | ❌ | `1` 执行人视角，`2` 创建人视角 |
| `taskType` | Integer | ❌ | 任务类别过滤 |
| `startTime` | String | 条件必填 | 提醒开始时间，与 `endTime` 同时填写 |
| `endTime` | String | 条件必填 | 提醒结束时间，与 `startTime` 同时填写 |
| `deadlineStart` | String | 条件必填 | 截止开始日期，与 `deadlineEnd` 同时填写 |
| `deadlineEnd` | String | 条件必填 | 截止结束日期，与 `deadlineStart` 同时填写 |
| `createFrom` | Byte | ❌ | `1` 手动创建，`2` 规则创建 |
| `sortOrder` | String | ❌ | `asc`/`desc` |
| `sortBy` | Byte | ❌ | `1` 创建时间，`2` 提醒时间 |

---

## 4. 返回参数

返回结构与 [查询任务列表](查询任务列表.md) 完全一致，请参考该文档。

---

## 5. 请求示例

```
POST https://open.workec.com/v2/task/asyncQuery
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "exeStatus": 0,
    "pageNo": 1,
    "pageSize": 20
}
```

---

## 6. 成功返回示例

```json
{
    "code": 200,
    "msg": "成功",
    "data": {
        "pageNo": 1,
        "pageSize": 20,
        "total": 1,
        "list": [
            {
                "id": 4001234567891,
                "jobId": 5001234567891,
                "title": "8月回访A组",
                "exeStatus": 0,
                "taskStatus": 1,
                "endTime": "2026-08-31 23:59:59",
                "targetNum": 50,
                "completedNum": 0,
                "createFrom": 1
            }
        ]
    }
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10004 | 参数值无效 | 检查 `exeStatus`、`pageNo`、`pageSize` 等约束 |
| 10005 | 必填参数为空 | 检查 `userId`、`exeStatus`、`pageNo`、`pageSize` 是否已传 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

