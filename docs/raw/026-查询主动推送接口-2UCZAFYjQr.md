## <a id="querypush">查询主动推送接口</a>

### 1. 接口url

   https://open.workec.com/v2/apipush/getApiPush

###  2. 功能

   可以查询最近的主动推送， 包括失败的主动推送 和 成功的主动推送

###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	 @Test
    public void testList() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret,MyConfig.domain);
        // 2. 构建请求参数
        ApiPushVo dto = new ApiPushVo();
        dto.setBeginTime("2020-08-04 11:11:11");
        dto.setEndTime("2020-08-24 17:11:11");
        dto.setPageSize(1);
        // 只获取失败的主动推送
        dto.setOnlyError(true);
        // 3. 请求服务器 获取数据
        ApiPushResp res = ApiPush.list(dto);
        // 4。 处理结果1
        System.out.println(JSONObject.toJSONString(res));

    }

```

### 5. 入参说明

| 参数名称 | 说明                               | 是否必须 | 类型   |
| :------- | :--------------------------------- | :------- | :----- |
| beginTime   | 查询开始时间 , 格式: 2020-08-05 13:00:00 | true     | string |
| endTime   | 查询结束时间 , 格式: 2020-08-07 13:00:00  | true     | string |
| pageSize   | 默认最多查询1000条 | false     | int |
| onlyError   | 是否只是查询推送失败的 推送记录 , 默认是 true, 表示只查询失败的主动推送| false     | Boolean |

**几点说明**

**1. 开始时间 < 结束数据， 并且， 两个时间的间隔不要太长， 如果数据比较多， 可以将时间分割成小期间查询**

**2. pageSize默认1000, 表示最多查询1000条记录，如果数据超过1000条， 把 查询时间企业分割小一点，分多次查询 **

**3.  onlyError=true , 表示只关注主动推送失败的， 我们认为的失败是:没有收到您返回的 200 状态码**

**4.  如果您只关注失败的推送数据记录，数据规模会小的很多**

**5.  可以查询最近半年的主动推送， 没有分页接口，您只能通过缩小查询范围来实现多次查询， 比如， 每次查询2 个小时的主动推送**		
		
				

**入参示例**

```json
{
  "beginTime": "2020-08-04 00:00:00",
  "endTime": "2020-08-24 17:11:11",
  "onlyError": true,
  "pageSize": 500
}
```

### 6. 结果说明

**响应结果**

| 字段 | 类型     | 描述                                                      |
| :--- | :------- | :-------------------------------------------------------- |
| code | int      | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String   | 响应信息。OK代表成功，其他表示具体错误信息                |
| data | ApiPushEntity[] | 具体业务信息,返回为一个数组                               |

**ApiPushEntity说明**

| 字段     | 类型   | 描述                              |
| :------- | :----- | :-------------------------------- |
| f_id    | long   | 推送id                          |
| f_cost_time    | long   | 推送耗时，单位 毫秒                         |
| f_create_time    | String   | 推送时间                            |
| f_corp_id    | long   | 企业id                            |
| f_push_paras    | String   | 推送的参数，已经被json 转义了，您需要去除转义                            |
| f_push_url    | String   | 推送的链接                            |
| f_return_code    | long   | 推送返回码      ， 200 和 0 都是成功的                     |


**结果样例**

```json
{
  "code": 200,
  "msg": "成功",
  "data": [
    {
      "f_corp_id": 2536113,
      "f_cost_time": 26,
      "f_create_time": "2020-08-04 11:11:11.0",
      "f_id": 10896844,
      "f_push_paras": "{\"crmId\":3917176609,\"time\":\"2020-08-04 11:11:10\",\"type\":4,\"userId\":10012926}",
      "f_push_url": "https://statistics.jiajiayong.com/api/ec_work/subscribe",
      "f_return_code": 403
    }
  ]
}
```

<br/>

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

***

<br/>

