# 更改待办明细状态

> 适用接口：`/v2/todo/updateDetailStatus`

---

## 关键提醒

> - `userId`：**必填**，大于 0；
> - `taskId`：**必填**，待办 ID；
> - `listIds`：**必填**，非空列表，来自查询待办明细返回的 `listId`；
> - `exeType`：**必填**，只能为 `0`（改为待执行）、`1`（自动已执行）、`2`（手动已执行）；
> - 重复标记或不满足业务条件时，接口返回 `10002` 并附带业务原因。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/todo/updateDetailStatus` |
| 请求方式 | `POST` |
| 功能说明 | 批量更改待办明细状态（标记完成/未完成） |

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
| `taskId` | Long | ✅ | 待办 ID；`listIds` 中每个明细必须属于该待办 |
| `listIds` | List\<Long> | ✅ | 明细 ID 列表，不能为空，来自查询待办明细的 `listId` |
| `exeType` | Integer | ✅ | `0` 改为待执行，`1` 自动标记为已执行，`2` 手动标记为已执行 |

> **说明**：与旧接口映射关系：旧版 `markCompleted` 对应 `exeType=2`，旧版 `markUncompleted` 对应 `exeType=0`。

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
POST https://open.workec.com/v2/todo/updateDetailStatus
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "taskId": 1001234567890,
    "listIds": [3001234567890, 3001234567891],
    "exeType": 2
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
| 10004 | 参数值无效 | 检查 `exeType` 是否为 `0/1/2` |
| 10005 | 必填参数为空 | 检查 `userId`、`taskId`、`listIds`、`exeType` 是否已传 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段（如重复标记/无权限/明细不属于该待办），记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

