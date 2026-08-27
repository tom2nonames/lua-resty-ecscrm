## <a >背景</a>
 **考虑到很多用户使用了php语言开发， 而我们只提供了java sdk，没有php sdk, php 用户的使用不方便。</br>
为此，下面写了两个 php demo , 一个是 post 请求， 一个是 get 请求。</br></br>
其他接口的接入， 您只需要了解 请求入参参数 和 请求出参参数， 然后做少量的改动即可。</br>
您也可以根据我们的demo , 优化成您自己工具类。</br></br>**



**对接前，你先要阅读 “接入前必读” 这个章节 ， 了解基本的接入流程**



**非php程序猿， java 程序猿， 如果写的不好，您可以自行改进，也可以给我们提宝贵的意见 **

## <a >1.  PHP 接入例子：post 方法接入</a>

### 例子： 批量新增客户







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

### PHP 代码实现

```php
<?php

/**
 *  签名算法
 *  该方法可以公用
 * @param int $timeStamp
 * @param string $appId
 * @param string $appSecret
 * @return string 返回签名数据
 */
function getSign($timeStamp, $appId, $appSecret)
{
    $sign = "appId={$appId}&appSecret={$appSecret}&timeStamp={$timeStamp}";
    return strtoupper(md5($sign));
}

/**
 * post 业务请求
 * 该方法可以公用
 * @param string $url
 * @param string $jsonData
 * @param int $cid
 * @param string $appId
 * @param string $appSecret
 */
function http_post_json($url, $jsonData, $cid, $appId, $appSecret)
{
    // 1. 获取当前时间戳
    $timeStamp = time() * 1000;
    // 2. 获取签名
    $sign = getSign($timeStamp, $appId, $appSecret);
    // 3. 封装请求头
    $head = array(
        'Content-Type: application/json; charset=utf-8',
        'X-Ec-Cid: ' . $cid,
        'X-Ec-Sign: ' . $sign,
        'X-Ec-TimeStamp: ' . $timeStamp,
        'Content-Length: ' . strlen($jsonData)
    );

    // 3. 传入http 参数
    $ch = curl_init();
    curl_setopt($ch, CURLOPT_POST, 1);
    curl_setopt($ch, CURLOPT_URL, $url);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, 1);
    // https 支持 - 对认证证书来源的检查
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, 0);
    // 请求数据放这里
    curl_setopt($ch, CURLOPT_POSTFIELDS, $jsonData);
    // head
    curl_setopt($ch, CURLOPT_HTTPHEADER, $head);

    // 请求服务器
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    // 组织，返回结果和响应码
    return array(
        $httpCode,
        $response
    );
}

/**
 * 该方法可以公用
 */
function doPost($url, $jsonData)
{
    $cid = 222; // 需要换成您自己的 企业id
    $appId = "222222"; // 需要换成您自己的 appId
    $appSecret = "2222"; // 需要换成您自己的 appSecret
    return http_post_json($url, $jsonData, $cid, $appId, $appSecret);
}

function testAddCustomer()
{
    // 1. 组装请求数据
    $data = array(
        'list' => [
            array(
                "followUserId" => 22222,
                "mobile" => 13522222222,
                "name" => "测试数据1"
            ),
            array(
                "followUserId" => 22222,
                "mobile" => 13522222223,
                "name" => "测试数据2"
            )
        ],
        'optUserId' => '22222'
    );
    $jsonData = json_encode($data);

    // 2. 请求服务器处理
    $url = "https://open.workec.com/v2/customer/addCustomer";
    list ($returnCode, $returnContent) = doPost($url, $jsonData);

    // 3. 输出结果：处理您的结果
    echo "code = " . $returnCode . "\n";
    echo "result = " . $returnContent . "\n";
}
// 测试入口
testAddCustomer();

?>




```











## <a >2.  PHP 接入例子：get 方法接入</a>

### 例子：查询客户分组



### 参考的接口文档

https://open.workec.com/newdoc/003_customer/customer_query.html#getCustomerGroup



### 请求入参

```json
{
  "userId": 22222
}
```

### PHP 代码实现

```php
<?php

/**
 *  签名算法
 *  该方法可以公用
 * @param int $timeStamp
 * @param string $appId
 * @param string $appSecret
 * @return string 返回签名数据
 */
function getSign($timeStamp, $appId, $appSecret)
{
    $sign = "appId={$appId}&appSecret={$appSecret}&timeStamp={$timeStamp}";
    return strtoupper(md5($sign));
}

/**
 * get 请求业务
 * 该方法可以公用
 *
 * @param string $url
 * @param string $jsonData
 * @param int $cid
 * @param string $appId
 * @param string $appSecret
 */
function http_get($url, $cid, $appId, $appSecret)
{
    // 1. 获取当前时间戳
    $timeStamp = time() * 1000;
    // 2. 获取签名
    $sign = getSign($timeStamp, $appId, $appSecret);
    // 3. 封装请求头
    $head = array(
        'Content-Type: application/json; charset=utf-8',
        'X-Ec-Cid: ' . $cid,
        'X-Ec-Sign: ' . $sign,
        'X-Ec-TimeStamp: ' . $timeStamp
    );
    // 3. 传入http 参数
    $ch = curl_init();
    curl_setopt($ch, CURLOPT_URL, $url);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, 1);
    // https 支持 - 对认证证书来源的检查
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, 0);
    // head
    curl_setopt($ch, CURLOPT_HTTPHEADER, $head);

    // 请求服务器
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    // 组织，返回结果和响应码
    return array(
        $httpCode,
        $response
    );
}

/**
 * 该方法可以公用
 * 将参数拼接到url地址中
 * @param string $url
 * @param string $params
 * @return string|string|string
 */
function addParmasToUrl($url, $params)
{
    $urlParmas = $url;
    if (empty($params)) {
        return $urlParmas;
    }
    $isFist = true;
    foreach ($params as $key => $val) {
        if ($isFist) {
            $urlParmas = $urlParmas . "?" . $key . "=" . $val;
            $isFist = false;
        } else {
            $urlParmas = $urlParmas . "&" . $key . "=" . $val;
        }
    }
    return $urlParmas;
}

/**
 * 该方法可以公用
 *
 * @param string $url
 * @param string $params
 * @return string[]
 */
function doGet($url, $params)
{
    // 拼接Url
    $url = addParmasToUrl($url, $params);
    echo "url=" . $url . "\n";
    $cid = 222; // 需要换成您自己的 企业id
    $appId = "222222"; // 需要换成您自己的 appId
    $appSecret = "2222"; // 需要换成您自己的 appSecret
    return http_get($url, $cid, $appId, $appSecret);
}

function testAddCustomer()
{
    // 1. 组装请求数据
    $params = array(
        "userId" => 222222
    );
    // 2. 请求服务器处理
    $url = "https://open.workec.com/v2/customer/getCustomerGroup";
    list ($returnCode, $returnContent) = doGet($url, $params);
    // 3. 输出结果：处理您的结果
    echo "code = " . $returnCode . "\n";
    echo "result = " . $returnContent . "\n";
}
// 测试入口
testAddCustomer();

?>

```



