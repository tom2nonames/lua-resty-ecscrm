# 修改员工

> 来源: https://open.workec.com/newdoc/doc/2cvZN9q5if

组织架构 - 修改员工

**1.0.0**

**使用场景**

用户可以通过此接口修改员工信息

POST```
https://open.workec.com/v2/org/user/updateUser
```
java-sdk

第一步 引入maven

[更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6)

第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目
```
    @Test
    public void updateUser() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        String userName = "Janson2";
        long userId = 5003582L;
        long deptId = 3248806L;
        UpdateUserVO updateUserVO = new UpdateUserVO();
        updateUserVO.setDeptId(deptId);
        updateUserVO.setName(userName);
        updateUserVO.setUserId(userId);
        updateUserVO.setOptUserId(userId);
        updateUserVO.setTitle("开发工程师");
        updateUserVO.setEmail("test333@ecqun.com");
        OrganizationResponse&lt;Void&gt; response = Organization.updateUser(updateUserVO);
        System.out.println(JSON.toJSONString(response));
    }
```
参数

| 字段 | 类型 | 描述 |
| --- | --- | --- |
| userId | long | 员工id。 |
| name可选 | String | 员工姓名。长度2-20字符 |
| email可选 | String | 员工邮箱地址。 如果没有变化，填写原来的邮箱 |
| title | String | 员工职位。长度不超过20字符 |
| deptId | long | 部门ID。 |
| optUserId | long | 操作人ID。 |
| &nbsp;mobile&nbsp;&nbsp; | &nbsp;String | &nbsp;手机号码 |
| &nbsp;account | &nbsp;String | &nbsp;登录账号- 只支持手机号码 |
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
    "email": "5558625@qq.com",
    "title ": "销售经理",
    "name": "张小五",
    "deptId ": 1231,
    "optUserId": 123
}
```
返回样例

```
{
    "code": 200,    "msg": "OK"}
```
