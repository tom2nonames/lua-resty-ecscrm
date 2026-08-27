# 新建退货单

### 1. 接口url

https://open.workec.com/v2/sales/saveReturn

### 2. 功能

**该接口可以让您 创建退货单**

### 3. 支持方法 :

post

### 4. 如何接入sdk

**第一步 引入maven**

*   [更多参考 ： 如何引入 maven](http://openapidocprerelease.ops.ecqun.com/newdoc/doc/1jSJquAT6)

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```
    @Test
    public void saveReturn() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        AddReturnDto addReturnDto = new AddReturnDto();
        addReturnDto.setUserId(3446438L);
        SaleReturnVO saleReturnVO = new SaleReturnVO();
        saleReturnVO.setTitle("退货单1");
        saleReturnVO.setCrmId(3025981239L);
        saleReturnVO.setCode("code1");
        saleReturnVO.setSaleId(1083335935L);
        //退货原因枚举1产品损坏、2质量问题、3订单下错产品、4产品尺寸/参数不符、5发票问题、6客户原因、7其他原因
        saleReturnVO.setReturnReason(1);
        saleReturnVO.setMemo("退货备注");
        SaleReturnProductDTO saleReturnProductDTO = new SaleReturnProductDTO();
        saleReturnProductDTO.setProductId(19700L);
        saleReturnProductDTO.setProductName("产品1");
        saleReturnProductDTO.setReturnMoney(new BigDecimal("300"));
        saleReturnProductDTO.setReturnQuantity(BigDecimal.ONE);
        saleReturnProductDTO.setReturnTotal(new BigDecimal("300"));
        saleReturnProductDTO.setSpecsId(76L);
        saleReturnProductDTO.setSpecsName("64G");
        saleReturnVO.setSaleReturnProducts(Arrays.asList(saleReturnProductDTO));
        addReturnDto.setSaleReturn(saleReturnVO);
        SalesResponse<Long> response = Sales.saveReturn(addReturnDto);
        System.out.println(response.toString());
    }

```

### 5. 入参说明	

| 参数名称       | 类型           | 是否必须 | 说明    |
| :--------- | :----------- | :--- | :---- |
| userId     | Long         | true | 用户id  |
| saleReturn | SaleReturnVO | true | 退货单信息 |

**SaleReturnVO**

| 参数名称               | 类型                          | 是否必须  | 说明                                                       |
| :----------------- | :-------------------------- | :---- | :------------------------------------------------------- |
| title              | String                      | true  | 退货单标题:35字数限制                                             |
| groupId            | Long                        | true  | 产品分类                                                     |
| crmId              | String                      | true  | 客户id                                                     |
| code               | String                      | false | 编号                                                       |
| saleId             | Long                        | true  | 订单id                                                     |
| returnReason       | Integer                     | true  | 退货原因				1产品损坏、2质量问题、3订单下错产品、4产品尺寸/参数不符、5发票问题、6客户原因、7其他原因 |
| memo               | String                      | false | 备注:50字数                                                  |
| saleReturnProducts | List\<SaleReturnProductDTO> | true  | 商品信息上传                                                   |

**SaleReturnProductDTO**

| 参数名称           | 类型         | 是否必须  | 说明   |
| :------------- | :--------- | :---- | :--- |
| productId      | Long       | true  | 商品id |
| productName    | String     | false | 商品名称 |
| returnMoney    | BigDecimal | true  | 返回售价 |
| returnQuantity | BigDecimal | true  | 返回数量 |
| returnTotal    | BigDecimal | true  | 返回总计 |
| specsId        | Long       | true  | 规格id |
| specsName      | String     | false | 规格名称 |

**入参样例**

```
{
  "saleReturn":{
    "crmId":3025981239,
    "returnReason":1,
    "saleId":1083335935,
    "saleReturnProducts":[
      {
        "productId":19700,
        "productName":"产品1",
        "returnMoney":200,
        "returnQuantity":1,
        "returnTotal":200,
        "specsId":76,
        "specsName":"规格1"
      },
      {
        "productId":19800,
        "productName":"产品2",
        "returnMoney":300,
        "returnQuantity":2,
        "returnTotal":600,
        "specsId":77,
        "specsName":"规格2"
      }
    ],
    "title":"退货单1"
  },
  "userId":3446438
}

```

### 6. 结果说明

**响应结果**

| 字段   | 类型     | 描述                                                                                       |
| :--- | :----- | :--------------------------------------------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](http://openapidocprerelease.ops.ecqun.com/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息                                                                   |
| data | Long   | 退货单id                                                                                    |

**结果样例**

```

{
    "code":200,
    "msg":"成功",
    "data":147
}
```

