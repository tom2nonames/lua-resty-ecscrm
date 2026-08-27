# 获取电话录音

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/record/getTelVoice

- 请求方式      POST

- 使用此接口，您可以获取指定wasteId的电话录音的播放地址和下载地址
<br/>


### SDK
 提供了配套的开发工具集（SDK），能更方便的调用 API。
 ***
 <br/>
```json
    @Test
    public void getTelVoice() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        String path = "/v2/record/getTelVoice";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        // 参数
        Map<String,Object> map = new HashMap<>();
        map.put("startTime", 1653639405L);//准确时间  
        map.put("userId",13154L);
        map.put("wasteId", 165363940595128171L);
        String postUrl = HttpUtils.buildUrl(path);
        String resp = HttpUtils.post(paramsJson, postUrl);
        // 处理结果
        System.out.println(resp);
    }


```


### 2. 输入参数
| 参数名称   | 类型    | 必选 | 描述         |
| :--------- | :------ | :------- | :----------- |
| userId | long | 是     | 拨打人用户id|
| wasteId | long | 是     |  电话记录唯一id |
| startTime | long | 是     | 拨打开始时间戳 精确到秒 |





### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |
| data | Object | 具体业务信息 |


| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| playPath | String    | 授权播放地址 有效期15分钟   playPath 为-1 通话录音已删除 |
| downPath  | String | 授权下载地址 有效期15分钟 |
| wasteId | long |  电话记录唯一id |





### 4. 示例
#### 示例1 获取 wasteId 为 165369940515128171 的录音

 **输入示例**

```json
{
    "wasteId":165369940515128171,
    "startTime":1651334400,
    "userId":1245
}
```

**输出示例**

```json
{
    "msg":"成功",
    "code":200,
    "data":{
        "playPath":"",
        "wasteId":0,
        "downPath":""
    }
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
