# 查询任务明细列表

> 适用接口：`/v2/newTask/detailList`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `taskId`：**必填**，任务 ID（jobId），大于 0；
> - `pageNo`：**必填**，大于等于 `1`；
> - `pageSize`：**必填**，大于 0。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/newTask/detailList` |
| 请求方式 | `POST` |
| 功能说明 | 分页查询指定任务下的号码明细列表 |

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
| `exeStatus` | Byte | ❌ | 执行状态过滤：`0` 未拨打，`1` 已拨打 |
| `pageNo` | Integer | ✅ | 页码，大于等于 `1` |
| `pageSize` | Integer | ✅ | 每页条数，大于 0 |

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
| `data.list[].listId` | Long | 明细 ID（itemId） |
| `data.list[].crmId` | Long | 客户 ID |
| `data.list[].crmName` | String | 客户名称 |
| `data.list[].exeStatus` | Byte | 执行状态：`0` 未拨打，`1` 已拨打 |
| `data.list[].contactNum` | String | 联系号码（脱敏） |
| `data.list[].corpName` | String | 客户公司名称 |
| `data.list[].lastCallTime` | String | 最后拨打时间 |
| `data.list[].callLabel` | Byte | 通话标记，`1~10` |
| `data.list[].executorId` | Long | 执行人 ID |
| `data.list[].executorName` | String | 执行人姓名 |
| `data.list[].executorFace` | String | 执行人头像 URL |
| `data.list[].importStatus` | Byte | 导入状态 |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/task/detailList
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "taskId": 5001234567890,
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
        "total": 80,
        "list": [
            {
                "listId": 6001234567890,
                "crmId": 30001,
                "crmName": "张三",
                "exeStatus": 0,
                "contactNum": "138****1234",
                "corpName": "ABC科技",
                "executorId": 20001,
                "executorName": "李四"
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
| 10005 | 必填参数为空 | 检查 `userId`、`taskId`、`pageNo`、`pageSize` 是否已传 |
| 10004 | 参数值无效 | 检查字段值是否符合约束 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

