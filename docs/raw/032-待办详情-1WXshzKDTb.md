# 待办详情

> 适用接口：`/v2/todo/detail`

---

## 关键提醒

> - `userId`：**必填**，大于 0；
> - `taskId`：**必填**，待办 ID（即新建待办返回的 `jobId`）；
> - 待办不存在、已删除或无权查看时，接口返回 `10002` 并附带业务原因，而不是返回 `data=null`。

**失败时强烈建议记录 `reqId` 便于后续日志追踪。**

---

## 1. 接口信息

| 项 | 内容 |
| :-- | :-- |
| 接口地址 | `https://open.workec.com/v2/todo/detail` |
| 请求方式 | `POST` |
| 功能说明 | 获取单条待办详情，可用于编辑前回填 |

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
| `taskId` | Long | ✅ | 待办 ID（jobId），来自新建待办的返回值 |

---

## 4. 返回参数

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 返回码 |
| `msg` | String | 响应信息 |
| `data` | Object | 待办详情 |
| `data.id` | Long | 待办 ID（jobId），编辑时使用此值 |
| `data.userTodoId` | Long | 用户待办 ID |
| `data.title` | String | 标题 |
| `data.content` | String | 内容 |
| `data.noticeTime` | String | 提醒时间 |
| `data.endTime` | String | 截止时间 |
| `data.exeType` | Integer | 执行方式：`1/3/5/6/7/11` |
| `data.exeUserType` | Byte | 执行人类型：`1` 指定成员，`2` 客户跟进人 |
| `data.crmIds` | List\<Long> | 关联客户 ID 列表；无客户时为空列表 |
| `data.exeUserIds` | List\<Long> | 执行人 ID 列表；无执行人时为空列表 |
| `data.autoMark` | Byte | `1` 到期自动完成，`2` 手动完成 |
| `data.finishCondition` | Object | 电话完成要求；未配置时为 `null` |
| `data.finishCondition.callWay` | Integer | 通话方向：`0` 不限，`1` 呼入，`2` 呼出 |
| `data.finishCondition.durationType` | Integer | 时长类型：`0..6` |
| `data.finishCondition.startDuration` | Integer | 自定义时长（秒），`durationType=6` 时有值 |
| `data.finishCondition.recordFileType` | Integer | 录音要求：`0` 不限，`1` 无录音，`2` 有录音 |
| `data.finishConditionEditable` | Boolean | 完成要求是否可编辑 |
| `data.exeStatus` | Byte | 待办级状态：`1` 未开始，`2` 进行中，`3` 已完成，`4` 已逾期 |

---

## 5. 请求示例

```
POST https://open.workec.com/v2/todo/detail
Content-Type: application/json
X-Ec-Cid: 100001
X-Ec-Sign: A1B2C3D4E5F67890ABCDEF1234567890
X-Ec-TimeStamp: 1780565067355

{
    "userId": 20001,
    "taskId": 1001234567890
}
```

---

## 6. 成功返回示例

```json
{
    "code": 200,
    "msg": "成功",
    "data": {
        "id": 1001234567890,
        "userTodoId": 2001234567890,
        "title": "回访重点客户",
        "content": "确认本周拜访安排",
        "noticeTime": "2026-08-10 10:00:00",
        "exeType": 11,
        "exeUserType": 1,
        "crmIds": [30001, 30002],
        "exeUserIds": [20001],
        "autoMark": 2,
        "finishCondition": null,
        "finishConditionEditable": true,
        "exeStatus": 1
    }
}
```

---

## 7. 错误码

| code | 说明 | 处理建议 |
| :--- | :--- | :--- |
| 200 | 成功 | - |
| 10005 | 必填参数为空 | 检查 `userId`、`taskId` 是否已传 |
| 10002 | 平台内部服务处理异常 | 查看 `msg` 字段（如待办不存在/已删除/无权限），记录 `reqId` 联系技术支持 |
| 1004 | 权限认证失败 | 检查鉴权信息 |
| 1006 | 签名错误 | 检查签名算法 |
| 1008 | 签名已过期 | 检查时间戳有效期 |

