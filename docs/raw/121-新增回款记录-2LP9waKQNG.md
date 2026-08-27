# 新增回款记录

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/sales/addPaymentRecord
- 请求方式      POST





### 2. 输入参数
| 字段 | 类型   | 必填|描述                                        |
| :--- | :----- | :----- | :------------------------------------------ |
| optUserId | long    | 是| 操作人 |
| saleId  | long |  是 |订单Id  |
| planName | String  | 是| 回款期数名 |
| money | BigDecimal  |是| 回款金额 |
| paymentDate | Date  |是| 回款日期, 格式 YMD |
| type | String  || 回款方式段 |
| memo | String  || 备注 |


</br>




</br>







### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |






### 4. 示例


      
```json
{
  "optUserId": 3446438,
  "saleId": 1083335989,
  "planName": "第1期",
  "paymentDate": "2023-08-09T12:00:00Z",
  "type": "支付宝支付",
  "memo": "restfulToolkitX",
  "money":2.12
}

```


**输出示例**

```json

{
    "code":200,
    "msg":"成功"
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
