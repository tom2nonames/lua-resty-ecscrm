## <a id="addCustomer">新增客户(支持批量)</a>

### 1. 接口url

   https://open.workec.com/v2/customer/addCustomer

###  2. 功能

  **该接口可以让您 批量创建客户**

###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	@Test
	public void addCustomer() throws ClientProtocolException, IOException {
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
		AddCustomerVo dto = new AddCustomerVo();
		dto.setOptUserId(7689179L);

		// 新增客户
		List<CustomerDetail> list = new ArrayList<>();
		dto.setList(list);
		// 客户1
		CustomerDetail cd = new CustomerDetail();
		cd.setName("shicy-test-002");
		cd.setMobile("13510472121");
		cd.setFollowUserId(dto.getOptUserId());
		list.add(cd);
		
		// 客户2
		cd = new CustomerDetail();
		cd.setName("shicy-test-003");
		cd.setMobile("13510472121");
		cd.setFollowUserId(dto.getOptUserId());
		list.add(cd);
	
		// 3. 请求服务器 获取数据
		AddCustomerResp res = Customer.addCustomer(dto);
		// 4。 处理结果
		System.out.println(JSONObject.toJSONString(res));

	}

```

### 5. 入参说明


| 字段      | 类型                   | 是否必填 | 描述                  |
| :-------- | :--------------------- | :------- | :-------------------- |
| optUserId | long                  | true     | 操作人, 必传参数      |
| list      | CustomerDetail[] | true     | 要新增的 客户详细数据（不超过50） |
| notify      | boolean | false     | 新增客户成功后，是否发送消息提醒用户,默认发送 |
| repeat          | boolean   | false     | 默认 false , 设置为ture 并且企业管理后台设置允许创建重复客户, 那么 API允许您创建重复客户 |
| supply_detail          | boolean   | false     | 默认 false :当且只有一条重复数据时更新已存在的客户资料  true：重复不修改客户资料</p>注意，只支持未填资料进行补充，不支持存在资料时修改原信息|
| candidateFollowUserIds          | List< Long >   | false     | 候选跟进人，默认空，最多可传200个；若跟进入ID不传，从200个用户ID随机分配|



```json
为了避免过多发送消息提示，造成干扰， 现在对发消息做了如下控制
1.  只有成功入库的客户，才会发送消息提示
2.  每隔一段时间（目前2分钟）会发送一次， 或者 入库成功客户积累到 N个客户（暂定50个）会发送一次
3. 新增客户成功 发送消息的格式 ： 张三 通过API 为您导入 100 条数据 ， 点击进入可以查看详情
```

## [系统字段:中英文名字对照关系（不知道对应关系，可以点击这里）](/newdoc/doc/1jRy6T9uy) 

**CustomerDetail字段描述如下**


| 字段              | 类型   | 是否必填 | 描述                                                         |
| :---------------- | :----- | :------- | :----------------------------------------------------------- |
| followUserId      | long   |      | 跟进人ID，即员工的userId, 填了跟进人则<br/>客户数据在跟进人的对应分组里查看，<br/>不填跟进人请在公共库里查看。</br>[如何获取用户ID](/newdoc/doc/jnfYEiJbU)  |
|createCrmType | int | false, 不填默认是个人客户  | 创建客户类型 0个人客户 1企业客户 |
| groupId           | long   |          | 分组ID，[如何获取分组ID](/newdoc/doc/jnfYEiJbU)                 |
| publicPondId      | long   |          | 业务组公海，[如何业务组ID](/newdoc/doc/jnfYEiJbU)               |
| name              | String | true     | 客户姓名，长度50个字以内                                     |
| call              | String |          | 称呼，长度在50个字以内                                       |
| gender            | int    |          | 客户性别0无/1/男/2女                                         |
| birthday          | String |          | 客户生日，yyyy-mm-dd |
| isBirthdayLunar   | int    |          | 0/1 是否是阴历 默认0 1:阴历                                  |
| birthdayLunarLeap | int    |          | 0/1 是否是阴历润月 默认0                                     |
| title             | String |          | 职位                                                         |
| qq                | String |          | Q号码                                                        |
| mobile            | String |          | 手机号码默认空字符串                                         |
| phone             | String |          | 电话号码 如07558888XXXX-001 默认空字符                       |
| fax               | String |          | 传真号码 如07558888XXXX-001 默认空字符                       |
| mobileCode        | String |          | 手机国家码 如 +86 默认空字符串                               |
| phoneCode         | String |          | 电话国家码 如 +86 默认空字符串                               |
| faxCode           | String |          | 传真国家码 如 +86 默认空字符串                               |
| email             | String |          | 邮箱号码                                                     |
| company           | String |          | 公司                                                         |
| companyUrl        | String |          | 公司网址（最大长度100字符）                                               |
| companyAddress    | String |          | 公司地址         （最大长度80字符）                                            |
| memo              | String |          | 备注 （最大长度500字符）                                                         |
| vocation          | String |          | 行业, 参考下面的格式补充                                          |
| channelId         | int    |           | 来源ID，[如何获取来源ID](/newdoc/doc/jnfYEiJbU)                 |
| prefecture        | String |         |            国家地区级联, 参考下面的格式补充           |
| wechat        | String |         |            客户微信号           |
| stars        | int |         |            客户星级           |
| founddate        | String |         |            企业客户的成立日期, 格式: 2021-01-11 11:11:11           |
| fields            | Map    |          | 自定义字段信息， [点击查看自定义字段格式](/newdoc/doc/2TpgKTWyDi) |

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
https://open.workec.com/v2/config/getNewVocation

获取地区 GET请求：
https://open.workec.com/v2/config/getAreas


***



 **入参示例**

```json
// 简单实例
{
    "list":[
        {
            "followUserId":7689179,
            "mobile":"13510472121",
            "name":"shicy-test-002"
        },
        {
            "followUserId":7689179,
            "mobile":"13510472121",
            "name":"shicy-test-003"
        }
    ],
    "optUserId":7689179
}

// 含有自定义字段 实例
//  假设 fieldId= 814088011 表示职业 (具体需要去查询对应的 获取自定义字段，然后根据中文名称（fieldName），找到 fieldId )
//  假设 fieldId= 814088012 表示爱好
{
    "list":[
        {
            "followUserId":7689179,
            "mobile":"13510472121",
            "name":"shicy-test-002",
            "channelId" : 100,
            "prefecture":"中国|广东|深圳|南山",
            "fields" : {
                "814088011": "经济师",
                "814088012" : "打球"
            }
        },
        {
            "followUserId":7689179,
            "mobile":"13510472121",
            "name":"shicy-test-003",
						 "fields" : {
                "814088011": "工程师",
                "814088012" : "爬山"
            }
        }
    ],
    "optUserId":7689179
}

```

### 6. 结果说明

**响应结果**

| 字段 | 类型            | 描述                                                      |
| :--- | :-------------- | :-------------------------------------------------------- |
| code | int             | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String          | 响应信息。OK代表成功，其他表示具体错误信息                |
| data | AddCustomerItem | 具体业务信息,参考下面说明                                 |

**AddCustomerItem说明**

| 字段          | 类型                           | 描述         |
| :------------ | :----------------------------- | :----------- |
| failureList   | AddCustomerFailureItem[] | 失败列表信息 |
| successIdList | AddCustomerSuccessItem[] | 成功列表信息 |

**AddCustomerFailureItem说明**

| 字段         | 类型   | 描述       |
| :----------- | :----- | :--------- |
| failureCause | String | 失败原因   |
| index        | int    | 失败的序号 |

**AddCustomerSuccessItem**

| 字段  | 类型 | 描述           |
| :---- | :--- | :------------- |
| crmId | long | 成功后的客户id |
| index | int  | 成功的序号     |

**结果样例**

```json
{
  "code": 200,  // 返回码。 200 代表成功，其他表示具体错误信息 
  "msg": "成功", // msg  String  响应信息。OK代表成功，其他表示具体错误信息
  "data": {     // 具体的结果
    "failureList": [ // 失败列表
      {
        "failureCause": "该客户被多人频繁操作，请稍后重试。",
        "index": 1
      }
    ],
    "successIdList": [ // 成功列表
      {
        "crmId": 3490122523,
        "index": 0
      }
    ]
  } 
}


{
    "code":200,
    "data":{
        "failureList":[
            {
                "code":3001,
                "failureCause":"您输入的手机已被多个客户所占用。",
                "index":0
            }
        ],
        "successIdList":[

        ]
    },
    "msg":"成功"
}
```



**单条插入失败样例**

```json


{
    "code":200,
    "data":{
        "failureList":[
            {
                "code":3001,
                "failureCause":"您输入的手机已被多个客户所占用。",
                "index":0
            }
        ],
        "successIdList":[

        ]
    },
    "msg":"成功"
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***

<br/>



