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



## <a id="workeffic_digital">工作效率-数字图接口</a>

### 1. 接口url

   https://open.workec.com/v2/statistics/digitalMap/workeffic

  

###  2. 功能

   通过该接口， 您可以查询工作系效率各个指标的统计数据， 包括[环比数据](/newdoc/doc/1jStMSEdM#sequential) 




###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  
  
  



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	 @Test
	public void digitalMap() throws IOException {
		// 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
		// 调试的时候，需要换成您的企业id
		long corpId = MyConfig.corpID;
		// 调试的时候，需要换成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要换成您的secret
		String secret = MyConfig.appSecret;
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret);
		DigitalMapDto<WorkefficParmas> dto = new  DigitalMapDto<>();
		// 企业Id
		dto.setCorpId(MyConfig.corpID);
		// 用户Id
		dto.setUserId(121212L);
		dto.setSequential(1);	
		// 指标
		dto.getBusinessIndexs().add(501);
		dto.getBusinessIndexs().add(502);
		dto.getBusinessIndexs().add(503);
		dto.getBusinessIndexs().add(504);
		dto.getBusinessIndexs().add(505);
		dto.getBusinessIndexs().add(506);
		dto.getBusinessIndexs().add(507);
		// 1
		WorkefficParmas parmas = WorkefficParmas.newIntance();
		parmas.setQueryType(2);
		parmas.setDeptIds(new ArrayList<Long>());
		parmas.getDeptIds().add(0L);
		parmas.setStartDate("2020-04-01");
		parmas.setEndDate("2020-04-30");
		parmas.setSmsIndexType(2);
		
		dto.setApiParams(parmas);
		
		
		DigitalMapResp res = Workeffic.digitalMap(dto);
		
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
| sequential | Integer | true | 是否包括[环比数据](/newdoc/doc/1jStMSEdM#sequential) <br>0: 不包含环比数据<br/>1：包含环比数据 |
| apiParams | json格式 | true | 查询条件,参考下面说明 |



**入参格式和请求实例**

```json
###
# 下面是apiParams 参数说明
###
#apiParams json 格式 ： 这些字段不一定都要填写，根据请求指标来填写
{
   "queryType" : 1,                   // 必填参数, 查询类型
   "startDate" : "2020-04-13",  	  // 必填参数,开始时间 
   "endDate" : "2020-04-13",    	  // 必填参数,结束时间
   "deptIds" : [11,22,33],            // 部门id列表
   "userIds" : [154545,154541,33],    // 员工id列表
   "contactType" : [0,1,2,3],    // 有效联系方式
   "smsIndexType" : 0,   		 // 短信类型
   "mailndexType" : 0,    		 // 邮件类型
   "callType" : 0,        		 // 通话类型
   "timeType" : [1,2,3],  		 // 通话时长类型
   "tagsType" : [1],        		 // 标签查询类型
   "tags" : [1,2,3],      		 // 标签列表
   "inStorageType" : [1,2,3],    // 入库类型
}

#apiParams json 详细说明
1. queryType: 查询类型: 【1:员工，2:部门，3:员工部门 4:企业】
2. startDate: 开始时间，startDate ,最近一年的数据， 格式 "yyyy-MM-dd"
3. endDate: 结束时间，结束时间和开始时间跨度不大于31天
4. deptIds: 部门id列表，如果 queryType = 2 或者 queryType = 3, 则该参数必填
5. userIds: 员工id列表，如果 queryType = 1 或者 queryType = 3, 则该参数必填
6. contactType ：有效联系方式, 如果您的查询指标包含 501:联系客户数 或者 502:跟进记录数,则该参数必填
   有效联系方式包括:
     0 全部, 
     1 微信
     2 QQ
     3 短信
     4 邮件
     5 电话
     6 拜访
     7 ec智能名片会话
     8 网站客户会话
7. smsIndexType:短信类型,0 全部， 1 营销短信，2 普通短信 , 如果您的查询指标包含 504:短信,则该参数必填
8. mailndexType:邮件类型,0 全部， 1 发送，2 接收 , 如果您的查询指标包含 506:邮件,则该参数必填

# 下面的参数说明，是电话联系相关指标的， 如果您的查询 包括 508 电话-拨打次数 509 电话-通话时长
# 这些指标的某一个，那么下面参数必填
9. callType: 通话类型， 包括如下类型:
     0:全部
     1:座机
   	 2:公费电话
	 3:手机
	 4:EC 云呼
	 5:总机
	 6:外部电话
10. timeType: 通话时长类型，包括如下类型:
	 0:全部
	 1: 0秒
	 2:(1-30秒) 
	 3: (31-60秒) 
	 4: (61-120秒)
	 5: (121-180秒)
	 6: (180秒以上)
  
# 下面的参数说明，是客户统计相关指标的， 如果您的查询包括 513 入库客户这些指标的某一个，那么下面参数必填
11. tagsType: 标签查询类型， 包括如下类型:
     1:不限
	 2:选择标签
	 3: 无标签
12. tags: 标签列表， 如果 tagsType=2, 则必须指定该列表

13. inStorageType: 入库类型， 包括如下类型:
	 100 全部
	 101 新增客户
	 102 同事转入
	 103 分配客户
	 104 回收站还原
	 105 公海领取
	 106 合并客户

###
# 下面是几个请求demo,
###

# demo1. 查询最近 2020-03-01 到 2020-03-15： qq,微信，短信 的联系次数
{   
    "corpId":1231221,
    "userId":1111,
    "businessIndexs": [503,504,507], // 
    "sequential": 1,  // 需要环比 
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
    "corpId":1231221,
    "userId":1111,
    "businessIndexs": [503,504,507], // 
    "sequential": 1,  // 需要环比 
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

| 参数名称  | 类型      | 说明     |
| :-------- | :-------- | :------- |
| chartData | ChartData | 表格数据 |



**<a id="query_data_detail">ChartData对象信息</a>**

包含一组 ChartData 对象，每一个ChartData是一个数字图指标数据

| 参数名称   | 类型   | 说明                                                         |
| :--------- | :----- | :----------------------------------------------------------- |
| id         | int    | 指标id                                                       |
| name       | String | 指标名称                                                     |
| preValue   | int    | 上个周期数值<br>如果请求参数指定 sequential=1，该结果才有意义 |
| nowValue   | int    | 本周期数值                                                   |
| trend      | int    | 环比趋势 0 下降 ， 1 上升, <br/>如果 nowValue > preValue，则上升，否则下降<br/>如果请求参数指定 sequential=1，该结果才有意义 |
| percentage | double | 如果preValue>0, 环比率才有意义<br/>环比率 :（nowValue-preValue）/ preValue<br/>如果请求参数指定 sequential=1，该结果才有意义 |



**结果样例**

```json
{
  "msg": "操作成功",
  "code": 200,
  "data": {
    "chartData": [
      {
        "id": 11,            // 指标id
        "name": "通话时长",
        "preValue": 500,   // 上个周期数值
        "nowValue": 400,   // 本周期数值
        "trend": 0,        // 0 下降 ， 1 上升
        "percentage": 0.8
      },
      {
        "id": 12,         // 指标id
        "name": "拨打次数",
        "preValue": 500, // 上个周期数值
        "nowValue": 400, // 本周期数值
        "trend": 0,      // 0 下降 ， 1 上升
        "percentage": 0.8
      }
    ]
  }
}
```


[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***
