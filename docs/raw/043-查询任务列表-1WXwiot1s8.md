# 查询任务列表

> 适用接口：`/v2/newTask/query`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `exeStatus`：**必填**，`0` 待执行，`1` 已执行；
> - `pageNo`：**必填**，大于等于 `1`；
> - `pageSize`：**必填**，范围 `1..200`；
> - `startTime` 与 `endTime` 必须同时填写或同时不填；
> - `deadlineStart` 与 `deadlineEnd` 必须同时填写或同时不填。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/newTask/query` |
| 请求方式 | `POST` |
| 功能说明 | 分页查询分配电话任务列表 |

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
| `userType` | Byte | ❌ | `1` 执行人视角，`2` 创建人视角 |
| `exeStatus` | Byte | ✅ | 执行状态：`0` 待执行，`1` 已执行 |
| `taskType` | Integer | ❌ | 任务类别过滤 |
| `startTime` | String | 条件必填 | 提醒开始时间，格式 `yyyy-MM-dd HH:mm:ss`，与 `endTime` 必须同时填写 |
| `endTime` | String | 条件必填 | 提醒结束时间，格式 `yyyy-MM-dd HH:mm:ss`，与 `startTime` 必须同时填写 |
| `deadlineStart` | String | 条件必填 | 截止开始日期，格式 `yyyy-MM-dd`，与 `deadlineEnd` 必须同时填写 |
| `deadlineEnd` | String | 条件必填 | 截止结束日期，格式 `yyyy-MM-dd`，与 `deadlineStart` 必须同时填写 |
| `createFrom` | Byte | ❌ | `1` 手动创建，`2` 规则创建 |
| `sortOrder` | String | ❌ | `asc` 升序，`desc` 降序 |
| `sortBy` | Byte | ❌ | `1` 创建时间，`2` 提醒时间 |
| `pageNo` | Integer | ✅ | 页码，大于等于 `1` |
| `pageSize` | Integer | ✅ | 每页条数，范围 `1..200` |

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Object | 分页结果 |
| `data.pageNo` | Integer | 当前页码 |
| `data.pageSize` | Integer | 当前页大小 |
| `data.total` | Long | 总记录数 |
| `data.list` | List | 任务列表 |
| `data.list[].id` | Long | 任务明细 ID |
| `data.list[].userTodoId` | Long | 用户任务 ID |
| `data.list[].jobId` | Long | 任务 ID（jobId） |
| `data.list[].title` | String | 任务名称 |
| `data.list[].content` | String | 任务内容 |
| `data.list[].exeStatus` | Byte | 执行状态：`0` 待执行，`1` 已执行 |
| `data.list[].taskStatus` | Byte | 任务状态：`1` 未开始，`2` 进行中，`3` 已完成，`4` 已逾期 |
| `data.list[].noticeTime` | String | 提醒时间 |
| `data.list[].endTime` | String | 截止时间 |
| `data.list[].targetNum` | Integer | 目标号码总数 |
| `data.list[].completedNum` | Integer | 已拨打数 |
| `data.list[].taskType` | Integer | 任务类别 |
| `data.list[].createFrom` | Byte | `1` 手动创建，`2` 规则创建 |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/task/query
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
        "total": 3,
        "list": [
            {
                "id": 4001234567890,
                "userTodoId": 3001234567890,
                "jobId": 5001234567890,
                "title": "7月客户回访任务",
                "exeStatus": 0,
                "taskStatus": 2,
                "endTime": "2026-08-31 23:59:59",
                "targetNum": 100,
                "completedNum": 20,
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
| 10004 | 参数值无效 | 检查 `exeStatus`、`pageNo`、`pageSize` 等是否符合约束 |
| 10005 | 必填参数为空 | 检查 `userId`、`exeStatus`、`pageNo`、`pageSize` 是否已传 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查 `X-Ec-Cid` 与签名 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

