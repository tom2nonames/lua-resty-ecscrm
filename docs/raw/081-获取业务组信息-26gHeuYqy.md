## <a id="getPubicPond">获取业务组信息</a>

### 1. 接口url

   https://open.workec.com/v2/config/getPubicPond

  

###  2. 功能

   通过该接口， 您可以查询业务组的信息


###  3. 支持方法 :

   GET

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	 
    @Test
    public void getPubicPond() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        ConfigResponse<ConfigPubicPondResp> res = com.ec.v2.service.Config.getPubicPond();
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
| publicPondId | Long | 公海ID |
| publicPondName   | String   | 公海名称     |


**结果样例**

```json
{
    "code":200,
    "data":[
        {
            "publicPondId":29,
            "publicPondName":"a9"
        }
    ],
    "msg":"成功"
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>
***
<br/>