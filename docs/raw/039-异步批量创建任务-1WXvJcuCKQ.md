# 异步批量创建任务

> 适用接口：`/v2/newTask/asyncCreate`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `idempotentKey`：**必填**，幂等键，用于防重复提交，相同 key 不会重复创建；
> - `items`：**必填**，任务列表，每项校验规则与新建任务一致；
> - 接口立即返回受理数量，任务异步处理，实际创建结果可通过异步查询接口轮询。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/newTask/asyncCreate` |
| 请求方式 | `POST` |
| 功能说明 | 异步批量创建分配电话任务，立即返回受理数量 |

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
| `idempotentKey` | String | ✅ | 幂等键，不能为空，相同 key 不重复创建 |
| `items` | List\<Object> | ✅ | 任务列表，每项字段与新建任务一致 |
| `items[].userId` | Long | ✅ | 任务操作用户 ID |
| `items[].title` | String | ✅ | 任务名称，最长 30 字 |
| `items[].fileId` | String | ✅ | 号码文件 ID |
| `items[].allocationType` | Byte | ✅ | `2` 平均分配，`3` 自定义分配 |
| `items[].allocations` | List\<Object> | ✅ | 执行人分配列表，1~10 项 |
| `items[].allocations[].userId` | Long | ✅ | 执行人 ID |
| `items[].allocations[].numberCount` | Integer | ✅ | 分配号码数，大于 0 |
| `items[].endTime` | String | ✅ | 截止时间，格式 `yyyy-MM-dd HH:mm:ss` |

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Integer | 受理任务数量（成功加入队列的条数） |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/task/asyncCreate
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "idempotentKey": "batch_20260716_001",
    "items": [
        {
            "userId": 20001,
            "title": "8月回访A组",
            "fileId": "file_abc001",
            "allocationType": 2,
            "allocations": [
                { "userId": 20001, "numberCount": 50 }
            ],
            "endTime": "2026-08-31 23:59:59"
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
    "data": 1
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10005 | 必填参数为空 | 检查 `userId`、`idempotentKey`、`items` 是否已传 |
| 10004 | 参数值无效 | 检查 `items` 中每项字段是否符合新建任务约束 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

