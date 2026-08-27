# 获取客户头像

> 来源: https://open.workec.com/newdoc/doc/1RaOk8sao

客户 - 获取客户头像

**1.0.0**

-**使用场景**

如果您设置了客户的头像，可以通过该接口获取到客户的头像

POST
```
https://open.workec.com/v2/customer/face
```

java-sdk

第一步 引入maven

[更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6)

```
@Test
    public void face() throws IOException {
        long corpId = MyConfig.corpID;
        String appId = MyConfig.appID;
        String secret = MyConfig.appSecret;
        Config.initConfig(corpId,appId,secret,MyConfig.domain);
        FaceVO faceVO = new FaceVO();
        faceVO.setPageNo(1);
        faceVO.setPageSize(-200);
        ResultResponse&lt;List&lt;FaceDTO&gt;&gt; resp = Customer.face(faceVO);
        System.out.println(resp);
    }
```

参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| crmIdList可选 | List | 客户的ID，如果填写了,分页的参数就不再生效(最大值200) |
| pageSize | int | 每页的数量 |
| pageNo | int | 页码 |

请求样例

```
{
    "pageNo": 1,
    "pageSize": 100
}
```

响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| code | int | 返回码。 200 代表成功，其他表示具体错误信息 |
| msg | String | 响应信息。OK代表成功，其他表示具体错误信息 |
| data | Object | 具体业务信息 |
data
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| crmId | long | 客户id |
| face | String | 头像的下载链接，下载的文件不带后缀名，如有需要下载的时候请修改后缀名为.png |
| name | String | 客户的名字 |

```
{
    "code": 200,
    "msg": "OK",
    "data": [
        {
            "crmId": 1234513,
            "face": "https://ec-space.oss-cn-hangzhou.aliyuncs.com/ecstore/public/crm-face/7689178/26346244408875336bf02a91dc313f5c159?t=1544804395000",            "name": "test"
        }

    ]
}
```
