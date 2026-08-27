# 修改规则参与人

> 适用接口：`/v2/taskRule/updateUsers`

---

## 关键提醒

> **调用前必读**
> - `userId`：**必填**，操作用户 ID，大于 0；
> - `ruleId`：**必填**，规则 ID，大于 0；
> - `userList`：**必填**，1~200 项，每项 `id`（大于 0）与 `type`（`0/1/2`）必填；
> - 本接口为**全量替换**参与人，提交后旧参与人列表将被完整覆盖。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/taskRule/updateUsers` |
| 请求方式 | `POST` |
| 功能说明 | 全量替换指定规则的参与人列表 |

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
| `userList` | List\<Object> | ✅ | 参与人列表，1~200 项 |
| `userList[].id` | Long | ✅ | 用户/部门 ID，大于 0 |
| `userList[].type` | Integer | ✅ | `0` 员工，`1` 部门，`2` 全企 |
| `userList[].name` | String | ❌ | 名称 |
| `userList[].face` | String | ❌ | 头像 URL |

> **校验规则**：`userList` 不能为空，最多 200 项；每项 `id` 大于 0，`type` 只能为 `0`、`1`、`2`。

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
POST https://open.workec.com/v2/taskRule/updateUsers
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "ruleId": 7001234567890,
    "userList": [
        { "id": 20001, "type": 0, "name": "张三" },
        { "id": 20003, "type": 0, "name": "王五" }
    ]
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
| 10005 | 必填参数为空 | 检查 `userId`、`ruleId`、`userList` 是否已传 |
| 10004 | 参数值无效 | 检查 `userList` 数量是否在 1~200，每项 `id` 大于 0，`type` 在 `0/1/2` |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

