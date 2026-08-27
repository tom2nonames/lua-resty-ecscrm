# 获取产品自定义字段

## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/sales/getProductFieldMapping
- 请求方式      GET


### 2. 输入参数
无
</br>


### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。200返回成功，其他表示具体错误信息  |
| data  | JSON数组 | 表示返回的自定义字段信息，具体解释如下  |


**<a id="data">data对象信息</a> **

| 参数名称      | 类型                                  | 说明     |
| :------------ | :------------------------------------ | :------- |
| id | int | 字段id |
| name   | String   | 字段名称     |
| type   | int  | 字段类型， 1.文本，6.时间，7.货币，8.下拉，9.单选，10.复选     |
| isnotnull   | int  | 是否必填：0否/1是    |
| status   | int  | 状态:0启用/1禁用    |
| params |Object[]| 如果字段类型是7货币, 8下拉, 9单选, 10复选 则有参数值|
</br>




### 4. 示例

**入参请求示例**
 https://open.workec.com/v2/sale/getProductFieldMapping

**输出示例**

```json
{
	"code": 200,
	"msg": "成功",
	"data": [{
		"groupId": 0,
		"groupName": "默认分组",
		"fields": [{
				"id": 4955,
				"name": "select",
				"stype": 0,
				"type": 8,
				"params": [{
						"id": 10066,
						"value": "1"
					},
					{
						"id": 10067,
						"value": "2"
					}
				],
				"isnotnull": 0,
				"status": 0
			},
			{
				"id": 4959,
				"name": "text",
				"stype": 0,
				"type": 1,
				"params": null,
				"isnotnull": 0,
				"status": 0
			},

			{
				"id": 4957,
				"name": "checkbox",
				"stype": 0,
				"type": 10,
				"params": [{
						"id": 10070,
						"value": "a"
					},
					{
						"id": 10071,
						"value": "b"
					},
					{
						"id": 10072,
						"value": "c"
					}
				],
				"isnotnull": 0,
				"status": 0
			}
		]
	}],
	"reqId": "4f29ff16cb6573d59fc6e46640ffbcab"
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
