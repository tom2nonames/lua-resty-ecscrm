# 统计相关接口说明

> 来源: https://open.workec.com/newdoc/doc/1jStMSEdM

## <a id="sequential">环比数据</a>

​    **什么是环比是数据呢？**

   例如：

​        数据1： 最近7天的qq联系次数

​        数据2：  上一个7天(也就是最近7天，在往前推7天)的qq联系次数

​        数据1的环比数据 ： 包括两个值

​       trend = 0 (或者1)

​			 当  数据1 <  数据 2时， 趋势下降, trend=0 ;  

​             当  数据1 >  数据2 时， 趋势上升, trend=1

​           percentage : 0.8 



## <a id="digitalMap">数字图</a>
返回的数据样式参考， 支持您通过相关图表组件，渲染成实际图形

数字图（参考EC客户端 -> 应用中心 -> 销售管理 -> 看板数据）：

![](/newdoc/assets/img/api/shuzi.jpg)



## <a id="histogram">柱状图</a>
返回的数据样式参考， 支持您通过相关图表组件，渲染成实际图形


柱状图（参考EC客户端 -> 应用中心 -> 销售管理 -> 看板数据）：

![](/newdoc/assets/img/api/zhuzhuang.jpg)

## <a id="lineGraph">折线图</a>
返回的数据样式参考， 支持您通过相关图表组件，渲染成实际图形

折线图（参考EC客户端 -> 应用中心 -> 销售管理 -> 看板数据）：

![](/newdoc/assets/img/api/zhexian.jpg)












