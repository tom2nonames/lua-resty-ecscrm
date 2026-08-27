# 新建分配电话任务

> 适用接口：`/v2/newTask/create`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `title`：**必填**，任务名称，最长 30 字；
> - `fileId`：**必填**，号码文件 ID；
> - `allocationType`：**必填**，只能为 `2`（平均分配）或 `3`（自定义分配）；
> - `allocations`：**必填**，1~10 项；每项 `userId` 与 `numberCount`（大于 0）均必填；
> - `endTime`：**必填**，截止时间，必须晚于当前时间。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/newTask/create` |
| 请求方式 | `POST` |
| 功能说明 | 新建一个分配电话任务，返回用户任务 ID（userTaskId） |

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
| `title` | String | ✅ | 任务名称，最长 30 字 |
| `fileId` | String | ✅ | 号码文件 ID，不能为空 |
| `allocationType` | Byte | ✅ | 分配方式：`2` 平均分配，`3` 自定义分配 |
| `allocations` | List\<Object> | ✅ | 执行人分配列表，1~10 项 |
| `allocations[].userId` | Long | ✅ | 执行人用户 ID，必须大于 0 |
| `allocations[].numberCount` | Integer | ✅ | 分配号码数，必须大于 0 |
| `endTime` | String | ✅ | 截止时间，格式 `yyyy-MM-dd HH:mm:ss`，必须晚于当前时间 |

> **校验规则**：所有字段均必填；`allocationType` 只能为 `2` 或 `3`；`allocations` 必须为 1~10 项；`endTime` 必须严格晚于当前时间。

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码，`200` 表示成功 |
| `msg` | String | 响应信息 |
| `data` | Long | 成功时返回用户任务 ID（userTaskId） |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/task/create
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "title": "7月客户回访任务",
    "fileId": "file_abc123",
    "allocationType": 3,
    "allocations": [
        { "userId": 20001, "numberCount": 50 },
        { "userId": 20002, "numberCount": 50 }
    ],
    "endTime": "2026-08-31 23:59:59"
}
```

---

## 6. 成功返回示例

```json
{
    "code": 200,
    "msg": "成功",
    "data": 3001234567890
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10004 | 参数值无效 | 检查 `allocationType`、`endTime`、`allocations` 数量及每项 `numberCount` 是否合法 |
| 10005 | 必填参数为空 | 检查 `userId`、`title`、`fileId`、`allocationType`、`allocations`、`endTime` 是否已传 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查 `X-Ec-Cid` 是否正确，企业是否已开通 API |
| 1006 | 签名错误 | 检查签名算法和 `appSecret` |
| 1008 | 签名已过期 | 检查 `X-Ec-TimeStamp` 是否在 120 秒内 |

