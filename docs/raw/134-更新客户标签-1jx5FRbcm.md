## <a id="labelUpdate">修改客户标签（支持批量）</a>

### 1. 接口url

   https://open.workec.com/v2/label/update

  

###  2. 功能

   通过该接口， 您可以做如下的事情：

   * 清空客户已有的标签
   * 修改客户已有的标签
   * 给客户新增标签


###  3. 支持方法 :

   post

### 4. 如何接入sdk

** 第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  



**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	@Test
	public void update() throws ClientProtocolException, IOException {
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
		UpdateTagVO dto = new UpdateTagVO();
		dto.setOptUserId(7769329L);
		dto.setCrmIds("1864965989");
		dto.setType(1);
		//dto.setLabels("82434656");
		
		// 3. 请求服务器 获取数据
		BoolMsgResponse res = Label.update(dto);
		// 4。 处理结果
		System.out.println(JSONObject.toJSONString(res));

}

```

 

### 5. 入参说明

| 参数名称  | 类型   | 是否必须 | 说明                                                         |
| :-------- | :----- | :------- | :----------------------------------------------------------- |
| optUserId | long   | true     | 操作的员工ID                                         |
| crmIds    | String | true     | 需要操作的客户id列表，例如:11223,122   （不超过200）                |
| labels    | String | false    | 需要替换的标签ID，[如何获取标签ID](/newdoc/doc/jnfYEiJbU)       |
| type      | int    | true     | 替换标签方式：（默认为0）<br>0=增量打标签，如果标签分组为单选，则会替换原有标签，如果为多选则新增标签 <br>1=替换标签，用当前传递的标签替换客户原来的所有标签；当labels参数为空时，替换则清空原有标签。 |

**入参示例**

```json
{
    "crmIds":"1864965989",
    "optUserId":7769329,
    "type":1
}
```

<br/>

***

### 6. 结果说明

**响应结果**

| 字段 | 类型    | 描述                                                         |
| :--- | :------ | :----------------------------------------------------------- |
| code | int     | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm)    |
| msg  | String  | 响应信息。OK代表成功，其他表示具体错误信息                   |
| data | boolean | true: 表示操作成， false  表示修改不成功，<br/>不成功参考 msg 和  code 获取更多信息 |



**结果样例**

```json
{
  "code": 200,
  "msg": "成功",
  "data": true
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)


<br/>

***

<br/>