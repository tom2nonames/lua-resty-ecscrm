#   分页获取产品源数据



### 1. 接口url

  https://open.workec.com/v2/sales/getProductList



###  2. 功能

         ** 支持分页获取全部产品信息 **
   





###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java

    @Test
    public void getProductList() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret,MyConfig.domain);
        // 1.构建  接口Url
        String path = "/v2/sales/getProductList";
        String postUrl = HttpUtils.buildUrl(path);
        // 2. 构建请求参数
        JSONObject param = new JSONObject();
        param.put("pageNo",1);
        param.put("pageSize",2);
        param.put("optUserId",3446438);
        String resp = HttpUtils.post( param.toJSONString(),postUrl );
        System.out.println(resp);
    }


```

### 5. 入参说明
| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| optUserId |Long | true     | 用户id |
| pageNo | Integer | true |  第几页 |
| pageSize | Integer | true |  一页几条 |






**入参样例**

```json
{
    "pageNo":1,
    "pageSize":2,
    "optUserId":3446438
}
```

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Json   | 产品数据                                     |






**结果样例**

```json

{
    "code":200,
    "msg":"成功",
    "data":{
        "pageSize":2,
        "pageNo":1,
        "total":3439,
        "maxPageNo":1720,
        "list":[
            {
                "id":570,
                "groupId":4,
                "productName":"产品1",
                "productMoney":100,
                "costMoney":0,
                "productSpecsList":[
                    {
                        "specsId":31,
                        "productSpecsName":"规格1",
                        "productSpecsMoney":1,
                        "costMoney":0,
                        "select":0,
                        "onOff":0
                    },
                    {
                        "specsId":32,
                        "productSpecsName":"规格2",
                        "productSpecsMoney":1,
                        "costMoney":0,
                        "select":0,
                        "onOff":0
                    }
                ],
                "select":0,
                "unit":"次",
                "onOff":0,
                "specs":1,
                "modifyTime":"2021-08-09 16:52:06",
                "userName":"小明"
            },
            {
                "id":568,
                "groupId":4,
                "productName":"产品2",
                "productMoney":100,
                "costMoney":0,
                "productSpecsList":[

                ],
                "select":0,
                "unit":"次",
                "onOff":0,
                "specs":0,
                "modifyTime":"2021-08-04 13:45:29",
                "userName":"小红"
            }
        ]
    }
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>