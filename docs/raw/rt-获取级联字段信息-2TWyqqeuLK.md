# 获取级联字段信息

> 来源: https://open.workec.com/newdoc/doc/2TWyqqeuLK

客户 - 获取级联字段信息

**
**

**使用场景**

获取级联字段信息。

POST
```
https://open.workec.com/v2/customer/getCasCadeFieldMapping

```

java-sdk

第一步 引入maven

[更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6)
```
@Test
	public void getCasCadeFieldMappingTest() throws IOException {
		long corpId = MyConfig.corpID;
		// 调试的时候，需要换成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要换成您的secret
		String secret = MyConfig.appSecret;
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret);

		CasCadeFieldVO casCadeFieldVO = new CasCadeFieldVO();
		casCadeFieldVO.setFieldIds(Collections.singletonList(81393440));
		CustomerResp&lt;CrmFieldParamListDTO&gt; resp = Customer.getCasCadeFieldMapping(casCadeFieldVO);
		System.out.println(JSON.toJSONString(resp));
	}
```

参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| fieldIds | int[] | 级联字段ID；通过企业管理后台查看，或通过【获取自定义字段信息】接口获取（fieldType=0，为级联字段） |
| lastId | int | 根据每页返回的最后一条数据的paramId进行翻页首次查询可不传该值。 |

响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| code | int | 返回码。 200 代表成功，其他表示具体错误信息 |
| msg | String | 响应信息。OK代表成功，其他表示具体错误信息 |
| data | Object[] | 具体业务信息 |
data
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| nextPageDTO | Object | 下一页对象 |
| fieldParams | Object[] | 自定义字段选项集合 |
nextPageDTO
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| pageSize | int | 每页大小 |
| hasNextPage | int | 下页判断 1=有下一页；0=没有下一页 |
| nextLastId | int | 翻页Id 用于翻页的lastId值 |
fieldParams
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| fieldId | int | 级联字段ID |
| paramId | int | 字段的选项ID |
| parentParamId | int | 字段的父级选项ID |
| paramName | String | 字段的选项名称 |
| sort | int | 字段排序 |

**[点击这里 -> 去请求调试](/newdoc/doc/mAEhpkwkK)
****请求样例**

```
{
  "fieldIds":[001,002],
  "lastId":10001
}
```
返回样例

```
{
    "code": 200,
    "msg": "OK",
    "data": {
        "nextPageDTO": {
            "pageSize": 500,
            "hasNextPage": 0,
            "nextLastId": 0
        },
        "fieldParams": [
            {
                "fieldId": 80214393,
                "paramId": 370040,
                "parentParamId": 0,
                "paramName": "父1",
                "sort": 1
            },
            {
                "fieldId": 80214393,
                "paramId": 370041,
                "parentParamId": 370040,
                "paramName": "子1",
                "sort": 1
            },
            {
                "fieldId": 80214393,
                "paramId": 370042,
                "parentParamId": 370041,
                "paramName": "孙1",
                "sort": 1
            },
            {
                "fieldId": 80214393,
                "paramId": 370043,
                "parentParamId": 370042,
                "paramName": "曾孙1",
                "sort": 1
            },
            {
                "fieldId": 80214393,
                "paramId": 704629,
                "parentParamId": 370042,
                "paramName": "曾孙2",
                "sort": 2
            },
            {
                "fieldId": 80214393,
                "paramId": 705248,
                "parentParamId": 370042,
                "paramName": "曾孙3",
                "sort": 3
            },
            {
                "fieldId": 80214393,
                "paramId": 705249,
                "parentParamId": 370042,
                "paramName": "曾孙4",
                "sort": 7
            },
            {
                "fieldId": 80214393,
                "paramId": 705250,
                "parentParamId": 370042,
                "paramName": "曾孙5",
                "sort": 6
            },
            {
                "fieldId": 80214393,
                "paramId": 705251,
                "parentParamId": 370042,
                "paramName": "曾孙6",
                "sort": 5
            },
            {
                "fieldId": 80214393,
                "paramId": 705252,
                "parentParamId": 370042,
                "paramName": "曾孙7",
                "sort": 4
            },
            {
                "fieldId": 80214393,
                "paramId": 705404,
                "parentParamId": 0,
                "paramName": "一级1",
                "sort": 2
            }
        ]
    }
}
```
