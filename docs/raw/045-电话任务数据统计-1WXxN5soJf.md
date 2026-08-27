# 电话任务数据统计

> 适用接口：`/v2/newTask/dataStatistics`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `taskId`：**必填**，任务 ID（jobId），大于 0；
> - `executorId`：选填，指定统计某执行人的数据；不传则统计任务整体数据。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/newTask/dataStatistics` |
| 请求方式 | `POST` |
| 功能说明 | 查询指定电话任务的数据统计概览 |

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
| `executorId` | Long | ❌ | 执行人 ID；不传则返回任务整体统计 |

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Object | 统计结果 |
| `data.total` | Integer | 号码总数 |
| `data.called` | Integer | 已拨打数 |
| `data.callDurationTotal` | Integer | 有效通话总秒数 |
| `data.callDurationDist` | Object | 通话时长分布，key 为时长段，value 为数量 |
| `data.callLabel` | Object | 通话标记分布，key 为标记值（1~10），value 为数量 |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/task/dataStatistics
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "taskId": 5001234567890
}
```

---

## 6. 成功返回示例

```json
{
    "code": 200,
    "msg": "成功",
    "data": {
        "total": 100,
        "called": 35,
        "callDurationTotal": 7200,
        "callDurationDist": {
            "1": 10,
            "2": 15,
            "3": 10
        },
        "callLabel": {
            "1": 5,
            "2": 8,
            "3": 12
        }
    }
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10005 | 必填参数为空 | 检查 `userId`、`taskId` 是否已传 |
| 10004 | 参数值无效 | 检查字段值是否大于 0 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

