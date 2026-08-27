## <a id="special_select">订单产品明细查询</a>

### 1. 接口url

   https://open.workec.com/v2/sales/getProductsDetail

###  2. 功能

  **通过 指定的参数， 查询订单下面的产品信息**
  
	
###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	 @Test
    public void queryList() throws IOException {
		// 调试的时候，需要换成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要换成您的secret
		String secret = MyConfig.appSecret;
		String path = "/v2/sales/getProductsDetail";
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret,);
		// 参数
		Map<String,Object> map = new HashMap<>();
		map.put("userId", 1000);
		map.put("saleIds", );
		String resp = HttpUtils.post(JSONObject.toJSONString(map), HttpUtils.buildUrl(path));
		// 处理结果
		System.out.println(resp);
    }

```

### 5. 入参说明


| 字段      | 类型                   | 是否必填 | 描述                  |
| :-------- | :--------------------- | :------- | :-------------------- |
| userId  | string                  | true     | 订单所属的用户id     |
| saleIds      |   Array of Long  | true     | 订单id列表，最多10个 saleid, 最少一个 |


#### 入参示例
```json
{
   "userId" : 1000,
   "saleIds" : [11,4447391]
}
```

### 6. 出参说明 

**响应结果**

| 字段 | 类型     | 描述                                                      |
| :--- | :------- | :-------------------------------------------------------- |
| code | int      | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String   | 响应信息。OK代表成功，其他表示具体错误信息                |
| data | Array or product |  产品详情数组                      |

**data 是一个数组， 每个原始的信息 描述如下**

#### 
| 字段      | 类型             | 描述                  |
| :-------- | :--------------------- | :-------------------- |
| id         |         long      |      暂时没有用的字段，保留御用 | 
| saleId       |          long      |        订单id  |
| specsId          |         long      |       规格id  |
| productSpecsName           |        String      |       产品规格名称  |
| unit         |         String      |      产品单位| 
| productGroupId       |          long      |        产品分组id  |
| productId          |         long      |       产品ID  |
| productName           |        String      |       产品名称  |
| productNum         |         int      |      产品数量|  |
| originalMoney       |          double      |        产品原单价  |
| saleMoney          |         double      |       产品销售单价  |
| saleDiscount           |        int      |       销售折扣保留四位整数 计算折扣除1000  |
| onOff           |        int      |       是否下架 1:下架 , 0:上架，代表可以使用  |
| del           |        int      |       产品是否删除 1:删除  ,  0:还没有被删除，代表可以使用 |
| productMemo           |        String      |       产品备注 |
| customFieldValues           |        Map      |       产品自定义字段 |

#### 出参示例
```json
{
	"code": 200,
	"msg": "成功",
	"data": [{
			"id": 0,
			"saleId": 350882,
			"specsId": 21651,
			"productSpecsName": "3",
			"unit": "管家婆测试",
			"productGroupId": 473,
			"productId": 122281,
			"productName": "管家婆测试",
			"productNum": 1,
			"originalMoney": 123,
			"saleMoney": 123,
			"saleDiscount": 0,
			"onOff": 0,
			"del": 0
		},
		{
			"id": 0,
			"saleId": 350882,
			"specsId": 21789,
			"productSpecsName": "6",
			"unit": "管家婆测试",
			"productGroupId": 473,
			"productId": 122281,
			"productName": "管家婆测试",
			"productNum": 2,
			"originalMoney": 6,
			"saleMoney": 6,
			"saleDiscount": 0,
			"onOff": 0,
			"del": 0,
			"customFieldValues": {
				"4959": "测试字段",
				"4952": "10064",
				"4957": "10071"
			}
		}
	]
}
```







