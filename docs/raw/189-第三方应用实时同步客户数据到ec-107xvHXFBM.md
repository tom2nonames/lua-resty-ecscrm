## <a id="datapush">第三方引用实时同步客户数据到ec</a>

## 1. 功能
支持 百度等第三方 线索平台 ，实时同步数据到ec (成功的前提是： 当线索更变的时候， 他们会给我们推送才行)



## 2. 如何接入

1. 进入【企业管理】-【应用互联】页面，点击"API开放接口"，添加第三方Token
2. 使用 X-Ec-Third-Token 作为认证口令， 同步数据到 ec
3. 配置要同步的字段，
4. 同步，测试
5. 如果需要修改，重置 X-Ec-Third-Token, 可以在【第三方Token】页面自行操作



## 3. 数据同步接口配置
### url :   https://open.workec.com/v2/push/customer

### 支持方法 :  post

###  请求头

| 字段     |  说明                               |
| :----------- | :------------------------- |
| Content-Type     | application/json  |  
| X-Ec-Cid |  您的企业id        |               
| X-Ec-Third-Token  |  认证的口令       |  
| \_\_data\_from\_\_\_ |同步来源字段 ，默认填 2|


*** X-Ec-Third-Token ： 该认证口令，拥有少数接口权限***

***1. 该口令， 只能调用 上述接口， 像EC 推送数据***

*** 2.  为了安全起见， 使用该口令去查询EC数据的时候，会自动拦截，不允许查询用户数据 ***

### body
***目前仅仅支持如下字段***

| 字段      | 类型                   | 是否必填 | 描述                  |
| :-------- | :--------------------- | :------- | :-------------------- |
| optUserId | long                  | true     | 操作人, 必传参数      |
| followUserId      | long   |      | 跟进人ID，即员工的userId, 填了跟进人则<br/>客户数据在跟进人的对应分组里查看，<br/>不填跟进人请在公共库里查看。 |
| name              | String | true     | 客户姓名，长度50个字以内                                     |
| gender            | int    |          | 客户性别0无/1/男/2女                                         |
| title             | String |          | 职位                                                         |
| qq                | String |          | Q号码                                                        |
| mobile            | String |          | 手机号码默认空字符串                                         |
| phone             | String |          | 电话号码 如07558888XXXX-001 默认空字符                       |
| fax               | String |          | 传真号码 如07558888XXXX-001 默认空字符                       |
| email             | String |          | 邮箱号码                                                     |
| company           | String |          | 公司                                                         |
| companyUrl        | String |          | 公司网址（最大长度80字符）                                               |
| companyAddress    | String |          | 公司地址                                                     |
| memo              | String |          | 备注                                                         |
| channel         | String    |           | 来源名称    例：百度营销广告            |
| wechat        | String |         |            客户微信号           |
| fields\_\_\_${fieldId}        | String |         |            自定义字段id           |

```
说明 
1. fields___${fieldId}  ： 自定义拓展字段
 如果您发现 上述同步的字段， 没有支持您的业务字段，您可以通过配置 自定义字段， 然后通过自定义字段， 同步到ec
 
 举个例子1 ： 
 
   飞鱼crm系统 有个字段:  交易地点    , 但是 ec 没有， 
	 
	 您可以在 EC 定义一个自定义字段： 交易地点， 然后通过 接口文档获取到该字段的id 未： 1212124540
	 
	 获取自定义字段id 的接口参考:  https://open.workec.com/newdoc/doc/26fdLfhUC
	 
	 那么您就可以在 body 里面这样使用
	 
	 {
	   // 这里还有其他字段没有描述
		 // 交易地点字段
	   "fields___1212124540" : "在深圳交易"
	 }
 
 

```


### 一个post 例子
```json

curl "https://open.workec.com/v2/push/customer" -X POST 
-H "Content-Type:application/json" 
-H "X-Ec-Cid:21299"
-H "X-Ec-Third-Token:3BF1E1A54C36F75D73748F8A05C93CF6"
-H "__data_from___:1"
-d '
{
    "followUserId":3456477,
    "optUserId":3456477,
    "name" : "姓名1",
    "gender" : 1,
    "title" : "高级工程师1",
    "qq" : "84751210001",
    "phone" : "07558865001",
    "fax" : "07558861001",
    "email" : "894770001@qq.com",
    "company" : "六度人和-测试1",
    "companyUrl" : "https://wiki.workec.com",
    "companyAddress":"深圳市南山去",
    "memo":"努力努力1",
    "wechat":"shicyi110",
    "mobile":"13510472126"
    "fields___80298116":"shichangyi110"
}
'

```



