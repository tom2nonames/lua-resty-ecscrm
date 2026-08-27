# 订单回款计划列表

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/sales/getPaymentPlanList
- 请求方式      GET





## 2. 输入参数
| 字段 | 类型   | 必填|描述                                        |
| :--- | :----- | :----- | :------------------------------------------ |
| saleId  | long |  是 |订单Id  |
| optUserId  | long | 是| 操作人Id |
</br>
</br>




## 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |
| data  | List | 实际查询的业务数据，参考下面的json  |

**data字段描述如下**

| 字段 | 类型    | 说明 | 描述                                                         |
| :---- | :------ | :------- | :------- |
| configId      | long   |      | 回款计划配置Id |
| planNum           | Integer   |          | 计划期数数量 |
| guessMoney              | BigDecimal  |      | 计划回款总金额  |
| paymentMoney             | BigDecimal  |          | 实际回款总金额                                  |
| edit            | Integer |          | 是否可编辑 0：否 1：是                                 |
| notice            | Integer |          | 是否提醒 0：否 1：是                                 |
| noticeDay            | Integer |          | 提前提醒时间                            |
| plans          | List  |          | 计划回款期数列表 |

**plans字段描述如下**

| 字段 | 类型    | 说明 | 描述                                                         |
| :---- | :------ | :------- | :------- |
| planId  | Long |回款期数Id|  |
| planName  | String |回款期数名称|  |
| planCode  | String |回款计划编号|  |
| planDate  | Date |计划回款日期|  |
| guessMoney  | BigDecimal |计划回款金额|  |
| paymentMoney  | BigDecimal |实际回款金额|  |
| type  | String |类型 |  |
| memo  | String |备注|  |
| status  | Integer |状态 0:回款中,1:正常回款,2:已逾期|  |
| order  | Integer |排序|  |


## 4. 示例

**输入示例**
      
```json
{
	"saleId": 1083336666,
	"optUserId": 3494311
}

```


**输出示例**

```json

{
    "code": 200,
    "msg": "成功",
    "data": {
        "configId": 250,
        "planNum": 3,
        "guessMoney": 160.00,
        "paymentMoney": 0.00,
        "edit": 1,
        "notice": 1,
        "noticeDay": 0,
        "plans": [
            {
                "planId": 100000000407,
                "planName": "第2期",
                "planCode": "HKJH100000000407",
                "planDate": "2024-10-10T16:00:00.000+00:00",
                "guessMoney": 10.00,
                "paymentMoney": 0.00,
                "type": "正常回款",
                "memo": "11",
                "status": 2,
                "order": 0
            },
            {
                "planId": 100000000406,
                "planName": "第1期",
                "planCode": "HKJH100000000406",
                "planDate": "2024-10-10T16:00:00.000+00:00",
                "guessMoney": 60.00,
                "paymentMoney": 0.00,
                "type": "订金",
                "memo": "33",
                "status": 2,
                "order": 1
            },
            {
                "planId": 100000000415,
                "planName": "第3期",
                "planCode": "HKJH100000000415",
                "planDate": "2024-10-11T16:00:00.000+00:00",
                "guessMoney": 90.00,
                "paymentMoney": 0.00,
                "type": "正常回款aaa",
                "memo": "111",
                "status": 0,
                "order": 3
            }
        ]
    },
    "reqId": "9a2ca17549a88105abe68c5703099981"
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
