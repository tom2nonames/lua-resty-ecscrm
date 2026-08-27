# 异步批量创建待办

> 适用接口：`/v2/todo/asyncCreate`

---

## 关键提醒

> - `userId`：**必填**，大于 0；
> - `items`：**必填**，非空，最多 100 项；每项字段校验与新建待办相同；
> - `idempotentKey`：**必填**，不能为空；同一业务批次使用相同键，幂等窗口 **480 秒**；
> - 方法立即返回已受理条数，不代表每一项最终都创建成功；
> - 服务不提供单项失败明细，请通过查询待办接口确认结果；
> - 幂等窗口内重复相同 `idempotentKey` 的响应由平台幂等组件决定，不保证与首次请求返回相同 `data`。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/todo/asyncCreate` |
| 请求方式 | `POST` |
| 功能说明 | 批量异步创建待办，立即返回受理条数；各项独立执行，单项失败不中断后续项 |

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
| `items` | List | ✅ | 待办列表，不能为空，最多 100 项；每项字段与新建待办一致 |
| `idempotentKey` | String | ✅ | 幂等键，不能为空；同一批次请求使用相同的唯一键，幂等窗口 480 秒 |

每项 `items` 元素的字段，请参考 [新建待办](./新建待办.md) 的请求参数说明。

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Integer | 成功受理的条数（即 `items.size()`），**不代表每项都创建成功** |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/todo/asyncCreate
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "idempotentKey": "todo-batch-20260716-001",
    "items": [
        {
            "userId": 20001,
            "title": "回访客户A",
            "noticeTime": "2026-08-10 10:00:00",
            "crmIds": [30001],
            "exeUserType": 1,
            "exeUserIds": [20001],
            "exeType": 11
        },
        {
            "userId": 20001,
            "title": "回访客户B",
            "noticeTime": "2026-08-11 10:00:00",
            "crmIds": [30002],
            "exeUserType": 1,
            "exeUserIds": [20002],
            "exeType": 5
        }
    ]
}
```

---

## 6. 成功返回示例

```json
{
    "code": 200,
    "msg": "成功",
    "data": 2
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功（受理，非全部落库成功） | 通过查询接口确认落库结果 |
| 10004 | 参数值无效 | 检查 `items` 中各项字段约束 |
| 10005 | 必填参数为空 | 检查 `userId`、`items`、`idempotentKey` 是否已传 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

