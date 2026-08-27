# 录入线索

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/clue/import
- 请求方式      POST





### 2. 输入参数
| 字段 | 类型   | 必填|描述                                        |
| :--- | :----- | :----- | :------------------------------------------ |
| name				 | String			     | 是| 联系人姓名|
| phone				  | String			  |  是   |  联系人手机
| source				| Integer			   | 是|  来源id <a href="https://open.workec.com/newdoc/doc/26gj45QnQ" target="_blank"> 获取来源</a> |
| tagIds				| List<Long>			   | 否|  标签id <a href="https://open.workec.com/newdoc/doc/26g0fHgi4" target="_blank"> 获取标签信息</a> |
| userId				| Integer			   | |  当前操作人id |
| company				| String			   | |  工作单位 |
| industryId							| String			   | |  行业id |
| country		| Integer			   | |  国家 |
| province			| Integer			   | |  省 |
| city			| Integer			   | |  城市 |
| region			| Integer			   | |  地区|
| qq			| String			   | |  qq |
| email			| String			   | |  email |
| wx			| String			   | |  微信 |
| remark			| String			   | |  备注（长度512） |
| job			| String			   | |  职务 |	
| customFields			| 对象数组			   | |  自定义字段 |	

customFields参数说明：
```json
{
	"customFields":[ 
		{
			"fieldId":80327460, // 客户库字段id
			"fieldValue":"123" // 字段值
		}
	]
}
```
fieldId参数说明：</br>
（1）自定义字段ID、配置选项ID，获取接口：https://open.workec.com/v2/clue/getCustomField</br>
（2）级联类型字段，二级、三级、四级选项ID，获取接口：https://open.workec.com/v2/clue/getCustomFieldChildParams</br>

fieldValue参数说明：</br>
（1）下拉、成员等复选类型字段的填写格式：选项ID1,选项ID2,选项ID3</br>
（2）货币类型字段的填写格式：币种ID|金额，例如：人民币10000元，传参格式为：1|10000</br>
（3）下拉文本组合类型字段的填写格式：选项ID|内容，例如：866475|客户希望更多介绍</br>
（4）多级联动类型字段的填写格式：一级选项ID,二级选项ID,三级选项</br>
（5）时间类型的填写格式：yyyy-mm-dd xx:xx，例如：2024-03-24 00:59</br>
</br>

获取行业  GET请求：
https://open.workec.com/v2/config/getNewVocation

获取地区 GET请求：
https://open.workec.com/v2/config/getAreas
				
</br>


### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。200返回成功，其他表示具体错误信息  |


</br>
**响应码类型**

| code | msg   | 
| :--- | :----- | 
| 200 | 请求成功    | 
| 4001  | 不合法的参数 | 
| 450008  | 录入失败，该线索对应的手机号已存在 | 
| 450009  | 非法来源，请选择正确的来源 | 
| 450025  | 地区层级不匹配，请重新录入 | 
| 450015  | 无权限操作该线索数据 | 






### 4. 示例

**导入一条线索**
      
```json
{

	"country": 100000,
	"province": 110000,
	"region": 110101,
	"city": 110100,
	"company": "Test工作单位",
	"email": "",
	"industryId": "c1505",
	"name": "张十二",
	"phone": "13552312626",
	"qq": "355544589",
	"source": 8415,
	"tagIds": [80747963, 80722306]
	"wx": "",
	"remark": "",
	"customFields": [{
			"fieldId": 80327473,
			"fieldValue": "80327473|adfadsfaf"
		},
		{
			"fieldId": 80327472,
			"fieldValue": ","
		}
	]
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
