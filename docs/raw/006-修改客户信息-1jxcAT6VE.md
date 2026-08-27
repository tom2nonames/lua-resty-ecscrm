## <a id="updateCustomer">修改客户信息</a>

### 1. 接口url

   https://open.workec.com/v2/customer/updateCustomer

###  2. 功能

​    通过该接口，您可以修改客户的基本字段<br/>

###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
    @Test
	public void updateCustomer() throws ClientProtocolException, IOException {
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
		UpdateCustomerVo dto = new UpdateCustomerVo();
		dto.setOptUserId(7769329L);
		dto.setCrmId(2460694917L);
		dto.setName("小原梨子1111");
		// dto.setFax("55666857");

		// 3. 请求服务器 获取数据
		MsgResponse res = Customer.updateCustomer(dto);
		// 4。 处理结果
		System.out.println(JSONObject.toJSONString(res));

    }

```

### 5. 入参说明

## [系统字段:中英文名字对照关系（不知道对应关系，可以点击这里）](/newdoc/doc/1jRy6T9uy) 

| 字段              | 类型   | 是否必填 | 描述                                                         |
| :---------------- | :----- | :------- | :----------------------------------------------------------- |
| optUserId         | long   | true     | 操作人ID                                                     |
|  ~~repeat~~      | ~~boolean~~   | ~~false~~     | ~~默认 false , 设置为ture , 更新后，允许您的系统，出现多个客户，使用相同的手机号码（或者相同的企业名称）~~   |
| crmId             | long   | true     | 要修改的客户id                                               |
| name              | String |      | 客户全名，长度50个字以内                                     |
| call              | String |          | 客户简称，长度在50个字以内                                       |
| memo              | String |          | 备注                                                         |
| gender            | int    |          | 客户性别0无/1/男/2女                                         |
| title             | String |          | 职务                                                         |
| qq                | String |          | QQ                                                       |
| mobile            | String |          | 手机                                         |
| email             | String |          | 邮箱                                                     |
| wechat        | String |         |            微信           |
| company           | String |          | 工作单位                                                         |
| companyUrl        | String |          | 网址                                                     |
| companyAddress    | String |          | 地址                                                     |
| vocation          | String |          | 行业, 参考下面的格式补充                                          |
| channelId         | int    |           | 来源ID，[如何获取来源ID](/newdoc/doc/jnfYEiJbU)                 |
| prefecture        | String |            |   地区 |
| fields            | Map    |          | 自定义字段信息 ，[点击查看自定义字段格式](/newdoc/doc/1jRy6T9uy) |
| groupId           | long   |          | 分组ID，[如何获取分组ID](/newdoc/doc/jnfYEiJbU)                 |
| publicPondId      | long   |          | 业务组公海，[如何获取业务组ID](/newdoc/doc/jnfYEiJbU)           |
| phone             | String |          | 座机, 如07558888XXXX-001 默认空字符                       |
| fax               | String |          | 传真 如07558888XXXX-001 默认空字符                       |
| mobileCode        | String |          | 手机国家码 如 +86 默认空字符串                               |
| phoneCode         | String |          | 电话国家码 如 +86 默认空字符串                               |
| faxCode           | String |          | 传真国家码 如 +86 默认空字符串                               |
| birthday          | String |          | 客户生日，公历格式yyyy-mm-dd农历格式，<br/>您需要为生日添加“农历”类型标识。<br/>如农历yyyy年mm月dd日农历yyyy-mm-dd。<br/>如v遇到闰月<br/>，您需要在月份前加“闰”字，如：农历 2017-闰06-07 |
| isBirthdayLunar   | int    |          | 0/1 是否是阴历 默认0 1:阴历                                  |
| birthdayLunarLeap | int    |          | 0/1 是否是阴历润月 默认0                                     |
| founddate        | String |         |            企业客户的成立日期, 格式: 2021-01-11 11:11:11           |
| stars        | int |         |            客户星级           |


#### 格式补充：
***
vocation :  行业， 格式: 一级行业|二级行业 
例如: 
vocation = "互联网|通讯技术"

<br/>
prefecture ：格式:国家|省州|市名|区县
例如: 
prefecture = "中国|广东|深圳|南山"

获取行业  GET请求：
https://open.workec.com/v2/config/getVocation

获取地区 GET请求：
https://open.workec.com/v2/config/getAreas

***

~~***repeat ： 设置为 ture , 并且您的企业管理后台设置允许创建重复客户， 那么 ，更新后，允许您的系统, 多个 客户引用相同的手机号码（个人客户）, 多个客户引用相同的企业名称(企业客户) ***~~

### 

 **入参示例**

```json
{
    "crmId":2460694917,
    "name":"小原梨子1111",
    "optUserId":7769329
}
```

### 6. 结果说明

**响应结果**

| 字段 | 类型   | 描述                                                      |
| :--- | :----- | :-------------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息                |



**结果样例**

```json
{
  "msg": "成功",
  "code": 200
}
```
[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***

<br/>
