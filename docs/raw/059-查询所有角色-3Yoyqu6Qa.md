# 查询所有角色

---


## 1.接口描述


    
- 接口请求地址      https://open.workec.com/v2/role/list
- 请求方式      POST



### SDK
 提供了配套的开发工具集（SDK），能更方便的调用 API。
 ***
 <br/>
 
 * 暂略


### 2. 输入参数
| 字段      | 类型      | 必填  |   描述                                        |
| :---      | :-----    | :-----| :------------------------------------------   |
| userId | Long      | 是    | ec用户ID - 管理员用户    |
              

 


 





### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |
| data  | List<Role> | 角色具体的描述信息  |

	

**Role**  

| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| corpId | Long    | 企业id |
| userId | Long   | 操作人uid (ec 的userid) |
| roleId | Long   | 角色id 唯一标识符， 更新，删除的时候，需要这个标识符 |
| roleName | String   | 角色名称 |
| sort | Long   | 角色排序 |
		

		

	





### 4. 示例

**输入示例**
      
```json
{
  "userId" : 111
}


```

**输出示例**
      
```json

{
  "code": 200,
  "msg": "成功",
  "data" : [
    {
      "corpId" : 2121,
      "userId" : 21,
      "roleId" : 2,
      "roleName" : "管理员",
      "sort" : 1,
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
