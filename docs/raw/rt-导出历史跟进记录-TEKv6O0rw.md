# 导出历史跟进记录

> 来源: https://open.workec.com/newdoc/doc/TEKv6O0rw

**

联系记录 - 导出历史跟进记录
1.0.0

**

**注意**

建议使用【客户轨迹】接口替换此接口进行查询(此接口只支持查询2017年以后的数据)

**使用场景**

使用此接口，您可以将客户的跟进记录批量导出。支持您通过部门/员工、时间等维度筛选需要导出的记录。(可导不包含当天的数据，如有需要当天的数据请使用查询客户轨迹接口)

POST
```
https://open.workec.com/v2/trajectory/findHistoryUserTrajectory
```
java-sdk

第一步 引入maven

[更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6)

第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目
```
    /**
     *  0.0.5 新增
     * 	导出历史跟进记录
     * @throws IOException
     */
    @Test
    public void findHistoryUserTrajectory() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        SelectHisFollowRecordRequest recordRequest = new SelectHisFollowRecordRequest();
        recordRequest.setDeptIds("0");
        recordRequest.setUserIds("2222");
        recordRequest.setCrmIds("222222");
        recordRequest.setEndDayOfMonth("30");
        recordRequest.setStartDayOfMonth("1");
        recordRequest.setMonth("6");
        recordRequest.setYear("2020");
        recordRequest.setPageNo(1);
        TrajectoryResp&lt;Page&lt;SelectFollowRecordResponse&gt;&gt; resp =  Trajectory.findHistoryUserTrajectory(recordRequest);
        System.out.println(resp.toString());
    }
```

参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| deptIds可选 | String | 部门ID，希望导出的操作员工所在部门ID，可输入多个值，用分号(;)隔开。(最大值10) |
| userIds可选 | String | 员工ID，希望导出的操作员工ID，可输入多个值，用分号(;)隔开。(最大值50) |
| crmIds可选 | String | 客户ID，被呼叫的客户的ID，可输入多个值，用分号(;)隔开。(最大值200) |
| year | int | 统计时间年，如：2017 取值[2017-当年] |
| month | int | 统计时间月，如：01 取值[01-12] |
| startDayOfMonth | int | 统计时间开始日，如：01 取值[01-31] 不填默认取01 |
| endDayOfMonth | int | 统统计时间结束日，如：01 取值[01-31] 不填默认取至当月最后一天 |
| pageNo可选 | int | 分页请求时当前请求第几页的数据，从1开始(每页50条)。 |

请求样例

```
{
    "deptIds": "0",
    "userIds": "64634;5000130",
    "crmIds": "161543274;161543272;161665181;161549750",
    "year": 2017,
    "month": 5,
    "startDayOfMonth": 1,
    "endDayOfMonth": 31,
    "pageNo": 1
}
```

响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| code | int | 返回码。 200 代表成功，其他表示具体错误信息 |
| msg | String | 响应信息。OK代表成功，其他表示具体错误信息 |
| data | Object | 具体业务信息 |
data
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| pageSize | int | 每页显示多少条记录（固定值50） |
| pageNo | int | 分页请求时当前请求第几页的数据，从1开始 |
| total | int | 查询到的数据总量 |
| maxPageNo | int | 总页数 |
| startRow | int | 开始行 |
| result | Object[] | 具体业务信息，数组 |
result
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| contactTime | String | 联系时间,跟进记录的时间，精确到年月日时分秒 |
| crmId | long | 客户ID,被拨打的客户的ID，即联系人的ID |
| customer | String | 联系人,被拨打的客户的姓名 |
| customerCompany | String | 公司,被拨打的客户所在公司的名称 |
| userId | long | 员工ID,此电话记录的产生员工的ID |
| content | String | 跟进记录,跟进记录的内容 |
| md5 | String | MD5值 |

返回样例

```
{
    "code": 200,    "msg": "OK",    "data": {
        "pageSize": 50,
        "pageNo": 1,
        "total": 2,
        "maxPageNo": 1,
        "startRow": 0,
        "result": [
            {
                "contactTime": "2016-02-19 10:47:11",
                "crmId": 161664042,
                "customer": "大苏打",
                "customerCompany": "",
                "userId": 64634,
                "content": "飒飒",
                "md5": "cebe9fc769cb4ceb07f42d0c9ec2d4f4"
            },
            {
                "contactTime": "2016-02-19 10:47:30",
                "crmId": 160760438,
                "customer": "杨钦理",
                "customerCompany": "斯蒂芬森的",
                "userId": 64634,
                "content": "得瑟得瑟",
                "md5": "cebe9fc769cb4ceb07f42d0c9ec2d4f4"
            }
        ]
    }
}
```
