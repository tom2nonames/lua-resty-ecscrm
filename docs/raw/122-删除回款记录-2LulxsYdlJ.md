# 删除回款记录

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/sales/deletePaymentRecord
- 请求方式      POST





### 2. 输入参数
| 字段 | 类型   | 必填|描述                                        |
| :--- | :----- | :----- | :------------------------------------------ |
| optUserId | long    | 是| 操作人 |
| recordId | long    | 是| 回款记录id |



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
	"recordId": 100000001379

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
