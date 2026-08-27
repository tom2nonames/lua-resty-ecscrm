## <a id="special_select">查询指定的某个销售计划</a>

### 1. 接口url

   https://open.workec.com/v2/special/select

###  2. 功能

  **通过 指定的 id  查询某个销售列表**
  
	
###  3. 支持方法 :

   post

### 4. 如何接入sdk

**第一步  引入maven**

* [更多参考 ： 如何引入 maven](/newdoc/doc/1jSJquAT6) 

  

**第二步 拷贝下面单元测试代码到您的项目中，调试通过后使用于您的项目**

```java
	 @Test
    public void querySaleTaskId() throws IOException {
        // 1. 在同一个进程中，第一次调用，需要初始化配置， 后续调用无需初始化, 直接从第二步开始
        // 调试的时候，需要换成您的企业id
        long corpId = MyConfig.corpID;
        // 调试的时候，需要换成您的appId
        String appId = MyConfig.appID;
        // 调试的时候，需要换成您的secret
        String secret = MyConfig.appSecret;
        String path = "/v2/special/select";
        // 初始化配置信息
        Config.initConfig(corpId, appId, secret);
        // 参数
        Map<String,Object> map = new HashMap<>();
        map.put("serviceId","querySaleTaskId");
        // [id] ： 相当于  id = ${您传递的id}
        map.put("params", Arrays.asList(9770));
        // 查询
        // 1.构建  接口Url
        String postUrl = HttpUtils.buildUrl(path);
        // 2. 构建请求参数
        String paramsJson = JSONObject.toJSONString(map);
        String resp = HttpUtils.post(paramsJson, postUrl);
        // 处理结果
        System.out.println(resp);
    }
```

### 5. 入参说明


| 字段      | 类型                   | 是否必填 | 描述                  |
| :-------- | :--------------------- | :------- | :-------------------- |
| serviceId  | string                  | true     | 业务id，这里固定是 querySaleTask     |
| params      |   array  | true     | 业务id 对应的参数 |


#### 格式补充：serviceId 和其对应的 params
```json

serviceId=querySaleTaskId
params(参数) : [id] 
# 相当于  id = ${您传递的id}
id :   要查询的销售id
完整参数示例:
{
	"serviceId" : "querySaleTaskId",
	"params" : [11111]
}

```

### 6. 出参说明 (每次最多返回1条数据)

**1. 最多返回 1 个记录**

**2. 所有返回结果的 id 都等于 传递的id 参数**


| 字段      | 类型             | 描述                  |
| :-------- | :--------------------- | :-------------------- |
| id         |         long      |      销售任务ID|  |
| configId       |          int      |        任务配置ID  |
| corpId          |         long      |       企业ID  |
| userId           |        long      |       用户ID  |
| departmentId      |       int   |           部门ID  |
| userName          |       string    |       用户名称  |
| remark            |       string       |    任务摘要  |
| description        |      string     |      任务说明  |
| memo            |         string    |       任务备注  |
| condition       |         int         |     任务条件  1：无条件，2：新入职，3：新增客户 4:添加标签  |
| subCondition      |       string   |        任务条件详情  |
| type          |           int         |     任务类型 1：新增客户，2：电话联系，3：短信联系  |
| isRead     |              int        |      任务是否已读  0：否，1：是,  |
| deadlineTime      |       string    |       任务截止日期, 格式2020-11-11 00:00:00  |
| finishTime         |      string      |     任务完成日期,格式2020-11-11 00:00:00  |
| finishNumber       |      int       |       已执行任务数(包含逾期已执行任务数)  |
| overdueNumber      |      int     |         逾期已执行任务数  |
| total               |     int         |     任务总量 (有条件任务总量会变化)  |
| createTime        |       string     |      创建时间  |
| updateTime       |        string      |     最后修改时间  |



