# 获取订单附件

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/sales/getSalesFiles
- 请求方式      POST



### SDK
 提供了配套的开发工具集（SDK），能更方便的调用 API。
 ***
 <br/>

* <a href="https://gitee.com/ec-liudu/openapi/blob/main/javademo/sales/getSalesFiles.md" target="_blank"> java sdk 接入 & java 示例代码</a>

### 2. 输入参数
| 字段 | 类型   | 必填|描述                                        |
| :--- | :----- | :----- | :------------------------------------------ |
| crmId | long    | 是| 客户id|
| saleId  | int | 是|订单id  |
| type | int  |是| 枚举：3 4 5 (3订单附件 4回款附件 5合同附件) |


### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |
| data | CrmFileItem 数组 | 文件详情 |


**CrmFileItem**

| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| crmId | Long    | 文件所属客户Id |
| folderId  | Long | 文件所属目录,顶层文件是0  |
| createUserId | Long | 创建人用户id, 0 表示系统创建的文件 |
| createUserName | String | 创建人的用户名 |
| path | String | 文件路径<p style="color:red">（有效期15分钟）</p> |
| id | Long | 文件Id |
| name | String | 文件名称 |
| size | Long | 文件大小:字节数 |
| updateTime | String | 最后更新时间 |




### 4. 示例

**获取订单附件输入示例**

```json
{
    "crmId":3026156178,
    "saleId":4447526,
    "type":3
}

```


**输出示例**

```json
{
    "code":200,
    "msg":"成功",
    "data":[
        {
            "crmId":3026156178,
            "folderId":3,
            "createUserId":3446438,
            "createUserName":"张三",
            "path":"http://path01",
            "id":776306,
            "name":"订单附件01.csv",
            "size":696,
            "updateTime":"2021-07-16 17:50:17"
        },
        {
            "crmId":3026156178,
            "folderId":3,
            "createUserId":3446438,
            "createUserName":"张三",
            "path":"http://path01",
            "id":776305,
            "name":"订单附件02.jpg",
            "size":40908,
            "updateTime":"2021-07-16 17:50:15"
        }
    ]
}


```
<br/>

<br/>
<br/>

<br/>

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

<br/>

<br/>

<br/>

<br/>
