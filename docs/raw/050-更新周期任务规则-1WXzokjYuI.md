# 更新周期任务规则

> 适用接口：`/v2/taskRule/update`

---

## 关键提醒

> - `userId`：**必填**，操作用户 ID，大于 0；
> - `ruleId`：**必填**，规则 ID，大于 0；
> - 其余字段约束与 [创建规则](创建周期任务规则.md) 完全一致，为**全量更新**；
> - 建议先调用详情接口获取当前配置后再提交完整内容。

> 注意：与创建规则不同，更新规则时 `ruleId` 为**必填**字段。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/taskRule/update` |
| 请求方式 | `POST` |
| 功能说明 | 全量更新周期任务规则 |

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
| `ruleName` | String | ✅ | 规则名称，最长 50 字 |
| `title` | String | ❌ | 任务标题模板 |
| `description` | String | ❌ | 任务描述 |
| `taskRuleType` | Integer | ✅ | 规则类型：`8`/`10`/`16`/`17`/`18`/`19` |
| `taskNum` | Integer | ✅ | 每次生成任务数量，范围 `1..100000` |
| `userList` | List\<Object> | ✅ | 参与人列表，1~200 项（字段同创建接口） |
| `timeSet` | Object | ✅ | 周期配置（字段同创建接口） |
| `timeLimit` | Object | ❌ | 限时配置（传入时子字段均必填） |
| `visitTagId` | Long | ❌ | 拜访标签 ID |
| `visitTagName` | String | ❌ | 拜访标签名称 |

> **校验规则**：`userId`、`ruleId`、`ruleName`、`taskRuleType`、`taskNum`、`userList`、`timeSet` 均必填，约束与创建接口一致。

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
POST https://open.workec.com/v2/taskRule/update
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "ruleId": 7001234567890,
    "ruleName": "每日客户回访规则（修订版）",
    "taskRuleType": 8,
    "taskNum": 15,
    "userList": [
        { "id": 20001, "type": 0, "name": "张三" },
        { "id": 20002, "type": 0, "name": "李四" }
    ],
    "timeSet": {
        "repeat": "daily",
        "times": ["09:00", "14:00"],
        "skipWeekend": true
    }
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
| 10005 | 必填参数为空 | 检查 `userId`、`ruleId`、`ruleName`、`taskRuleType`、`taskNum`、`userList`、`timeSet` 是否已传 |
| 10004 | 参数值无效 | 检查 `taskRuleType`、`taskNum`、`userList` 数量等约束 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

