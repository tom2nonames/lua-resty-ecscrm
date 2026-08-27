# 异步查询待办

> 适用接口：`/v2/todo/asyncQuery`

---

## 关键提醒

> - 本接口与 [查询待办](./查询待办.md) **请求参数、返回字段完全一致**，接口名称中的"异步"不表示延迟结果或状态轮询，方法立即返回列表结果；
> - `userId`：**必填**，大于 0；
> - `exeStatus`：**必填**，`0` 待执行，`1` 已执行；
> - `pageNo`：**必填**，大于等于 `1`；
> - `pageSize`：**必填**，范围 `1..200`。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/todo/asyncQuery` |
| 请求方式 | `POST` |
| 功能说明 | 分页查询待办列表（与查询待办参数一致，立即返回结果） |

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

与 [查询待办](./查询待办.md) 完全一致，请参阅该文档的参数说明。

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :---: | :--- |
| `userId` | Long | ✅ | 操作用户 ID，必须大于 0 |
| `userType` | Byte | ❌ | `1` 执行人视角（我的），`2` 创建人视角（团队） |
| `exeStatus` | Byte | ✅ | 执行状态：`0` 待执行，`1` 已执行 |
| `taskType` | Integer | ❌ | 执行方式过滤：`1/3/5/6/7/11` |
| `startTime` | String | 条件必填 | 提醒开始时间，格式 `yyyy-MM-dd HH:mm:ss`，与 `endTime` 必须同时填写 |
| `endTime` | String | 条件必填 | 提醒结束时间，格式 `yyyy-MM-dd HH:mm:ss`，与 `startTime` 必须同时填写 |
| `deadlineStart` | String | 条件必填 | 截止开始日期，格式 `yyyy-MM-dd`，与 `deadlineEnd` 必须同时填写 |
| `deadlineEnd` | String | 条件必填 | 截止结束日期，格式 `yyyy-MM-dd`，与 `deadlineStart` 必须同时填写 |
| `createFrom` | Byte | ❌ | `1` 手动创建，`2` 规则创建；不传表示全部 |
| `isRelatedToCustomer` | Byte | ❌ | `0` 未关联客户，`1` 已关联客户；不传表示全部 |
| `sortOrder` | String | ❌ | `asc` 升序，`desc` 降序；默认 `desc` |
| `sortBy` | Byte | ❌ | `1` 创建时间，`2` 提醒时间；默认 `1` |
| `pageNo` | Integer | ✅ | 页码，大于等于 `1` |
| `pageSize` | Integer | ✅ | 每页条数，范围 `1..200` |

---

## 4. 返回参数

与 [查询待办](./查询待办.md) 完全一致，请参阅该文档的返回参数说明。

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Object | 分页结果 |
| `data.pageNo` | Integer | 当前页码 |
| `data.pageSize` | Integer | 当前页大小 |
| `data.total` | Long | 总记录数 |
| `data.list` | List | 待办列表，字段结构同查询待办 |
| `data.list[].id` | Long | 待办 ID（jobId） |
| `data.list[].userTodoId` | Long | 用户待办 ID |
| `data.list[].title` | String | 标题 |
| `data.list[].content` | String | 内容 |
| `data.list[].exeStatus` | Byte | 执行状态：`0` 待执行，`1` 已执行 |
| `data.list[].taskStatus` | Byte | 待办级状态：`1` 未开始，`2` 进行中，`3` 已完成，`4` 已逾期 |
| `data.list[].noticeTime` | String | 提醒时间 |
| `data.list[].createTime` | String | 创建时间 |
| `data.list[].endTime` | String | 截止时间 |
| `data.list[].createFrom` | Byte | `1` 手动创建，`2` 规则创建 |
| `data.list[].source` | Integer | 创建来源；Open API 创建固定为 `17` |
| `data.list[].targetNum` | Integer | 目标数 |
| `data.list[].completedNum` | Integer | 已完成数 |
| `data.list[].firstCustomerName` | String | 首位关联客户名称；无关联客户时为 `null` |
| `data.list[].customerSummary` | String | 客户摘要；无关联客户时为 `null` |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/todo/asyncQuery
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
                "id": 1001234567890,
                "userTodoId": 2001234567890,
                "title": "回访重点客户",
                "exeStatus": 0,
                "taskStatus": 1,
                "noticeTime": "2026-08-10 10:00:00",
                "createTime": "2026-07-16 09:00:00",
                "createFrom": 1,
                "source": 17,
                "targetNum": 2,
                "completedNum": 0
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
| 10004 | 参数值无效 | 检查 `exeStatus`、`taskType`、`pageNo`、`pageSize` 等是否符合约束 |
| 10005 | 必填参数为空 | 检查 `userId`、`exeStatus`、`pageNo`、`pageSize` 是否已传 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查 `X-Ec-Cid` 与签名 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

