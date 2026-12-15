Flutter 每日小技巧 · Day 007 💡

每个接口都要手动打开和关闭 Loading？

在 MaterialApp.builder 中放一个全局遮罩，用 loading.run() 包装异步请求。

引用计数处理并发，最后一个请求结束才关闭；finally 保证异常时也能恢复。

无需第三方插件，也不用每次传 BuildContext。

源码及 Demo：
https://github.com/HDAES/flutter-daily-plugins/tree/main/day007_global_loading
