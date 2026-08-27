# 批量添加跟进记录

> 来源: https://open.workec.com/newdoc/doc/TEKMFExzK

联系记录 - 批量添加跟进记录

**1.0.0**

**使用场景**

使用此接口，您可以给EC中指定的客户添加一条跟进记录，跟进记录内容由跟进时间、详细内容等构成。

POST
```
https://open.workec.com/v2/trajectory/saveUserTrajectory
```
java-sdk

第一步 引入maven

[更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6)

第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目
```
    /**
     * 0.0.5 新增
     * 	批量添加跟进记录
     */
    @Test
    public void saveUserTrajectory() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        FollowRecordRequest followRecordRequest = new FollowRecordRequest();
        List&lt;FollowRecordBean&gt; list = new ArrayList&lt;&gt;();
        FollowRecordBean followRecordBean = new FollowRecordBean();
        followRecordBean.setContactTime("2020-06-08 16:55:00");
        followRecordBean.setContent("api test33");
        followRecordBean.setUserId(String.valueOf(22222));
        followRecordBean.setCrmId(222222L);
        followRecordBean.setId("222222");
        list.add(followRecordBean);
        followRecordRequest.setList(list);
        TrajectoryResp&lt;List&lt;AddFollowRecordDto&gt;&gt; resp =  Trajectory.saveUserTrajectory(followRecordRequest);
        System.out.println(resp.toString());
    }
```

参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| list | Object[] | 跟进记录列表,数组（不超过200） |
list
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| id | String | 用户自定义主键，用来唯一标识一条记录，插入完成后在返回结果一同返回 |
| crmId | long | 客户ID |
| contactTime可选 | String | 联系时间, 默认为当前系统时间（日期需为距今两个月以内） |
| userId | String | 操作人ID |
| content | String | 跟进记录, 字长为1000 |

请求样例

```
{
    "list": [
        {
            "id": "123456abc",
            "crmId": 160760438,
            "userId": 64634,
            "contactTime": "2016-03-08 16:45:00",
            "content": "test"
        },
        {
            "id": "123457abc",
            "crmId": 160760438,
            "userId": 64634,
            "contactTime": "2016-03-05 16:45:00",
            "content": "test"
        }
    ]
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
| pageSize | int | 每页的数据大小 |
| pageNo | int | 当前查询页 |
| total | int | 查询到的数据总量 |
| maxPageNo | int | 总页数 |
| startRow | int | 开始行 |
| result | Object[] | 具体业务信息 |
result
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| id | String | 跟进记录ID |
| trajectoryId | &nbsp;long | &nbsp;轨迹id |
| msg | String | 请求结果描述信息 |
| code | int | 请求结果返回码 |

返回样例

```
{
    "code": 200,    "msg": "OK",    "data": {
        {
            "id": "123456abc",&nbsp;&nbsp;&nbsp;&nbsp;        "trajectoryId": 1478955245,
            "errMsg": "OK",
            "errCode": 200
        },
        {
            "id": "123457abc",  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;"trajectoryId": 1478955245,            "errMsg": "OK",
            "errCode": 200
        }
    }
}
```
