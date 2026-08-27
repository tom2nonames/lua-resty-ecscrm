# 获取删除客户

> 来源: https://open.workec.com/newdoc/doc/27lmGgXAvS

客户 - 获取删除的客户

**1.0.0**

-**使用场景**

当您企业员工在EC客户端上删除了某些客户时，可以通过这个接口拿到那些删除的客户。（只记录2017年10月27号之后被删除的客户）

POST```
https://open.workec.com/v2/customer/delcrms
```
参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| startTime可选 | String | 查询删除客户的开始时间,格式yyyy-MM-dd HH:mm:ss |
| endTime可选 | String | 查询删除客户的截止时间,格式yyyy-MM-dd HH:mm:ss, 与startTime最大间隔7天 |
| lastId可选 | String | 根据此参数来进行翻页。上一次请求得到的最后一条记录中的id，初始值可为""。 |

请求样例

```
{
    "startTime": "2017-10-25 00:00:00",
    "endTime": "2017-10-26 00:00:00",
    "lastId": ""
}
```

响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| errCode | int | 返回码。 200 代表成功，其他表示具体错误信息 |
| errMsg | String | 响应信息。OK代表成功，其他表示具体错误信息 |
| data | Object | 具体业务信息 |
data
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| crmId | long | 客户id |
| delTime | String | 该客户被删除的时间，毫秒值 |
| id | String | 唯一ID，翻页查询时使用它作为下一页的起点。 |

返回样例

```
{
    "errCode": 200,
    "errMsg": "OK",
    "data": [
        {
            "crmId": 1234513,
            "delTime": "2017-10-26 18:44:46",
            "id": "59f1bc9e7b10a08110883018"
        },
        {
            "crmId": 123,
            "delTime": "2017-10-26 18:44:49",
            "id": "59f1bca1d40ac4506416ae7a"
        },
        {
            "crmId": 23452345,
            "delTime": "2017-10-26 19:47:34",
            "id": "59f1cb564d255a38fb48f4ec"
        }
    ]
}
```
