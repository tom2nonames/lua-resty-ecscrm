# 修改规则周期配置

> 适用接口：`/v2/taskRule/updateTimeSet`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `ruleId`：**必填**，规则 ID，大于 0；
> - `timeSet`：**必填**，周期配置，`repeat` 与 `times` 必填；
> - 仅修改周期配置，其余规则属性不变。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/taskRule/updateTimeSet` |
| 请求方式 | `POST` |
| 功能说明 | 单独修改指定规则的周期触发配置 |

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
| `timeSet` | Object | ✅ | 周期配置 |
| `timeSet.repeat` | String | ✅ | 重复类型，如 `daily`/`weekly`/`monthly` |
| `timeSet.number` | List\<Integer> | ❌ | 重复数字列表，如每周几 |
| `timeSet.skipWeekend` | Boolean | ❌ | 是否跳过周末 |
| `timeSet.skipVacation` | Boolean | ❌ | 是否跳过假期 |
| `timeSet.times` | List\<String> | ✅ | 每天触发时间，格式 `HH:mm` |
| `timeSet.dayTime` | String | ❌ | 全天时间段，格式 `HH:mm-HH:mm` |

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
POST https://open.workec.com/v2/taskRule/updateTimeSet
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "ruleId": 7001234567890,
    "timeSet": {
        "repeat": "weekly",
        "number": [1, 3, 5],
        "times": ["09:30"],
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
    "data": true
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10005 | 必填参数为空 | 检查 `userId`、`ruleId`、`timeSet`、`timeSet.repeat`、`timeSet.times` 是否已传 |
| 10004 | 参数值无效 | 检查 `timeSet` 各字段格式 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

