# 获取周期任务规则详情

> 适用接口：`/v2/taskRule/detail`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `ruleId`：**必填**，规则 ID，大于 0。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/taskRule/detail` |
| 请求方式 | `POST` |
| 功能说明 | 获取单条周期任务规则的完整详情 |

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
| `ruleId` | Long | ✅ | 规则 ID，必须大于 0 |

---

## 4. 返回参数

返回结构与 [查询列表](查询周期任务规则列表.md) 中单条 `list[]` 条目一致，以下为完整字段说明：

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Object | 规则详情 |
| `data.id` | Long | 规则 ID |
| `data.ruleName` | String | 规则名称 |
| `data.status` | Byte | 规则状态：`0` 停用，`1` 启用 |
| `data.taskRuleType` | Integer | 规则类型 |
| `data.taskNum` | Integer | 每次生成任务数量 |
| `data.title` | String | 任务标题模板 |
| `data.description` | String | 任务描述 |
| `data.userNum` | Integer | 参与人数量 |
| `data.createUserId` | Long | 创建人 ID |
| `data.createUserName` | String | 创建人姓名 |
| `data.createUserFace` | String | 创建人头像 URL |
| `data.createTime` | String | 创建时间 |
| `data.visitTagId` | Long | 拜访标签 ID |
| `data.visitTagName` | String | 拜访标签名称 |
| `data.timeSet` | Object | 周期配置（字段同创建接口） |
| `data.timeLimit` | Object | 限时配置，无限时时为 `null` |
| `data.userList` | List | 参与人列表（字段同创建接口） |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/taskRule/detail
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "ruleId": 7001234567890
}
```

---

## 6. 成功返回示例

```json
{
    "code": 200,
    "msg": "成功",
    "data": {
        "id": 7001234567890,
        "ruleName": "每日客户回访规则",
        "status": 1,
        "taskRuleType": 8,
        "taskNum": 10,
        "createUserId": 20001,
        "createUserName": "张三",
        "createTime": "2026-07-16 10:00:00",
        "timeSet": {
            "repeat": "daily",
            "times": ["09:00"],
            "skipWeekend": false
        },
        "userList": [
            { "id": 20001, "type": 0, "name": "张三" }
        ]
    }
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10005 | 必填参数为空 | 检查 `userId`、`ruleId` 是否已传 |
| 10004 | 参数值无效 | 检查 `userId`、`ruleId` 是否大于 0 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

