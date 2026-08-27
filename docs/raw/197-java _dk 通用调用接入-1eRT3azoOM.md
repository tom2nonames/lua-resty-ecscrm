## <a id="xx">java sdk通用调用接入</a>

```

1. 为了保证版本的稳定性, 现在sdk 不再频繁升级。

2. 现在所有的入参 和出参 都可以使用 JSON作为参数 ，然后使用下面的调用demo来调用EC的 api接口

3. sdk 本身专注于: 加密认证和http请求的组装 

```



### 1. java-sdk post demo

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	  /**
     * post 通用调用接口
     * 入参 和 出差 都是 JSONObject，您可以根据接口文档组装json入参
     * @throws IOException
     */
    @Test
    public void testPost() throws IOException {
        // step1. 设置您的密钥信息
        // 调试的时候，需要换成您的企业id
        long corpId =1;
        // 调试的时候，需要换成您的appId
        String appId = "11";
        // 调试的时候，需要换成您的secret
        String secret = "";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);

        // step2. 构建请求参数
        JSONObject jsonParm = new JSONObject();
        // todo ...拼接您的入参，不同的接口，入参不一样，请参考相关的接口文档

        // step3. 请求
        // todo 请求路径，url 不含域名。不同接口，路径不一样，请自行调整
        String postUrl = HttpUtils.buildUrl("/v2/contactbook/delete"); //
        String paramsJson = JSONObject.toJSONString(jsonParm);
        String str = HttpUtils.post(paramsJson, postUrl);

        // step4. 解析并处理您的请求结果
        JSONObject resp = JSONObject.parseObject(str);
        // todo .... 不同的接口，出参不一样，请参考相关的接口文档

    }
```


### 2. java-sdk get demo

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	 /**
     * get 通用调用接口
     * 入参 和 出差 都是 JSONObject，您可以根据接口文档组装json入参
     * @throws IOException
     */
    @Test
    public void testGet() throws IOException {
        // step1. 设置您的密钥信息
        // 调试的时候，需要换成您的企业id
        long corpId =1;
        // 调试的时候，需要换成您的appId
        String appId = "11";
        // 调试的时候，需要换成您的secret
        String secret = "";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);

        // step2. 构建请求参数
        JSONObject jsonParm = new JSONObject();
        // todo ...拼接您的入参，不同的接口，入参不一样，请参考相关的接口文档

        // step3. 请求
        // todo 请求路径，url 不含域名。不同接口，路径不一样，请自行调整
        String getUrl = HttpUtils.buildUrl("/v2/contactbook/delete"); //
        // note: jsonParm 会被解析，并且拼接到 Url
        String str = HttpUtils.get( getUrl,jsonParm);
        // step4. 解析并处理您的请求结果
        JSONObject resp = JSONObject.parseObject(str);
        // todo .... 不同的接口，出参不一样，请参考相关的接口文档

    }
		
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***

<br/>
