## <a id="getBookFieldMapping">获取客户字段分组</a>

### 1. 接口url

   https://open.workec.com/v2/config/getFieldGroups?withParam=true

  

###  2. 功能

   通过该接口， 您可以查询客户字段分组
	 


###  3. 支持方法 :

   GET

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
  @Test
	public void getFieldGroups() throws IOException {
		// 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
		long corpId = MyConfig.corpID;
		// 调试的时候，需要换成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要换成您的secret
		String secret = MyConfig.appSecret;
		String path = "/v2/config/getFieldGroups?withParam=true";
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret);
		String getUrl = HttpUtils.buildUrl(path);
		String resp = HttpUtils.get(getUrl);
		// 处理结果
		System.out.println(resp);
	}
    
```

### 5. 入参说明
			withParam  是否需要字段选项

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1jPZyYjTY) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Array of  Group | 分组        |

**<a id="data"> Group字段数据</a> **

| 参数名称      | 类型                                  | 说明     |
| :------------ | :------------------------------------ | :------- |
| id | int | 字段的d |
| name   | string  | 字段名称     |
| fields   | Array of   | 具体字段信息详细数组     |

**<a id="data"> Filed字段数据</a> **

| 参数名称      | 类型                                  | 说明     |
| :------------ | :------------------------------------ | :------- |
| id | int | 字段的d |
| name   | string  | 字段名称     |
| text   | string |  字段文本描述   |
| type   | int | 自定义字段类型    |
| flag   | string | 系统字段标识 |
| isMust   | json对象  | 是否必填 0：否，1：是     |
| regex   | string | 正则表达式  |
| level   | int | 选项最大层级  |
| params   | object | 字段选项数据  |





***说明***
```
{
    "id":1,
    "name":"demoData",
    "fields":{
        "id":1,
        "name":"demoData",
        "text":"demoData",
        "type":1,
        "flag":1,
        "isMust":1,
        "regex":"demoData",
        "level":1
    }
}

```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>
***
<br/>