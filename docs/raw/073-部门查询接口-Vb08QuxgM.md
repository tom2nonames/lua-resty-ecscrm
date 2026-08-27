## <a id="create">通过部门id查询部门数据</a>

### 1. 接口url

  https://open.workec.com/v2/org/dept/getDeptInfosByIds

  

###  2. 功能

   通过部门id查询部门数据




###  3. 支持方法 :

   post



### 4. 入参说明
| 参数名称   | 类型    | 是否必须 | 说明         |
| :--------- | :------ | :------- | :----------- |
| deptIds     | Long[] | true     | 部门id列表 ，最多50个id |

 **入参示例**

```json
{
  "deptIds" : [3239464,3477070,3478552]
}

```

### 5. 结果说明

**响应结果** 

| 字段 | 类型   | 描述                                                   |
| :--- | :----- | :----------------------------------------------------- |
| code | int    | 返回码。 200 代表成功，[更多信息参考这里](/newdoc/doc/1iqT8Bqqm) |
| msg  | String | 响应信息。OK代表成功，其他表示具体错误信息             |
| data | Object | 具体业务信息                                           |

**<a id="query_data">data对象信息</a>**

| 参数名称 | 类型 | 说明       |
| :------- | :--- | :--------- |
| deptId   | long | 部门的ID |
| deptName   | String | 部门的名称 |
| parentDeptId   | long | 父部门的ID |

**结果样例**

```json
{
  "msg": "成功",
  "code": 200,
  "data": [
    {
      "deptId": 3239464,
      "deptName": "西南销售中心",
      "parentDeptId": 3239456
    }
  ]
}
```

[异常结果：参考场景的错误码](/newdoc/doc/1iqT8Bqqm)

