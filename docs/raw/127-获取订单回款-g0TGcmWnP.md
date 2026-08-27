# 获取订单回款

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/sales/getPaymentRecord
- 请求方式      POST





### 2. 输入参数
| 字段 | 类型   | 必填|描述                                        |
| :--- | :----- | :----- | :------------------------------------------ |
| userId  | long | 是| 操作人 |
| saleId  | long |  是 |订单Id  |


</br>




</br>







### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |
| data | List | 实际查询的业务数据，参考下面的json                        |

**data字段描述如下**

| 字段 | 类型    | 说明 | 描述                                                         |
| :---- | :------ | :------- | :------- |
| id      | long   |      | 回款记录ID |
| recordCode           | String   |          | 回款编号 |
| paymentDate              | Date  |      | 回款时间  |
| saleId             | long  |          | 订单Id                                  |
| crmId            | long |          | 客户Id                                 |
| planId          | long  |          | 回款期数id-回款计划编号 |
| money   | BigDecimal     |          | 回款金额                                  |
| planName             | String  |          | 回款期数                                                         |
| type                | String  |          | 回款方式                                                        |
| receivePayPerson            | String  |          |收款人                                        |
| memo             | String  |          | 备注                       |
| status               | Integer  |          | 回款状态:0正常，1，2审核中，3已失效                      |





### 4. 示例


      
```json
{
  "userId": 3446438,
  "saleId": 1083335989
}

```


**输出示例**

```json

{
    "code": 200,
    "msg": "成功",
    "data": [
        {
            "id": 100000001344,
            "recordCode": "HK100000001344",
            "paymentDate": "2023-08-08T16:00:00.000+00:00",
            "saleId": 1083335989,
            "crmId": 3028382770,
            "planId": null,
            "money": 1.12,
            "planName": "第1期",
            "type": "",
            "receivePayPerson": "",
            "memo": "restfulToolkitX",
            "status": 0
        },
        {
            "id": 100000001347,
            "recordCode": "HK100000001347",
            "paymentDate": "2023-08-08T16:00:00.000+00:00",
            "saleId": 1083335989,
            "crmId": 3028382770,
            "planId": null,
            "money": 2.12,
            "planName": "第1期",
            "type": "支付宝支付",
            "receivePayPerson": "3446438测试",
            "memo": "restfulToolkitX",
            "status": 0
        }
    ]
}


```
<br/>

<br/>
<br/>

<br/>

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

<br/>

<br/>

<br/>
