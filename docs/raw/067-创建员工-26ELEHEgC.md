

## <a id="createUser">创建员工</a>

### 1. 接口url

   https://open.workec.com/v2/org/user/create

  

###  2. 功能

   通过该接口， 您可以创建一个新员工




###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	@Test
    public void createUser() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        UserAddVO userAddVO = new UserAddVO();
        userAddVO.setAccount("100000000");
        userAddVO.setName("openApiTest2");
        userAddVO.setOptUserId(7689179L);
        userAddVO.setTitle("CEO");
        OrganizationResponse<UserAddResponse> response = Organization.createUser(userAddVO);
        System.out.println(JSON.toJSONString(response));
    }

```

### 5. 入参说明
| 参数名称   | 类型    | 是否必须 | 说明         |
| :--------- | :------ | :------- | :----------- |
| name     | String | true     | 姓名：长度在2-20字之间       |
| account | String | true     | 手机账号|
| title | String | true     | 职位：长度最多20字|
| email | String | false     | 邮箱：长度80个字以内，必须包含“@”和“.” |
| deptId | long | false     | 部门ID |
| optUserId | long | true     | 操作人ID|

 **入参示例**

```json
{
    "account":"150770906895",
    "name":"openApiTest2",
    "optUserId":7689179,
    "title":"CEO2"
}
```

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Object | 具体业务信息                                           |

**data对象信息**

| 参数名称   | 类型   | 说明                                                         |
| :--------- | :----- | :----------------------------------------------------------- |
| userId     | long | 返回的userId |


**结果样例**

```json
{
    "code":200,
    "data":{
        "userId":13305225
    },
    "msg":"操作成功！"
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)


<br/>
***
<br/>