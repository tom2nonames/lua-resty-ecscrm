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


function testUpload()
{
    $url = "https://open.workec.com/v2/customer/file/upload";
    
    $cid = 21299; // 需要换成您自己的 企业id
    $appId = "xx"; // 需要换成您自己的 appId
    $appSecret = "xx"; // 需要换成您自己的 appSecret
    // 1. 获取当前时间戳
    $timeStamp = time() * 1000;
    // 2. 获取签名
    $file_path = 'ec_api_demo2.php';
    $sign = getSign($timeStamp, $appId, $appSecret);
    
    // 3. 封装请求头
    $head = array(
        'Content-Type: multipart/form-data',
        'X-Ec-Cid: ' . $cid,
        'X-Ec-Sign: ' . $sign,
        'X-Ec-TimeStamp: ' . $timeStamp
    );

    // 3. 传入http 参数
    $ch = curl_init();
    curl_setopt($ch, CURLOPT_POST, 1);
    curl_setopt($ch, CURLOPT_URL, $url);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, 1);
    // https 支持 - 对认证证书来源的检查
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, 0);
    // 请求数据放这里
    curl_setopt($ch, CURLOPT_POSTFIELDS, [
    'crmId' => '3034911329',
    'optUserId' => '3325939',
    'file' => new CURLFile($file_path) ,
    ]);
    // head
    curl_setopt($ch, CURLOPT_HTTPHEADER, $head);

    // 请求服务器
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    // 组织，返回结果和响应码
    echo $timeStamp;
    echo $response;
}

// 测试入口
testUpload();

?>

```



