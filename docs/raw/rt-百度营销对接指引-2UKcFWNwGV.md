# 百度营销对接指引

> 来源: https://open.workec.com/newdoc/doc/2UKcFWNwGV

#   百度营销对接指引



### 步骤1-新建规则


![]( https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/new.gif)
<center>自定义规则名称</center>

<br>
<br>

### 步骤2-线索通知接口设置

![]( https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/notify_url.gif)
<center>填写通知URL</center>


<br>
<br>
如何获取企业id（X-Ec-Cid）
<br>
<br>

![]( https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/corpId.gif)
<center>自定义请求头 X-Ec-Cid</center>


<br>
<br>
如何获取密钥（X-Ec-Third-Token），联系在线客服获取独立的token，可点击下方链接查看动图
<br>
<br>

![]( https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/get_token.gif)



<br>
<br>
填写 __data_from___ 默认值为2
<br>
<br>


![]( https://gitee.com/ec-liudu/openapi/raw/main/imgs/baidu/data_from.gif )
<center>填写参数 __data_from___</center>

### 步骤3-映射关系设置
<br>
<br>
搭建基木鱼账户ID（ucid），可点击下方链接查看动图
<br>
<br>
![]( https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/baidu_uid.gif )


<br>
<br>

线索ID(clueId)
<br>
<br>
<img src="https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/clueId.gif" alt="线索ID"/><br/>


<br>
<br>
如何填写表单字段
<br>
<br>
<img src="https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/form.gif" alt="表单字段"/><br/>
<center>该图方式为系统字段，若需定义自定义字段参考 线索ID(clueId)方式</center>

### 步骤4-自定义字段设置
<br>
<br>
自定义字段：需要填写ec必传字段操作人optUserId

<br>
followUserId不填，数据默认进入大公海，填了进入指定用户名下，团队客户可查
<br>
具体操作步骤，optUserId，followUserId 获取方式，可点击下方链接查看动图
<br>

<img src="https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/custom.gif" alt="自定义字段"/><br/>


<br>
<br>

### 步骤5-配置完成开始测试


##### 错误1

{"msg":"X-Ec-Cid必填参数为空","code":10005}

{"msg":"权限认证失败,服务系统异常","code":1004}

<br>
该错误提示为请求头的X-Ec-Cid 未传值，判断为百度方面原因，可将步骤2中的X-Ec-Cid X-Ec-Third-Token放入自定义配置里面
<br>





<img src="https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/X-Cid_error.gif" alt="X-Ec-Cid报错解决"/><br/>





##### 错误2

{"msg":"成功","code":200,"data":{"successIdList":[],"failureList":[{"index":0,"failureCause":"mobile请求参数值无效,value=example","code":3003}]}}

<br>
<img src="https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/param_error.gif" alt="请求参数错误"/><br/>

<br>
<br>
<br>

### 效果展示
<br>
<img src="https://ec-space-1251002710.cos.ap-shanghai.myqcloud.com/ecpublic/other/openapi/baidu/view.gif" alt="效果展示"/><br/>


<br>
<br>
<br>
<br>

<br>
<br>

<br>
<br>

<br>
<br>
<br>
<br>


