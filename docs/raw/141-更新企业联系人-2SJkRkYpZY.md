## <a id="add">更新联系人</a>

### 1. 接口url

   https://open.workec.com/v2/contactbook/update

###  2. 功能

   更新一个已经存在的联系人
	 
	 ***该接口是全量更新， 不能局部更新， 例如： 如果传递参数只有 name, name 字段更新为您传递的值， 其他字段没有传递值，其他字段将会置空***，


###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java

    @Test
    public void testUpdate() throws  IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        // 2. 构建请求参数
        ContactBookRequest dto = new ContactBookRequest();
        dto.setCrmId(3024585995L);
        dto.setOptUserId(2204933L);
        dto.setId(3024586000L);
        CrmContactBookVO vo = new  CrmContactBookVO();
        vo.setName("test_2");
        vo.setCallName("test-测试2");
        vo.setMemo("测试使用xxx");
        vo.setMobile("13511111111");
        dto.setCrmContactBookVO(vo);
        // 3. 请求服务器 获取数据
        MsgResponse res = ContactBook.update(dto);
        // 4。 处理结果
        System.out.println(JSONObject.toJSONString(res));

    }


```

### 5. 入参说明

| 参数名称 | 说明  | 是否必须 | 类型   |
| :------- | :---- | :------- | :----- |
| optUserId   | 操作人id |   true   | Long |
| crmId   | 企业客户id | true     | Long |
| id   | 联系人id | true     | Long |
| crmContactBookVO   | 联系人详细信息 | true     | CrmContactBookVO |

**CrmContactBookVO字段描述如下**

| 参数名称 | 类型  | 是否必须 | 说明   |
| :--- | :------- | :---- |:---- |
| name | String  | true | 姓名，必填，如果不打算更新姓名，那么填写原来的姓名即可 |
| callName | String    | false | 称呼|
| title | String    | false | 职位|
| mobile | String    | false | 手机号码|
| mobileCode | String    | false | 手机号码国家码|
| phone | String    | false | 电话号码|
| phoneCode | String    | false | 电话号码国家码|
| phoneExtension | String    | false | 电话号码分机号码|
| qq | String    | false | qq|
| email | String    | false | 邮箱|
| wechat | String    | false | 微信|
| birthday | String    | false | 生日|
| lunarBirthday | String    | false | 农历生日|
| lunarLeap | Integer    | false | 是否闰月 0/1|
| memo | String    | false | 备注|
| gender | Byte    | false | 客户性别  0：无，1：男，2：女|
| fields            | Map    |          | 企业联系人自定义字段信息， [点击查看自定义字段格式](/newdoc/doc/1ENlyqKqSY) |


**入参示例**

```json
{
  "crmId": 3024585995,
  "id": 3024586000,
  "optUserId": 2204933,
  "crmContactBookVO": {
    "email": "222222222@qq.com",
    "gender": 1,
    "name": "shicy"
  }
}
```

### 6. 结果说明

**响应结果**

| 字段 | 类型     | 描述                                                      |
| :--- | :------- | :-------------------------------------------------------- |
| code | int      | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String   | 响应信息。OK代表成功，其他表示具体错误信息                |




**结果样例**
```json
// 正常样例
{
  "code": 200,
  "msg": "操作成功！"
}

// 异常样例
 {
  "code":10003,
   "msg":"企业联系人不存在"
 }

```
[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***

<br/>
