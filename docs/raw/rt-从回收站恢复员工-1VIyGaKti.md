# 从回收站恢复员工

> 来源: https://open.workec.com/newdoc/doc/1VIyGaKti

组织架构 - 从回收站恢复员工(即将支持)

**1.0.0**

**使用场景**

用户可以通过此接口 将已经 离职的用户，从回收站 恢复。

POST  ```
https://open.workec.com/v2/org/user/recover

```

参数

| 字段 | 是否必填 | 类型 | 描述 |
| --- | --- | --- | --- |
| optUserId | 必填 | &nbsp;long | &nbsp;操作人userId |
| userId | 选填 | long | 需要恢复的 员工id。 account 和 userId 必须填写一个 |
| account&nbsp; | 选填 | String | 账号- 只支持手机号码. account 和 userId 必须填写一个 |
| title | 选填 | String | 员工职位。长度不超过20字符 , 不填写，则试图还原到之前的状态 |
| deptId | 选填 | long | 部门ID , 不填写，则试图还原到之前的状态 |
| name&nbsp; | 选填 | &nbsp;String | 姓名 , 不填写，则试图还原到之前的状态 |
响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| code | int | 返回码。 200 代表成功，其他表示具体错误信息 |
| msg | String | 响应信息。OK代表成功，其他表示具体错误信息 |
| &nbsp;data | &nbsp;userInfo | &nbsp;用户信息, 恢复后的用户信息.&nbsp; 更多信息，可以通过账号去查询详情信息。&nbsp; |

userInfo 描述如下
```
{
    "userId": 1112,
    "account": "1351047212x",
    "title ": "销售经理",
    "name": "张小五",
    "deptId ": 1231
}
```

[点击这里 -> 去请求调试](/newdoc/doc/mAEhpkwkK)

**请求样例 **

```
// 通过userid还原
{
    "userId ": 1112,
    "optUserId": 123
}

// 通过手机账号还原
{
    "account": "1351047xxxx",
    "optUserId": 123
}
```

返回样例

```
{
  "code": 200,
  "msg": "success",
  "data": {
    "userId": 1112,
    "account": "1351047212x",
    "title ": "销售经理",
    "name": "张小五",
    "deptId ": 1231
  }
}
```
