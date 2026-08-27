## <a id="getFieldMapping">获取客户自定义字段</a>

### 1. 接口url

   https://open.workec.com/v2/config/getFieldMapping

  

###  2. 功能

   通过该接口， 您可以查询客户的自定义字段信息
	 
	** change: 本期新增的 category 字段 , 1： 适用于所有类型， 2. 适用于个人客户， 3： 适用于企业客户**
	


###  3. 支持方法 :

   GET

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	 @Test
    public void getFieldMapping() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        ConfigResponse<ConfigCustomFieldResp> res = com.ec.v2.service.Config.getFieldMapping();
        // 4。 处理结果
        System.out.println(JSONObject.toJSONString(res));
    }
    
```

### 5. 入参说明
			无

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1jPZyYjTY) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Object | 具体的业务信息                                         |

**<a id="data">data对象信息</a> **

| 参数名称      | 类型                                  | 说明     |
| :------------ | :------------------------------------ | :------- |
| fieldGroupId | int | 分组id |
| fieldGroupName   | String   | 分组名称     |
| fieldGroupSort   | int  | 排序     |
| fieldId   | int | 字段Id    |
| fieldName   | String  | 字段名称     |
| category   | int  | 自定义字段分类， 1： 适用于所有类型， 2. 适用于个人客户， 3： 适用于企业客户     |
| fieldSort   | int  | 字段排序     |
| filedType   | int  | 字段类型， 1.文本，6.时间，7.货币，8.下拉，9.单选，10.复选，11.下拉文本组合，12.手机，13.邮箱，14.电话，15.多级联动，16.微信，17.超链接，18.数值，19.用户，20.编号     |
| fieldParam |List<[ConfigCustomFieldParamResp](#paramResp)>| 字段参数|



**<a id="paramResp">ConfigCustomFieldParamResp对象信息</a> **

| 参数名称    | 类型    | 说明     |
| :---------- | :------ | :------- |
| paramId   | int  | 字段选项ID |
| paramName | String  | 字段选项名称 |
| paramSort  | int  | 选项排序   |

**结果样例**

```json
{
  "code": 200,
  "data": [
    {
      "category": 2,
      "fieldGroupId": 1,
      "fieldGroupName": "基本信息",
      "fieldGroupSort": 0,
      "fieldId": 81344061,
      "fieldName": "test",
      "fieldParam": [
        {
          "paramId": 1709262,
          "paramName": "是",
          "paramSort": 1
        },
        {
          "paramId": 1709263,
          "paramName": "否",
          "paramSort": 2
        }
      ],
      "fieldSort": 1,
      "filedType": 9
    }
  ],
  "msg": "成功"
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>
***
<br/>