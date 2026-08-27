# 创建周期任务规则

> 适用接口：`/v2/taskRule/create`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `ruleName`：**必填**，规则名称，最长 50 字；
> - `taskRuleType`：**必填**，只能为 `8`、`10`、`16`、`17`、`18`、`19`；
> - `taskNum`：**必填**，任务数量，范围 `1..100000`；
> - `userList`：**必填**，参与人列表，1~200 项，每项 `id` 与 `type` 必填；
> - `timeSet`：**必填**，周期配置，`repeat` 与 `times` 必填；
> - `timeLimit`：选填，若传入则 `timeValue`、`num`（大于 0）、`unit` 必填。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/taskRule/create` |
| 请求方式 | `POST` |
| 功能说明 | 创建一条周期任务规则，返回规则 ID（ruleId） |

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
| `ruleName` | String | ✅ | 规则名称，最长 50 字 |
| `title` | String | ❌ | 任务标题模板 |
| `description` | String | ❌ | 任务描述 |
| `taskRuleType` | Integer | ✅ | 规则类型：`8`/`10`/`16`/`17`/`18`/`19` |
| `taskNum` | Integer | ✅ | 每次生成任务数量，范围 `1..100000` |
| `userList` | List\<Object> | ✅ | 参与人列表，1~200 项 |
| `userList[].id` | Long | ✅ | 用户/部门 ID，大于 0 |
| `userList[].type` | Integer | ✅ | `0` 员工，`1` 部门，`2` 全企 |
| `userList[].name` | String | ❌ | 名称 |
| `userList[].face` | String | ❌ | 头像 URL |
| `timeSet` | Object | ✅ | 周期配置 |
| `timeSet.repeat` | String | ✅ | 重复类型，如 `daily`/`weekly`/`monthly` |
| `timeSet.number` | List\<Integer> | ❌ | 重复数字列表，如每周几 |
| `timeSet.skipWeekend` | Boolean | ❌ | 是否跳过周末，默认 `false` |
| `timeSet.skipVacation` | Boolean | ❌ | 是否跳过假期，默认 `false` |
| `timeSet.times` | List\<String> | ✅ | 每天触发时间列表，格式 `HH:mm` |
| `timeSet.dayTime` | String | ❌ | 全天时间段，格式 `HH:mm-HH:mm` |
| `timeLimit` | Object | ❌ | 限时配置，传入时子字段均必填 |
| `timeLimit.timeValue` | String | 条件必填 | 时间值 |
| `timeLimit.num` | Integer | 条件必填 | 数量，大于 0 |
| `timeLimit.unit` | String | 条件必填 | 单位，如 `hour`/`day` |
| `visitTagId` | Long | ❌ | 拜访标签 ID |
| `visitTagName` | String | ❌ | 拜访标签名称 |

> **校验规则**：`userId`、`ruleName`、`taskRuleType`、`taskNum`、`userList`、`timeSet` 均必填；`taskRuleType` 只能为 `8/10/16/17/18/19`；`userList` 为 1~200 项；传 `timeLimit` 时其子字段均必填。

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码，`200` 表示成功 |
| `msg` | String | 响应信息 |
| `data` | Long | 成功时返回规则 ID（ruleId） |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/taskRule/create
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "ruleName": "每日客户回访规则",
    "taskRuleType": 8,
    "taskNum": 10,
    "userList": [
        { "id": 20001, "type": 0, "name": "张三" }
    ],
    "timeSet": {
        "repeat": "daily",
        "times": ["09:00"],
        "skipWeekend": false
    }
}
```

---

## 6. 成功返回示例

```json
{
    "code": 200,
    "msg": "成功",
    "data": 7001234567890
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10005 | 必填参数为空 | 检查 `userId`、`ruleName`、`taskRuleType`、`taskNum`、`userList`、`timeSet` 是否已传 |
| 10004 | 参数值无效 | 检查 `taskRuleType` 是否在允许范围内；`taskNum` 是否在 `1..100000`；`userList` 是否为 1~200 项 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查 `X-Ec-Cid` 是否正确，企业是否已开通 API |
| 1006 | 签名错误 | 检查签名算法和 `appSecret` |
| 1008 | 签名已过期 | 检查 `X-Ec-TimeStamp` 是否在 120 秒内 |

