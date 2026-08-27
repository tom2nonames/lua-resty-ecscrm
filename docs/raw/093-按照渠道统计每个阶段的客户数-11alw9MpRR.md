# 按照渠道统计每个阶段的客户数



### 1. 接口url

  https://open.workec.com/v2/statistics/crmStats/queryStepCountByChannel



###  2. 功能

   **1 - 统计一个公司内，指定时间范围内的每个渠道每个阶段的客户总数**




###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
    @Test
    public void queryStepCountByChannel() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        String path = "/v2/statistics/crmStats/queryStepCountByChannel";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        // 参数
        JSONObject date = new JSONObject();
        date.put("startDate","2013-05-16");
        date.put("endDate","2013-05-16");
        // 查询
        // 1.构建  接口Url
        String postUrl = HttpUtils.buildUrl(path);
        // 2. 构建请求参数
        String resp = HttpUtils.post(paramsJson, postUrl);
        // 处理结果
        System.out.println(resp);
    }
```

### 5. 入参说明
| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| startDate |String | true     | 开始时间 |
| endDate | String | true |  结束时间 |


**入参样例**

```json
{
    "endDate":"2021-04-20",
    "startDate":"2021-04-15"
}
```

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| len  | int | data数组的长度             |
| data | Json   | 代表返回的指标数据                                     |

**<a id="query_data">data对象信息</a>**

| 参数名称  | 类型      | 说明     |
| :-------- | :-------- | :------- |
| corpId | long | 公司id |
| createDate | string | 日期 |
| step | int | 阶段 |
| count | int | 客户数量 |
| userId | long | 用户id |
| channelId | long | 渠道id |




**结果样例**

```json
{
    "msg":"成功",
    "code":200,
    "data":[
        {
            "corpId":10519158,
            "createDate":"2021-05-13",
            "step":0,
            "count":80,
            "userId":0,
            "channelId":0
        },
        {
            "corpId":10519158,
            "createDate":"2021-05-13",
            "step":3,
            "count":1,
            "userId":15426478,
            "channelId":101
        }
    ]
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>