## <a id="queryList">导出客户</a>

```

1. 判断一个号码是否存在于客户库 ： 建议使用 客户查询 - 手机查询客户信息 接口，这个比较快 

2. 如果希望把公司的客户全部导出： 只能使用 客户查询 -导出客户 接口 

3. 其他客户信息相关查询： 建议使用  客户查询 - 查询客户列表 接口，这个支持更多的功能 

```



### 1. 接口url

   https://open.workec.com/v2/customer/queryCustomer

###  2. 功能

   **支持通过条件筛选分页导出所有客户，建议根据crmId正序及条件筛选获取所有客户**
	 
   **丰富的过滤条件,不限页数**
	 


###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
  @Test
    public void queryCustomer() throws IOException {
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
        CustomerQueryRequest dto = new CustomerQueryRequest();
        // ....
        //在这您还可以填写非必须的筛选条件，可以参考分页查询客户列表接口
        dto.setPageSize(1000);  //默认200，支持1-1000
        SortBaseVO crmIdSort = new SortBaseVO();    //必填
        crmIdSort.setSortType("asc");
        crmIdSort.setSortField("crmId");            //必须要有crmId排序，支持多种排序
        dto.setOrderBy(Arrays.asList(crmIdSort));
        CustomerQueryResponse customerQueryResponse = new CustomerQueryResponse();
        dto.setSort(new Object[]{0});               //必须带排序参数，每次查询成功有数据后有返回
        customerQueryResponse  = Customer.queryCustomer(dto);

    }

```

### 5. 入参说明

| 参数名称 | 说明  | 是否必须 | 类型   |
| :------- | :---- | :------- | :----- |
| mobile   | 手机号码 | false     | string |
| email   | 邮箱 | false     | string |
| step   | 客户阶段（最大不超过20） | false     | int 数组 |
| labelIds   | 标签IDs（最大不超过20），[如何获取标签ID](/newdoc/doc/jnfYEiJbU) | false     |  int 数组 |
| followUserId   | 跟进人ID（最大不超过200）  | false     | long 数组 |
| publicPondId   | 业务组ID （最大不超过20），[如何获取业务组ID](/newdoc/doc/jnfYEiJbU) | false     | long 数组 |
| modifyTime   | 动态时间 | false     | TimeRangeBaseVO |
| contactTime   | 联系时间 | false     | TimeRangeBaseVO |
| createTime   | 创建时间 | false     | TimeRangeBaseVO |
| crmIds   | 客户id列表 （最大不超过200）| false     | long 数组 |
| gender   |  客户性别 0:无(未知)   ,  1: 男  ,  2 : 女      | false     | int |
| fax   | 传真 | false     | string |
| msn   | msn | false     | string |
| qq   | qq | false     | string |
| lastContactTime   | 最后联系时间 | false     | QueryListContactTimeVo |
| phone   | 座机 | false     | string |
| name   | 姓名 | false     | string |
| memo   | 备注 | false     | string |
| company   | 公司名称 | false     | string |
| emailNums   | 邮箱个数过滤 | false     | int |
| mobileNums   | 手机个数过滤 | false     | int |
| channel   | 客户来源id列表（最大不超过50） | false     | long 数组 |
| shared   |  true: 只查询共享客户, false或者不填: 查询不受限 | false     | boolean |
| apiAdd   |   true: 只查API 新增的客户（2019-05-15 之后通过API新增的） , false 或者不填：查询不受限 | false     | bool |
| crmType   | 客户类型, 1: 企业客户， 0： 个人客户 , 不填写，则不限制类型  | false     | int |
| shareUserId   | 查询 共享给 shareUserId 的客户 | false     | long 数组 |
| createUserIdList      | 创建人id (sdk需要升级0.1.8) |  false    |  long 数组|
| pageSize   | 分页大小(不能超过1000) | false     | int |
| pageNo   | 当前页码(默认1,表示当前是第一页) | false     | int |
| includes   | 需要返回的字段（字段来源后面的返回字段） | false     | string 数组 |
| orderBy   | 排序，sortField必须带有crmId排序 |** true**    | SortBaseVO数组 |
| sort   | last sortField value 数组 | ** true**    | *** 说明见下 *** 分页参数， 查询下一页的时候， 需要把上一页的返回的 sort 带上 |
*** 该接口只能向后翻页 ***
</br>
*** 首次查询时  sort确定一个初始值，若筛选到数据存在查询结果会将sort数组返回 ***
</br>
若想根据crmId asc排序 ： "sort":[0]
</br>
若想根据crmId asc 并且 createTime desc 排序 ： "sort":[0,"2021-09-08 11:20:00"]
</br>
</br>
*** 翻页时 将上一页查询结果返回的sort替换原来的sort字段实现翻页***





**SortBaseVO字段描述如下**

| 参数名称 | 说明  | 是否必须 | 类型   |
| :------- | :---- | :------- | :----- |
| sortField   | 枚举 | 是     |modifyTime, contactTime,createTime, crmId,followUserId,channel|
| sortType   | 枚举 | 是     | asc,desc |


 

**入参示例**

```json
{
  "channel": [ // 查询 客户来源Id 属于 当前列表id
    10,
    20,
    30
  ],
  "company": "六度人和", 
  "contactTime": {
    "endTime": "2020-10-20 10:00:00",
    "startTime": "2020-10-15 10:00:00"
  },
  "createTime": {
    "endTime": "2020-10-20 10:00:00",
    "startTime": "2020-10-15 10:00:00"
  },
  "crmIds": [   // 查询 客户Id 属于 当前列表id
    110022232,
    110022235
  ],
  "email": "shicy@qq.com",
  "emailNums": 1,
  "fax": "0755-45454144",
  "followUserId": [   // 查询 客户跟进人Id 属于 当前列表id
    10,
    20,
    30
  ],
  "gender": 1,
  "includes": [
    "name",
    "mobile",
    "crmId"
  ],
  "labelIds": [   // 查询 客户标签Id 属于 当前列表id
    10,
    20,
    30
  ],
  "lastContactTime": {   // 查询 客户最后联系时间介于[endTime,startTime]  且 联系类型 属于 types 列表id
    "time": {
      "endTime": "2020-10-20 10:00:00",
      "startTime": "2020-10-15 10:00:00"
    },
    "types": [  
      1,
      2,
      3,
      4,
      5
    ]
  },
  "memo": "优秀的备注",
  "mobile": "13522222222",
  "mobileNums": 0,
  "modifyTime": { 
    "endTime": "2020-10-20 10:00:00",
    "startTime": "2020-10-15 10:00:00"
  },
  "msn": "asd121212",
  "name": "小王",
  "pageNo": 2,
  "pageSize": 50,
  "publicPondId": [   // 查询 公海ID 属于 当前列表id ， 如果这个参数非空， 那么 followUserId 无效， 只查询公海数据
    10,
    20,
    30
  ],
  "qq": "84756514111",
  "step": [   // 查询 阶段Id 属于 当前列表id
    1,
    2,
    3
  ],
    "orderBy":[
    	{
    		"sortField":"crmId",
    		"sortType":"asc"
    		}
    ],
    "sort":[
        110119872               // last sortField value
    ]

}

```

### 6. 结果说明

**响应结果**

| 字段 | 类型     | 描述                                                      |
| :--- | :------- | :-------------------------------------------------------- |
| code | int      | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String   | 响应信息。OK代表成功，其他表示具体错误信息                |
| data | Map | 实际查询的业务数据，参考下面的json                        |


**data字段描述如下**

| 字段 | 类型     | 描述                                        |
| :-------| :------- | :---- |
| list | CustomerInfoItem[]     | 客户列表 |
| page | QueryListPageItem      | 分页信息 |
| sort   |数组 | last sortField value  数组 |


**QueryListPageItem字段描述如下**

| 字段 | 类型     | 描述 |
| :--- | :------- | :---- |
| pageSize | int     | 分页大小，默认200,范围1-1000 |
| pageNo | int      | 当前处于第几页，从第一页开始算起 |
| total | long      | 总客户数量 |
| maxPageNo | int      | 总共的页数 |

**CustomerInfoItem字段描述如下**

| 字段 | 类型    | 说明 | 描述                                                         |
| :---- | :------ | :------- | :------- |
| followUserId      | long   |      | 跟进人ID，即员工的userId, 填了跟进人则<br/>客户数据在跟进人的对应分组里查看，<br/>步填跟进人请在公共库里查看。 |
| groupId           | long   |          | 分组ID，[如何获取分组ID](/newdoc/doc/jnfYEiJbU)） |
| name              | String  |      | 客户姓名，长度50个字以内                                     |
| call              | String  |          | 称呼，长度在50个字以内                                       |
| gender            | String |          | 客户性别 0:无(未知)   ,  1: 男  ,  2 : 女                                 |
| birthday          | String  |          | 客户生日，公历格式yyyy-mm-dd农历格式，<br/>您需要为生日添加“农历”类型标识。<br/>如农历yyyy年mm月dd日农历yyyy-mm-dd如v遇到闰月<br/>，您需要在月份前加“闰”字，如：农历 2017-闰06-07 |
| isLunarBirthday   | int     |          | 0/1 是否是阴历 默认0 1:阴历                                  |
| title             | String  |          | 职位                                                         |
| qq                | String  |          | Q号码                                                        |
| mobile            | String  |          | 手机号码默认空字符串                                         |
| phone             | String  |          | 电话号码 如07558888XXXX-001 默认空字符                       |
| fax               | String  |          | 传真号码 如07558888XXXX-001 默认空字符                       |
| email             | String  |          | 邮箱号码                                                     |
| company           | String  |          | 公司                                                         |
| companyUrl        | String  |          | 公司网址                                                     |
| companyAddress    | String  |          | 公司地址                                                     |
| memo              | String  |          | 备注                                                         |
| vocation          | String |          | 行业, 参考下面的格式补充                                          |
| channel         | String    |           | 来源             |
| prefecture        | String |         |            国家地区级联, 参考下面的格式补充           |
| fieldInfos            | Map    |          | 自定义字段信息， [点击查看自定义字段格式](/newdoc/doc/1jRy6T9uy) |
| crmId              | String |          | 客户Id                                                      |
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
| stars        | int |           |            客户星级           |
| firstUserId        | int |           |           首个联系人           |
| aiFieldInfo        | Map |           |           客户 AI字段信息        |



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
vocation :  行业， 格式: 一级行业 二级行业 
例如: 
vocation = "互联网 通讯技术"

<br/>
prefecture ：格式:国家/省州/市名/区县
例如: 
prefecture = "中国/广东/深圳/南山"
***



**结果样例**

```json
{
    "code":200,
    "data":{
        "list":[
            {
                "birthday":"",
                "call":"",
                "channel":"",
                "company":"深圳六度人和科技有限公司",
                "companyAddress":"",
                "companyUrl":"",
                "contactTime":"2018-04-17 18:03:24",
                "createTime":"2013-11-07 10:12:56",
                "createUserId":58842,
                "crmId":110119872,
                "email":"",
                "fax":"",
                "followUserId":64634,
                "gender":"未知",
                "groupId":0,
                "isLunarBirthday":0,
                "lastFollowUserId":64634,
                "memo":"''",
                "mobile":"+86 1888888888",
                "mobiles":[
                    "1888888888"
                ],
                "modifyTime":"2018-04-17 18:03:22",
                "name":"张三",
                "phone":"+86 3905129",
                "prefecture":"",
                "qq":"",
                "step":0,
                "title":"",
                "vocation":""
            }
        ],
        "page":{
            "maxPageNo":2497,
            "pageNo":1,
            "pageSize":1,
            "total":2497
        },
        "sort":[
            110119872
        ]
    },
    "msg":"成功"
}
```
[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

***

<br/>
