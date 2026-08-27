# 创建订单

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/sales/addSales
- 请求方式      POST



### SDK
 提供了配套的开发工具集（SDK），能更方便的调用 API。
 ***
 <br/>

* <a href="https://gitee.com/ec-liudu/openapi/blob/main/javademo/sales/addSales.md" target="_blank"> java sdk 接入 & java 示例代码</a>

### 2. 输入参数
| 字段 | 类型   | 必填|描述                                        |
| :--- | :----- | :----- | :------------------------------------------ |
| optUserId | long    | 是| 操作人 【备注】该操作人默认作为订单建单人【备注】会进行权限校验，仅限客户的跟进人，共享跟进人，以及跟进人的销售经理|
| crmId  | long |  是 |订单挂靠的客户id，通过查询客户接口可以取到crmId  |
| 1 | String  | | 订单主题，必填字段。100个字以内 |
| 3 | int  || 订单状态，默认为2。2：发现机会 |
| 4 | double  || 订单金额,后台设置是否必填. |
| 2101可选 | String  || 自定义字段示例。2101为字段id,后台设置是否必填,通过获取订单自定义字段接口获得自定义字段的id，stype =0即是自定义的字段 |
| 2109可选 | String  || 自定义字段示例。2109为字段id,后台设置是否必填,通过获取订单自定义字段接口获得自定义字段的id，stype =0即是自定义的字段 |
| product| List<Product>  || 产品信息 |

</br>


**Product** * <a href="https://open.workec.com/newdoc/doc/2LK2l1EaDK" target="_blank"> 获取产品源数据 Product</a>

| 字段 | 类型   | 必填|描述                                        |
| :--- | :----- | :----- | :------------------------------------------ |
| productId | long    | 是| 产品id|
| specsId | long    | 是| 规格id|
| saleMoney  | BigDecimal |是 |销售金额  |
| costMoney | BigDecimal  | 是 | 成本价 |
| saleDiscount| int  | 否  | 折扣 |
| productNum | int  | 是  | 数量 |
| productQuantity | bigdecimal  | 否  | 支持小数类型，当传入小数类型时productNum应为0，否则该参数不生效 |
| productMemo | String  | 否  | 产品备注 |
| fields |  Map   |  否    | 自定义字段信息 ，[点击查看自定义字段格式](/newdoc/doc/DZWoV1EkH) |




</br>
**自定义字段传值参考** * <a href="https://open.workec.com/newdoc/doc/1VLid6K74" target="_blank"> 查看订单自定义字段 </a>

| 类型 |  示例|备注                                        |
| :--- |  :----- | :------------------------------------------ |
| 文本类型 |  “2133”:”我是文本”  | 不能超过100个字符 |
| 时间类型 |  “2132”:”2108-02-21 12:12:12” | 时间格式: yyyy-mm-dd hh-mm-ss |
| 下拉类型 |  “自定义字段id”:“下拉选项的id”，例如“2135”:123，下拉选项的值需要填该字段预定义好的参数值,通过获取订单自定义字段接口获得,id=自定义字段的id | type=8 |
| 单选类型 |   “自定义字段id”:“选项的id”，例如“2135”:123,值需要填该字段预定义好的参数值,通过获取订单自定义字段接口获得，id=自定义字段的id | type=9 |
| 复选类型 |   “自定义字段id”:“选项的id#选项的id2”，例如“2135”:”5511#1134”,值需要填该字段预定义好的参数值,通过获取订单自定义字段接口获得，id=自定义字段的id | type=10 |
| 订单的状态字段类型 |   “3”:“状态的id”，例如“3”: 2，值需要填该字段预定义好的参数值,通过获取订单自定义字段接口获得，id=3 | type=11 |
| 货币类型 |  “自定义字段ID”:”数值#币种” 代表自定义字段2131的值为123.12人民币 示例: 。例如：”2131”:”123.12#1”| 1 人民币(CNY) </br> 2 港币(HKD) </br> 3 澳门元(MOP) </br> 4 台币(TWD) </br> 5 日元(JPY) </br> 6 美元(USD) </br> 7 英镑(GBP) </br> 8 欧元(EUR) </br> 9 泰铢(THP) </br> 10 越南盾(VND) </br> 11 韩国元(KRW) </br> 12 新加坡元(SGD) </br> 13 加拿大元(CAD) </br> 14 法国法郎(FRF) </br> 15 澳大利亚元(AUD) </br> 16 俄罗斯卢布(SUR) </br> 17 瑞士法郎(CHF) </br> 18 德国马克(DEM) </br> 19 其他 |










### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |
| data | long  | 创建成功返回订单的ID,后续可以用来查询详情、修改状态 |





### 4. 示例

**给客户3025981239新增一笔订单（包含2个产品）输入示例**
      
```json
{
	"crmId": 3025981239,
	"1": "产品订单包含产品信息", //订单主题
	"3": 2, //订单状态
	"4": 888800.256, //系统订单金额
	"5841": 8638, //单选 type:9
	"5842": 8641, //下拉 type:8
	"5843": "123.51#2", //货币 type:7
	"optUserId": 3446438, //操作人  
	"5844": "2021-07-20 12:40:00", //时间 type:6
	"product": [{
			"costMoney": 5,
			"productId": 570,
			"productNum": 2,
			"saleDiscount": 100,
			"saleMoney": 10,
			"specsId": 31
		},
		{
			"costMoney": 5,
			"productId": 570,
			"productNum": 1,
			"saleDiscount": 50,
			"saleMoney": 10,
			"specsId": 32,
			"fields": {
				"4959": "测试字段",
				"4957": 10071,
				"4952": 10064
			}
		}
	]

}

```


**输出示例**

```json

{
    "code":200,
    "msg":"成功",
    "data":1083335204   //订单id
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
