# 整体编辑待办

> 适用接口：`/v2/todo/update`

---

## 关键提醒

> - `todoId`：**必填**，主待办 ID，来自详情响应的 `id` 字段（**不是** `userTodoId`）；
> - `title`：**必填**，不能为空，最长 30 字；
> - `noticeTime`：**必填**，必须晚于当前时间；
> - `exeUserType` 与 `exeType`：**必填**，约束与新建待办一致；
> - 建议先调用待办详情接口获取当前配置，再提交完整内容（全量编辑）；
> - `finishCondition` 仅适用于已关联客户且 `exeType=5` 的电话待办，不能与 `autoMark=1` 同时使用。

> 注意：与新建待办不同，整体编辑待办时 `title` 为**必填**字段。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/todo/update` |
| 请求方式 | `POST` |
| 功能说明 | 全量编辑一条待办（含执行人、客户、提醒时间、完成要求等） |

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
| `todoId` | Long | ✅ | 主待办 ID，来自详情响应的 `id` 字段 |
| `title` | String | ✅ | 标题，不能为空，最长 30 字 |
| `content` | String | ❌ | 内容，最长 1000 字 |
| `noticeTime` | String | ✅ | 提醒时间，格式 `yyyy-MM-dd HH:mm:ss`，必须晚于当前时间 |
| `crmIds` | List\<Long> | 条件必填 | 客户 ID 列表，最多 200 个；`exeUserType=2` 时必填 |
| `exeUserType` | Byte | ✅ | 执行人类型：`1` 指定成员，`2` 客户跟进人 |
| `exeUserIds` | List\<Long> | 条件必填 | 执行人 ID 列表，最多 100 个；`exeUserType=1` 时必填；`exeUserType=2` 时必须为空 |
| `exeType` | Integer | ✅ | 执行方式：`1/3/5/6/7/11` |
| `autoMark` | Byte | ❌ | `1` 到期自动完成，`2` 手动完成 |
| `finishCondition` | Object | ❌ | 电话完成要求，仅 `exeType=5` 且已关联客户时可设置 |
| `finishCondition.callWay` | Integer | ❌ | `0` 不限，`1` 呼入，`2` 呼出 |
| `finishCondition.durationType` | Integer | ❌ | `0` 不限，`1~5` 固定时长，`6` 自定义 |
| `finishCondition.startDuration` | Integer | 条件必填 | 自定义时长（秒），`durationType=6` 时必填且大于 0 |
| `finishCondition.recordFileType` | Integer | ❌ | `0` 不限，`1` 无录音，`2` 有录音 |
| `finishCondition.forceSet` | Integer | ❌ | `0` 不锁定，`1` 锁定完成要求 |
| `finishCondition.configType` | Integer | ❌ | `0` 无要求，`1` 系统检测 |

> **校验规则**：`userId`、`todoId`、`title`、`noticeTime`、`exeUserType`、`exeType` 为必填；约束与新建待办一致；`finishCondition` 不能与 `autoMark=1` 同时使用。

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
POST https://open.workec.com/v2/todo/update
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "todoId": 1001234567890,
    "title": "回访重点客户（已更新）",
    "noticeTime": "2026-08-15 10:00:00",
    "crmIds": [30001, 30002],
    "exeUserType": 1,
    "exeUserIds": [20001],
    "exeType": 5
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
| 10004 | 参数值无效 | 检查 `exeType`、`exeUserType`、`noticeTime` 等约束 |
| 10005 | 必填参数为空 | 检查 `userId`、`todoId`、`title`、`noticeTime`、`exeUserType`、`exeType` |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段，记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

