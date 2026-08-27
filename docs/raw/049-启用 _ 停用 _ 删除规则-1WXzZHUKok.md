# 启用 / 停用 / 删除规则

> 适用接口：
> - 启用：`/v2/taskRule/enable`
> - 停用：`/v2/taskRule/stop`
> - 删除：`/v2/taskRule/delete`

---

## 关键提醒

> **调用前必读**
> - 三个接口请求参数完全相同，仅路径不同；
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `ruleId`：**必填**，规则 ID，大于 0；
> - **删除操作不可逆**，请谨慎调用。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 操作 | 接口地址 | 说明 |
| :--- | :--- | :--- |
| 启用规则 | `https://open.workec.com/v2/taskRule/enable` | 将规则状态设置为启用 |
| 停用规则 | `https://open.workec.com/v2/taskRule/stop` | 将规则状态设置为停用 |
| 删除规则 | `https://open.workec.com/v2/taskRule/delete` | 永久删除规则，不可恢复 |

所有接口请求方式均为 `POST`。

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

三个接口的请求参数完全相同：

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :---: | :--- |
| `userId` | Long | ✅ | 操作用户 ID，必须大于 0 |
| `ruleId` | Long | ✅ | 规则 ID，必须大于 0 |

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Boolean | 操作结果，成功为 `true` |

---

## 5. 请求示例（以启用规则为例）

```
POST https://open.workec.com/v2/taskRule/enable
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "ruleId": 7001234567890
}
```

停用规则请将路径改为 `/v2/taskRule/stop`，删除规则改为 `/v2/taskRule/delete`，请求体不变。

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
| 10005 | 必填参数为空 | 检查 `userId`、`ruleId` 是否已传 |
| 10004 | 参数值无效 | 检查 `userId`、`ruleId` 是否大于 0 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

