# 修改角色名称

---


## 1.接口描述


    
- 接口请求地址      https://open.workec.com/v2/role/changeName
- 请求方式      POST




### 最低权限点
```
 
一，使用EC营客通：
1，ec-sales-ykt-manage(管理营客通)【权限点】 
2，ec-customer-auth-all(权限范围->全企业)  【权限点】 
3，ec-customer-auth-dept(权限范围->所在部门及下级部门) 【权限点】 

二，使用营销素材：

ec-sales-material-manage(管理营销素材)【权限点】
 
 
```

 ***
 <br/>
 
 * 暂略


### 2. 输入参数
| 字段      | 类型      | 必填  |   描述                                        |
| :---      | :-----    | :-----| :------------------------------------------   |
| userId | Long      | 是    | ec用户ID - 管理员用户    |
| roleId    | String      | 是    | 角色id   |               
| roleName    | String      | 是    |角色名称   |               




### 3. 输出参数
| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息  |






### 4. 示例

**输入示例**
      
```json
{
  "userId" : 111,
  "roleId" : 1,
  "roleName" : "改变后的角色名称"
}




```

**输出示例**
      
```json

// 成功场景
{
  "code": 200,
  "msg": "成功",
}
// 失败场景
{
  "code": -1,
  "msg": "修改失败",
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
