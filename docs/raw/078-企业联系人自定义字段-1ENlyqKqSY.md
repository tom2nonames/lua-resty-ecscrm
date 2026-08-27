## <a id="getBookFieldMapping">获取 企业联系人 自定义字段</a>

### 1. 接口url

   https://open.workec.com/v2/config/getBookFieldMapping

  

###  2. 功能

   通过该接口， 您可以查询 **企业联系人** 自定义字段
	 


###  3. 支持方法 :

   GET

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 
   



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
      /**
     * 获取 企业联系人的自定义字段
     *
     * @throws IOException
     */
    @Test
    public void testGetBookCustomField() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        BookCustomFieldResp res = com.ec.v2.service.Config.getBookCustomField();
        // 4。 处理结果
        System.out.println(JSONObject.toJSONString(res));
    }
    
```

### 5. 入参说明
			无

### 6. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1jPZyYjTY) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Array of  BookCustomField | 存放具体字段xiang信息详细的 数组        |

**<a id="data"> BookCustomField 对象信息</a> **

| 参数名称      | 类型                                  | 说明     |
| :------------ | :------------------------------------ | :------- |
| id | int | 字段的d |
| text   | string  | 字段名称     |
| type   | int |  字段类型，详情参考下面说明   |
| isMust   | int | 是否必填：0- 非必填， 其他值-必填    |
| regex   | string | 正则表达式限制,具体看下面的demo  |
| level   | int | 联动字段的有几级， 4级联动的话， level=4    |
| params   | json对象  | 附加, 具体参见下面说明     |



***说明***
```
  // 1. type 字段说明 : 代表自定义字段的类型，不同类型，要求传值不一样
	type = 1 :   文本 类型 自定义字段
	type = 6 :   时间 类型 自定义字段
	type = 7 :   货币 类型 自定义字段
	type = 8 :   下拉 类型 自定义字段
	type = 9 :   单选 类型 自定义字段
	type = 10 : 复选 类型 自定义字段
	type = 11 : 下拉文本组合 类型 自定义字段
	type = 12 : 手机 类型 自定义字段
	type = 13 : 邮箱 类型 自定义字段
	type = 14 : 电话 类型 自定义字段
	type = 15 : 多级联动 类型 自定义字段
	type = 16 : 微信 类型 自定义字段
	
	// 2. regex 字段说明：正则表达式，
	如果该字段不为空(不是 null 或者 '')， 那么在赋值的时候，
	后台会 使用相关的正则去验证数据，不通过则赋值失败
	
	// 3. params ： 下拉，复选，单选等字段的选项信息 , 下面的货币类型的例子
 [
     {
          "id": 1,   //  option 的 id , int 类型
          "name": "人民币(CNY)",  //  option 的 显示名字 ,
          "childNumber": 0 // 如果是多级联动， 这个参数代表下一级的联动 id
        },
        {
          "id": 2,
          "name": "港币(HKD)",
          "childNumber": 0
        }
	]
	
	例如： 金额字段 的 regex= ^\d+$|^\d+[.]?\d+$， 则表示 该字段只能设置为 整数


**结果样例**

```json

{
  "msg": "成功",
  "code": 200,
  "data": [
    {
      "id": 80306126,
      "text": "文本_营业额",
      "type": 1,
      "isMust": 0,
      "regex": "^\d+$|^\d+[.]?\d+$",
      "level": 0,
      "params": [
        
      ]
    },
    {
      "id": 80306159,
      "text": "文本_名字",
      "type": 1,
      "isMust": 0,
      "regex": "",
      "level": 0,
      "params": [
        
      ]
    },
    {
      "id": 80306164,
      "text": "货币_金额",
      "type": 7,
      "isMust": 0,
      "regex": "",
      "level": 0,
      "params": [
        {
          "id": 1,
          "name": "人民币(CNY)",
          "childNumber": 0
        },
        {
          "id": 2,
          "name": "港币(HKD)",
          "childNumber": 0
        }
      ]
    },
    {
      "id": 80306165,
      "text": "下拉框_地区",
      "type": 8,
      "isMust": 0,
      "regex": "",
      "level": 0,
      "params": [
        {
          "id": 840220,
          "name": "南山区",
          "childNumber": 0
        },
        {
          "id": 840221,
          "name": "龙华区",
          "childNumber": 0
        },
        {
          "id": 840222,
          "name": "坪山去",
          "childNumber": 0
        }
      ]
    },
    {
      "id": 80306166,
      "text": "单选_颜色",
      "type": 9,
      "isMust": 0,
      "regex": "",
      "level": 0,
      "params": [
        {
          "id": 840223,
          "name": "绿色",
          "childNumber": 0
        },
        {
          "id": 840224,
          "name": "蓝色",
          "childNumber": 0
        },
        {
          "id": 840225,
          "name": "红色",
          "childNumber": 0
        }
      ]
    },
    {
      "id": 80306167,
      "text": "复选_运动",
      "type": 10,
      "isMust": 0,
      "regex": "",
      "level": 0,
      "params": [
        {
          "id": 840226,
          "name": "篮球",
          "childNumber": 0
        },
        {
          "id": 840227,
          "name": "羽毛球",
          "childNumber": 0
        },
        {
          "id": 840228,
          "name": "乒乓球",
          "childNumber": 0
        },
        {
          "id": 840229,
          "name": "跑步",
          "childNumber": 0
        }
      ]
    },
    {
      "id": 80306168,
      "text": "联动_地址",
      "type": 15,
      "isMust": 0,
      "regex": "",
      "level": 4,  // 联动字段， 4级联动
      "params": [
        {
          "id": 840230,
          "name": "广东省",
          "childNumber": 2
        }
      ]
    },
    {
      "id": 80306169,
      "text": "下拉文本",
      "type": 11,
      "isMust": 0,
      "regex": "",
      "level": 0,
      "params": [
        {
          "id": 840236,
          "name": "文本1",
          "childNumber": 0
        },
        {
          "id": 840237,
          "name": "文本2",
          "childNumber": 0
        },
        {
          "id": 840238,
          "name": "文本3",
          "childNumber": 0
        }
      ]
    },
    {
      "id": 80306170,
      ,
      "text": "超链接_网址",
      "type": 17,
      "isMust": 0,
      "regex": "",
      "level": 0,
      "params": [
        
      ]
    }
  ]
}

```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>
***
<br/>