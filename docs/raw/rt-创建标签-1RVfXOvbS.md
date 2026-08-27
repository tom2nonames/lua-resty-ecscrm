# 创建标签

> 来源: https://open.workec.com/newdoc/doc/1RVfXOvbS

客户标签 - 创建标签

**1.0.0**

创建标签

POST https://open.workec.com/v2/label/addLabel

java-sdk

第一步 引入maven

[更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6)

```
	public void addLabel() throws IOException {
		// 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
		// 调试的时候，需要换成您的企业id
		long corpId = MyConfig.corpID;
		// 调试的时候，需要换成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要换成您的secret
		String secret = MyConfig.appSecret;
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret);

		// 2. 构建请求参数
		AddTagVO addTagVO = new AddTagVO();
		addTagVO.setGroupValue("test2");
		addTagVO.setName("xxx");
		addTagVO.setUserId(121214L);

		// 3. 请求服务器 获取数据
		LabelResponse&lt;List&lt;GetTagDTO&gt;&gt; res = Label.addLabel(addTagVO);
		// 4。 处理结果
		System.out.println(JSONObject.toJSONString(res));
	}
```

参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| name | String | 标签名 |
| groupValue可选 | String | 分组id或者分组名 既可以使用标签分组ID，也就是使用分组标签名 |
| userId | long | 操作人ID |
[点击这里 -> 去请求调试](/newdoc/doc/mAEhpkwkK)

请求样例

```
{
    "name": "激进型",
    "groupValue": "客户类型",
    "userId": 13556
}
```

响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| code | int | 返回码。 200 代表成功，其他表示具体错误信息 |
| msg | String | 响应信息。OK代表成功，其他表示具体错误信息 |

返回样例

```
{
    "code": 200,
    "msg": "OK"
}
```
