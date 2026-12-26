Flutter 每日小技巧 · Day 018 💡

页面跳转时传参数，返回时还要刷新数据？不用全局变量，也不用层层传回调。

构造函数传入类型安全的参数，await Navigator.push<T>() 等待结果，下一页用 Navigator.pop(context, result) 回传。

返回 null 代表取消，保留原数据；await 后记得检查 mounted。

源码与 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day018_route_result
