# 共享客户

> 来源: https://open.workec.com/newdoc/doc/1mQgECUN7Z

客户 - 共享客户

**1.0.0**

-**使用场景**

当您需要把您企业下的客户共享给同事，您可以使用此接口。

POST```
https://open.workec.com/v2/customer/share
```
参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| optUserid | long | 操作人ID。 |
| crmIds | Long[] | 客户ID列表。单次最多输入200个id。 |
| userIds可选 | Long[] | 员工id列表。单次最多可以输入50个id，不同的id之间用分号隔开。 |
| type | int | 1：保持原有共享关系，新增共享同事,2：用新的共享同事覆盖原有共享关系 |

请求样例

```
{
    "type": 1,
    "optUserid": 2056659,
    "userIds": [
        1245,
        4545
    ],
    "crmIds": [
        313715459,
        12345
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
| crmId | long | 客户ID |
| userId | long | 用户ID |
| code | int | 错误码 |
| msg | String | 错误信息 |

返回样例

```
{
    "code": 200,
    "msg": "部分成功",
    "data": [
        {
            "crmId": 3100,
            "code": 40002,
            "msg": "crmId不存在"
        },
        {
            "userId": 6001,
            "code": 40003,
            "msg": "userId不存在"
        },
        {
            "userId": 6002,
            "code": 40004,
            "msg": "userId为客户跟进人"
        },
        {
            "crmId": 3400,
            "code": 40005,
            "msg": "客户存在于公海中"
        }
    ]
}
```
