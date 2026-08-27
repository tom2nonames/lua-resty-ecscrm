# 获取订单合同

---


## 1.接口描述



  指定订单id和合同状态过滤对应的订单合同
    
- 接口请求地址      https://open.workec.com/v2/sales/getSaleContractList
- 请求方式      POST



### SDK
 提供了配套的开发工具集（SDK），能更方便的调用 API。
 ***
 <br/>

```
     @Test
    public void getSaleContractList() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        String path = "/v2/sales/getSaleContractList";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        // 参数
        JSONObject map = new JSONObject();
        map.put("saleId", 4474913);
        map.put("contractStatus",8);

        // 查询
        // 1.构建  接口Url
        String postUrl = HttpUtils.buildUrl(path);
        // 2. 构建请求参数
        String resp = HttpUtils.post(JSONObject.toJSONString(map), postUrl);
        // 处理结果
        。。。

    }

```

### 2. 输入参数
| 字段 | 类型   | 必填|描述                                        |
| :--- | :----- | :----- | :------------------------------------------ |
| saleId				 | Long			     | 是| 订单id|
| contractStatus				  | Integer			  |  是   |  订单状态

				

### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |
| data |  状态数组 | 状态详情 |


**Object**

| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| contractId  | Long | 订单合同Id |
| contractName  | String | 合同标题 |
| contractMoney  | BigDecimal | 合同金额 |
| contractCode  | String | 合同编号 |
| startDate  | String | 合同开始时间 |
| endDate  | String | 合同结束时间 |
| contractStatus  | Integer | 合同状态 1未开始 2 执行中  3已结束 4 已终止 |
| userId  | Long | 归属人Id |
| approveStatus | Integer |审批状态，0：正常，1：修改类型的审批，2：新增类型的审批，3：审批失效 |






### 4. 示例

**获取订单合同输入示例**

```json
{"contractStatus":8,"saleId":4474913}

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
