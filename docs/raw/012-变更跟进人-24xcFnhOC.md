## <a id="changeUser">变更跟进人(支持批量)</a>

### 1. 接口url

   https://open.workec.com/v2/customer/change/user

###  2. 功能

* 通过该接口，您可以批量的转让客户，将一批客户从一个员工转移到另外一个员工
* 领取客户接口
* 转让客户接口

 

###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
    
	@Test
	public void user() throws ClientProtocolException, IOException {
		// 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
		// 调试的时候，需要换成您的企业id
		long corpId = MyConfig.corpID;
		// 调试的时候，需要换成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要换成您的secret
		String secret = MyConfig.appSecret;
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret);

		// 2. 构建请求参数
		ChangeUserVO dto = new ChangeUserVO();
		dto.setOptUserId(7769329L);
		dto.setCrmIds("2460694909,2460694917,2460694933");
		dto.setFollowUserId(7769329L);
		
		// 3. 请求服务器 获取数据
		ChangeResp res = CustomerChange.user(dto);
		// 4。 处理结果
		System.out.println(JSONObject.toJSONString(res));

	}
	

```



### 5. 入参说明

| 参数名称     | 类型   | 是否必须 | 说明                             |
| :----------- | :----- | :------- | :------------------------------- |
| followUserId | long   | true     | 跟进人ID                         |
| crmIds       | String | true     | 客户ID列表最多200个,英文逗号分隔 |
| optUserId    | long   | true     | 操作人ID                         |
| reasonId  | int | false | 变更原因id,参考如下方式获取                                          |

</br>
</br>
   GET请求获取变更原因配置  https://open.workec.com/v2/config/getChangeReasonConfig
```json

{
    "id":1,//变更原因id
    "reason":"demoData",变更原因
    "options":[
        1
    ] //项值代表后台的是否勾选使用 1：删除客户 2：放弃客户 3：转让客户 4:分配客户
}
```



**入参示例**

```json
{
    "crmIds":"2460694909,2460694917,2460694933",
    "followUserId":7769329,
    "optUserId":7769329
}
```


### 6. 结果说明

**响应结果**

| 字段 | 类型           | 描述                                                      |
| :--- | :------------- | :-------------------------------------------------------- |
| code | int            | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String         | 响应信息。OK代表成功，其他表示具体错误信息                |
| data | ChangeRespItem | 具体业务信息,参考下面说明                                 |

**ChangeRespItem说明**

| 字段    | 类型                   | 描述     |
| :------ | :--------------------- | :------- |
| nums    | int                    | 总个数   |
| errors  | int                    | 失败数   |
| success | int                    | 成功数   |
| list    | ChangeRespItemDetail[] | 详细列表 |

**ChangeRespItemDetail说明**

| 字段  | 类型   | 描述                                               |
| :---- | :----- | :------------------------------------------------- |
| code  | int    | 状态码 200成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg   | String | 错误信息                                           |
| crmId | long   | 客户ID                                             |
| name  | String | 客户名字                                           |




**结果样例**

```json
{
  "code": 200,
  "data": {
    "errors": 3,
    "list": [
      {
        "code": 40003,
        "crmId": 2460694909,
        "msg": "此客户已在公海。",
        "name": "资料齐全的客户_7849"
      },
      {
        "code": 40003,
        "crmId": 2460694917,
        "msg": "此客户已在公海。",
        "name": "小原梨子1111"
      },
      {
        "code": 40003,
        "crmId": 2460694933,
        "msg": "此客户已在公海。",
        "name": "资料齐全的客户_7854"
      }
    ],
    "nums": 3,
    "success": 0
  },
  "msg": "成功"
}
```
[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)
***

<br/>