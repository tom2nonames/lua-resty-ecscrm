# 查询待办明细

> 适用接口：`/v2/todo/detailList`

---

## 关键提醒

> - `userId`：**必填**，大于 0；
> - `taskId`：**必填**，待办 ID（jobId）；
> - `exeStatus`：**必填**，`0` 待执行，`1` 已执行；
> - `pageNo`：**必填**，大于等于 `1`；
> - `pageSize`：**必填**，范围 `1..200`。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/todo/detailList` |
| 请求方式 | `POST` |
| 功能说明 | 按待办 ID 分页查询客户明细，`exeStatus` 下推到明细状态过滤 |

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
| `taskId` | Long | ✅ | 待办 ID |
| `exeStatus` | Byte | ✅ | 明细执行状态：`0` 待执行，`1` 已执行 |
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
| `data.list` | List | 明细列表 |
| `data.list[].listId` | Long | 明细 ID，更改状态时使用 |
| `data.list[].crmId` | Long | 客户 ID |
| `data.list[].crmName` | String | 客户名称 |
| `data.list[].exeStatus` | Byte | 明细状态：`0` 待执行，`1` 已执行 |
| `data.list[].contactNum` | String | 联系号码（映射自客户手机号） |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/todo/detailList
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "taskId": 1001234567890,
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
        "total": 2,
        "list": [
            {
                "listId": 3001234567890,
                "crmId": 30001,
                "crmName": "张三",
                "exeStatus": 0,
                "contactNum": "13800138001"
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
| 10004 | 参数值无效 | 检查 `exeStatus`、`pageNo`、`pageSize` 是否符合约束 |
| 10005 | 必填参数为空 | 检查 `userId`、`taskId`、`exeStatus`、`pageNo`、`pageSize` |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

