## <a >背景</a>
 **考虑到很多用户使用了c#语言开发， 而我们只提供了java sdk，没有c# sdk, c# 用户的使用不方便。</br>
为此，下面写了 c# post请求 demo 。</br></br>
其他接口的接入， 您只需要了解 请求入参参数 和 请求出参参数， 然后做少量的改动即可。</br>
您也可以根据我们的demo , 优化成您自己工具类。</br></br>**

**对接前，你先要阅读 “接入前必读” 这个章节 ， 了解基本的接入流程**

**非c#程序猿， java 程序猿， 如果写的不好，您可以自行改进，也可以给我们提宝贵的意见 **

## <a >1.  c# 接入例子：post 方法接入</a>

### 例子： 批量新增客户



### 参考的接口文档

http://localhost:4000/003_customer/customer_update.html#addCustomer



### 请求入参

```json
{
  "list": [
    {
      "followUserId": 22222,
      "mobile": "13522222222",
      "name": "测试数据1"
    },
    {
      "followUserId": 22222,
      "mobile": "13522222223",
      "name": "测试数据2"
    }
  ],
  "optUserId": 22222
}
```

### c# 代码实现

```c#

using System;
using System.Text;
using DotNet.Utilities;
using System.Security.Cryptography;
namespace c_demo2

{
    public class HttpTest
    {
        public void Test()
        {
            //替换您的corpID
            String corpID = ""; 
            //替换您的appID     
            String appID = "";
            //替换您的appSecret        
            String appSecret = "";  

            HttpHelper http = new HttpHelper();
            string json = "{\"list\":[{\"followUserId\":13171977,\"mobile\":\"13511111590\",\"name\":\"" + "李四测试" + "\"}],\"optUserId\":13171977}";
            HttpItem item = new HttpItem()
            {
                //URL必需项
                URL = "https://open.workec.com/v2/customer/addCustomer",
                Encoding = Encoding.UTF8,
                Method = "post",
                PostDataType = PostDataType.String,
                PostEncoding = Encoding.UTF8,
                Postdata = json,
                ContentType = "application/json;charset=utf-8"
            };

            TimeSpan ts = DateTime.UtcNow - new DateTime(1970, 1, 1, 0, 0, 0, 0);
            string timeStamp = Convert.ToInt64(ts.TotalMilliseconds).ToString();
            Console.WriteLine("timeStamp:" + timeStamp);
            item.Header.Add("x-ec-cid", corpID);
            item.Header.Add("appid", appID);
            item.Header.Add("appsecret", appSecret);
            item.Header.Add("X-Ec-TimeStamp", timeStamp);
            string sign = getSign(appID, appSecret, timeStamp);
            Console.WriteLine("sign:" + sign);
            item.Header.Add("X-Ec-Sign", sign);
            //请求
            HttpResult result = http.GetHtml(item);
            Console.WriteLine("result:" + result.Html);
        }
        public static string getSign(string appId, string appSecret, string timeStamp)
        {
            StringBuilder str = new StringBuilder();
            str.Append("appId=" + appId);
            str.Append("&appSecret=" + appSecret);
            str.Append("&timeStamp=" + timeStamp);
            using (MD5 mi = MD5.Create())
            {
                byte[] buffer = Encoding.Default.GetBytes(str.ToString());
                byte[] newBuffer = mi.ComputeHash(buffer);
                StringBuilder sb = new StringBuilder();
                for (int i = 0; i < newBuffer.Length; i++)
                {
                    sb.Append(newBuffer[i].ToString("x2"));
                }
                return sb.ToString().ToUpper();
            }
        }
    }
}
```

### C# HttpHelper基类库



```c#
http://tool.sufeinet.com/CodePreview/CodeView.aspx
```







