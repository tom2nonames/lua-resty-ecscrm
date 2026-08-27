## <a id="add">查询联系人</a>

### 1. 接口url

   https://open.workec.com/v2/contactbook/list

###  2. 功能

   通过crmid，查询企业联系人

###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
  @Test
    public void testList() throws  IOException {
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
        // 3. 请求服务器 获取数据
        ContactBookResp res = ContactBook.list(dto);
        // 4。 处理结果
        System.out.println(JSONObject.toJSONString(res));

    }


```

### 5. 入参说明

| 参数名称 | 说明  | 是否必须 | 类型   |
| :------- | :---- | :------- | :----- |
| optUserId   | 操作人id |   true   | Long |
| crmId   | 企业客户id | true     | Long |




**入参示例**

```json
{
  "crmId": 3024585995,
  "optUserId": 2204933
}
```

### 6. 结果说明

**响应结果**

| 字段 | 类型     | 描述                                                      |
| :--- | :------- | :-------------------------------------------------------- |
| code | int      | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String   | 响应信息。OK代表成功，其他表示具体错误信息                |
| data | CrmContactBookVO[] | 企业联系明细                      |

**CrmContactBookVO字段描述如下**

| 参数名称 | 类型   | 说明   |
| :--- | :------- | :---- |:---- |
| name | String   | 姓名 |
| callName | String     | 称呼|
| title | String     | 职位|
| mobile | String     | 手机号码|
| mobileCode | String     | 手机号码国家码|
| phone | String     | 电话号码|
| phoneCode | String     | 电话号码国家码|
| phoneExtension | String     | 电话号码分机号码|
| qq | String     | qq|
| email | String     | 邮箱|
| wechat | String     | 微信|
| birthday | String     | 生日|
| lunarBirthday | String     | 农历生日|
| lunarLeap | Integer     | 是否闰月 0/1|
| memo | String     | 备注|
| gender | Byte     | 客户性别  0：无，1：男，2：女|
| fields            | Map    |          | 企业联系人自定义字段信息， [点击查看自定义字段格式](/newdoc/doc/1ENlyqKqSY) |

**结果样例**
```json
{
  "code": 200,
  "msg": "请求成功！",
  "data": {
    "count": 2,
    "list": [
      {
        "birthday": "1998-08-14",
        "callName": "test-测试2",
        "corpId": 22222,
        "createTime": 1598001561000,
        "createUserId": 2204933,
        "crmId": 2222222222,
        "email": "222222222@qq.com",
        "gender": 1,
        "id": 3024586006,
        "lunarBirthday": "1998-06-23",
        "lunarLeap": 0,
        "memo": "测试使用xxx",
        "mobile": "13511111111",
        "mobileCode": "+86",
        "name": "test_2",
        "phone": "07167222222",
        "phoneCode": "+86",
        "phoneExtension": "32",
        "qq": "222222222",
        "title": "高级工程师",
        "updateTime": 1598252334000,
        "wechat": "shichangyi110"
      }
    ]
  }
}
```
[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***

<br/>
