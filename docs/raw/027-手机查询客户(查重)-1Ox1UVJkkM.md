## <a id="queryList">手机查询客户(判重)</a>

```
 
1. 如果希望把公司的客户全部导出： 只能使用 客户查询 -导出客户 接口 

2. 其他客户信息相关查询： 建议使用  客户查询 - 查询客户列表 接口，这个支持更多的功能 

```


### 1. 接口url

   https://open.workec.com/v2/customer/queryExist

###  2. 功能
```

** 查询手机号码是否存在于客户库中**

** 该接口，主要对应客户端的手机查重接口，不支持企业联系人里面的手机 **

** 如果需要查询的手机，包含企业联系人的手机： 参考 客户列表查询接口的 mobile 参数 **

** 手机包括： 系统手机，自定义字段手机（不包括企业联系人的手机和企业联系人自定义字段的手机）**

 ```	 


###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java

    /**
     * 查询号码是否存在
     * 号码包括： 1. 客户的手机号码： 包括系统的手机 和 自定义字段的手机
     * 作用： 判断手机 是否在客户库中
     *
     * @throws IOException
     */
    @Test
    public void queryExist() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        // 路径
        String path = "/v2/customer/queryExist";
        // 查询参数设置
        JSONObject params = new JSONObject();
       // 查询的手机号码
        params.put("mobile","15163498XXX,13588888XXX,13588888XXX");
        // 包含的字段
        params.put("includes",Arrays.asList("followUserId","name","crmType","mobiles"));

        params.put("maxNumsPreMobile",1);
        JSONObject res = GeneralDemo.post(path, params.toJSONString());
        // 4。 处理结果
        System.out.println(res.toJSONString());

    }
		

```

### 5. 入参说明

| 参数名称 | 说明  | 是否必须 | 类型   |
| :------- | :---- | :------- | :----- |
| mobile   | 手机号码，多个号码英文逗号分开，最多50个，系统手机号码或者自定义手机号码 | true     | string |
| maxNumsPreMobile   | 每个号码, 最多返回多少个 CustomerInfoItem 明细数据， 默认是： 1  | false     | int |
| includes   | 需要返回的字段（具体参考下面描述） | false     | string 数组 |

```

1. maxNumsPreMobile ：每个号码, 最多返回多少个 CustomerInfoItem 明细数据， 默认是： 1 

场景1： 不关心明细数据信息 , 只关心是否重复，有多少个客户重复， 建议设置  maxNumsPreMobile = 0

场景2： 如果1手机号码，存在若干个客户 （但是不会太多）， 可以按照您的需求设置  maxNumsPreMobile ，建议 小于100

场景3： 1手机号码，存在较多的客户， 可能超过 500 个， 我现在都需要查询明细数据， 
     这种情况下， 建议设置为  maxNumsPreMobile = 0， 不返回明细数据 ， 明细数据，通过另外的 客户列表接口单独查询 

 
2. includes 来自于下面 CustomerInfoItem 描述的字段， 用来控制我要关心的明细数据 

场景1： 我只关注 crmid 和 号码的重复情况， 那么 includes 无需指定， 默认总会返回 crmid, fieldId 这两个字段的明细数据

场景2： 除了  crmId,fieldId ， 我可能还需关注其他字段， 比如: name, step，qq 等， 那么，
  设置 includes = ["name","step","qq"] , 更多支持字段，参考下面 的 CustomerInfoItem 字段


```






### 6. 结果说明

**响应结果**

| 字段 | 类型     | 描述     |
| :--- | :------- | :-------------------------------------------------------- |
| code | int      | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String   | 响应信息。OK代表成功，其他表示具体错误信息 |
| data |  array of MobileResult  | 每个号码对应的返回信息，一个数组  |

**MobileResult字段描述如下**

| 字段 | 类型     | 描述     |
| :--- | :------- | :-------------------------------------------------------- |
| num | int      | 在客户库中，有几个客户使用了该号码 |
| mobile  | String   | 对应查询时的手机号码 |
| list |  array of CustomerInfoItem  | 该号码对应的客户详情，一个数组，包括crmid等信息  |

***1. 一次查询，最多返回 500 个客户详情，如果客户详情超过 500个客户， 每个手机，最大返回 10个客户详情  ***

***2.  如果您的号码重复度比较高，缩小 mobile包含的手机数  ***

**CustomerInfoItem字段描述如下**

| 字段 | 类型    | 说明 | 描述                         |
| :---- | :------ | :------- | :------- |
| crmId      | String  |          |    客户Id ， 无需在 includes 指定，总是返回该字段      |
| fieldId     | int        |          |    自定义字段id ， 无需在 includes 指定，总是返回该字段   |
| followUserId      | long   |      | 跟进人ID，即员工的userId, 填了跟进人则<br/>客户数据在跟进人的对应分组里查看，<br/>步填跟进人请在公共库里查看。 |
| groupId           | long   |          | 分组ID，[如何获取分组ID](/newdoc/doc/jnfYEiJbU)） |
| name              | String  |      | 客户姓名，长度50个字以内                                     |
| call              | String  |          | 称呼，长度在50个字以内                                       |
| gender            | String |          | 客户性别 0:无(未知)   ,  1: 男  ,  2 : 女                                 |
| title             | String  |          | 职位                                                         |
| qq                | String  |          | Q号码                                                        |
| phone             | String  |          | 电话号码 如07558888XXXX-001 默认空字符                       |
| fax               | String  |          | 传真号码 如07558888XXXX-001 默认空字符                       |
| email             | String  |          | 邮箱号码                                                     |
| company           | String  |          | 公司                                                         |
| companyUrl        | String  |          | 公司网址                                                     |
| companyAddress    | String  |          | 公司地址                                                     |
| memo              | String  |          | 备注                                                         |
| vocation          | String |          | 行业, 参考下面的格式补充                                          |
| channel         | int    |           | 来源ID，[如何获取来源ID](/newdoc/doc/jnfYEiJbU)                 |
| prefecture        | String |         |            国家地区级联, 参考下面的格式补充           |
| fieldInfos            | Map    |          | 自定义字段信息， [点击查看自定义字段格式](/newdoc/doc/1jRy6T9uy) |
| modifyTime              | String |          | 动态时间                                                        |
| contactTime              | String |          | 联系时间                                                         |
| createTime              | String |          | 创建时间                                                      |
| lastFollowUserId              | long |          | 最后跟进人id                                                         |
| step              | int |          | 客户阶段 id，也叫关系进展 id                                                         |
| createUserId              | long |          |  客户创始人id |
| wechat        | String |          |            客户微信号           |
| wechats        | String |          |            客户的所有微信号 列表           |
| emails        | String |          |            客户的所有邮箱 列表           |
| mobiles        | String |          |            客户的所有手机号码 列表     |
| storageTime        | String |          |            最新入库时间，例如:2020-10-14 11:11:12           |
| publicPondId        | long |          |            业务组公海id，仅当  followUserId=0 才有意义          |
| apiAdd        | boolean |          |            是否是API导入的（2019-05-15之后导入的）           |
| crmType        | int |          |           客户类型，  1: 企业客户， 0： 个人客户          |
| shareUserId        | Arrary of Long（数字类型） |          |      客户共享人列表(这里不含当前跟进人)          |
| lastContactTime        | ApiLastContactTime |           |            最近一次的联系时间           |

**ApiLastContactTime**

| 字段 | 类型    | 说明 | 描述                                                         |
| :---- | :------ | :------- | :------- |
| time        | String |          |            联系时间，例如:2020-10-14 11:11:12     |
| type        | int |          |            联系方式     |

 
 ```java
 ApiLastContactTime 的各自联系类型（type）如下：
1: QQ联系
2:拨打电话
3:发送邮件
4:发送短信
5:添加跟进记录
6:拜访客户
7:EC联系
11:微信联系
15:名片会话
16:网站客服

 ```
 
		
#### 格式补充：
***
vocation :  行业， 格式: 一级行业|二级行业 
例如: 
vocation = "互联网|通讯技术"

<br/>
prefecture ：格式:国家|省州|市名|区县
例如: 
prefecture = "中国|广东|深圳|南山"
***



**请求样例, 结果样例**

```json

// 1. 请求入参
{
  "mobile": "1351047xxxx,1351047yyyy",
  "includes": [
    "followUserId",
    "name"
  ]
}


// 2. 返回结果
{
  "code": 200,
  "msg": "成功",
  "data": [
    {
      "num": 0,
      "mobile": "1351047xxxx",
      "list": [
        
      ]
    },
    {
      "num": 1,
      "mobile": "1351047yyyy",
      "list": [
        {
          "crmId": 12454545451,
          "fieldId": 9,
          "followUserId": 121311,
          "name": "李四"
        }
      ]
    }
  ]
}
	
```
[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***

<br/>
