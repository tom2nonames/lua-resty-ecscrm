# 创建标签分组

> 来源: https://open.workec.com/newdoc/doc/1RVNiDesh

客户标签 - 创建标签分组

**1.0.0**

创建标签分组

POST
```
https://open.workec.com/v2/label/addLabelGroup
```

java-sdk​

第一步 引入maven

[更多参考 ： 如何引入 maven](http://10.0.195.150:6443/newdoc/doc/1jSJquAT6)

第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目
```
 @Test
  public void addLabelGroup() throws IOException {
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
		AddLabelGroupVO addLabelGroupVO = new AddLabelGroupVO();
		addLabelGroupVO.setType(0);
		addLabelGroupVO.setColor("c2");
		addLabelGroupVO.setName("api t");
		addLabelGroupVO.setUserId(MyConfig.userId);

		// 3. 请求服务器 获取数据
		LabelResponse&lt;List&lt;GetTagDTO&gt;&gt; res = Label.addLabelGroup(addLabelGroupVO);
		// 4。 处理结果
		System.out.println(JSONObject.toJSONString(res));
	}
```

参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| name | String | 标签分组名 |
| type可选 | int | 分组类型 默认值为0 取值： 0 代表此分组的标签可以多选 1 代表此分组的标签只能单选 |
| color可选 | String | 分组颜色 默认值为 c1,取值范围[c1~c20] |
| userId | long | 操作人ID |

```
响应数据字段类型描述codeint返回码。 200 代表成功，其他表示具体错误信息msgString响应信息。OK代表成功，其他表示具体错误信息
```

[点击这里 -> 去请求调试](http://10.0.195.150:6443/newdoc/doc/mAEhpkwkK)

**请求样例**

```
{
    "name": "意向客户",
    "type": 0,
    "color": "c1",
    "userId": 13556
}
```

返回样例

```
{
    "code": 200,    "msg": "OK"}
```
