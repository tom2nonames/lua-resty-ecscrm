## <a id="getStages">获取客户进展信息</a>

### 1. 接口url

   https://open.workec.com/v2/config/getStages

  

###  2. 功能

   通过该接口， 您可以查询企业的客户进展信息


###  3. 支持方法 :

   GET

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	 
   @Test
	public void getStages() throws IOException {
		// 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
		// 调试的时候，需要换成您的企业id
		long corpId = MyConfig.corpID;
		// 调试的时候，需要换成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要换成您的secret
		String secret = MyConfig.appSecret;
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret);
		ConfigResponse<CrmStageDTO> res = com.ec.v2.service.Config.getStages();
		// 4。 处理结果
		System.out.println(JSONObject.toJSONString(res));
	}
    
```

### 5. 入参说明
			无

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1jPZyYjTY) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Object | 具体的业务信息                                         |

**<a id="data">data对象信息</a> **

| 参数名称      | 类型                                  | 说明     |
| :------------ | :------------------------------------ | :------- |
| name | String   | 进展名称 |
| stage | int | 进展ID |
| status | int | 状态，1：启用 |






**结果样例**

```json
{
  "code": 200,
  "data": [
    {
      "name": "新入库",
      "stage": 0,
      "status": 1
    },
    {
      "name": "初步沟通",
      "stage": 1,
      "status": 1
    },
    {
      "name": "立项分析",
      "stage": 2,
      "status": 1
    },
    {
      "name": "合同签订",
      "stage": 4,
      "status": 1
    }
  ],
  "msg": "成功"
}

```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)