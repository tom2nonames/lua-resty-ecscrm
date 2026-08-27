# 获取员工签到记录

> 来源: https://open.workec.com/newdoc/doc/1Rb4uSYM7

客户 - 获取员工签到记录

**1.0.0**

-**使用场景**

通过员工ID和部门ID等查询条件获取自己企业员工的签到记录。

    翻页错误问题在SDK 0.1.9 版本修复

 SDK0.2.0返回字段新增备注、拜访事件类型

POST
```
https://open.workec.com/v2/customer/getCrmVisitDetails

```

java-sdk

第一步 引入maven

[更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6)

```
@Test
	public void getCrmVisitDetailsTest() throws IOException {
		long corpId = MyConfig.corpID;
		// 调试的时候，需要换成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要换成您的secret
		String secret = MyConfig.appSecret;
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret);
		CrmVisitQueryBean crmVisitQueryBean = new CrmVisitQueryBean();
		crmVisitQueryBean.setUserIds(Collections.singletonList(MyConfig.userId));
		crmVisitQueryBean.setStartDate("2020-01-01");
		crmVisitQueryBean.setEndDate("2020-06-23");
		CustomerResp&lt;List&lt;CrmVisitDetail&gt;&gt; resp = Customer.getCrmVisitDetails(crmVisitQueryBean);
		System.out.println(JSON.toJSONString(resp));
	}
```

参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| userIds | Long[] | 员工ID数组,通过组织架构接口取得员工和部门信息。必填参数。 |
| deptIds可选 | Long[] | 部门ID数组,通过组织架构接口取得员工和部门信息。 |
| startTime | Long | 签到时间，查询开始时间,时间戳 精确到秒 |
| endTime | Long | 签到时间，查询结束时间,时间戳 精确到秒 |
| pageNo可选 | int | 分页参数,默认为1，数据量有分页时必填。 |
| pageSize可选 | int | 每页的数量, 默认50,取值范围：1~50。 |

[点击这里 -> 去请求调试](/newdoc/doc/mAEhpkwkK)

请求样例

```
{
    "userIds": [
        63439,
        63440,
        63441
    ],
    "deptIds": [
        123
    ],
    "startTime": 1723046400,
    "endTime": 1723132800,
    "pageNo":1
}
```

响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| code | int | 返回码。 200 代表成功，其他表示具体错误信息 |
| msg | String | 响应信息。OK代表成功，其他表示具体错误信息 |
| data | Object[] | 具体业务信息 |
data
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| userId | long | 员工ID |
| userName | String | 员工名称 |
| crmId | long | 客户ID |
| crmName | String | 客户名称 |
| companyId | long | 公司ID（客户所关联的公司） |
| companyName | String | 客户公司的名称 |
| time | String | 签到的时间 |
| address | String | 签到的地址 |
| longitude | double | 签到所在地的经度 |
| latitude | double | 签到所在地的纬度 |
| &nbsp;remark | &nbsp;String | &nbsp;备注 |
| &nbsp;visitTagNameList | List&lt;String&gt;&nbsp; | &nbsp;拜访事件类型 |

返回样例

```
{
    "code": 200,
    "msg": "OK",
    "data": [
        {
            "userId": 344080,
            "userName": "测试账号",
            "crmId": 63523,
            "companyId": 0,
            "time": "2018-03-30 14:34:48",
            "address": "广东省深圳市南山区深南大道9068号靠近深南沙河立交",
            "longitude": 113.957323,
            "latitude": 22.540085
        },
        {
            "userId": 344080,
            "userName": "测试账号1",
            "crmId": 13455,
            "companyId": 0,
            "time": "2018-03-30 14:34:31",
            "address": "广东省深圳市南山区深南大道9068号靠近深南沙河立交",
            "longitude": 113.957331,
            "latitude": 22.540086
        }
    ]
}
```
