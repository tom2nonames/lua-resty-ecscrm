# 加密方式调用API接口

> 来源: https://open.workec.com/newdoc/doc/KeDJo1Wh5

# 加密方式调用API接口

---


## 对接指引


    
- 需在原有请求头信息的基础上加上 <font color=red>  X-Ec-Encryption-Type </font>  参数,值为 <font color=red>  AES </font> 



| 参数名称       | 说明                   | in     | 是否必须 | 类型   |
| :------------- | :--------------------- | :----- | :------- | :----- |
| Content-Type       | 除了文件上传，其他接口都是： application/json              | header | true     | string |
| X-Ec-Cid       | 企业ID                 | header | true     | string |
| X-Ec-Sign      | 请求签名               | header | true     | string |
| X-Ec-TimeStamp | 请求时间戳，精确到毫秒 | header | true     | string |
| X-Ec-Encryption-Type| 数据加密传输指定:AES | header | true     | string |

</br>

-   点击此处<a href="https://html.ecqun.com/kf/sdk/openwin.html?corpid=21299&cstype=rand&mode=0&cskey=spAa0wPhYEOKk1s6oR&scheme=2&source=110" target="_blank"> 【在线客服】</a>获取<font color=red>  加密密钥 </font> 

</br>

##### 可用接口

| 接口名称       | 操作                   | 
| :------------- | :--------------------- |
| 手机查询客户(查重)      | <a href="https://open.workec.com/newdoc/doc/1Ox1UVJkkM" target="_blank">查看接口详情</a>             |
| 新增客户      | <a href="https://open.workec.com/newdoc/doc/1jx5GQqVE" target="_blank">查看接口详情</a>             |
| 录入线索      | <a href="https://open.workec.com/newdoc/doc/2PDQ5hfqZy" target="_blank">查看接口详情</a>             |


##### 参考示例

<font color=red>  错误示例1: </font>
若接口未返回数据，请用下面解密方法decrypt看能否正常解密数据

</br>
<font color=red>  错误示例2: </font></br>
{</br>
    "msg": "body解析异常,请检查json字符串是否符合要求",</br>
    "code": 10004</br>
}</br>
检查请求头是否有传递X-Ec-Encryption-Type该参数
</br>

</br>
</br>
</br>
</br>
<font color=red> 不要使用以下加密参数调用API，仅供验证加密算法使用 </font>
</br>
<font color=red> 正式调用接口的加密字符串请调用加密算法跟分配的对应密钥生成</font>
```
//密钥
cbfc354f946317573f50d08a93123dfb

新增客户接口参数

{"list":[{"createCrmType":0,"followUserId":10001,"mobile":"18230561227","name":"客户名必传"}],"optUserId":10000,"repeat":false}

加密字符串

yJjrdptnCXWvKXt1tcTUajrd++1ROEtSBXWouFT3qkl5AlvdfHhXzQBHUxAPzXci0FE7+rQoKHJpqaagTru4sPvoFU9aYjnlC+TkWxUCSUFzzCZ38sqkWrIJXvSw3IFrl2isHGxxTkNOVXZh1zlSOjojtNx8pyiMz2V6CM2oRqJXcWF35wwGHYKqJ/EEb+Cu


手机查询客接口参数
{"mobile":"18230520000"}

加密字符串
ZBDv3pgDEOWBmZKjP4yGoDkPkYLd1VnSnJC7Rfd4LLw=


```







```
// 加密
public static String encrypt(String param, String sKey) throws Exception {
    if (sKey == null) {
        System.out.print("Key为空null");
        return null;
    }
    if (sKey.length() != 16) {
        System.out.print("Key长度不是16位");
        return null;
    }
    byte[] raw = sKey.getBytes("utf-8");
    SecretKeySpec skeySpec = new SecretKeySpec(raw, "AES");
    Cipher cipher = Cipher.getInstance("AES/ECB/PKCS5Padding");
    cipher.init(Cipher.ENCRYPT_MODE, skeySpec);
    byte[] encrypted = cipher.doFinal(param.getBytes("utf-8"));

    return Base64.getEncoder().encodeToString(encrypted);
}
```


```
// 解密
public static String decrypt(String sSrc, String sKey) throws Exception {
    try {
        if (sKey == null) {
            System.out.print("Key为空null");
            return null;
        }
        if (sKey.length() != 16) {
            System.out.print("Key长度不是16位");
            return null;
        }
        byte[] raw = sKey.getBytes("utf-8");
        SecretKeySpec skeySpec = new SecretKeySpec(raw, "AES");
        Cipher cipher = Cipher.getInstance("AES/ECB/PKCS5Padding");
        cipher.init(Cipher.DECRYPT_MODE, skeySpec);
        byte[] encrypted1 = Base64.getDecoder().decode(sSrc);
        try {
            byte[] original = cipher.doFinal(encrypted1);
            String originalString = new String(original, "utf-8");
            return originalString;
        } catch (Exception e) {
            System.out.println(e.toString());
            return null;
        }
    } catch (Exception ex) {
        System.out.println(ex.toString());
        return null;
    }
}
```

