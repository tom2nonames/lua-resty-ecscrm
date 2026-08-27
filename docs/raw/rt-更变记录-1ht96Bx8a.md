# 更变记录

> 来源: https://open.workec.com/newdoc/doc/1ht96Bx8a

# 当前最新版本
``` java
<dependency>
  <groupId>com.workec.open</groupId>
  <artifactId>javaSdk</artifactId>
  <version>0.1.8</version>
</dependency>
```

***

# 0.1.8 -  客户支持创建人筛选

### sdk 版本

``` java
<!-- https://mvnrepository.com/artifact/com.workec.open/javaSdk -->

<dependency>
    <groupId>com.workec.open</groupId>
    <artifactId>javaSdk</artifactId>
    <version>0.1.8</version>
</dependency>

```

***


## 1. 企业客户增强（0.1.7）

``` java

// 1. 给企业客户 新增 企业联系人 - 现在支持自定义字段
接口文档地址: https://open.workec.com/newdoc/doc/2SJjr3qiRM

// 2. 给企业客户 修改 企业联系人 - 现在支持自定义字段
接口文档地址: https://open.workec.com/newdoc/doc/2SJkRkYpZY

// 3. 查询企业客户 的 企业联系人 - 现在返回自定义字段 
接口文档地址: https://open.workec.com/newdoc/doc/2SJkiZU0wj

// 4. 新增查询企业联系人自定义字段的接口
接口文档地址: https://open.workec.com/newdoc/doc/1ENlyqKqSY

```


## 2. 标签能力增强（0.1.7）

``` java

// 1. 重命名标签组
接口文档地址: https://open.workec.com/newdoc/doc/1F5PnjipWz

// 2. 删除客户标签
接口文档地址:  https://open.workec.com/newdoc/doc/1F5G7OmH9c

```


## 3. 其他接口增强（0.1.6）
```java

1. 用户查询接口-支持部门
接口文档地址:  https://open.workec.com/newdoc/doc/TFhDguiys

2. 获取ec在线用户
接口文档地址: https://open.workec.com/newdoc/doc/1H3aeppIM0

```

			
# 版本更新日志

# 0.1.5 -  2021-05-18（即将上线）
### 1. [查询客户列表优化](/newdoc/doc/257slYQKO)
  
```
包括
1.   新增返回字段： 业务组公海id  -  publicPondId
2.   新增返回字段： 是否是 api 新增的 - apiAdd
3.   新增返回字段： 企业客户 or 个人客户 - crmType
4.   新增返回字段：分享者列表(被分享人)  - shareUserId
5.   新增查询字段：是否是共享的客户  -  shared 
6.   新增查询字段：查询共享给某人的客户- shareUserId 
7.   新增查询字段：查询某人共享的客户  - shareFromUserId
8.   新增查询字段：企业客户 or 个人客户 - crmType
9.   新增查询字段：是否是API 新增的 - apiAdd
```

### 2. 接口可以配置超时时间 ： 现在 java sdk 支持 超时时间限制， 超过时间，直接快速失败

### 3. 各种无法解析的异常错误，现在支持统一处理，返回成 {"code":xxx,"msg":"error"} 的形式



# 0.1.1 -  2021-03-05

### 1. 接口增强 - 文件上传支持上传到指定的目录
接口文档 :https://open.workec.com/newdoc/doc/1jxg5rqxY

### 2. 接口新增 - 客户资料-文件列表查询
接口文档 : https://open.workec.com/newdoc/doc/XEtfELaZV

### 3. 接口新增 - 客户资料-文件目录查询
接口文档 :https://open.workec.com/newdoc/doc/XEv18Q5n2


### 4. 接口新增 - 导出电话历史记录(新版)
   **1. 原来只能查询最近一年的轨迹，现在时间不限制**
	
   **2. 更高的性能查询**
	 
接口文档 :https://open.workec.com/newdoc/doc/trX0FFh0N

### 5. 接口增强 - 分页查询客户轨迹 
 **1. 现在查询这个接口，可以不指定 trajectoryType 参数（也就是说，可以不用先知道轨迹类型，就可以查询轨迹） **
 
 **2. 原来只能查询最近一年的轨迹，现在不限制，客户端有的，这里都能查询到  **
 
接口文档 :https://open.workec.com/newdoc/doc/1kFT56gIa


### 6. 功能新增 - 针对接口进行授权，只有授权的接口才能在API调用
 
   **背景1： 能有效的防止第三方开发,调用您的非授权接口，导致数据丢失 (主要防止外部公司在未经授权的情况下, 查询手机)**
	 
  ** 背景2： 在不更改口令的前提下，暂时禁用所有的接口调用**
	 
	 如何开通配置 ： 在线客户找 EC 工程师 -> 评估业务接口 -> 授权指定的业务接口 -> OK（达到防止数据安全的作用）
	    
	 
# 0.1.0 -  2020-12-18
***1. 新增客户 支持微信字段 ***

***2. 合并客户 支持微信字段 ***

***3. 更新客户 支持微信字段 ***

***4. 批量更新客户 支持微信字段 ***

***5. 客户列表查询 支持微信字段 返回***

***6. 新增客户 ：新增客户失败后，除了返回错误原因外，现在还加上了错误码:code ***

***7. 客户列表查询 的结果返回 新增了 最后流转时间(最近入库时间) ***

***8. 客户列表查询 的结果返回 新增了 最近连续时间和联系方式  ***

***9. 客户列表查询 的结果返回 新增了 手机数组，邮箱数组，微信数组 等字段  ***

***10. 通过API新增客户，对于成功的客户，现在会发送消息框通知用户 ***

***11. 轨迹查询，支持更多的种类  ***



***说明： *** 

*** 1.  在某些情况下， 一个客户是可以有多个手机，多个邮箱，多个微信的，***

***之前只返回一个系统手机，邮箱，现在新增数组字段，返回所有的手机，邮箱，微信***

***2. 新增客户成功 发送消息的频率 ： 每隔一段时间（目前2分钟）， 或者入库成功客户积累到 N个客户（暂定50个）： 就会发送一次 ***

***3. 新增客户成功 发送消息的格式 ： 张三 通过API 为您导入 100 条数据   ， 点击进入可以查看详情 ***


### 客户列表查询接口:  https://open.workec.com/newdoc/doc/257slYQKO

# 0.0.9 -  2020-10-31
*  新增 ：新增统一查询接口 ，支持查询销售任务
*  
# 0.0.8 -  2020-08-31


*   修改 ： [获取自定义字段接口](/newdoc/doc/26fdLfhUC)  区分 企业客户自定义字段 和 个人客户自定义字段
*   新增：  新增企业联系人的 增删改查接口，   [详情参考这里](/newdoc/doc/2SJjr3qiRM) 
*   新增：  企业客户 API 操作说明页面 [详情参考这里](/newdoc/doc/2SJl9Teyph) 
*   新增：  系统字段的中文和英文名字 对照表 [详情参考这里](/newdoc/doc/1jRy6T9uy) 
*   新增：  新增 主动推送记录 查询[详情参考这里](/newdoc/doc/2UCZAFYjQr) 
*   新增：  主动推新增几种类型 [详情参考这里](/newdoc/doc/1jTSbKY3c) 


***


***
# 0.0.7 -  2020-07-28
*   修改 ： 电话外呼接口 新增备注， 该备注被标记在 通话记录，用于外呼类型分类， 给外呼 打标签
*   修改： 通话记录 & 导出历史通话记录 接口 新增 返回 备注参数(memo)
*   说明： 以上修改是在原来拓展的基础上 新增字段，兼容之前的接口

***
# 0.0.6 -  2020-07-20
*   新增  [获取客户头像接口](/newdoc/doc/1RaOk8sao) -  现在支持给客户资料上传文件
# 0.0.5 -  2020-07-01
### ** 除了下面列举的接口，sdk0.0.5还有其他接口（这些接口是未稳定的，还没有提供接口文档，不要使用 ,有接口文档的接口，才可以使用sdk）**

*   新增  [文件上传接口](/newdoc/doc/1jxg5rqxY) -  现在支持给客户资料上传文件
*  新增   [客户资料 -高级查询接口](/newdoc/doc/258H9Xxxo)： 通过各种条件，灵活的查询自己的客户库数据
*  新增  [获取指定员工信息接口](/newdoc/doc/TFhDguiys)： 您可以查询到员工具体的信息( v1版本迁移过来 )
*  新增  [联系记录 - 导出跟进记](/newdoc/doc/TEKenTnxK)录 ( v1版本迁移过来 )
*  新增  [联系记录 - 批量添加跟进记录](/newdoc/doc/TEKMFExzK)( v1版本迁移过来 )
*  新增  [联系记录 - 导出历史跟进记录](/newdoc/doc/TEKv6O0rw)( v1版本迁移过来 )
*  新增  [联系记录 - 导出历史短信记录](/newdoc/doc/TEM5MJ1uj)( v1版本迁移过来 )
*  新增  [联系记录 - 导出历史电话记录](/newdoc/doc/TELhK4RIB)( v1版本迁移过来 )
*  新增  [联系记录 - 添加电话记录](/newdoc/doc/TEMYpP63H)( v1版本迁移过来 )
*  修改：[分页查询客户轨迹](/newdoc/doc/1kFT56gIa) 接口现在支持查询最近一年的轨迹， 但是每次查询的最长跨度时间是 31 天
*  

# 0.0.4   - 2020-05-01

* 加入高级查询接口 ：
* 加入统计相关接口


# 0.0.3   - 2020-04-01



* 首次发版


