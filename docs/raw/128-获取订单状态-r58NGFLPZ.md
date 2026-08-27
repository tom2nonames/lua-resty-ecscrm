# 获取订单状态

---


## 1.接口描述

  可获取订单状态，包含售前状态和售后状态。在【新增/修改订单接口】或者【修改订单状态】，可传【statusId】在【3】中实现订单状态变更。</br>
  注：如若中间需要审批，需要等审批人通过才会变更状态为审批人通过的状态。
    
- 接口请求地址      https://open.workec.com/v2/sales/getStatus
- 请求方式      GET



### SDK
 提供了配套的开发工具集（SDK），能更方便的调用 API。
 ***
 <br/>

```
    @Test
    public void getStatus() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        String path = "/v2/sales/getStatus";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        String getUrl = HttpUtils.buildUrl(path);
        String resp = HttpUtils.get(getUrl);
        // 处理结果
        System.out.println(resp);
    }
```




### 2. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |
| data |  状态数组 | 状态详情 |



| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| name | Long    | 状态名称 |
| sort  | Integer | 顺序 |
| statusId | Integer | 状态id |





### 3. 示例

**获取订单状态输出示例**

```json
{
    "code":200,
    "msg":"成功",
    "data":[
        {
            "name":"发现机会11",
            "sort":1,
            "statusId":2
        },
        {
            "name":"确认机会2",
            "sort":2,
            "statusId":106313
        },
        {
            "name":"谈判审核3",
            "sort":3,
            "statusId":106315
        },
        {
            "name":"状态4",
            "sort":4,
            "statusId":209697
        },
        {
            "name":"状态5",
            "sort":5,
            "statusId":209728
        },
        {
            "name":"状态6",
            "sort":6,
            "statusId":257902
        },
        {
            "name":"状态7",
            "sort":7,
            "statusId":259848
        },
        {
            "name":"状态8",
            "sort":8,
            "statusId":259849
        },
        {
            "name":"成交",
            "sort":9,
            "statusId":3
        },
        {
            "name":"丢单",
            "sort":10,
            "statusId":4
        },
        {
            "name":"售后1a",
            "sort":0,
            "statusId":357860
        },
        {
            "name":"售后2",
            "sort":1,
            "statusId":357861
        },
        {
            "name":"售后3",
            "sort":2,
            "statusId":357862
        },
        {
            "name":"售后4",
            "sort":3,
            "statusId":357863
        },
        {
            "name":"售后5",
            "sort":4,
            "statusId":357864
        }
    ]
}

```

<br/>

<br/>
<br/>

<br/>

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

<br/>

<br/>

<br/>
