## <a id="changeAbandon">客户资料-文件上传(支持批量)</a>

### 1. 接口url

   https://open.workec.com/v2/customer/file/upload

###  2. 功能

   上传文件到客户资料

​    客户端对应功能是 ：我的客户-客户资料-上传文件



###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
   @Test
	public void upload() throws ClientProtocolException, IOException {
		// 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二不开始
		// 调试的时候，需要还成您的企业id
		long corpId = MyConfig.corpID;
		// 调试的时候，需要还成您的appId
		String appId = MyConfig.appID;
		// 调试的时候，需要还成您的secret
		String secret = MyConfig.appSecret;
		// 初始化配置信息
		Config.initConfig(corpId, appId, secret);

		// 2. 构建请求参数
		CrmFileUploadVo dto = buildDto(corpId);
		// 3. 请求服务器 获取数据
		CrmFileUploadResp res = CustomerFile.upload(dto);
		// 4。 处理结果
		System.out.println(JSONObject.toJSONString(dto));
		System.out.println(JSONObject.toJSONString(res));

	}

	// 这里测试上传两个文件，您需要根据实际修改
	private CrmFileUploadVo buildDto(long corpId) {
		CrmFileUploadVo dto = new CrmFileUploadVo();
		dto.setCrmId(3012401031L);
		dto.setOptUserId(5003582L);
		String basePath = "C:\\api\\myfile";
		for (int i = 1; i < 3; i++) {
			String fileName = String.format("f_%s.txt", i);
			File file = new File(basePath, fileName);
			if (file.exists()) {
				dto.getFiles().add(file);
			}
		}
		return dto;
	}

```



### 5. 入参说明

**由于是文件上传，请求头的 Content-type 需要修改成如下 ：**

**Content-type: multipart/form-data**



| 参数名称  | 类型   | 是否必须 | 说明                                |
| :-------- | :----- | :------- | :---------------------------------- |
| optUserId | long   | true     | 操作人ID， 必须是某一个有效的userId |
| crmId     | String | true     | 客户id, 表示您要给哪个客户上传文件  |
| folderId     | int | flase     | 指定上传的文件目录, 目录id 可以从 (客户资料-文件目录查询) 这个接口查询获取,不传递则上传到更目录  |
| file      | File[] | true     | 文件类型，支持多个文件              |

**入参示例**

```json
// 不指定目录Id , 上传到根目录
{
    "crmId":"111",
    "optUserId":111111,
    "file":[{上传的文件}] // 您如果是 java ，强烈建议参考我们的sdk
}

// 指定目录Id , 上传到指定的目录
{
    "crmId":"111",
    "optUserId":111111,
		"folderId":1,
    "file":[{上传的文件}] // 您如果是 java ，强烈建议参考我们的sdk
}
```

### 6. 结果说明

**响应结果**

| 字段 | 类型              | 描述                                                      |
| :--- | :---------------- | :-------------------------------------------------------- |
| code | int               | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String            | 响应信息。OK代表成功，其他表示具体错误信息                |
| data | CrmFileUploadItem | 具体业务信息,参考下面说明                                 |

**CrmFileUploadItem说明**

| 字段      | 类型       | 描述             |
| :-------- | :--------- | :--------------- |
| corpId    | long       | 企业id           |
| optUserId | long       | 操作人           |
| crmId     | long       | 客户Id           |
| fileList  | FileInfo[] | 上传后的文件列表 |

**FileInfo说明**

| 字段     | 类型   | 描述               |
| :------- | :----- | :----------------- |
| fileName | String | 实际的文件名称     |
| size     | long   | 文件大小, 单位字节 |



**结果样例**

```json
{
  "code": 200,
  "data": {
    "corpId": 1111,
    "crmId": 111111,
    "fileList": [
      {
        "fileName": "f_1.txt",
        "size": 1
      },
      {
        "fileName": "f_2.txt",
        "size": 19
      }
    ],
    "optUserId": 1111111
  },
  "msg": "成功"
}
```


[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)
<br/>

***

<br/>
