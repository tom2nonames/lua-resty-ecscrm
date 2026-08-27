# 删除员工

> 来源: https://open.workec.com/newdoc/doc/2cvalq3BCb

组织架构 - 删除员工

**1.0.0**

**使用场景**

用户可以通过此接口 删除 指定的员工， 支持删除到回收站 和 彻底删除

**彻底删除后，不能还原了，只能重新新增。**

POST```
https://open.workec.com/v2/org/user/delete
```
java-sdk

第一步 引入maven

[更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6)

第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目
```

```
参数

| 字段 | 类型 | 描述 |
| --- | --- | --- |
| userId | long | 待删除的员工id |
| optUserId | long | 操作人ID |
| deleteType&nbsp;&nbsp; | &nbsp;long | &nbsp;删除方式 ， 默认为 1&nbsp;deleteType=1: 删除到回收站&nbsp; &nbsp;&nbsp;deleteType=2: 彻底删除 |
响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| code | int | 返回码。 200 代表成功，其他表示具体错误信息 |
| msg | String | 响应信息。OK代表成功，其他表示具体错误信息 |

[点击这里 -> 去请求调试](/newdoc/doc/mAEhpkwkK)

**请求样例 **

```
{
    "userId ": 1112,
    "deleteType": 1, // 删除到回收站.
    "optUserId": 123
}
```
返回样例

```
{
    "code": 200,    "msg": "OK"}
```
