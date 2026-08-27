# 修改标签组名称

---


## 1.接口描述
    
- 接口请求地址      https://open.workec.com/v2/label/updateLabelGroupName
- 请求方式      POST

- 通过该接口，您可以根据标签组id修改标签组名称



### SDK
 提供了配套的开发工具集（SDK），能更方便的调用 API。
 ***
 <br/>

* <a href="https://gitee.com/ec-liudu/openapi/blob/main/javademo/label/updateTagGroupName.md" target="_blank"> java sdk 接入 & java 示例代码</a>

### 2. 输入参数
| 参数名称   | 类型    | 必选 | 描述         |
| :--------- | :------ | :------- | :----------- |
| optUserId     | long | 是    |跟进人ID  |
| labelGroupId     | Long | 是    |标签分组id     |
| name     | Long  | 是    |标签分组名称  |


### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |






### 4. 示例
#### 示例1 修改标签组名称

 **输入示例**

```json
{
    "labelGroupId":152868,
    "name":"aaa2",
    "optUserId":5003582
}
```


**输出示例**

```json

可点击key和value值进行编辑
{
    "code":200,
    "msg":"成功"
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
