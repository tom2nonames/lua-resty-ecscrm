## <a id="add">新增联系人</a>

### 1. 接口url

   https://open.workec.com/v2/contactbook/add

###  2. 功能

   给企业客户新增一个联系人


###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
@Test
    public void testAdd() throws  IOException {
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
        
        CrmContactBookVO vo = new  CrmContactBookVO();
        vo.setName("test1");
        vo.setCallName("测试1");
        vo.setEmail("222222222@qq.com");
        vo.setTitle("高级工程师");
        vo.setMobile("13510472222");
        vo.setMobileCode("+86");
        vo.setQq("222222222");
        vo.setMemo("测试使用");
        Byte gender = 1;
        vo.setGender(gender);
        dto.setCrmContactBookVO(vo);
        // 3. 请求服务器 获取数据
        LongMsgResponse res = ContactBook.add(dto);
        // 4。 处理结果
        System.out.println(JSONObject.toJSONString(res));

    }


```

### 5. 入参说明

| 参数名称 | 说明  | 是否必须 | 类型   |
| :------- | :---- | :------- | :----- |
| optUserId   | 操作人id |   true   | Long |
| crmId   | 企业客户id | true     | Long |
| crmContactBookVO   | 联系人详细信息 | true     | CrmContactBookVO |

**CrmContactBookVO字段描述如下**

| 参数名称 | 类型  | 是否必须 | 说明   |
| :--- | :------- | :---- |:---- |
| name | String  | true | 姓名 |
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
  "optUserId": 2204933,
  "crmContactBookVO": {
    "birthday": "1998-08-14",
    "callName": "测试1",
    "email": "222222222@qq.com",
    "gender": 1,
    "lunarBirthday": "1998-06-23",
    "memo": "测试使用",
    "mobile": "13510472222",
    "mobileCode": "+86",
    "name": "test1",
    "phone": "07167872999",
    "phoneCode": "+86",
    "phoneExtension": "32",
    "qq": "222222222",
    "title": "高级工程师",
    "wechat": "shi_text111"
  }
}
```

### 6. 结果说明

**响应结果**

| 字段 | 类型     | 描述                                                      |
| :--- | :------- | :-------------------------------------------------------- |
| code | int      | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String   | 响应信息。OK代表成功，其他表示具体错误信息                |
| data | Long | 企业联系人id                        |



**结果样例**

```json
{
  "code": 200,
  "data": 3024586006,
  "msg": "操作成功！"
}

```
[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***

<br/>
