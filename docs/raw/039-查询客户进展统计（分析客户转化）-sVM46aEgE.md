## <a id="special_select">查询客户进展统计（分析客户转化）</a>

### 1. 接口url

   https://open.workec.com/v2/special/select

###  2. 功能

  **查询某段时间区间内创建的客户中，各个客户进展的客户数，用于分析客户转化趋势**
  
	
###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
    /**
     * 根据创建时间范围查询各个进展的客户数
     * @throws IOException
     */
    @Test
    public void queryStepCount() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        String path = "/v2/special/select";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret,MyConfig.domain);
        // 参数
        Map<String,Object> map = new HashMap<>();
        map.put("serviceId","queryStepCount");
        // [f_crm_id]
        map.put("params", Arrays.asList("2020-02-12 17:09:18", "2020-02-30 17:09:18"));
        // 查询
        // 1.构建  接口Url
        String postUrl = HttpUtils.buildUrl(path);
        // 2. 构建请求参数
        String paramsJson = JSONObject.toJSONString(map);
        String resp = HttpUtils.post(paramsJson, postUrl);
        // 处理结果
        System.out.println(resp);
    }
```

### 5. 入参说明


| 字段      | 类型                   | 是否必填 | 描述                  |
| :-------- | :--------------------- | :------- | :-------------------- |
| serviceId  | string                  | true     | 业务id，这里固定是 queryStepCount     |
| params      |   array  | true     | 2个参数，开始时间和结束时间，格式：yyyy-MM-dd HH:mm:ss |


#### 格式补充：serviceId 和其对应的 params
```json

# 功能 ： 根据创建时间范围查询各个进展的客户数
serviceId=queryStepCount
params(参数) : [startTime,endTime] 
startTime :   开始时间，字符串，格式：yyyy-MM-dd HH:mm:ss
endTime :   结束时间，字符串，格式：yyyy-MM-dd HH:mm:ss
完整参数示例:
{
	"serviceId" : "queryStepCount",
	"params" : ["2020-02-12 17:09:18", "2020-02-30 17:09:18"]
}

```

### 6. 出参说明 
| 字段      | 类型             | 描述                  |
| :-------- | :--------------------- | :-------------------- |
| step         |         int      |      客户进展id |
| stepCount        |          long      |        客户数量  |




