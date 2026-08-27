# 任务详情

> 适用接口：`/v2/newTask/detail`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `taskId`：**必填**，任务 ID（即 `jobId`），大于 0。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/newTask/detail` |
| 请求方式 | `POST` |
| 功能说明 | 获取单个电话任务的详情信息 |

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

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Object | 任务详情 |
| `data.id` | Long | 任务明细 ID |
| `data.userTodoId` | Long | 用户任务 ID |
| `data.jobId` | Long | 任务 ID（jobId） |
| `data.title` | String | 任务名称 |
| `data.content` | String | 任务内容 |
| `data.noticeTime` | String | 提醒时间 |
| `data.endTime` | String | 截止时间 |
| `data.taskType` | Integer | 任务类别 |
| `data.exeStatus` | Byte | 执行状态：`0` 待执行，`1` 已执行 |
| `data.taskStatus` | Byte | 任务状态：`1` 未开始，`2` 进行中，`3` 已完成，`4` 已逾期 |
| `data.targetNum` | Integer | 目标号码总数 |
| `data.completedNum` | Integer | 已拨打数 |
| `data.creatorId` | Long | 创建人 ID |
| `data.creatorName` | String | 创建人姓名 |
| `data.creatorFace` | String | 创建人头像 URL |
| `data.executorId` | Long | 执行人 ID |
| `data.executorName` | String | 执行人姓名 |
| `data.executorFace` | String | 执行人头像 URL |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/task/detail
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
        "id": 4001234567890,
        "userTodoId": 3001234567890,
        "jobId": 5001234567890,
        "title": "7月客户回访任务",
        "exeStatus": 0,
        "taskStatus": 2,
        "endTime": "2026-08-31 23:59:59",
        "targetNum": 100,
        "completedNum": 20,
        "creatorId": 20001,
        "creatorName": "张三",
        "executorId": 20001,
        "executorName": "张三"
    }
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10005 | 必填参数为空 | 检查 `userId`、`taskId` 是否已传 |
| 10004 | 参数值无效 | 检查 `userId`、`taskId` 是否大于 0 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

