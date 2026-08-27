#   删除产品信息



### 1. 接口url

  https://open.workec.com/v2/sales/deleteProduct



###  2. 功能

            **1 - 根据产品id 批量地删除指定产品 **
     **2 - Java sdk 需升级 0.1.9 **





###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java

      @Test
    public void deleteProduct() throws IOException {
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
        String path = "/v2/sales/deleteProduct";
        String postUrl = HttpUtils.buildUrl(path);
        // 2. 构建请求参数
        JSONObject deleteProductVo = new JSONObject();
        deleteProductVo.put("optUserId",3446438);
        deleteProductVo.put("productIds",Arrays.asList(19644L));

        String resp = HttpUtils.post( deleteProductVo.toJSONString(),postUrl );
        System.out.println(resp);
    }

```

### 5. 入参说明
| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| optUserId |Long | true     | 用户id |
| productIds| List<Long>  | true |  产品ids |






**入参样例**

```json
{
    "productIds":[
        19644
    ],
    "optUserId":3446438
}
```

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Json   | 删除状态                                     |






**结果样例**

```json

{"code":200,"msg":"成功","data":true}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>