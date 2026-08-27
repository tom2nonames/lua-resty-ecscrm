#   上传订单附件



### 1. 接口url

  https://open.workec.com/v2/sales/upload



###  2. 功能

         **1 - 指定订单上传至 订单 回款 合同 **
   





###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java

  @Test
    public void upload() throws IOException {

        MyConfig.setEnv();
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二不开始
        // 调试的时候，需要还成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要还成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要还成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret,MyConfig.domain);

        // 2. 构建请求参数
        CrmFileUploadVo dto = new CrmFileUploadVo();
        ...
        ...
        ...
        //  省略参数设置
        // 3. 请求服务器 获取数据

        CrmFileUploadResp res = Sales.upload(dto);

        // 4。 处理结果
        System.out.println(JSONObject.toJSONString(dto));
        System.out.println(JSONObject.toJSONString(res));

    }

```

### 5. 入参说明
**由于是文件上传，请求头的 Content-type 需要修改成如下 ：**

**Content-type: multipart/form-data**

| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| optUserId |Long | true     | 用户id |
| crmId | Long | true |  crmId |
| folderId | Long | true |  文件目录id |
| salesId | Long | true |  订单id |
| files | File[] | true |  文件类型，上传的文件 |





**入参样例**

```json
{
    "crmId":30259812300,
    "files"[{上传的文件}],
    "folderId":3,
    "optUserId":3494311
}
```

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Json   | 文件上传数据                                     |






**结果样例**

```json

{
    "code": 200,
    "msg": "成功",
    "data": {
        "corpId": 21299,
        "optUserId": 3494311,
        "crmId": 30259812300,
        "fileList": [
            {
                "fileName": "35a42298cfd8edb15dc3e2d19224aee7.jpeg",
                "size": 36296
            }
        ]
    }
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>