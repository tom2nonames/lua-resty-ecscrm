# 销售计划模板

> 来源: https://open.workec.com/newdoc/doc/2bmOuCXuJX

销售计划 - 获取销售计划企业模板信息（即将下线）

**接口将在2025-01-16下线**

**1.0.0**

**使用场景**

用户可通过此接口获取企业的销售计划企业模板信息。

GET
```
https://open.workec.com/v2/plan/getPlanTemplate?optUserId=55555
```

SDK接入

第一步 引入maven

[更多参考 ： 如何引入 maven](https://open.workec.com/newdoc/doc/1jSJquAT6)

第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目
```
   @Test
   public void testGetSalesFieldMapping() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        String path = "/v2/plan/getPlanTemplate?optUserId=555555";
        String url = HttpUtils.buildUrl(path);
        // 调用api，查询数据
        String str = HttpUtils.get(url);;
        // 处理您的结果，这里是简单的打印
        System.out.println(str);
    }
```

参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| optUserId | long | 操作者员工的id,从组织架构接口里获取此参数。拼接在请求路径里面 |

请求样例

```
{
    "optUserId": 55555
}
```

响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| code | int | 返回码。 200 代表成功，其他表示具体错误信息 |
| msg | String | 响应信息。OK 代表成功，其他表示具体错误信息 |
| data | Object[] | 销售计划的模板信息集合 |

data

| 字段 | 类型 | 描述 |
| --- | --- | --- |
| modelId | int | 模版ID |
| title | String | 模版标题 |
| description | String | 模版描叙 |
| content | String | 模版内容 |
| groupId | long | 模版所属分组ID |
| createTime | String | 模版创建的时间戳,(单位: 秒) |
| planType | int | 模版类型,1：邮件 2：QQ，3：短信 4电话，5电话，6微信，7提醒 |
| dateType | int | 时间类型,默认0 1按天，2按周，3按月 4按小时 5自定义日期 |
| dateValue | String | 1.按日：天|时分，2|09:30 2.按周：周|星期|时分 1|1|12:00 3.按月：月|天|时分 2|21|12:31 4.按小时: 小时 2 5.按日期：日期|时间 2018-07-01|12:31 |
| call | int | 是否添加称呼，1是 0否 |
| sign | int | 是否添加签名，1是 0否 |
| letterPaper | int | 默认0，没有信纸,邮件信纸选择序号 备注 |
| subTitle | String | 默认空字符串，邮件的主题 |
| subType | String | 默认0，微信计划类型有效，用于表示微信计划类型，1文本，2URL |

返回样例

```
{
  "code": 200,
  "msg": "成功",
  "data": [
    {
      "modelId": 1354791,
      "title": "第一天 短信问候",
      "description": "第一天 短信问候",
      "content": "身体健康！万事如意！",
      "groupId": 1116016,
      "createTime": 1488445052,
      "planType": 3,
      "dateType": 1,
      "dateValue": "1|17:00",
      "call": 0,
      "sign": 0,
      "letterPaper": 0,
      "subTitle": "",
      "subType": 1
    }
  ]
}
```
