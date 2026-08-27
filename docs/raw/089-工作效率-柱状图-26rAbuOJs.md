# 工作效率统计
## 1. 支持的图形接口
### 1.1 目前主要支持[数字图](/newdoc/doc/1jStMSEdM#digitalMap) 接口和[柱状图](/newdoc/doc/1jStMSEdM#histogram)接口



## 2. 支持的统计指标

**<a id="query_data">data对象信息</a>**

| 指标id  | 指标名称      | 说明     |
| :-------- | :-------- | :------- |
| 501 | 联系客户数  | 例如最近7天的轨迹联系客户统计 |
| 502 | 跟进记录数 | 例如最近7天的跟进记录数统计 |
| 503 | QQ | 例如最近7天的跟进记录统计 |
| 504 | 短信 | 例如最近7天的QQ联系统计 |
| 505 | 拜访 | 例如最近7天的拜访联系统计 |
| 506 | 邮件 | 例如最近7天的邮件联系统计 |
| 507 | 微信 | 例如最近7天的微信联系统计 |
| 508 | 电话-拨打次数 | 例如最近7天的拨打次数统计 |
| 509 | 电话-通话时长 | 例如最近7天的通话时长统计 |
| 513 | 入库客户 | 例如最近7天的入库客户统计 |


## <a id="workeffic_histogram">工作效率-柱状图接口</a>

### 1. 接口url

   https://open.workec.com/v2/statistics/histogram/workeffic

  

###  2. 功能

- **查询工作效率相关指标的柱状图数据**




###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  
  
  



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	@Test
	public void histogram() throws IOException {
		// 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
		// 调试的时候，需要换成您的企业id
		long corpId = MyConfig.corpID;
		// 调试的时候，需要换成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要换成您的secret
		String secret = MyConfig.appSecret;
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret);
	
		HistogramDto<WorkefficParmas> dto = new  HistogramDto<>();
		// 企业Id
		dto.setCorpId(MyConfig.corpID);
		// 用户Id
		dto.setUserId(121212L);	
		// 指标
		dto.getBusinessIndexs().add(501);
		dto.getBusinessIndexs().add(502);
		dto.getBusinessIndexs().add(503);
		dto.getBusinessIndexs().add(504);
		dto.getBusinessIndexs().add(505);
		dto.getBusinessIndexs().add(506);
		dto.getBusinessIndexs().add(507);
		WorkefficParmas parmas = WorkefficParmas.newIntance();
		parmas.setQueryType(2);
		parmas.setDeptIds(new ArrayList<Long>());
		parmas.getDeptIds().add(0L);
		parmas.setStartDate("2020-04-01");
		parmas.setEndDate("2020-04-30");
		parmas.setSmsIndexType(2);
		dto.setApiParams(parmas);
		HistogramResp res = Workeffic.histogram(dto);
		// 4。 处理结果
		System.out.println(JSONObject.toJSONString(res));
	}

```

### 5. 入参说明
| 参数名称   | 类型    | 是否必须 | 说明         |
| :--------- | :------ | :------- | :----------- |
| corpId | Long | true | 企业id |
| userId | Long | true | 操作人id |
| businessIndexs | List\<Integer\> | true     | 查询指标id列表，支持多个 |
| apiParams | json格式 | true | 查询条件,参考下面说明 |



**入参格式和请求实例**

```json

# 下面是apiParams 参数说明：和  工作效率-数字图接口 的 apiParams 相同
# demo1. 柱状图：查询最近 2020-03-01 到 2020-03-15： qq,微信，短信 的联系次数
{   
    "businessIndexs": [503,504,507], // 
    "apiParams": {
        "queryType" : 1,   // 按员工查询
        "userIds" : [154545,154541,33],    // 员工id列表
        "startDate" : "2020-03-01",  	  // 必填参数,开始时间 
        "endDate" : "2020-03-15",    	  // 必填参数,结束时间
        "smsIndexType" : 2 // 短信类型,只是关注营销短信
    }                   
}

# demo2. 查询最近 2020-03-01 到 2020-03-15： qq,微信，短信 的联系次数
{   
    "businessIndexs": [503,504,507], // 
    "apiParams": {
        "queryType" : 1,   // 按员工查询
        "userIds" : [154545,154541,33],    // 员工id列表
        "startDate" : "2020-03-01",  	  // 必填参数,开始时间 
        "endDate" : "2020-03-15",    	  // 必填参数,结束时间
        "smsIndexType" : 2 // 短信类型,只是关注营销短信
    }                   
}

```

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Json   | 代表返回的指标数据                                     |

**<a id="query_data">data对象信息</a>**

| 参数名称  | 类型      | 说明                                                         |
| :-------- | :-------- | :----------------------------------------------------------- |
| index     | String[]  | 指标名称列表，字符串数组<br>同 请求参数 businessIndexs 一一对应 |
| chartData | ChartData | 柱状图表格数据                                               |



**<a id="query_data_detail">ChartData对象信息</a>**

固定格式：一个json数组，里面有一个对象，包含里面有一个 value 元素，

 vaule 对应一个数组，数组里面的每一个字 值，分别对应各个指标的统计值

[ {"value": [120, 132, 101, 134, 90, 230, 210]} ]



**结果样例**

```json
{
  "msg": "操作成功",
  "code": 200,
  "data": {
    "index": ["入库客户","联系客户","电话-通话时长","短信","微信","QQ","拜访"],// 各个指标值
    "chartData": [
      {"value": [120, 132, 101, 134, 90, 230, 210]} // 各个指标对应的统计量
    ]
  }
}
```


[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***
