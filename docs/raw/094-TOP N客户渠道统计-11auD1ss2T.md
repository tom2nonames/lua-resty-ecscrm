# TOP N客户渠道统计



### 1. 接口url

  https://open.workec.com/v2/statistics/crmStats/getTopStepCountByChannel



###  2. 功能

    **1 - 统计一个公司内，在某段时间内指定进展转化率前N的渠道**
   
    **2 - 可指定用户id分析**




###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
    @Test
    public void getTopStepCountByChannel() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        String path = "/v2/statistics/crmStats/getTopStepCountByChannel";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        // 参数
        JSONObject param = new JSONObject();
        JSONArray userIdList = new JSONArray();
        userIdList.add(59114L);
        userIdList.add(59115L);
        param.put("userIdList",userIdList);//可根据用户id筛选
        JSONObject date = new JSONObject();
        date.put("startDate","2021-04-13");
        date.put("endDate","2021-05-13");
        param.put("date",date);
        param.put("startStepId",1);
        param.put("endStepId",4);
        param.put("topNum",2);
        // 查询
        // 1.构建  接口Url
        String postUrl = HttpUtils.buildUrl(path);
        // 2. 构建请求参数
        String paramsJson = JSONObject.toJSONString(param);
        String resp = HttpUtils.post(paramsJson, postUrl);
        // 处理结果
        System.out.println(resp);
    }

```

### 5. 入参说明
| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| userIdList |List<Long> | false     | 用户id |
| topNum | int | true |  转化率前n数据 |
| startStepId |int | true     | 开始阶段 |
| endStepId |int | true     | 结束阶段 |
| date | DateRangeBaseVo | true |  时间范围 |


DateRangeBaseVo

| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| startDate |String | true     | 开始时间 |
| endDate | String | true |  结束时间 |

**入参样例**

```json
{
    "date":{
        "endDate":"2021-05-13",
        "startDate":"2021-04-13"
    },
    "topNum":2,
    "userIdList":[
        59114,
        59115
    ],
    "endStepId":4,
    "startStepId":1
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
| channelId | int | 渠道id |
| startStepCount | int | 开始阶段数量 |
| endStepCount | int | 结束阶段数量 |
| conversionPercent | double | 转化率 |




**结果样例**

```json
{
    "msg":"成功",
    "code":200,
    "data":[
        {
            "channelId":101,
            "startStepCount":0,
            "endStepCount":1,
            "conversionPercent":"1.0"
        },
        {
            "channelId":0,
            "startStepCount":96,
            "endStepCount":6,
            "conversionPercent":0.0625
        }
    ]
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>