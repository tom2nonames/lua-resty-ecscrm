# 标签统计

## 1. 支持的图形接口

### 1.1 目前主要支持 [数字图](/newdoc/doc/1jStMSEdM#digitalMap) 接口和 [柱状图](/newdoc/doc/1jStMSEdM#histogram) 接口


## 2. 支持的统计指标

**41 - 标签新增量**

**42  - 标签删除量**

**43  - 标签净增量**

***

## <a id="histogram">标签-柱状图接口</a>


### 1. 接口url

  https://open.workec.com/v2/statistics/histogram/tag

  

###  2. 功能

   通过该接口， 您可以执行统计标签各个指标的柱状图，包括[环比数据](/newdoc/doc/1jStMSEdM#sequential) 




###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	 @Test
    public void histogram() throws IOException{
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);

        HistogramDto<TagParam> tagHistogram = new HistogramDto<>();
        // 企业ID
        tagHistogram.setCorpId(corpId);
        // 用户ID
        tagHistogram.setUserId(5003582L);
        // 指标列表 标签只能统计一个指标
        List<Integer> list = new ArrayList<>();
        list.add(41);
        tagHistogram.setBusinessIndexs(list);

        // 标签相关参数设置
        TagParam tagParam = new TagParam();
        // 查询类型
        tagParam.setQueryType(4);
        // 开始时间
        tagParam.setStartDate("2019-10-02");
        // 结束时间
        tagParam.setEndDate("2019-11-01");
        // 标签ID
        List<Long> list2 = new ArrayList<>();
        list2.add(1L);list2.add(2L);
        tagParam.setTags(list2);

        tagHistogram.setApiParams(tagParam);

        DigitalMapResp digitalMapResp = Tag.histogram(tagHistogram);

        System.out.println(digitalMapResp.toString());

    }

```

标签数字图 apiParams 参数

### 5. 入参说明

| 参数名称       | 类型 | 是否必须 | 说明                                                         |
| :------------- | :--- | :------- | :----------------------------------------------------------- |
| businessIndexs | List | true     | 业务指标 【41:标签新增量,42:标签删除量,43:标签净增量】（只能填写一个指标） |
| corpId         | int  | true     | 企业ID                                                       |
| userId         | int  | true     | 用户ID                                                       |
| apiParams      | json | true     | 标签数字图参数，参考如下                                     |

```json
# apiParams
{
    "tags": [] ,//必填 标签 
    "queryType": 1, //必填 查询类型
    "endDate": "2016-10-02", //必填 结束时间
    "startDate": "2016-10-01", //必填 开始时间
  	"deptIds":[],//部门ID
    "userIds":[]//用户ID
}
#参数说明：
	 tags : [] // 必填 标签 
     queryType : 1, //必填 查询类型: 【1:员工，2:部门，3:员工部门 4:企业】
     endDate : "2016-10-02", //必填 结束时间
     startDate : "2016-10-01", //必填 开始时间
  	 deptIds :[], //部门id列表 根据部门查询需要传递
     userIds :[]  //用户id列表 根据员工查询需要传递
   
#入参示例：
#查询整体企业标签ID为1的柱状图
{
    "businessIndexs": [11,12] ,  
    "corpId": 1, 
    "userId":1,
    "apiParams": {
		"tags":[1], 
   		"queryType": 4, 
    	"endDate": "2016-10-02", 
    	"startDate": "2016-10-01"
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

| 参数名称  | 类型      | 说明       |
| :-------- | :-------- | :--------- |
| chartData | ChartData | 表格数据   |
| index     | 数组      | 对应的指标 |

**<a id="query_data_detail">ChartData对象信息</a>**

包含一组 ChartData 对象，每一个ChartData是一个数字图指标数据

| 参数名称 | 类型 | 说明   |
| :------- | :--- | :----- |
| value    | 数组 | 指标值 |

**结果样例**

```json
{
    "msg":"操作成功！",
    "code":200,
    "data":{
        "chartData":[
            {
                "value":[
                    0,
                    0,
                    0,
                    0
                ]
            }
        ],
        "index":[
            80706758,
            80706760,
            80706762,
            807061
        ]
    }
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)


<br/>

***

<br/>