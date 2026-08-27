# 6. 各种ID数据获取

> 来源: https://open.workec.com/newdoc/doc/1YaGiv4l5

1. **什么是企业id (corpid 或者 CorpID)**

**
**

    1.1 企业id, 对应的接口文档里面的 corpid， 每个企业只有一个，代表一个企业的唯一Id

    1.2  进入 企业管理后台（企业管理） ， 找到** 我的企业 -> 企业信息** ， 然后点击进入， 里面有个  corpid  就是企业id

**2. 如何开通api （或者如何查看 AppID,AppSecret ）**

    2.1. 进入 企业管理后台（企业管理）

    2.2.  找到 **应用互联  ->  API 开放接口**  ，进入配置界面，然后操作即可

    2.3  界面里面， 如果已经开通 API ，可以看到** AppID,AppSecret** 等信息。

    [参考 这里获取](https://open.workec.com/newdoc/doc/7wQRq1umF) 更多信息

**3. optUserId & followUserId & userId 分别是什么**

optUserId: 操作人的用户id

followUserId: 跟进人的用户Id, 值为 0 表示公海数据

userId： 用户id

**如何获取用户id?**

**3.1 通过接口获取用户id  **

   # 通过组织架构，查询所有的用户列表

   https://open.workec.com/newdoc/doc/26E1HRnwW

   # 通过手机号码查询用户id

    https://open.workec.com/newdoc/doc/TFhDguiys

**3.2 通过企业管理后台查看**

  3.1.  找到 **组织架构 ->  员工&部门**   ，进入员工界面

  3.2 随便挑选一个员工， 进入员工详情界面， 里面的 userid 就是 当前员工对应的用户id
