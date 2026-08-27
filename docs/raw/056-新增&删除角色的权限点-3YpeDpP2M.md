# 新增&删除角色的权限点


---


## 1.接口描述


    
- 接口请求地址      https://open.workec.com/v2/role/changePrivileges
- 请求方式      POST



### 部分功能最低权限要求
```
 
一，使用EC营客通：
1，ec-sales-ykt-manage(管理营客通)【权限点】 
2，ec-customer-auth-all(权限范围->全企业)  【权限点】 
3，ec-customer-auth-dept (权限范围->所在部门及下级部门) 【权限点】 （或者  ec-customer-auth-all (全企业) ）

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
| roleId    | Long      | 是    | 角色id   |               
| addPrivileges    | String 数组      |     | 新增的权限列表,已存在权限点，则会更新点|               
| delPrivileges     |  String 数组       |     | 删除的权限列表，不存在的权限点自动忽略   |    
 
<font color=	#DC143C>delPrivileges 和 addPrivileges 不能同时为空 , 可以同时传递2个参数</font>


```
# 支持的权限

ec-customer(客户)  - 
    ec-customer-base  
        ec-customer-view(查看客户)               -  权限点
        ec-customer-abandon(放弃客户)        -  权限点
        ec-customer-export(导出客户)         -  权限点
        ec-customer-share(共享客户)          -  权限点
        ec-customer-delete(删除客户)         -  权限点
        ec-customer-merge(合并客户)          -  权限点
        ec-customer-rollback(回滚客户进展)      -  权限点             
        ec-customer-import(导入客户给同事)            -  权限点       
        ec-customer-type-transfer(转换客户类型)           -  权限点   
        ec-customer-deal-progress(设定已成交客户进展)       -  权限点  
        ec-customer-transfer(转让客户)                      
            ec-customer-transfer-solo(仅个人)                -  权限点
            ec-customer-transfer-all(全企业)                   -  权限点
            ec-customer-transfer-dept(所在部门及下级部门)   -  权限点  
        
        ec-customer-auth(权限范围) 
            ec-customer-auth-solo(仅个人)                  -  权限点
            ec-customer-auth-all(全企业)                     -  权限点
            ec-customer-auth-dept(所在部门及下级部门)   -  权限点
           
    ec-customer-gh(公海客户) - 仅仅起到分类左右，不应该作为权限点使用

        ec-customer-gh-obtain(领取客户)    -  权限点
        ec-customer-gh-view(查看公司大公海)   -  权限点
        ec-customer-gh-export(导出公海客户)    -  权限点
        ec-customer-gh-delete(删除公海客户)    -  权限点
        ec-customer-gh-distribution(分配公海客户)           
            ec-customer-gh-distribution-all(全企业)   -  权限点
            ec-customer-gh-distribution-dept(所在部门及下级部门)   -  权限点
            ec-customer-gh-distribution-choosen(指定部门)    -  权限点
        ec-customer-gh-transfer(转换客户类型)                     -  权限点
        ec-customer-gh-repeat-view(查看所有重复客户)         -  权限点     
    ec-customer-more(更多功能)  
        ec-customer-more-person-to-ent(个人转企业客户)        -  权限点    

ec-sales(营销)
    ec-sales-material(营销素材)        
       ec-sales-material-manage(管理营销素材)    -  权限点
    ec-sales-ykt(营客通)
        ec-sales-ykt-manage(管理营客通)     -  权限点


```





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
  "addPrivileges" : [
     "ec-customer-export" ,"ec-customer-demo" 
  ],
	 "delPrivileges" : [
     "ec-customer-export" 
  ]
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
  "msg": "新增失败",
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
