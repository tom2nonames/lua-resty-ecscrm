# 电话统计
## 1. 支持的图形接口
### 1.1 目前主要支持 [数字图](/newdoc/doc/1jStMSEdM#digitalMap) 接口和 [折线图](/newdoc/doc/1jStMSEdM#lineGraph) 接口


## 2. 支持的统计指标

**11 - 通话时长**

**12  - 通话次数**

**13  - 接通次数**

**14  - 接通率**

**15  - 平均通话时长**

**16  - 联系人数量 **


***

## <a id="phone_digital">电话-数字图接口</a>


### 1. 接口url

  https://open.workec.com/v2/statistics/digitalMap/phone

  

###  2. 功能

   通过该接口， 您可以执行统计电话各个指标的数字图，包括[环比数据](/newdoc/doc/1jStMSEdM#sequential) 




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

        DigitalMapDto<PhoneParam> phoneDigitalMap = new DigitalMapDto<>();
        // 企业ID
        phoneDigitalMap.setCorpId(corpId);
        // 环比
        phoneDigitalMap.setSequential(1);
        // 用户ID
        phoneDigitalMap.setUserId(7689179L);
        // 指标列表
        List<Integer> list = new ArrayList<>();
        list.add(11);list.add(12);list.add(13);list.add(14);list.add(15);list.add(16);
        phoneDigitalMap.setBusinessIndexs(list);

        // 电话相关参数设置
        PhoneParam phoneParam = new PhoneParam();
        // 通话类型
        phoneParam.setCallType(0);
        // 查询类型
        phoneParam.setQueryType(4);
        // 通话方式
        phoneParam.setInoutType(0);
        // 开始时间
        phoneParam.setStartDate("2019-10-02");
        // 结束时间
        phoneParam.setEndDate("2019-11-01");
        // 通话时长类型
        phoneParam.setTimeType(Collections.singletonList(0));
        phoneDigitalMap.setApiParams(phoneParam);

        DigitalMapResp digitalMapResp = Phone.digitalMap(phoneDigitalMap);

        System.out.println(digitalMapResp.toString());
    }

```

电话数字图 apiParams 参数
### 5. 入参说明
| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| sequential | int | true     | 1 有环比， 0 无环比 |
| businessIndexs | List | true | 业务指标 【11:通话时长,12:拨打次数,13:接通次数,14:接通率,15:平均通话时长,16:联系人数量】 |
| corpId | int | true | 企业ID |
| userId | int | true | 用户ID                                                       |
| apiParams | json | true | 电话数字图参数，参考如下 |

```json
# apiParams
{
    "callType": 0, // 必填 通话类型
    "timeType": [] ,//必填 通话时长类型  
    "queryType": 1, //必填 查询类型
    "inoutType":0, //必填 通话方式
    "endDate": "2016-10-02", //必填 结束时间
    "startDate": "2016-10-01", //必填 开始时间
  	"deptIds":[],
    "userIds":[]
}
#参数说明：
callType: 通话类型， 包括如下类型:
     0:全部
     1:座机
		 2:公费电话
	 3:手机
	 4:EC 云呼
	 5:总机
	 6:外部电话
timeType: 通话时长类型，包括如下类型:
	 0:全部
	 1: 0秒
	 2:(1-30秒) 
	 3: (31-60秒) 
	 4: (61-120秒)
	 5: (121-180秒)
	 6: (180秒以上)
queryType : 1, //必填 查询类型
		1:员工
		2:部门
	3:员工部门 
	4:企业
     
inoutType : 0, //必填 通话方式
	0:全部
	1:呼入
	2: 呼出
queryType: 查询类型: 【1:员工，2:部门，3:员工部门 4:企业】
startDate: 开始时间，startDate ,最近一年的数据， 格式 "yyyy-MM-dd"
endDate: 结束时间，结束时间和开始时间跨度不大于31天
deptIds: 部门id列表，如果 queryType = 2 或者 queryType = 3, 则该参数必填
userIds: 员工id列表，如果 queryType = 1 或者 queryType = 3, 则该参数必填

#入参示例：
#  demo1: 查询2020-04-01到2020-04-10的通话时长，通话次数， 包括环比数据
{
    "sequential": 1, 
    "businessIndexs": [11,12] ,  
    "corpId": 212121, 
    "userId":121214,
    "apiParams": {
    	"callType": 0,  // 通话类型：所有
    	"timeType": [0] , // // 通话时长类型：不限
   		"queryType": 4,  // 查询类型： 查询整个企业的数据统计
    	"inoutType":0,   // 通话方式：不限
    	"endDate": "2020-04-10", 
    	"startDate": "2020-04-01"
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
<br/>