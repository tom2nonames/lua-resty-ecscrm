# 新增角色

---


## 1.接口描述


    
- 接口请求地址      https://open.workec.com/v2/role/add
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
| roleName    | String      | 是    | 角色名称   |               
| privilegeList    | List<String>      | 是    | 初始权限列表，如果不传递，只会创建一个空角色，没有分配权限点   |               

 
           
**权限点描述**
      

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
| data  | Role | 创建成功后，返回的角色信息  |


	
**Role**  

| 字段 | 类型   | 描述                                        |
| :--- | :----- | :------------------------------------------ |
| corpId | Long    | 企业id |
| userId | Long   | 操作人uid (ec 的userid) |
| roleId | Long   | 角色id 唯一标识符， 更新，删除的时候，需要这个标识符 |
| roleName | String   | 角色名称 |

		

	





### 4. 示例

**输入示例**
      
```json
{
  "userId" : 111,
  "roleName" : "销售管理员",
  "privilegeList" : [
     "ec-customer-export" ,
     "ec-customer-demo"
   ]
}



```

**输出示例**
      
```json

{
  "code": 200,
  "msg": "成功",
  "data": {
    "corpId": 21266,
    "userId": 1222,
    "roleId": 12,
    "roleName": "新增的角色",
    
  }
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
