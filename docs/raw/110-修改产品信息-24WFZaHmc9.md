#   修改产品信息



### 1. 接口url

  https://open.workec.com/v2/sales/updateProduct



###  2. 功能

         **1 - 根据产品id更新指定的产品信息 **
         **2 - Java sdk 需升级 0.1.9 **
         
   





###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java

  @Test
    public void updateProduct() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        AddProductDto addProductDto = new AddProductDto();
        ProductDto product = new ProductDto();
        List<ProductSpecsDto> specsRequestList = new ArrayList<>();
        product.setSpecsRequestList(specsRequestList);
        addProductDto.setOptUserId(3446438);
        addProductDto.setProduct(product);
        product.setGroupId(52);
        product.setProductName("API新增产品1");
        product.setProductUnit("unit");
        product.setMoney(new BigDecimal(20));
        product.setCostMoney(new BigDecimal(10));
        product.setOnOff(0);
        product.setSpecs(1);

        ProductSpecsDto specs1 = new ProductSpecsDto();
        specs1.setProductSpecsName("规格1");
        specs1.setProductSpecsMoney(new BigDecimal(19.88));
        specs1.setCostMoney(new BigDecimal(10));

        ProductSpecsDto specs2 = new ProductSpecsDto();
        specs2.setProductSpecsName("规格2(下架)");
        specs2.setProductSpecsMoney(new BigDecimal(18.88));
        specs2.setCostMoney(new BigDecimal(10));
        specs2.setOnOff(1);

        specsRequestList.add(specs2);
        specsRequestList.add(specs1);
        SalesResponse<Long> longSalesResponse = Sales.updateProduct(addProductDto);
        System.out.println("param:"+addProductDto);
        System.out.println(longSalesResponse);
    }

```

### 5. 入参说明

| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| optUserId |Long | true     | 用户id |
| product | ProductDto | true |  产品信息 |


**ProductDto** 

| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| productId |Long | true     | 产品id |
| groupId | Long | true |  产品分类 |
| productName | String | true |  产品名称 |
| productUnit | String | true |  产品单位 |
| money | BigDecimal | true |  产品销售单价,保留2位小数点,产品无规则时必填，有规则时不填 |
| costMoney | BigDecimal | false |  产品成本价 |
| onOff | int | true |  上下架默认0 0:上架 1:下架 |
| specs | int | true |  是否有规格默认0 0:无规格 1:有规格 |
| specsRequestList | List<ProductSpecsDto> | true |  有规格不为空,规格列表 |

**ProductSpecsDto** 

| 参数名称     | 类型   | 是否必须 | 说明                   |
| :----------- | :----- | :------- | :--------------------- |
| productSpecsName | String | true |  产品规格名称 |
| productSpecsMoney | BigDecimal | true |  产品规格单价,保留2位小数点 |
| costMoney | BigDecimal | false |  产品成本价 |
| onOff | int | true |  上下架默认0 0:上架 1:下架 |

**入参样例**

```json
{
    "product":{
		    "productId":19646,
        "specs":1,
        "money":20,
        "specsRequestList":[
            {
                "productSpecsMoney":18.87,
                "costMoney":10,
                "productSpecsName":"规格2(下架)",
                "onOff":1
            },
            {
                "productSpecsMoney":19.85,
                "costMoney":10,
                "productSpecsName":"规格1"
            }
        ],
        "groupId":52,
        "costMoney":10,
        "productUnit":"unit",
        "productName":"API新增产品",
        "onOff":0
    },
    "optUserId":3446438
}
```

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Long   | 产品id                                     |






**结果样例**

```json

{
    "code":200,
    "msg":"成功",
    "data":19646
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>