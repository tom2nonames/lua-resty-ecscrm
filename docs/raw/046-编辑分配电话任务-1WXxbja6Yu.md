# 编辑分配电话任务

> 适用接口：`/v2/newTask/update`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `jobId`：**必填**，任务 ID，大于 0；
> - `title`、`endTime`、`transferUserIdMap` 至少传一项，不能全部为空；
> - 为全量编辑操作，建议先调用任务详情接口获取当前配置再提交。

> 注意：与新建任务不同，编辑任务时 `jobId` 为**必填**字段。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/newTask/update` |
| 请求方式 | `POST` |
| 功能说明 | 编辑分配电话任务的名称、截止时间或转移执行人 |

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
| `jobId` | Long | ✅ | 任务 ID，必须大于 0 |
| `title` | String | 条件必填 | 新任务名称，最长 30 字；与 `endTime`、`transferUserIdMap` 至少传一项 |
| `endTime` | String | 条件必填 | 新截止时间，格式 `yyyy-MM-dd HH:mm:ss`；与 `title`、`transferUserIdMap` 至少传一项 |
| `transferUserIdMap` | Object | 条件必填 | 执行人转移映射，key 为原执行人 ID，value 为新执行人 ID；与 `title`、`endTime` 至少传一项 |

> **校验规则**：`userId`、`jobId` 必填；`title`、`endTime`、`transferUserIdMap` 三者至少提供一项。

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
POST https://open.workec.com/v2/task/update
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "jobId": 5001234567890,
    "title": "7月客户回访任务（修订版）",
    "endTime": "2026-09-30 23:59:59"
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
| 10005 | 必填参数为空 | 检查 `userId`、`jobId` 是否已传；`title`/`endTime`/`transferUserIdMap` 至少传一项 |
| 10004 | 参数值无效 | 检查字段格式与约束 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

