#   获取产品分组



### 1. 接口url

  https://open.workec.com/v2/sales/getProductGroupList



###  2. 功能

         **1 - 获取产品分组信息 **
   





###  3. 支持方法 :

   GET

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java

    @Test
    public void getProductGroupList() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        // 1.构建  接口Url
        String path = "/v2/sales/getProductGroupList";
        String getUrl = HttpUtils.buildUrl(path);
        String resp = HttpUtils.get(getUrl);
        System.out.println(resp);
    }

```



### 5. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Json   | 产品分组信息                                     |






**结果样例**

```json
{
    "code":200,
    "msg":"成功",
    "data":[
        {
            "id":120,
            "name":"饮料（示例）",
            "sort":0,
            "del":0,
            "parentId":0
        },
        {
            "id":59,
            "name":"默认分类",
            "sort":0,
            "del":0,
            "parentId":0
        },
        {
            "id":117,
            "name":"水果",
            "sort":0,
            "del":0,
            "parentId":0
        }
    ]
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>