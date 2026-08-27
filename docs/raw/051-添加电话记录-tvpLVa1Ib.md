# 添加电话记录

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/record/addTelRecord

- 请求方式      POST

- 使用此接口，您可以将客户的呼入呼出记录（通话时长、通话录音等）批量导入同时生成客户动态记录（最近三天的电话记录才会产生动态记录如有需求请及时上传电话记录）。
<br/>
<br/>


### SDK
 提供了配套的开发工具集（SDK），能更方便的调用 API。
 ***
 <br/>
 ```json
 
  @Test
    public void addTelRecord() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        AddTelRecordVO addTelRecordVO = new AddTelRecordVO();
        AddTelRecordItem item = new AddTelRecordItem();
        item.setF_crm_id(22222L);
        item.setF_in_out_type(1);
        item.setF_Starttime("2020-06-22 10:47:11");
        item.setF_Endtime("2020-06-22 10:50:40");
        item.setF_path("https://dl.workec.com/api_test1xxxxxxx.mp3");
        item.setF_user_id(22222L);
        addTelRecordVO.setList(Collections.singletonList(item));
        RecordResponse<List<AddTelRecordRespItem>> res = Record.addTelRecord(addTelRecordVO);
        System.out.println(res.toString());
    }
```

### 2. 输入参数
| 参数名称   | 类型    | 必选 | 描述         |
| :--------- | :------ | :------- | :----------- |
| list     | Object[] | 是    |电话记录信息集合  |


| 参数名称   | 类型    | 必选 | 描述         |
| :--------- | :------ | :------- | :----------- |
| f_user_id     | String | 是    | 员工ID |
| f_crm_id | String | 否     |客户ID，被呼叫的客户的ID |
| f_Starttime | String | 是     |  电话的开始时间 |
| f_Endtime | String | 是     |电话的结束时间 |
| f_in_out_type | int | 是     |  1:为呼入类型，2呼出类型 |
| f_Calltime | int | 否     |  通话的时长（单位：秒）小于16777216的值，若传了f_path字段该参数必传否则客户端无法正常播放录音 |
| f_callno | String | 否     |  主叫号码 |
| f_calltono | String | 是     |  被叫号码 |
| f_path | String | 否     |  电话录音文件的路径（可直接下载的）长度200 |



### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |
| data | Object | 具体业务信息 |

| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| index | String    | 传入的电话记录位置下标 |
| mes  | String | OK 表示成功，其他表示失败并提示具体失败原因 |




### 4. 示例
#### 示例1 导入2条电话记录

 **输入示例**

```json
{
  "list": [
    {
      "f_crm_id": 160760438,
      "f_user_id": 64634,
      "f_Starttime": "2016-10-30 10:16:00",
      "f_Endtime": "2016-10-30 10:16:17",
      "f_in_out_type": 1,
      "f_calltono": "13510472126",
      "f_path": "https://dl.workec.com/ecsetup9703.mp3"
    },
    {
      "f_crm_id": 160760438,
      "f_user_id": 64634,
      "f_Starttime": "2016-10-30 10:16:00",
      "f_Endtime": "2016-10-30 10:16:17",
      "f_in_out_type": 2,
      "f_calltono": "13510472126",
      "f_path": "https://dl.workec.com/ecsetup9703.mp3"
    }
  ]
}


```

**输出示例**

```json
{
    "code": 200,
    "msg": "OK",
    "data": [
        {
            "index": "0",
            "mes": "OK"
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
-------------------------------------ec 是 有 底 线 的--------------------------------------------------------------