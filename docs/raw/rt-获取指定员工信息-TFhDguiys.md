# 获取指定员工信息

> 来源: https://open.workec.com/newdoc/doc/TFhDguiys

组织架构 - 获取指定员工信息

**1.0.0**

**使用场景**

当新增员工的时候可以通过EC账号或者用户ID来获取员工信息

POST```
https://open.workec.com/v2/org/user/findUserInfoById
```
java-sdk

**第一步 引入maven**

[更多参考 ： 如何引入 maven](http://10.0.195.150:6443/newdoc/doc/1jSJquAT6)

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```
    /**
     * 0.0.5
     *	 获取指定员工信息
     */
    @Test
    public void findUserInfoById() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        String userName = "Janson2";
        FindUserInfoVO findUserInfoVO = new FindUserInfoVO();
        findUserInfoVO.setUserId(22222L);
        OrganizationResponse&lt;UserInfoDTO&gt; response = Organization.findUserInfoById(findUserInfoVO);
        System.out.println(JSON.toJSONString(response));
    }
```

参数
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| &nbsp;deptInfo 可选 | &nbsp;boolean | &nbsp;是否返回部门id和部门名称, 默认 false ,不返回 |
| userId&nbsp;&nbsp;可选 | String | 用户ID。 userId、account 必须填写一个。 |
| account&nbsp;&nbsp;可选 | String | 用户账号(登录账号，不一定是手机号码)。userId、account 必须填写一个。 |
| &nbsp;deptInfo | &nbsp;Boolean | &nbsp;true 返回部门信息&nbsp; 默认：false 不返回 |

请求样例

```

```

响应数据
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| code | int | 返回码。&nbsp;200: 代表成功，其他表示具体错误信息&nbsp;408: 查询的用户信息不存在. |
| msg | String | 响应信息。OK代表成功，其他表示具体错误信息 |
| data | Object | 具体业务信息 |
data
| 字段 | 类型 | 描述 |
| --- | --- | --- |
| userId | long | 用户ID |
| mobile | String | 手机号码 |
| email | String | email |
| remark | String | 员工昵称 |
| name | String | 员工姓名 |
| account | String | 员工账号 |
| faceUrl | String | 员工头像 |
| &nbsp;deptId | &nbsp;long | &nbsp;部门id |
| &nbsp;deptName | &nbsp;String | &nbsp;部门名称 |
| &nbsp;address | &nbsp;String | &nbsp;地址 |
| &nbsp;discard | &nbsp;int | &nbsp;账号状态 1禁用 0正常 |

返回样例

```
{ "code": 200,  "msg": "操作成功！"   "data": {    "account": "1111111111",    "email": "1111111111@qq.com",    "faceUrl": "https://ec-web.oss-cn-hangzhou.aliyuncs.com/face/xxxx",    "mobile": "1111111111",    "name": "荆威",    "remark": "",    "userId": 7677369  }}

```
