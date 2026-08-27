## <a id="send">发送通知</a>

### 1. 接口url

   https://open.workec.com/v2/im/message/send

###  2. 功能
    
	提供给第三方发送通知，
	通知对象： ec 销售员
 
###  3. 支持方法 :

   post

### 4. 如何接入sdk(暂无提供java sdk)

### 5. 入参说明

| 参数名称 | 类型 | 是否必须 | 说明|
| :------- | :-------- | :------- | :----- |
| channelId   | int64 | true     | 频道ID, 获取频道id : 企业管理后台 -> 应用互联 -> API开发接口 -> 应用消息推送  |
| receiverType   | int64 | false     | 接收者类型 1 用户 2 企业， 默认为1 |
| receiver   | int64[] | false     | 接收者ID列表 ， 如果receiverType=1,则必须指定至少一个用户，最多 N 个用户|
| bodyTitle   | string | false     | 通知副标题, 不填则展示空 |
| bodyContent   | string | true     | 通知内容文本 |
| images   | string[] | false     | 通知内容展示图片,图片必须为可以直接访问地址， 图文样式 填写该参数 |
| originLink   | string | false     | 跳转详情地址，链接中可以带用户业务需要参数，或者第三方自己的鉴权参数 |
| originMobileLink   | string | false     | 手机独立通知详情跳转地址， originLink 填写了， 该字段才生效 |
| originLinkType   | string | false     | 0 内部浏览器打来， 1 外部浏览器打开， 默认为0 |
| style   | string | true     | 样式 ,目前仅支持 D类样式、S类样式 , 样式不填或者填错默认为D01   ,  [详情参考](https://gitee.com/ec-liudu/openapi/wikis/pages/preview?sort_id=4446006&doc_id=1296782) |
| click   | EcClick | false     |  按钮操作，审批类样式填写 |
| file   | FileInfo | false     |  文件下载相关参数，具体参考下面描述，文件下载类样式填写 |
| addMsg   | AddMsg[] | false     | 自定义扩展字段 , 部分样式支持扩展字段，  [详情参考](https://gitee.com/ec-liudu/openapi/wikis/pages/preview?sort_id=4446006&doc_id=1296782)|

***说明1： originLink,originMobileLink***
1. originLink: 详情跳转， 
2. originMobileLink： 手机端详情跳转，如果不填写， 手机端将会使用 originLink 作为详情跳转地址
3.  如果填写了 originMobileLink， 则必须也要填写 originLink， 否则 originMobileLink 不生效

**复合对象:FileInfo ,EcClick, AddMsg ，参考如下定义**

**EcClick**

| 字段名 | 类型 | 是否必须 | 说明|
| :------- | :-------- | :------- | :----- |
|  hideSubmit  | bool | false     | 是否隐藏主按钮,默认 false |
|  hideCancel  | bool | false     | 是否隐藏主按钮,默认 false  |
|  submit | string | true     | 主按钮名称 |
|   submitAfter | string | true     |主按钮确认后名称  |
|   submitUrl  | string | true     | 主按钮操作URL |
|  cancel  | string | true     | 副按钮名称  |
|  cancelAfter  | string | true     | 副按钮确认后名称  |
|  cancelUrl  | string | true     | 附按钮操作URL  |

**AddMsg**

| 字段名 | 类型 | 是否必须 | 说明|
| :------- | :-------- | :------- | :----- |
|  key  | string | true     | 扩展字段名 ,如果传递扩展字段，这里必填|
|  value  | string | true     | 扩展字段值 ,如果传递扩展字段，这里必填 |

**FileInfo**

| 字段名 | 类型 | 是否必须 | 说明|
| :------- | :-------- | :------- | :----- |
|  icon  | string | true     | 图标地址 |
|  filename  | string | true     | 文件名 |
|  target  | string[] | true     | 下载链接地址 |
		
				

**入参示例**
```json
// 1. D01: 纯文本, 没有自定义字段，没有详情
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,5009386
  ],
  "bodyTitle":"我的标题",
  "bodyContent": "今天是国庆节",
  "style":"D01"
}
```

### 6. 结果说明

**响应结果**

| 字段 | 类型   | 描述  |
| :--- | :------- | :-------- |
| code | int    | 返回码。 200 代表成功|
| msg  | String   | 响应信息。OK代表成功，其他表示具体错误信息       |


** 常见的code [更多信息参考这里](/newdoc/doc/1iqT8Bqqm) **

| 值 | 描述 |
| :--- | :----- |
|200|成功|
|1001|系统错误|
|4001|业务参数错误|


**结果样例**

```json
{
  "code": 200,
  "msg": "成功"
}
```




**全部的入参例子**

```json
// 1. D01: 纯文本, 没有自定义字段，没有详情
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,5009386
  ],
  "bodyTitle":"我的标题",
  "bodyContent": "今天是国庆节",
  "style":"D01"
}

D02: 纯文本, 没自定义字段，有详情

{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,5009386
  ],
  "bodyTitle":"我的标题",
  "bodyContent": "今天是国庆节",
   "originLink" : "https://gitee.com/ec-liudu/openapi/wikis/pages/preview?sort_id=4446006&doc_id=1296782",
  "style":"D02"
}

D03: 纯文本, 有自定义字段，没有详情
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,5009386
  ],
  "bodyTitle":"我的标题",
  "bodyContent": "今天是国庆节",
  "style":"D03",
  "addMsg" : [{
      "key" : "地区",
      "value":"中国"
  },
  {
      "key" : "姓名",
      "value":"李四"
  }]
}


D04: 纯文本, 有自定义字段，有详情

{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,5009386
  ],
  "bodyTitle":"我的标题",
  "bodyContent": "今天是国庆节",
  "originLink" : "https://gitee.com/ec-liudu/openapi/wikis/pages/preview?sort_id=4446006&doc_id=1296782",
  "style":"D03",
  "addMsg" : [{
      "key" : "地区",
      "value":"中国"
  },
  {
      "key" : "姓名",
      "value":"李四"
  }]
}

D05-下载，没自定义字段
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,
    5009386
  ],
  "bodyTitle": "我的标题",
  "bodyContent": "今天是国庆节",
  "file": {
    "icon": "https://wiki.workec.com/pages/viewpage.action?pageId=54563716&preview=/54563716/54565206/image2021-8-5_9-49-14.png",
    "filename": "my-rename.png",
    "target": ["https://wiki.workec.com/pages/viewpage.action?pageId=54563716&preview=/54563716/54565206/image2021-8-5_9-49-14.png"]
  },
  "style": "D05"
}


D06-下载，有自定义字段
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,
    5009386
  ],
  "bodyTitle": "我的标题",
  "bodyContent": "今天是国庆节",
  "file": {
    "icon": "https://wiki.workec.com/pages/viewpage.action?pageId=54563716&preview=/54563716/54565206/image2021-8-5_9-49-14.png",
    "filename": "my-rename.png",
    "target": [
      "https://wiki.workec.com/pages/viewpage.action?pageId=54563716&preview=/54563716/54565206/image2021-8-5_9-49-14.png"
    ]
  },
  "addMsg": [
    {
      "key": "地区",
      "value": "中国"
    },
    {
      "key": "姓名",
      "value": "李四"
    }
  ],
  "style": "D06"
}

D11-图文类,无标题
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,
    5009386
  ],
  "bodyTitle": "我的标题",
  "bodyContent": "今天是国庆节",
  "images": [
      "https://gitee.com/ec-liudu/openapi/raw/main/imgs/begin/corp_admin_enter.png",
      "https://gitee.com/ec-liudu/openapi/raw/main/imgs/begin/corp_admin_api_detail.png"
      ],
  "style": "D11"
}

D12-图文类,有标题
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,
    5009386
  ],
  "bodyTitle": "我的标题",
  "bodyContent": "今天是国庆节",
  "images": [
      "https://gitee.com/ec-liudu/openapi/raw/main/imgs/begin/corp_admin_enter.png",
      "https://gitee.com/ec-liudu/openapi/raw/main/imgs/begin/corp_admin_api_detail.png"
      ],
  "style": "D12"
}

D13-图文类,无标题，无内容
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,
    5009386
  ],
  "bodyTitle": "我的标题",
  "bodyContent": "今天是国庆节",
  "images": [
      "https://gitee.com/ec-liudu/openapi/raw/main/imgs/begin/corp_admin_enter.png",
      "https://gitee.com/ec-liudu/openapi/raw/main/imgs/begin/corp_admin_api_detail.png"
      ],
  "style": "D13"
}

S01-  提交审批
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,
    5009386
  ],
  "bodyTitle": "请假条",
  "bodyContent": "姜老师您好，我饿了，想请假去吃饭",
  "style": "S01",
  "click": {
    "hideSubmit": “true",
    "hideCancel": "true",
    "submit": "通过",
    "submitAfter": "再三考虑通过",
    "submitUrl" : "https://gitee.com/ec-liudu/openapi/raw/main/imgs/begin/corp_admin_enter.png",
    "cancel": "不通过",
    "cancelAfter": "不准请假",
    "cancelUrl": "https://gitee.com/ec-liudu/openapi/raw/main/imgs/begin/corp_admin_enter.png"
  }
}

S02- 审批通过
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,
    5009386
  ],
  "bodyTitle": "请假条",
  "bodyContent": "姜老师您好，我饿了，想请假去吃饭",
  "style": "S02"
}

S03 - 审批 , 不通过
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,
    5009386
  ],
  "bodyTitle": "请假条",
  "bodyContent": "姜老师您好，我饿了，想请假去吃饭",
  "style": "S03"
}

S04 - 审批 , 撤销
{
  "channelId": 133,
  "receiverType": 1,
  "receiver": [
    3456477,
    5009386
  ],
  "bodyTitle": "请假条",
  "bodyContent": "姜老师您好，我饿了，想请假去吃饭",
  "style": "S04"
}

```

