# 阶段客户数统计



### 1. 接口url

  https://open.workec.com/v2/statistics/crmStats/getStepCount



###  2. 功能

    **1 - 统计一个公司内，在某段时间内每个阶段的客户总数**
   
    **2 - 可指定用户id统计**




###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java

    @Test
    public void getStepCount() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        String path = "/v2/statistics/crmStats/getStepCount";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret
        // 参数
        JSONObject param = new JSONObject();
        JSONArray userIdList = new JSONArray();
        userIdList.add(59114L);
        userIdList.add(59115L);
         param.put("userIdList",userIdList);
        JSONObject date = new JSONObject();
        date.put("startDate","2021-04-13");
        date.put("endDate","2021-05-13");
        param.put("date",date);
        // 查询
        // 1.构建  接口Url
        String postUrl = HttpUtils.buildUrl(path);
        // 2. 构建请求参数
        String paramsJson = JSONObject.toJSONString(param);
        String resp = HttpUtils.post(paramsJson, postUrl);
        System.out.println(resp);
    }

```

### 5. 入参说明
| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| userIdList |List<Long> | false     | 用户id |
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
    "userIdList":[
        59114,
        59115
    ]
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
| step | int | 阶段 |
| count | int | 客户总数 |





**结果样例**

```json
{
    "msg":"成功",
    "code":200,
    "data":[
        {
            "step":0,
            "count":681
        },
        {
            "step":1,
            "count":148
        },
        {
            "step":2,
            "count":52
        },
        {
            "step":3,
            "count":125
        },
        {
            "step":4,
            "count":9
        }
    ]
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>