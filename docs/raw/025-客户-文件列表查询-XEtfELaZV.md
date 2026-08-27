## <a id="file-list">客户资料-文件列表查询</a>

### 1. 请求基本信息
  *  ***url : https://open.workec.com/v2/customer/file/list*** 
  *  ***method : 支持 post 方法*** 
  * ***Content-type:  application/json***
  
###  2. 功能
* 客户端对应功能模块 ：我的客户-客户资料-文件
* 查询指定目录下的所有 客户文件
* 查询所有 客户文件

### 3. sdk & 示例代码
* [java sdk 接入 & java 示例代码 ](https://gitee.com/ec-liudu/openapi/blob/main/javademo/file/file.md) 
***
* [php sdk 接入 & php 示例代码 ](https://gitee.com/ec-liudu/openapi/blob/main/phpdemo/file/file.md) 
***
* [python sdk 接入 & python 示例代码 ](https://gitee.com/ec-liudu/openapi/blob/main/pythondemo/file/file.md)   

### 4. 入参说明


| 参数名称  | 类型   | 是否必须 | 说明 |
| :-------- | :----- | :------- | :-----------|
| crmIds | array of long   | true |  查询哪些客户的文件 , 这里指定了客户id列表，列表长度不能超过10个客户   |
| folderId     | String | false     | 指定要查询的目录id，根目录Id 约定为0, 若该参数为空，将返回客户的所有文件  |

**入参示例**

```json
# 指定目录的 例子 , 将返回指定目录下文件的信息
{
    "crmIds":[1,2,3,4],
    "folderId": 1
}

# 不指定目录的 例子, 将返回客户所有文件的信息
{
    "crmIds":[1,2,3,4]
}

# 根目录的 例子, 将返回客户顶层文件的信息
{
    "crmIds":[1,2,3,4],
    "folderId": 0
}

```

### 6. 结果说明

**响应结果**

| 字段 | 类型              | 描述                                                      |
| :--- | :---------------- | :-------------------------------------------------------- |
| code | int               | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String            | 响应信息。OK代表成功，其他表示具体错误信息                |
| data | array of  CrmFolderItem | 文件信息,数组，表示多个文件                               |

**CrmFolderItem**

| 字段      | 类型       | 描述             |
| :-------- | :--------- | :--------------- |
| crmId    | long       | 文件所属客户Id |
| folderId | long       | 文件所属目录,顶层文件是0  |
| createUserId     | long       | 创建人用户id, 0 表示系统创建的文件 |
| createUserName  | string | 创建人的用户名 |
| path  | string | 文件路径, 通过该路径，可以下载文件，有效期为15天，超期不能在下载文件,需要重新查询，获取新路径 |
| id  | Long | 文件Id |
| name  | string | 文件名称 |
| size  | Long | 文件大小:字节数 |
| updateTime  | string | 最后更新时间 |

**结果样例**

```json
{
  "code": 200,
  "msg": "成功",
  "data": [
    {
      "crmId": 3025946222,                             
      "folderId": 3,
      "createUserId": 1974702,
      "createUserName": "自定义666666", 
      "path": "http://ec-space-fat.oss-cn-hangzhou.aliyuncs.com/ecstorem/xxx",
      "id": 771731, 
      "name": "订单附件1.txt",     
      "size": 13,                          
      "updateTime": "2021-02-25 14:41:41"    
    }
  ]
}
```


[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)
<br/>

***

<br/>
